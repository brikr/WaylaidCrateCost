local _, ns = ...

local Items = {}
ns.Items = Items

-- Item IDs for every material a Waylaid Crate is known to accept. Crate tooltips list
-- materials by name, and C_Item.GetItemInfoInstant(name) only resolves items already in
-- the client's cache, so this keeps lookups working for items you haven't seen yet.
local KNOWN = {
  -- Ore
  ["Copper Ore"] = 2770,
  ["Tin Ore"] = 2771,
  ["Iron Ore"] = 2772,
  ["Silver Ore"] = 2775,
  ["Gold Ore"] = 2776,
  ["Mithril Ore"] = 3858,
  ["Truesilver Ore"] = 7911,
  ["Thorium Ore"] = 10620,
  ["Dark Iron Ore"] = 11370,
  -- Bars
  ["Copper Bar"] = 2840,
  ["Bronze Bar"] = 2841,
  ["Silver Bar"] = 2842,
  ["Iron Bar"] = 3575,
  ["Tin Bar"] = 3576,
  ["Gold Bar"] = 3577,
  ["Steel Bar"] = 3859,
  ["Mithril Bar"] = 3860,
  ["Truesilver Bar"] = 6037,
  ["Dark Iron Bar"] = 11371,
  ["Thorium Bar"] = 12359,
  -- Herbs
  ["Silverleaf"] = 765,
  ["Mageroyal"] = 785,
  ["Peacebloom"] = 2447,
  ["Earthroot"] = 2449,
  ["Briarthorn"] = 2450,
  ["Bruiseweed"] = 2453,
  ["Wild Steelbloom"] = 3355,
  ["Kingsblood"] = 3356,
  ["Liferoot"] = 3357,
  ["Khadgar's Whisker"] = 3358,
  ["Grave Moss"] = 3369,
  ["Fadeleaf"] = 3818,
  ["Wintersbite"] = 3819,
  ["Stranglekelp"] = 3820,
  ["Goldthorn"] = 3821,
  ["Firebloom"] = 4625,
  ["Purple Lotus"] = 8831,
  ["Arthas' Tears"] = 8836,
  ["Sungrass"] = 8838,
  ["Blindweed"] = 8839,
  ["Ghost Mushroom"] = 8845,
  ["Gromsblood"] = 8846,
  ["Dreamfoil"] = 13463,
  ["Golden Sansam"] = 13464,
  ["Mountain Silversage"] = 13465,
  ["Plaguebloom"] = 13466,
  ["Icecap"] = 13467,
  -- Engineering parts
  ["Handful of Copper Bolts"] = 4359,
  ["Copper Tube"] = 4361,
  ["Copper Modulator"] = 4363,
  ["Bronze Tube"] = 4371,
  ["Whirring Bronze Gizmo"] = 4375,
  ["Bronze Framework"] = 4382,
  ["Iron Strut"] = 4387,
  ["Gold Power Core"] = 10558,
  ["Mithril Tube"] = 10559,
  ["Unstable Trigger"] = 10560,
  ["Mithril Casing"] = 10561,
  ["Thorium Widget"] = 15994,
  ["Thorium Tube"] = 16000,
  ["Truesilver Transformer"] = 18631,
  -- Cloth and leather
  ["Light Leather"] = 2318,
  ["Medium Leather"] = 2319,
  ["Linen Cloth"] = 2589,
  ["Wool Cloth"] = 2592,
  ["Heavy Leather"] = 4234,
  ["Thick Leather"] = 4304,
  ["Silk Cloth"] = 4306,
  ["Mageweave Cloth"] = 4338,
  ["Rugged Leather"] = 8170,
  ["Runecloth"] = 14047,
  -- Bolts and hides
  ["Bolt of Linen Cloth"] = 2996,
  ["Bolt of Woolen Cloth"] = 2997,
  ["Cured Light Hide"] = 4231,
  ["Cured Medium Hide"] = 4233,
  ["Cured Heavy Hide"] = 4236,
  ["Bolt of Silk Cloth"] = 4305,
  ["Bolt of Mageweave"] = 4339,
  ["Cured Thick Hide"] = 8172,
  ["Bolt of Runecloth"] = 14048,
  -- Enchanting
  ["Greater Magic Essence"] = 10939,
  ["Strange Dust"] = 10940,
  ["Small Glimmering Shard"] = 10978,
  ["Greater Astral Essence"] = 11082,
  ["Soul Dust"] = 11083,
  ["Large Glimmering Shard"] = 11084,
  ["Greater Mystic Essence"] = 11135,
  ["Vision Dust"] = 11137,
  ["Small Glowing Shard"] = 11138,
  ["Large Glowing Shard"] = 11139,
  ["Greater Nether Essence"] = 11175,
  ["Dream Dust"] = 11176,
  ["Small Radiant Shard"] = 11177,
  ["Large Radiant Shard"] = 11178,
  ["Small Brilliant Shard"] = 14343,
  ["Large Brilliant Shard"] = 14344,
}

local byLowerName = {}
for name, itemID in pairs(KNOWN) do
  byLowerName[name:lower()] = itemID
end

-- Resolves an item name to an itemID, or nil if it isn't a known/cached item.
function Items.GetIDByName(name)
  local itemID = byLowerName[name:lower()]
  if itemID then
    return itemID
  end
  itemID = C_Item.GetItemInfoInstant(name)
  if itemID then
    byLowerName[name:lower()] = itemID
  end
  return itemID
end
