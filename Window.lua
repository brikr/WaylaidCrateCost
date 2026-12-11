local _, ns = ...

local Window = {}
ns.Window = Window

local ROW_HEIGHT = 22
local HEADER_HEIGHT = 22
local PADDING = 12
local SCROLLBAR_WIDTH = 20
local GRAY = CreateColor(0.6, 0.6, 0.6)

local function Money(copper)
  if not copper then
    return GRAY:WrapTextInColorCode("no price")
  end
  return ns.Pricing.FormatMoney(math.floor(copper + 0.5))
end

local COLUMNS = {
  { key = "name", label = "Crate", width = 250, justify = "LEFT" },
  { key = "favor", label = "Favor", width = 50, justify = "CENTER",
    text = function(row) return row.favor and tostring(row.favor) or GRAY:WrapTextInColorCode("?") end },
  { key = "cratePrice", label = "Crate price", width = 115, justify = "RIGHT" },
  { key = "fillCost", label = "Cheapest fill", width = 115, justify = "RIGHT" },
  { key = "perFavor", label = "Per favor", width = 115, justify = "RIGHT" },
}

local TABLE_WIDTH = 0
for _, column in ipairs(COLUMNS) do
  TABLE_WIDTH = TABLE_WIDTH + column.width
end

local frame, scrollBox, headers, statusText, footerText
local rows = {}
local sortKey, sortAscending = "perFavor", true
local loading = false

-- Unpriced (nil) values always sort last, whichever the direction.
local function Compare(a, b)
  local va, vb = a[sortKey], b[sortKey]
  if va == nil or vb == nil then
    if va == vb then
      return a.name < b.name
    end
    return vb == nil
  end
  if va == vb then
    return a.name < b.name
  end
  if sortAscending then
    return va < vb
  end
  return va > vb
end

local function UpdateHeaders()
  for _, header in ipairs(headers) do
    local arrow = header.Arrow
    if header.column.key == sortKey then
      arrow:Show()
      if sortAscending then
        arrow:SetTexCoord(0, 0.5625, 1, 0)
      else
        arrow:SetTexCoord(0, 0.5625, 0, 1)
      end
    else
      arrow:Hide()
    end
  end
end

local function Populate()
  table.sort(rows, Compare)
  scrollBox:SetDataProvider(CreateDataProvider(rows), ScrollBoxConstants.RetainScrollPosition)
  UpdateHeaders()
  if loading then
    statusText:SetText("Loading crates...")
    statusText:Show()
  elseif #rows == 0 then
    statusText:SetText("No crates loaded yet. Try Refresh in a moment.")
    statusText:Show()
  else
    statusText:Hide()
  end
end

local function FormatAge(seconds)
  if seconds < 60 then
    return "just now"
  elseif seconds < 3600 then
    return string.format("%d min ago", math.floor(seconds / 60))
  elseif seconds < 86400 then
    return string.format("%.1f hours ago", seconds / 3600)
  end
  return string.format("%.1f days ago", seconds / 86400)
end

-- Most recent full/browse scan Auctionator recorded, or nil if it has none.
local function GetLastScanTime()
  local state = Auctionator and Auctionator.SavedState
  if not state then
    return
  end
  local latest
  for _, key in ipairs({ "TimeOfLastGetAllScan", "TimeOfLastReplicateScan", "TimeOfLastBrowseScan" }) do
    local value = state[key]
    if type(value) == "number" and (not latest or value > latest) then
      latest = value
    end
  end
  return latest
end

local function UpdateFooter()
  local scanned = GetLastScanTime()
  if scanned then
    footerText:SetFormattedText("Last Auctionator scan: |cffffffff%s|r (%s)",
      date("%Y-%m-%d %H:%M", scanned), FormatAge(time() - scanned))
  else
    footerText:SetText("Last Auctionator scan: " .. GRAY:WrapTextInColorCode("none recorded"))
  end
end

local function Refresh()
  UpdateFooter()
  if loading then
    return
  end
  loading = true
  Populate()
  ns.Ranking.Collect(function(collected)
    loading = false
    rows = collected
    if frame:IsShown() then
      Populate()
    end
  end)
end

