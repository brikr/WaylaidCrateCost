local addonName, ns = ...

local DEFAULTS = {
  showAll = false,
  showFavor = true,
  -- When to add the crate's own AH price: "never", "auction" (hovering it in the AH UI) or "always".
  crateCost = "auction",
}

local category

ns.RegisterEvent("ADDON_LOADED", function(loadedName)
  if loadedName ~= addonName then
    return
  end
  ns.db.options = ns.db.options or {}
  local options = ns.db.options
  for key, value in pairs(DEFAULTS) do
    if options[key] == nil then
      options[key] = value
    end
  end

  local layout
  category, layout = Settings.RegisterVerticalLayoutCategory(C_AddOns.GetAddOnMetadata(addonName, "Title"))

  local function AddHeader(text)
    if layout and CreateSettingsListSectionHeaderInitializer then
      layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
    end
  end

  local function Register(key, varType, label)
    return Settings.RegisterAddOnSetting(category, "WCC_" .. key, key, options, varType, label, DEFAULTS[key])
  end

  local function AddCheckbox(key, label, tooltip)
    Settings.CreateCheckbox(category, Register(key, "boolean", label), tooltip)
  end

  local function AddDropdown(key, label, tooltip, choices)
    local function GetChoices()
      local container = Settings.CreateControlTextContainer()
      for _, choice in ipairs(choices) do
        container:Add(choice[1], choice[2])
      end
      return container:GetData()
    end
    local CreateDropdown = Settings.CreateDropdown or Settings.CreateDropDown
    CreateDropdown(category, Register(key, "string", label), GetChoices, tooltip)
  end

  AddHeader("Tooltip")
  AddCheckbox("showAll", "List every bundle", "Always list every fill bundle sorted by cost, not only the cheapest. Holding Shift shows them either way.")
  AddCheckbox("showFavor", "Show cost per Merchant's Favor", "Show the cost divided by the Merchant's Favor the crate rewards (5/10/15/20 for Apprentice/Journeyman/Expert/Artisan, doubled for green crates).")
  AddDropdown("crateCost", "Include crate's AH price", "Add the crate's own auction price to the total and the cost per Merchant's Favor.", {
    { "never", "Never" },
    { "auction", "Only in the Auction House" },
    { "always", "Always" },
  })

  if layout and CreateSettingsButtonInitializer then
    AddHeader("Best crates")
    layout:AddInitializer(CreateSettingsButtonInitializer(
      "Top 5 cost per Merchant's Favor",
      "Print to chat",
      function()
        ns.Ranking.PrintBest()
      end,
      "Print the 5 crates with the lowest cost per Merchant's Favor, including buying the crate from the AH. Same as /wcc best.",
      true
    ))
  end

  Settings.RegisterAddOnCategory(category)
end)

function ns.OpenOptions()
  Settings.OpenToCategory(category:GetID())
end
