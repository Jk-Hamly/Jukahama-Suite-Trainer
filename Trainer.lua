local addonName, ns = ...
local Jukahama = Jukahama

local L = Jukahama.L

-- Every setting is a browser window setting; see Browser:CreateDefaults in the core.
local Module = Jukahama:RegisterModule("Trainer", {
  defaults = Jukahama.Browser:CreateDefaults(),
})
ns.module = Module

-- Returns the skill column's text: the name with its rank or note.
local function GetSkillText(entry)
  return ns.Items.GetLabel(entry)
end

-- Returns the requirement column's text.
local function GetRequirementText(entry)
  return entry.requirementText
end

-- Returns the cost column's text.
local function GetCostText(entry)
  return ns.Data:GetCostText(entry)
end

-- Returns what sorting by name, requirement or cost compares.
local function GetName(entry)
  return entry.name
end
local function GetRequiredRank(entry)
  return entry.requiredRank
end
local function GetCost(entry)
  return entry.cost
end

-- The list view's columns, shared by the window, its rows and the options page. Each is as wide
-- as its widest text, and sorts by its sortValue.
Module.COLUMNS = {
  { label = L["Skill"], sortKey = "NAME", text = GetSkillText, sortValue = GetName },
  { label = L["Requires"], sortKey = "REQUIRED", text = GetRequirementText,
    sortValue = GetRequiredRank },
  { label = L["Cost"], sortKey = "PRICE", text = GetCostText, sortValue = GetCost },
}

-- Blizzard's trainer window lives in its own addon, loaded the first time a trainer is used.
local BLIZZARD_TRAINER_ADDON = "Blizzard_TrainerUI"

local isTrainerOpen = false

-- True for the trainers our window handles: profession and class trainers. Pet trainers keep
-- Blizzard's window, as they charge pet training points, not gold.
local function IsHandledTrainer()
  return C_Trainer.GetTrainerType() ~= Enum.TrainerType.Pet
end

-- Blizzard opened its trainer window: open ours instead. The core keeps Blizzard's window shown
-- but off screen, as its OnHide ends the session.
local function OnBlizzardTrainerShown()
  if not IsHandledTrainer() then
    return
  end
  isTrainerOpen = true
  Module:OpenWindow()
end

-- The trainer session ended (walked away, Escape, or our window closed it).
local function OnBlizzardTrainerHidden()
  if isTrainerOpen then
    isTrainerOpen = false
    if Module.browser then
      Module.browser:Close()
    end
  end
end

-- Takes over Blizzard's trainer window for profession and class trainers.
local function TakeOverTrainerWindow()
  Jukahama.Movers:StandInFor(ClassTrainerFrame, IsHandledTrainer)
  ClassTrainerFrame:HookScript("OnShow", OnBlizzardTrainerShown)
  ClassTrainerFrame:HookScript("OnHide", OnBlizzardTrainerHidden)
end

-- True while a trainer session is open in our window.
function Module:IsTrainerOpen()
  return isTrainerOpen
end

-- Registers this module's options page.
function Module:OnInitialize()
  Jukahama.Browser:PrepareSettings(self.db)
  self:RegisterOptionsPage()
end

-- Re-applies the settings after the profile changed.
function Module:OnProfileChanged()
  Jukahama.Browser:OnProfileChanged(self)
end

-- Hooks Blizzard's trainer window now, or as soon as Blizzard loads it.
function Module:OnEnable()
  if C_AddOns.IsAddOnLoaded(BLIZZARD_TRAINER_ADDON) then
    TakeOverTrainerWindow()
  else
    self:RegisterEvent("ADDON_LOADED", "OnAddOnLoaded")
  end
  self:RegisterEvent("TRAINER_CLOSED", OnBlizzardTrainerHidden)
end

-- Hooks Blizzard's trainer window once its addon has loaded; it loads before it first shows.
function Module:OnAddOnLoaded(_, loadedName)
  if loadedName == BLIZZARD_TRAINER_ADDON then
    self:UnregisterEvent("ADDON_LOADED")
    TakeOverTrainerWindow()
  end
end
