local _, ns = ...

local LABEL = "|cff33ccffWCC|r "
local GRAY = CreateColor(0.6, 0.6, 0.6)

local function OptionText(option)
  return string.format("%dx %s", option.qty, option.name)
end

local function CostText(option)
  return option.cost and ns.Pricing.FormatMoney(option.cost) or GRAY:WrapTextInColorCode("no price")
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
  if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then
    return
  end
  local itemName = data and data.lines and data.lines[1] and data.lines[1].leftText
  if not ns.Crate.IsCrate(itemName) then
    return
  end

  local options = ns.Crate.Evaluate(data.lines)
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

  if ns.db.showAll or IsShiftKeyDown() then
    for index = cheapest.cost and 2 or 1, #options do
      local option = options[index]
      tooltip:AddDoubleLine("    " .. OptionText(option), CostText(option), 0.8, 0.8, 0.8, 1, 1, 1)
    end
  end
  ns.Debug("%s: %d options, cheapest %s", itemName, #options, cheapest.name)
end)
