local _, ns = ...

local Crate = {}
ns.Crate = Crate

-- Raw lines of the most recent crate tooltip, for /wcc dump.
local lastLines

function Crate.IsCrate(itemName)
  return itemName ~= nil and itemName:lower():find("waylaid crate", 1, true) ~= nil
end

-- Strips color codes, textures, bullets and trailing punctuation from a tooltip line.
local function Clean(text)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", "")
  text = text:gsub("^[%s%-%*\"•]+", ""):gsub("[%s%.,;\"]+$", "")
  return text
end

-- Matchers for one "fill option" segment. Each returns name, need, have (have optional).
-- The exact in-game format isn't documented, so several plausible layouts are accepted;
-- a segment only counts if its name resolves to an item.
local MATCHERS = {
  -- "5/20 Copper Ore"
  function(s)
    local have, need, name = s:match("^(%d+)%s*/%s*(%d+)%s+(.+)$")
    return name, need, have
  end,
  -- "Copper Ore: 5/20", "Copper Ore 5/20", "Copper Ore (5/20)"
  function(s)
    local name, have, need = s:match("^(.-)[%s:]+%(?(%d+)%s*/%s*(%d+)%)?$")
    return name, need, have
  end,
  -- "20 Copper Ore", "20x Copper Ore", "20 x Copper Ore"
  function(s)
    local need, name = s:match("^(%d+)%s*[xX]?%s*(.+)$")
    return name, need
  end,
  -- "Copper Ore x20", "Copper Ore x 20"
  function(s)
    local name, need = s:match("^(.-)%s+[xX]%s*(%d+)$")
    return name, need
  end,
  -- "Copper Ore (20)"
  function(s)
    local name, need = s:match("^(.-)%s*%((%d+)%)$")
    return name, need
  end,
  -- Count mid-sentence, e.g. "Fill with 20 Copper Ore"
  function(s)
    local need, name = s:match("(%d+)%s*[xX]?%s+(%a.+)$")
    return name, need
  end,
}

local function ParseSegment(segment)
  for _, matcher in ipairs(MATCHERS) do
    local name, need, have = matcher(segment)
    if name and need then
      name = strtrim(name)
      local itemID = name ~= "" and ns.Items.GetIDByName(name)
      if itemID then
        return { itemID = itemID, name = name, need = tonumber(need), have = tonumber(have) or 0 }
      end
    end
  end
end

-- A "Label: rest" prefix is dropped before matching; labels that sound like progress
-- ("Contains: 5 Copper Ore") are treated as the crate's current contents instead.
local PROGRESS_WORDS = { "contain", "fill", "progress", "current", "deposit" }

local function SplitLabel(text)
  local label, rest = text:match("^([^:%d]+):%s*(.+)$")
  if not label then
    return nil, text
  end
  local lower = label:lower()
  for _, word in ipairs(PROGRESS_WORDS) do
    if lower:find(word, 1, true) then
      return "progress", rest
    end
  end
  return nil, rest
end

-- Parses "20 Copper Ore or 20 Tin Ore" style text into options.
local function ParseText(text)
  local parsed = {}
  for segment in (text .. " or "):gmatch("(.-)%s+or%s+") do
    local option = ParseSegment(Clean(segment))
    if option then
      table.insert(parsed, option)
    end
  end
  return parsed
end

-- Returns the crate's fill options: list of { itemID, name, need, have }, deduped by item.
function Crate.ParseOptions(lines)
  local options, byItem, progress = {}, {}, {}
  for index = 2, #lines do
    local text = Clean(lines[index])
    local kind
    local parsed = ParseText(text)
    if #parsed == 0 then
      local rest
      kind, rest = SplitLabel(text)
      if rest ~= text then
        parsed = ParseText(rest)
      end
    end
    for _, option in ipairs(parsed) do
      if kind == "progress" then
        progress[option.itemID] = option.need
      elseif not byItem[option.itemID] then
        byItem[option.itemID] = option
        table.insert(options, option)
      end
    end
  end
  for itemID, amount in pairs(progress) do
    if byItem[itemID] and byItem[itemID].have == 0 then
      byItem[itemID].have = amount
    end
  end
  return options
end

-- Prices each option. Returns the options sorted cheapest first (unpriced last), each with
-- remaining (= need - have), unitCost and cost (nil when unpriced).
function Crate.PriceOptions(options)
  for _, option in ipairs(options) do
    option.remaining = math.max(option.need - option.have, 0)
    option.unitCost = ns.Pricing.GetUnitCost(option.itemID)
    option.cost = option.unitCost and option.unitCost * option.remaining
  end
  table.sort(options, function(a, b)
    if a.cost and b.cost then
      return a.cost < b.cost
    end
    return a.cost ~= nil and b.cost == nil
  end)
  return options
end

function Crate.Evaluate(tooltipLines)
  local lines = {}
  for _, line in ipairs(tooltipLines) do
    table.insert(lines, line.leftText or "")
  end
  lastLines = lines
  return Crate.PriceOptions(Crate.ParseOptions(lines))
end

function Crate.DumpLastTooltip()
  if not lastLines then
    ns.Print("hover a Waylaid Crate first")
    return
  end
  ns.Print("last crate tooltip (%d lines):", #lastLines)
  for index, text in ipairs(lastLines) do
    print(string.format("  %d: %s", index, text:gsub("|", "||")))
  end
  local options = Crate.ParseOptions(lastLines)
  ns.Print("parsed %d option(s):", #options)
  for _, option in ipairs(options) do
    print(string.format("  %s (%d): need %d, have %d", option.name, option.itemID, option.need, option.have))
  end
end
