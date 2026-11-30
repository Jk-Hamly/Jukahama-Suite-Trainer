local addonName, ns = ...
local Jukahama = Jukahama

local L = Jukahama.L
local Module = ns.module

-- Events the open window follows; the browser registers them while it is shown and refreshes
-- on each.
local WINDOW_EVENTS = {
  "TRAINER_UPDATE",
  "TRAINER_SERVICE_INFO_NAME_UPDATE",
  "PLAYER_MONEY",
  -- Learning or ranking up a profession changes the footer's skill bar.
  "SKILL_LINES_CHANGED",
}

-- The game's status filters, in menu order: Blizzard's trainer filters by these too, and the
-- game remembers them.
local STATUS_FILTERS = {
  { key = "available", label = L["Not learned"] },
  { key = "unavailable", label = L["Unavailable"] },
  { key = "used", label = L["Learned"] },
}

-- The category shown, or nil for every category; reset each time a trainer opens.
local selectedCategory
-- The selected skill's entry, valid until the next refresh replaces it; nil when none.
local selectedEntry

-- Returns the trainer's skills in one category (or all); the browser searches and sorts them.
local function CollectEntries()
  return ns.Data:Collect(selectedCategory)
end

-- True when the game shows skills with this status.
local function IsStatusShown(status)
  return GetTrainerServiceTypeFilter(status)
end

-- Shows or hides skills with this status; the game sends TRAINER_UPDATE with the new list.
local function ToggleStatus(status)
  SetTrainerServiceTypeFilter(status, not GetTrainerServiceTypeFilter(status))
end

-- True when this category (nil for all) is the one shown.
local function IsCategorySelected(category)
  return selectedCategory == category
end

-- Shows only one category, or every category for nil.
local function SelectCategory(category)
  selectedCategory = category
  Module.browser:RefreshFromTop()
end

-- Builds the filter menu: the statuses to show, then the categories when the trainer has any.
local function GenerateFilterMenu(_, root)
  root:CreateTitle(L["Show"])
  for i = 1, #STATUS_FILTERS do
    local filter = STATUS_FILTERS[i]
    root:CreateCheckbox(filter.label, IsStatusShown, ToggleStatus, filter.key)
  end
  local categories = ns.Data.categories
  if #categories > 0 then
    root:CreateDivider()
    root:CreateTitle(L["Category"])
    root:CreateRadio(L["All categories"], IsCategorySelected, SelectCategory, nil)
    for i = 1, #categories do
      root:CreateRadio(categories[i], IsCategorySelected, SelectCategory, categories[i])
    end
  end
end

-- Lets the Learn button work only while the selected skill can be learned and afforded.
local function UpdateLearnButton()
  Module.browser.buttonBar.learnButton:SetEnabled(selectedEntry ~= nil and selectedEntry.canLearn)
end

-- Learns the selected skill, as Blizzard's Train button does.
local function OnLearnClick()
  if selectedEntry then
    ns.Items.LearnSkill(selectedEntry)
  end
end

-- Builds the window's bottom bar: the Learn button on the left, as Blizzard's Train button, and
-- the profession's skill bar between it and the player's money on the right.
local function CreateButtons(bar)
  local Style = Jukahama.Style
  local spacing = Style.Layout.SPACING
  local learnButton = Style:CreateButton(bar, L["Learn"])
  learnButton:SetPoint("LEFT")
  learnButton:SetScript("OnClick", OnLearnClick)
  bar.learnButton = learnButton

  -- Blizzard's Professions-window skill bar, themed to the profession and shrunk to fit the
  -- strip; nil if Blizzard's professions templates cannot be loaded. It stretches between
  -- the button and the money; offsets are in its own, scaled units.
  local rankBar = Style:CreateProfessionRankBar(bar)
  if rankBar then
    local centerOffset = Style.ProfessionRankBar.CENTER_OFFSET
    rankBar:SetScale(Style.ProfessionRankBar.BUTTON_BAR_SCALE)
    rankBar:SetPoint("LEFT", learnButton, "RIGHT", spacing, centerOffset)
    rankBar:SetPoint("RIGHT", bar.money, "LEFT", -spacing, centerOffset)
    rankBar:Hide()
  end
  bar.rankBar = rankBar
