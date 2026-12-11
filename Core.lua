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

ns.RegisterEvent("ADDON_LOADED", function(loadedName)
  if loadedName ~= addonName then
    return
  end
  WaylaidCrateCostDB = WaylaidCrateCostDB or {}
  ns.db = WaylaidCrateCostDB
  -- showAll moved into ns.db.options.
  ns.db.showAll = nil
end)

SLASH_WAYLAIDCRATECOST1 = "/wcc"
SlashCmdList.WAYLAIDCRATECOST = function(msg)
  local cmd = strtrim(msg or ""):lower()
  if cmd == "debug" then
    ns.db.debug = not ns.db.debug
    ns.Print("debug %s", ns.db.debug and "on" or "off")
  elseif cmd == "best" then
    ns.Ranking.PrintBest()
  elseif cmd == "dump" then
    ns.Crate.DumpLastTooltip()
  elseif cmd == "settings" or cmd == "options" or cmd == "config" then
    ns.OpenOptions()
  else
    ns.Window.Toggle()
  end
end
