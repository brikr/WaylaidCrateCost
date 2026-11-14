local addonName, ns = ...

-- Identifies us to the Auctionator API.
ns.callerID = addonName

local eventFrame = CreateFrame("Frame")
local handlers = {}

function ns.RegisterEvent(event, handler)
  if not handlers[event] then
    handlers[event] = {}
    eventFrame:RegisterEvent(event)
  end
  table.insert(handlers[event], handler)
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
  for _, handler in ipairs(handlers[event]) do
    handler(...)
  end
end)

function ns.Print(fmt, ...)
  print("|cff33ccffWCC|r " .. string.format(fmt, ...))
end

function ns.Debug(fmt, ...)
  if ns.db and ns.db.debug then
    ns.Print("|cff999999" .. fmt .. "|r", ...)
  end
end

local DEFAULTS = {
  debug = false,
  -- Show every fill option (sorted by cost) instead of only the cheapest.
  showAll = false,
}

ns.RegisterEvent("ADDON_LOADED", function(loadedName)
  if loadedName ~= addonName then
    return
  end
  WaylaidCrateCostDB = WaylaidCrateCostDB or {}
  ns.db = WaylaidCrateCostDB
  for key, value in pairs(DEFAULTS) do
    if ns.db[key] == nil then
      ns.db[key] = value
    end
  end
end)

SLASH_WAYLAIDCRATECOST1 = "/wcc"
SlashCmdList.WAYLAIDCRATECOST = function(msg)
  local cmd = strtrim(msg or ""):lower()
  if cmd == "debug" then
    ns.db.debug = not ns.db.debug
    ns.Print("debug %s", ns.db.debug and "on" or "off")
  elseif cmd == "all" then
    ns.db.showAll = not ns.db.showAll
    ns.Print("show all options %s (hold Shift to show them either way)", ns.db.showAll and "on" or "off")
  elseif cmd == "dump" then
    ns.Crate.DumpLastTooltip()
  else
    ns.Print("/wcc all - toggle listing every fill option")
    ns.Print("/wcc dump - print the last Waylaid Crate tooltip's lines and how they parsed")
    ns.Print("/wcc debug - toggle debug output")
  end
end
