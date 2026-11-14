local _, ns = ...

local LABEL = "|cff33ccffWCC|r "
local GRAY = CreateColor(0.6, 0.6, 0.6)

local function OptionText(option)
  return string.format("%dx %s", option.qty, option.name)
end

local function CostText(option)
  return option.cost and ns.Pricing.FormatMoney(option.cost) or GRAY:WrapTextInColorCode("no price")
end

-- True when the tooltip belongs to a frame inside the Auction House window (Blizzard's
-- or Auctionator's tabs), i.e. the crate is being hovered in an AH listing.
local function IsFromAuctionHouse(tooltip)
  local ahFrame = AuctionHouseFrame or AuctionFrame
  local frame = ahFrame and ahFrame:IsShown() and tooltip:GetOwner()
  while frame do
    if frame == ahFrame then
      return true
    end
    frame = frame:GetParent()
  end
  return false
end

local function IncludeCratePrice(tooltip)
  local mode = ns.db.options.crateCost
  return mode == "always" or (mode == "auction" and IsFromAuctionHouse(tooltip))
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
  if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then
    return
  end
  local itemName = data and data.lines and data.lines[1] and data.lines[1].leftText
  if not ns.Crate.IsCrate(itemName) then
    return
  end

  local options = ns.Crate.Evaluate(data.lines, true)
  if #options == 0 then
    tooltip:AddLine(LABEL .. GRAY:WrapTextInColorCode("Couldn't read fill options (/wcc dump)"))
    return
  end

  local cheapest = options[1]
  if not cheapest.cost then
    tooltip:AddLine(LABEL .. GRAY:WrapTextInColorCode("No Auctionator prices for any fill option"))
  else
    tooltip:AddDoubleLine(LABEL .. "Cheapest: " .. OptionText(cheapest), CostText(cheapest), 1, 0.82, 0, 1, 1, 1)
  end

  if ns.db.options.showAll or IsShiftKeyDown() then
    for index = cheapest.cost and 2 or 1, #options do
      local option = options[index]
      tooltip:AddDoubleLine("    " .. OptionText(option), CostText(option), 0.8, 0.8, 0.8, 1, 1, 1)
    end
  end
  if not cheapest.cost or not data.id then
    return
  end

  local total = cheapest.cost
  if IncludeCratePrice(tooltip) then
    local cratePrice = ns.Crate.GetCratePrice(data.id)
    if cratePrice then
      total = total + cratePrice
      tooltip:AddDoubleLine(LABEL .. "Crate price", ns.Pricing.FormatMoney(cratePrice), 1, 0.82, 0, 1, 1, 1)
      tooltip:AddDoubleLine(LABEL .. "Total", ns.Pricing.FormatMoney(total), 1, 0.82, 0, 1, 1, 1)
    else
      tooltip:AddDoubleLine(LABEL .. "Crate price", GRAY:WrapTextInColorCode("no price"), 1, 0.82, 0, 1, 1, 1)
    end
  end

  local favor = ns.db.options.showFavor and ns.Crate.GetFavor(data.id, itemName)
  if favor then
    local label = string.format("Per Merchant's Favor (%d)", favor)
    tooltip:AddDoubleLine(LABEL .. label, ns.Pricing.FormatMoney(math.floor(total / favor + 0.5)), 1, 0.82, 0, 1, 1, 1)
  end
  ns.Debug("%s: %d options, cheapest %s, favor %s", itemName, #options, cheapest.name, tostring(favor))
end)
