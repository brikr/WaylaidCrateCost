local _, ns = ...

local Pricing = {}
ns.Pricing = Pricing

local function GetAuctionPrice(itemID)
  return Auctionator.API.v1.GetAuctionPriceByItemID(ns.callerID, itemID)
end

-- Price the item is sold for by a merchant, cached by Auctionator when merchants are visited.
local function GetVendorPrice(itemID)
  return Auctionator.API.v1.GetVendorPriceByItemID(ns.callerID, itemID)
end

-- Cheapest known way to acquire one of the item, or nil if unpriced.
function Pricing.GetUnitCost(itemID)
  local auction, vendor = GetAuctionPrice(itemID), GetVendorPrice(itemID)
  if auction and vendor then
    return math.min(auction, vendor)
  end
  return auction or vendor
end

function Pricing.FormatMoney(copper)
  return GetMoneyString(copper, true)
end