local function InitRow(button, row)
  if not button.cells then
    button:SetHeight(ROW_HEIGHT)
    button:RegisterForClicks("LeftButtonUp")
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.08)

    button.Icon = button:CreateTexture(nil, "ARTWORK")
    button.Icon:SetSize(ROW_HEIGHT - 4, ROW_HEIGHT - 4)
    button.Icon:SetPoint("LEFT", 4, 0)

    button.cells = {}
    local x = 0
    for index, column in ipairs(COLUMNS) do
      local cell = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      cell:SetJustifyH(column.justify)
      cell:SetWordWrap(false)
      local left = index == 1 and (ROW_HEIGHT + 4) or 6
      cell:SetPoint("LEFT", x + left, 0)
      cell:SetWidth(column.width - left - 6)
      button.cells[index] = cell
      x = x + column.width
    end

    button:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetItemByID(self.row.itemID)
      GameTooltip:Show()
    end)
    button:SetScript("OnLeave", GameTooltip_Hide)
    button:SetScript("OnClick", function(self)
      local link = select(2, C_Item.GetItemInfo(self.row.itemID))
      if link then
        HandleModifiedItemClick(link)
      end
    end)
  end

  button.row = row
  button.Icon:SetTexture(C_Item.GetItemIconByID(row.itemID))
  for index, column in ipairs(COLUMNS) do
    local cell = button.cells[index]
    if column.key == "name" then
      cell:SetText(row.name)
      local color = ITEM_QUALITY_COLORS[C_Item.GetItemQualityByID(row.itemID) or 1]
      if color then
        cell:SetTextColor(color.r, color.g, color.b)
      end
    elseif column.text then
      cell:SetText(column.text(row))
    else
      cell:SetText(Money(row[column.key]))
    end
  end
end

local function CreateHeaders(parent)
  headers = {}
  local x = 0
  for _, column in ipairs(COLUMNS) do
    local header = CreateFrame("Button", nil, parent)
    header.column = column
    header:SetSize(column.width, HEADER_HEIGHT)
    header:SetPoint("TOPLEFT", x, 0)
    local highlight = header:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.08)

    local label = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetText(column.label)
    local arrow = header:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture("Interface\\Buttons\\UI-SortArrow")
    arrow:SetSize(9, 8)
    header.Arrow = arrow
    if column.justify == "RIGHT" then
      label:SetPoint("RIGHT", -6, 0)
      arrow:SetPoint("RIGHT", label, "LEFT", -3, 0)
    elseif column.justify == "CENTER" then
      label:SetPoint("CENTER")
      arrow:SetPoint("LEFT", label, "RIGHT", 3, 0)
    else
      label:SetPoint("LEFT", 6, 0)
      arrow:SetPoint("LEFT", label, "RIGHT", 3, 0)
    end

    header:SetScript("OnClick", function()
      if sortKey == column.key then
        sortAscending = not sortAscending
      else
        sortKey = column.key
        -- Cheapest first for prices; most favor first for favor; A-Z for names.
        sortAscending = column.key ~= "favor"
      end
      Populate()
    end)
    table.insert(headers, header)
    x = x + column.width
  end
end

local function CreateWindow()
  frame = CreateFrame("Frame", "WaylaidCrateCostFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(TABLE_WIDTH + SCROLLBAR_WIDTH + PADDING * 2, 460)
  frame:SetPoint("CENTER")
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:Hide()
  table.insert(UISpecialFrames, frame:GetName())

  local title = frame.TitleText or frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  if not frame.TitleText then
    title:SetPoint("TOP", 0, -5)
  end
  title:SetText("Waylaid Crate Cost")

  local headerRow = CreateFrame("Frame", nil, frame)
  headerRow:SetPoint("TOPLEFT", PADDING, -30)
  headerRow:SetSize(TABLE_WIDTH, HEADER_HEIGHT)
  CreateHeaders(headerRow)

  local settingsButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  settingsButton:SetSize(90, 22)
  settingsButton:SetPoint("BOTTOMRIGHT", -PADDING, 10)
  settingsButton:SetText("Settings")
  settingsButton:SetScript("OnClick", function()
    frame:Hide()
    ns.OpenOptions()
  end)

  local refreshButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  refreshButton:SetSize(90, 22)
  refreshButton:SetPoint("RIGHT", settingsButton, "LEFT", -6, 0)
  refreshButton:SetText("Refresh")
  refreshButton:SetScript("OnClick", Refresh)

  footerText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  footerText:SetPoint("LEFT", frame, "BOTTOMLEFT", PADDING + 2, 21)
  footerText:SetPoint("RIGHT", refreshButton, "LEFT", -8, 0)
  footerText:SetJustifyH("LEFT")

  scrollBox = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
  scrollBox:SetPoint("TOPLEFT", headerRow, "BOTTOMLEFT", 0, -2)
  scrollBox:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PADDING + SCROLLBAR_WIDTH), 40)

  local scrollBar = CreateFrame("EventFrame", nil, frame, "WowTrimScrollBar")
  scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 4, 0)
  scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 4, 0)

  local view = CreateScrollBoxListLinearView(0, 0, 0, 0)
  view:SetElementExtent(ROW_HEIGHT)
  view:SetElementInitializer("Button", InitRow)
  view:SetPanExtent(ROW_HEIGHT * 3)
  ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

  statusText = scrollBox:CreateFontString(nil, "OVERLAY", "GameFontDisable")
  statusText:SetPoint("CENTER")

  frame:SetScript("OnShow", Refresh)
end

function Window.Toggle()
  if not frame then
    CreateWindow()
  end
  frame:SetShown(not frame:IsShown())
end
