local _, ns = ...

local Ranking = {}
ns.Ranking = Ranking

-- Every Waylaid Crate (each is either white or green; GetFavor reads quality by ID).
local CRATE_IDS = {
  248682, 248683, 248684, 248685, 248686, 248687, 248688, 248689, 248690, 248691,
  248692, 248693, 248694, 248695, 248696, 248697, 248698, 248699, 248702, 248703,
  248704, 248705, 248706, 248707, 248708, 248709, 248710, 248711, 248712, 248713,
}
local LOAD_TIMEOUT = 5
local TOP_COUNT = 5

local running = false

-- Calls onDone(CRATE_IDS) once every crate's item data has loaded (or timed out), so their
-- names and tooltips are available.
local function LoadCrates(onDone)
  local pending, finished = #CRATE_IDS, false
  local function Finish()
    if not finished then
      finished = true
      onDone(CRATE_IDS)
    end
  end
  for _, itemID in ipairs(CRATE_IDS) do
    Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
      pending = pending - 1
      if pending == 0 then
        Finish()
      end
    end)
  end
  C_Timer.After(LOAD_TIMEOUT, Finish)
end

-- Prices one crate. Returns a row { itemID, name, cheapest, fillCost, cratePrice, favor,
-- total, perFavor } where any price can be nil, or nil when the crate isn't loaded yet.
local function Describe(itemID)
  local name = C_Item.GetItemInfo(itemID)
  local data = C_TooltipInfo.GetItemByID(itemID)
  if not name or not data or not data.lines then
    return nil
  end
  local cheapest = ns.Crate.Evaluate(data.lines)[1]
  local row = {
    itemID = itemID,
    name = name,
    cheapest = cheapest,
    fillCost = cheapest and cheapest.cost,
    cratePrice = ns.Crate.GetCratePrice(itemID),
    favor = ns.Crate.GetFavor(itemID, name),
  }
  if row.fillCost and row.cratePrice then
    row.total = row.fillCost + row.cratePrice
    if row.favor then
      row.perFavor = row.total / row.favor
    end
  end
  return row
end

-- Returns a fully priced row or nil with a reason.
local function Evaluate(itemID)
  local row = Describe(itemID)
  if not row then
    return nil, "not loaded"
  elseif not row.fillCost then
    return nil, "no bundle prices"
  elseif not row.cratePrice then
    return nil, "no crate price"
  elseif not row.favor then
    return nil, "unknown favor"
  end
  return row
end

local function Report(crateIDs)
  local results, skipped = {}, 0
  for _, itemID in ipairs(crateIDs) do
    local result, reason = Evaluate(itemID)
    if result then
      table.insert(results, result)
    else
      skipped = skipped + 1
      ns.Debug("skipped %s: %s", C_Item.GetItemInfo(itemID) or itemID, reason)
    end
  end
  table.sort(results, function(a, b)
    return a.perFavor < b.perFavor
  end)

  if #results == 0 then
    ns.Print("no crates could be priced (%d found); scan crates and their materials with Auctionator first", #crateIDs)
    return
  end
  local Money = ns.Pricing.FormatMoney
  ns.Print("best cost per Merchant's Favor, buying the crate from the AH:")
  for rank = 1, math.min(TOP_COUNT, #results) do
    local r = results[rank]
    local link = select(2, C_Item.GetItemInfo(r.itemID)) or tostring(r.itemID)
    print(string.format("  %d. %s: |cffffffff%s|r per favor (%d)", rank, link, Money(math.floor(r.perFavor + 0.5)), r.favor))
    print(string.format("      crate %s + %dx %s %s = %s", Money(r.cratePrice), r.cheapest.qty, r.cheapest.name, Money(r.cheapest.cost), Money(r.total)))
  end
  if skipped > 0 then
    ns.Print("|cff999999%d of %d crates skipped (no AH price for the crate or its bundles)|r", skipped, #crateIDs)
  end
end

function Ranking.PrintBest()
  if running then
    return
  end
  running = true
  ns.Print("checking crate prices...")
  LoadCrates(function(crateIDs)
    running = false
    Report(crateIDs)
  end)
end

-- Calls onDone(rows) with a row (see Describe) for every crate that loaded.
function Ranking.Collect(onDone)
  LoadCrates(function(crateIDs)
    local rows = {}
    for _, itemID in ipairs(crateIDs) do
      local row = Describe(itemID)
      if row then
        table.insert(rows, row)
      else
        ns.Debug("skipped %s: not loaded", itemID)
      end
    end
    onDone(rows)
  end)
end