end

-- Shows a profession trainer's skill bar, with the player's rank or "not learned", and hides
-- it for class trainers.
local function UpdateSkillBar(window)
  local rankBar = window.buttonBar.rankBar
  local info = rankBar and ns.Data:GetProfessionInfo()
  if info then
    rankBar:Show()
    rankBar:Update(info)
    -- An empty bar sets its fill's mask to width 0, which the game reads as no width: the fill
    -- and its end flare would draw at their art's full size, past the bar. Hide them instead.
    rankBar.Fill:SetShown(info.isLearned)
    if not info.isLearned then
      rankBar.Flare:Hide()
      -- So the next Update takes the profession afresh and sets its flare up again.
      rankBar.lastProfession = nil
      rankBar.Rank.Text:SetText(L["%s: not learned"]:format(info.professionName))
    end
  elseif rankBar then
    rankBar:Hide()
  end
end

-- After every refresh: keeps the selection on the same skill, or, when it is gone (filtered out,
-- or nothing selected yet), selects the first skill that can be learned, as Blizzard does.
local function OnRefresh(window, entries)
  local Items = ns.Items
  selectedEntry = nil
  local firstLearnable
  for i = 1, #entries do
    local entry = entries[i]
    if Items.IsSelected(entry) then
      selectedEntry = entry
    end
    if not firstLearnable and entry.canLearn then
      firstLearnable = entry
    end
  end
  if not selectedEntry then
    selectedEntry = firstLearnable
    Items.Select(firstLearnable)
    window:ForEachVisibleFrame(Items.UpdateHighlight)
  end
  UpdateLearnButton()
  UpdateSkillBar(window)
end

-- Ends the trainer session when the window closes.
local function OnWindowClose()
  if Module:IsTrainerOpen() then
    CloseTrainer()
  end
end

-- Builds the trainer window on the core browser.
local function CreateWindow()
  Module.browser = Jukahama.Browser:Create({
    name = "Jukahama_TrainerWindow",
    title = L["Trainer"],
    portrait = Jukahama.Style.Textures.TRAINER_ICON,
    soundKind = "CHARACTER",
    module = Module,
    db = Module.db,
    panel = ClassTrainerFrame,
    columns = Module.COLUMNS,
    initCell = ns.Items.InitializeGridCell,
    initRow = ns.Items.InitializeListRow,
    collect = CollectEntries,
    events = WINDOW_EVENTS,
    onClose = OnWindowClose,
    createButtons = CreateButtons,
    filterMenu = GenerateFilterMenu,
    onRefresh = OnRefresh,
  })
end

-- Opens the trainer window for the trainer just spoken to.
function Module:OpenWindow()
  local start = debugprofilestop()
  local isFirst = not self.browser
  if isFirst then
    CreateWindow()
  end
  selectedCategory = nil
  -- A new trainer starts with no selection; the first refresh picks the first learnable skill.
  ns.Items.Select(nil)
  local window = self.browser.window
  Jukahama.Style:SetWindowTitle(window, UnitName("npc") or L["Trainer"])
  window:SetPortraitToUnit("npc")
  self.browser:Open()
  -- /juka debug shows what each opening took, the list included.
  Jukahama:Debug(("Trainer: opened in %.1f ms%s"):format(debugprofilestop() - start,
    isFirst and " (built the window)" or ""))
end

-- Selects a clicked skill: highlights it in place and updates the Learn button.
function Module:SelectSkill(entry)
  ns.Items.Select(entry)
  selectedEntry = entry
  self.browser:ForEachVisibleFrame(ns.Items.UpdateHighlight)
  UpdateLearnButton()
end
