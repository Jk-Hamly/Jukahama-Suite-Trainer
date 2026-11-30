local addonName, ns = ...
local Jukahama = Jukahama

local L = Jukahama.L

local GameTooltip = GameTooltip

local Items = {}
ns.Items = Items

-- The confirmation shown before learning a whole new profession, as Blizzard's trainer asks.
-- One table, filled in when shown, so asking makes no new table each time.
local professionPopup = { text = "" }
local pendingProfessionIndex

-- Learns the profession the player just confirmed.
local function LearnPendingProfession()
  if pendingProfessionIndex then
    BuyTrainerService(pendingProfessionIndex)
    pendingProfessionIndex = nil
  end
end
professionPopup.callback = LearnPendingProfession

-- The selected skill, kept by number and name: the game renumbers skills when filters change.
local selectedIndex, selectedName

-- True when entry is the selected skill.
function Items.IsSelected(entry)
  return entry.index == selectedIndex and entry.name == selectedName
end

-- Selects a skill, or clears the selection for nil; callers update the frames on show.
function Items.Select(entry)
  selectedIndex = entry and entry.index
  selectedName = entry and entry.name
end

-- Shows the selected highlight on the selected skill's tile or row.
function Items.UpdateHighlight(button)
  Jukahama.Style:SetRowSelected(button, button.entry ~= nil and Items.IsSelected(button.entry))
end

-- Learns a skill when the player can; a new profession is confirmed first.
function Items.LearnSkill(entry)
  if not entry.canLearn then
    return
  end
  if entry.isProfession then
    pendingProfessionIndex = entry.index
    professionPopup.text = L["Learn %s? You can only know a limited number of professions."]
      :format(entry.name)
    StaticPopup_ShowCustomGenericConfirmation(professionPopup)
    return
  end
  BuyTrainerService(entry.index)
end

-- Shift-click links the skill's item in chat where it has one; a click selects the skill, and
-- the window's Learn button learns it.
local function OnSkillClick(button)
  local entry = button.entry
  if IsModifiedClick() then
    HandleModifiedItemClick(GetTrainerServiceItemLink(entry.index))
    return
  end
  ns.module:SelectSkill(entry)
end

-- Shows Blizzard's trainer tooltip for the skill.
local function OnSkillEnter(button)
  GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
  GameTooltip:SetTrainerService(button.entry.index)
  GameTooltip:Show()
end

-- Hides the tooltip.
local function OnSkillLeave()
  GameTooltip:Hide()
end

-- Gives a pooled tile or row its scripts, once.
local function SetUpButton(button)
  button:RegisterForClicks("LeftButtonUp")
  button:SetScript("OnClick", OnSkillClick)
  button:SetScript("OnEnter", OnSkillEnter)
  button:SetScript("OnLeave", OnSkillLeave)
  Jukahama.Style:SetUpRowHighlight(button)
  -- GameTooltip calls this to refresh the tooltip while the mouse stays over the tile.
  button.UpdateTooltip = OnSkillEnter
end

-- Colours a skill's name: bright when it can be learned now, grey otherwise, as Blizzard does.
local function SetNameColor(text, entry)
  local color = entry.serviceType == "available" and HIGHLIGHT_FONT_COLOR or GRAY_FONT_COLOR
  text:SetTextColor(color:GetRGB())
end

-- Returns a skill's label: its name with its rank or note, such as "Fireball (Rank 2)".
function Items.GetLabel(entry)
  if entry.subText ~= "" then
    return L["%s (%s)"]:format(entry.name, entry.subText)
  end
  return entry.name
end

-- Fills a pooled grid tile with one skill.
function Items.InitializeGridCell(cell, entry)
  if not cell.itemButton then
    SetUpButton(cell)
    Jukahama.Browser:CreateTileParts(cell)
  end
  cell.entry = entry
  local itemButton = cell.itemButton
  SetItemButtonTexture(itemButton, entry.texture)
  -- Skills the player cannot learn yet are greyed, as on Blizzard's trainer.
  SetItemButtonDesaturated(itemButton, entry.serviceType == "unavailable")
  cell.nameText:SetText(Items.GetLabel(entry))
  SetNameColor(cell.nameText, entry)
  cell.detailText:SetText(ns.Data:GetCostText(entry))
  Items.UpdateHighlight(cell)
end

-- Fills a pooled list row's skill column; the browser fills the requirement and cost columns.
function Items.InitializeListRow(row, entry)
  if not row.icon then
    SetUpButton(row)
    Jukahama.Browser:CreateRowLabel(row)
  end
  row.entry = entry
  row.icon:SetTexture(entry.texture)
  row.icon:SetDesaturated(entry.serviceType == "unavailable")
  row.nameText:SetText(Items.GetLabel(entry))
  SetNameColor(row.nameText, entry)
  Items.UpdateHighlight(row)
end
