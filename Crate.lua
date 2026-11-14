local _, ns = ...

local Crate = {}
ns.Crate = Crate

-- Raw lines of the most recent crate tooltip, for /wcc dump.
local lastLines

function Crate.IsCrate(itemName)
  return itemName ~= nil and itemName:lower():find("waylaid crate", 1, true) ~= nil
end

-- Merchant's Favor from a white (common) crate of each tier; green crates give double.
local FAVOR_BY_TIER = {
  apprentice = 5,
  journeyman = 10,
  expert = 15,
  artisan = 20,
}

-- Merchant's Favor the crate rewards on turn-in, or nil if its tier/quality is unknown.
function Crate.GetFavor(itemID, itemName)
  local lower = itemName:lower()
  local base
  for tier, favor in pairs(FAVOR_BY_TIER) do
    if lower:find(tier, 1, true) then
      base = favor
      break
    end
  end
  local quality = C_Item.GetItemQualityByID(itemID)
  if not base or not quality then
    return
  end
  -- 2 = Uncommon (green).
  return quality >= 2 and base * 2 or base
end

-- The crate's own auction price, or nil if Auctionator has none.
function Crate.GetCratePrice(itemID)
  return Auctionator.API.v1.GetAuctionPriceByItemID(ns.callerID, itemID)
end

-- Strips color codes (|cffRRGGBB, |cnNAME:, |r), textures and bullets from a tooltip line.
local function Clean(text)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", "")
  text = text:gsub("|T.-|t", ""):gsub("|A.-|a", "")
  return strtrim((text:gsub("^[%s%-%*•]+", "")))
end

-- Parses one bundle line, e.g. "20 Soul Dust" (from "- 20 Soul Dust").
local function ParseBundle(text)
  local qty, name = text:match("^(%d+)%s*[xX]?%s+(.+)$")
  if not qty then
    return
  end
  name = strtrim(name)
  local itemID = ns.Items.GetIDByName(name)
  if itemID then
    return { itemID = itemID, name = name, qty = tonumber(qty) }
  end
end

-- Returns the crate's fill bundles: list of { itemID, name, qty }. The tooltip lists them
-- inside the "Use:" text, one per embedded newline:
--   Use: Fill the crate with any bundle from the following list:
--   - 20 Soul Dust
--   - 4 Greater Astral Essence
function Crate.ParseOptions(lines)
  local options, seen = {}, {}
  for index = 2, #lines do
    for part in (lines[index] .. "\n"):gmatch("(.-)\r?\n") do
      local option = ParseBundle(Clean(part))
      if option and not seen[option.itemID] then
        seen[option.itemID] = true
        table.insert(options, option)
      end
    end
  end
  return options
end

-- Prices each option. Returns the options sorted cheapest first (unpriced last), each with
-- unitCost and cost (nil when unpriced).
function Crate.PriceOptions(options)
  for _, option in ipairs(options) do
    option.unitCost = ns.Pricing.GetUnitCost(option.itemID)
    option.cost = option.unitCost and option.unitCost * option.qty
  end
  table.sort(options, function(a, b)
    if a.cost and b.cost then
      return a.cost < b.cost
    end
    return a.cost ~= nil and b.cost == nil
  end)
  return options
end

-- Prices the bundles listed in tooltip data lines ({ leftText = ... } tables).
-- remember = true keeps the lines for /wcc dump.
function Crate.Evaluate(tooltipLines, remember)
  local lines = {}
  for _, line in ipairs(tooltipLines) do
    table.insert(lines, line.leftText or "")
  end
  if remember then
    lastLines = lines
  end
  return Crate.PriceOptions(Crate.ParseOptions(lines))
end

function Crate.DumpLastTooltip()
  if not lastLines then
    ns.Print("hover a Waylaid Crate first")
    return
  end
  ns.Print("last crate tooltip (%d lines):", #lastLines)
  for index, text in ipairs(lastLines) do
    print(string.format("  %d: %s", index, (text:gsub("|", "||"))))
  end
  local options = Crate.ParseOptions(lastLines)
  ns.Print("parsed %d option(s):", #options)
  for _, option in ipairs(options) do
    print(string.format("  %dx %s (item %d)", option.qty, option.name, option.itemID))
  end
end
