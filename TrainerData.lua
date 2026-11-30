local addonName, ns = ...
local Jukahama = Jukahama

local L = Jukahama.L

local GetNumTrainerServices = GetNumTrainerServices
local GetTrainerServiceInfo = GetTrainerServiceInfo
local GetTrainerServiceCost = GetTrainerServiceCost
local GetTrainerServiceSkillReq = GetTrainerServiceSkillReq
local table_sort = table.sort
local AcquireEntry = Jukahama.Browser.AcquireEntry

local Data = {}
ns.Data = Data

-- Entry tables, reused across refreshes; Data.entries lists this refresh's.
local entryPool = {}
Data.entries = {}
-- The categories the trainer's skills use, sorted, for the filter menu; empty when it uses none.
Data.categories = {}
local seenCategories = {}

-- Builds the "Requires" text: the skill rank or player level needed, red while not reached.
local function BuildRequirementText(entry, skill, rank, hasSkillReq, reqLevel)
  local failureHex = Jukahama.Style.Colors.FAILURE_HEX
  if entry.needsProfessionSlot then
    return Jukahama.Style:Colorize(L["No free profession slot"], failureHex)
  end
  if skill then
    local text = L["%s (%d)"]:format(skill, rank)
    return hasSkillReq and text or Jukahama.Style:Colorize(text, failureHex)
  end
  if reqLevel and reqLevel > 1 then
    local text = L["Level %d"]:format(reqLevel)
    return UnitLevel("player") >= reqLevel and text or Jukahama.Style:Colorize(text, failureHex)
  end
  return ""
end

-- Fills an entry from one of the trainer's skills; false when the slot has no data.
local function FillEntry(entry, index, playerMoney, hasFreeProfessionSlot)
  local name, serviceType, texture, reqLevel, subText, category = GetTrainerServiceInfo(index)
  if not name then
    return false
  end
  local cost, isProfession = GetTrainerServiceCost(index)
  local skill, rank, hasSkillReq = GetTrainerServiceSkillReq(index)

  entry.index = index
  entry.name = name
  entry.subText = subText or ""
  entry.texture = texture
  entry.category = category or ""
  -- "available" (can learn now), "unavailable" (requirements not met) or "used" (learned).
  entry.serviceType = serviceType
  entry.cost = cost or 0
  entry.isProfession = isProfession
  entry.canAfford = entry.cost <= playerMoney
  -- Learning a new profession needs a free profession slot, as on Blizzard's trainer.
  entry.needsProfessionSlot = isProfession and serviceType == "available"
    and not hasFreeProfessionSlot
  entry.requiredRank = rank or reqLevel or 0
  entry.requirementText = serviceType == "used" and ""
    or BuildRequirementText(entry, skill, rank, hasSkillReq, reqLevel)
  entry.canLearn = serviceType == "available" and entry.canAfford
    and not entry.needsProfessionSlot
  return true
end

-- Records a skill's category for the filter menu.
local function NoteCategory(category)
  if category ~= "" and not seenCategories[category] then
    seenCategories[category] = true
    Data.categories[#Data.categories + 1] = category
  end
end

-- Rebuilds Data.entries from the trainer's skills, in the trainer's order. The game already
-- hides the statuses the player filtered out; this keeps one category (nil for every one). The
-- browser window searches and sorts them.
function Data:Collect(category)
  local entries, categories = self.entries, self.categories
  for i = #entries, 1, -1 do
    entries[i] = nil
  end
  for i = #categories, 1, -1 do
    seenCategories[categories[i]] = nil
    categories[i] = nil
  end

  local playerMoney = GetMoney()
  local hasFreeProfessionSlot = select(2, GetProfessions()) == nil
  for index = 1, GetNumTrainerServices() do
    local entry = AcquireEntry(entryPool, #entries + 1)
    if FillEntry(entry, index, playerMoney, hasFreeProfessionSlot) then
      NoteCategory(entry.category)
      if not category or entry.category == category then
        entries[#entries + 1] = entry
      end
    end
  end
  table_sort(categories)
  return entries
end

-- Formats an entry's cost: "Learned", coins in red when unaffordable, or nothing when free.
function Data:GetCostText(entry)
  local Style = Jukahama.Style
  if entry.serviceType == "used" then
    return Jukahama.Style:Colorize(L["Learned"], Style.Colors.MUTED_HEX)
  end
  if entry.cost <= 0 then
    return ""
  end
  return Style:FormatMoney(entry.cost, entry.canAfford)
end

-- The trainer's profession for the skill bar, reused between refreshes.
local professionInfo = {}

-- Returns the name, skill line, rank, maximum rank and rank bonus of a learned profession, from
-- the profession indexes GetProfessions returns (some may be nil). It is the one called name,
-- or, without a name, the one at the trainer's rank (trainerRank of trainerMaxRank).
local function FindLearnedProfession(name, trainerRank, trainerMaxRank, ...)
  for i = 1, select("#", ...) do
    local professionIndex = select(i, ...)
    if professionIndex then
      local professionName, _, rank, maxRank, _, _, skillLine, rankModifier =
        GetProfessionInfo(professionIndex)
      if professionName == name
          or (not name and rank == trainerRank and maxRank == trainerMaxRank) then
        return professionName, skillLine, rank, maxRank, rankModifier
      end
    end
  end
end

-- Returns the name of the profession the trainer's skills belong to, or nil.
local function GetTrainerProfessionName()
  for index = 1, GetNumTrainerServices() do
    local name = GetTrainerServiceSkillLine(index)
    if name and name ~= "" then
      return name
    end
  end
end

-- Returns the profession a profession trainer teaches, shaped for Blizzard's skill bar
-- (profession, professionName, skillLevel, maxSkillLevel, skillModifier) plus isLearned; nil
-- for class trainers, or when the trainer's profession cannot be told.
function Data:GetProfessionInfo()
  if not IsTradeskillTrainer() then
    return nil
  end
  local name = GetTrainerProfessionName()
  -- The trainer also reports the player's rank in its profession (0 when not learned); with no
  -- name from the skills, that rank finds the profession among those the player knows.
  local trainerRank, trainerMaxRank = GetTrainerTradeskillRankValues()
  if not name and not (trainerRank and trainerRank > 0) then
    Jukahama:Debug("Trainer skill bar: no profession name and no rank from the trainer")
    return nil
  end

  local info = professionInfo
  local learnedName, skillLine, rank, maxRank, rankModifier = FindLearnedProfession(name,
    trainerRank, trainerMaxRank, GetProfessions())
  if not learnedName and not name then
    Jukahama:Debug("Trainer skill bar: no learned profession at rank", trainerRank, trainerMaxRank)
    return nil
  end
  info.isLearned = skillLine ~= nil
  info.professionName = learnedName or name
  if skillLine then
    local blizzardInfo = C_TradeSkillUI.GetProfessionInfoBySkillLineID(skillLine)
    info.profession = blizzardInfo and blizzardInfo.profession
    info.skillLevel, info.maxSkillLevel, info.skillModifier = rank, maxRank, rankModifier or 0
  else
    -- Not learned, so the game has no skill line to look up; Enum.Profession's names give the
    -- bar its theme. UNVERIFIED: only matches English profession names; other clients get the
    -- bar's default theme.
    info.profession = Enum.Profession[(info.professionName:gsub(" ", ""))]
    info.skillLevel, info.maxSkillLevel, info.skillModifier = 0, 0, 0
  end
  return info
end
