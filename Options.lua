local addonName, ns = ...
local Jukahama = Jukahama

local L = Jukahama.L
local Module = ns.module

-- Adds this module's page to the suite's control window: the shared browser window settings.
function Module:RegisterOptionsPage()
  Jukahama.Browser:RegisterOptionsPage(self, L["Trainer"],
    L["Every skill a trainer teaches in one window, as tiles or a sortable list."],
    Jukahama.Style.Options.NAV_ICONS.trainer)
end
