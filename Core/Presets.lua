local _, ns = ...

local Presets = ns:RegisterModule("Presets", {})
local L       = ns.L

-- In a look, a key the preset leaves unset, as a fresh profile has it.
Presets.UNSET = {}
local UNSET = Presets.UNSET

-- The look a player sets by hand. Saving any of these marks a profile as customized for 2.27.0's split.
Presets.STYLE_LIST = {
    "font", "fontSize", "fontOutline", "titleSizeDelta", "textShadow", "textShadowColor", "textShadowStrength",
    "titleFont", "headerFont", "zoneHeaderFont",
    "titleColorMode", "colorByDifficulty", "titleColorUseClass", "titleColorOverride", "overrideCompleteGreen",
    "difficultyFinishedColor", "finishedQuestColor", "dailyQuestColor", "weeklyQuestColor", "pvpQuestColor",
    "newTagColor", "objectiveColor", "countColorNone",
    "countColorPartial", "countColorHalf", "countColorMost", "countColorDone", "finishedObjectiveColor",
    "headerColor", "headerColorUseClass", "headerDividerColor", "headerSizeDelta", "headerBar", "headerBarColor",
    "headerBarHeight", "headerBarStyle", "headerBarSoftEdges", "headerBarSoftEdgeStrength", "zoneHeaderSizeDelta",
    "zoneHeaderColor", "zoneHeaderColorUseClass", "zoneHeaderBar", "zoneHeaderBarColor", "zoneHeaderDivider",
    "zoneHeaderDividerColor", "zoneHeaderIndent", "zoneLabelColor", "blockSpacing", "lineSpacing", "headerSpacing", "blockLayout",
    "cardColor", "cardBorderColor", "cardBorderSize", "cardPadding", "cardTintByType", "cardTintCampaign",
    "cardTintLegendary", "cardTintDungeon", "cardTintRaid", "scenarioCard", "showBackground", "backgroundColor",
    "backgroundHoverAlpha", "showBorder", "borderColor", "borderSize", "scrollBarBg", "scrollBarBgColor",
    "scrollBarTexture", "skinScrollBar", "scrollBarThumbColor", "scrollBarThumbWidth", "hideScrollArrows",
    "scrollBarWidth", "hideScrollBar", "showLevelInTracker",
}

-- The rest of what a preset sets: row details, switches and the zone bar's and HUD's style.
Presets.OTHER_LIST = {
    "zoneHeaders", "dungeonHeader", "dungeonHeaderLast", "trackerGrowth", "showProgressBars",
    "showQuestProgressBars", "showScenarioProgressBars", "progressBar.height", "progressBar.showBackground",
    "progressBar.showBorder", "progressBar.barColor", "progressBar.backgroundColor", "progressBar.borderColor",
    "progressBar.barTexture", "showZoneProgressBar", "zoneProgressBar.barColor", "zoneProgressBar.borderColor",
    "zoneProgressBar.headerColor", "zoneProgressBar.countColor", "zoneProgressBar.showBorder",
    "zoneProgressBar.showBackground", "zoneProgressBar.backgroundColor", "zoneProgressBar.font",
    "zoneProgressBar.barTexture", "scenarioBonusHUD.enabled", "scenarioBonusHUD.showBorder",
    "scenarioBonusHUD.showBackground", "scenarioBonusHUD.borderColor", "scenarioBonusHUD.backgroundColor",
    "showQuestTypeTag", "showZoneTag", "showObjectiveNumbers", "objectiveCountsRight", "objectiveCountsAt", "showQuestID",
    "showQuestXP", "showQuestDistance", "showQuestChain", "showQuestText", "otherAddonTooltipLines", "showRecentlyAddedTag", "showFoldButtons",
    "simplifyMode", "hideFinishedObjectives", "autoMinimizeFinished", "showHandInText", "simplifyGroups.achievements",
    "compactMode", "compactTags", "compactFinished", "compactOneLine", "compactTagColor", "showQuestTotal",
    "stickySectionHeaders", "showOptionsIcon", "showSortButton", "showFilterButton", "showLogCount", "buttonSize",
    "buttonsOnMouseover", "showMinimizeButton",
}

-- The player's own: no preset sets them, though Loaded turns To-Do Mode on. Only docs/test_presets.lua reads this list.
Presets.KEPT_KEYS = {
    "anchor", "relativePoint", "xOffset", "yOffset", "width", "maxHeight", "scale", "trackerAlpha",
    "trackerAlphaHover", "trackerAlphaFocus", "trackerAlphaCombat", "fadeHoldTime", "fadeDuration", "pulseOnFinish",
    "pulseHoldTime", "highlightOnProgress",
    "fadeOtherQuests", "itemButtonsOnMouseover",
    "questSoundEnabled", "questCompleteSound", "questAcceptSoundEnabled",
    "questAcceptSound", "questTurnInSoundEnabled", "questTurnInSound", "objectiveDoneSoundEnabled",
    "objectiveDoneSound", "objectiveProgressSoundEnabled", "objectiveProgressSound", "soundChannel",
    "showOnlyWatched", "sortMode", "sortReverse", "sortFinishedLast", "sortMarkedFirst", "showWorldQuestFaction",
    "autoTrackAchievements",
    "manualOrder", "filters.showNormal", "filters.showDaily", "filters.showWeekly", "filters.showScheduled",
    "filters.showCampaign", "filters.showWorld", "filters.showBonus",
    "filters.onlyCurrentZone", "filters.campaignAnyZone", "filters.showInstance", "filters.showOutsideInstance",
    "filters.showUnfinished", "filters.showFinished", "sectionsHidden", "sectionOrder", "showTabs", "sectionTab",
    "tabLineColor", "tabLineSize", "tabInactiveLineColor", "tabActiveColor", "tabInactiveColor",
    "tabActiveTextColor", "tabInactiveTextColor", "tabTextSize", "tabHeight", "zoneHeaderOrder", "splitQuestClick",
    "questDetailsWindow",
    "showQuestTooltips", "tooltipPosition",
    "clickToUnfocus", "clickOpenLog", "clickUntrack", "clickShare", "clickLink", "clickPin", "clickFold",
    "focusAcceptedQuests", "showItemButtons", "showQuestPopups", "showTrackerWidgets",
    "showMythicPlusTimer", "showDelveLives", "showNemesisGroups", "buttonBarBottom", "scenarioBanner",
    "scenarioTextShadow", "scenarioTextShadowColor", "scenarioTextShadowStrength", "scenarioTextAlign",
    "scenarioTextSizeDelta", "scenarioFontSize", "scenarioTitleColor", "scenarioTitleSizeDelta",
    "zoneProgressLocation", "zoneProgressBar.point", "zoneProgressBar.relPoint", "zoneProgressBar.x",
    "zoneProgressBar.y", "zoneProgressBar.scale", "zoneProgressBar.locked", "scenarioBonusHUD.point",
    "scenarioBonusHUD.relPoint", "scenarioBonusHUD.x", "scenarioBonusHUD.y", "scenarioBonusHUD.scale",
    "scenarioBonusHUD.locked", "todoColorUnfinished", "todoColorReady", "todoColorHere", "todoColorAll",
    "todoMode", "todoShowNames", "todoShowUnfinished", "todoShowReady", "todoShowHere", "todoShowAll",
    "todoCountSizeDelta", "todoCountsLeft",
    "autoListZoneWorldQuests", "keepStartedWorldQuests", "worldQuestsPosition", "worldQuestsPinnedMaxFraction", "worldQuestsHeightOverride",
    "worldQuestsHeight",
}

-- The keys whose default moved to the Forever look in 2.27.0, with difficultyFinishedColor, new then.
Presets.CHANGED = {
    "font", "fontSize", "fontOutline", "textShadow", "textShadowStrength", "headerSizeDelta", "headerColor",
    "headerBar", "headerBarColor", "headerBarHeight", "headerBarSoftEdges", "headerDividerColor", "objectiveColor",
    "countColorNone", "countColorPartial", "countColorDone", "newTagColor", "lineSpacing", "blockSpacing",
    "headerSpacing", "hideScrollBar", "showLevelInTracker", "difficultyFinishedColor",
}

-- The default look before 2.27.0, frozen here so no later default change moves a preset.
Presets.BASE = {
    ["font"] = "GothamXNarrow Black",
    ["titleFont"] = UNSET,
    ["headerFont"] = UNSET,
    ["zoneHeaderFont"] = UNSET,
    ["fontSize"] = 15,
    ["fontOutline"] = "OUTLINE",
    ["titleSizeDelta"] = 0,
    ["textShadow"] = false,
    ["textShadowColor"] = { r = 0, g = 0, b = 0, a = 1 },
    ["textShadowStrength"] = 2,
    ["titleColorMode"] = UNSET,
    ["colorByDifficulty"] = true,
    ["titleColorUseClass"] = false,
    ["titleColorOverride"] = UNSET,
    ["overrideCompleteGreen"] = true,
    ["difficultyFinishedColor"] = false,
    ["finishedQuestColor"] = UNSET,
    ["dailyQuestColor"] = UNSET,
    ["weeklyQuestColor"] = UNSET,
    ["pvpQuestColor"] = UNSET,
    ["newTagColor"] = { r = 0.4196078431372549, g = 0.6862745098039216, b = 1 },
    ["objectiveColor"] = { r = 0.85, g = 0.85, b = 0.85 },
    ["countColorNone"] = { r = 1, g = 0.3137254901960784, b = 0.3137254901960784 },
    ["countColorPartial"] = { r = 0.9333333333333334, g = 0.6666666666666666, b = 0 },
    ["countColorHalf"] = UNSET,
    ["countColorMost"] = UNSET,
    ["countColorDone"] = { r = 0.26666666666666666, g = 1, b = 0.26666666666666666 },
    ["finishedObjectiveColor"] = UNSET,
    ["headerColor"] = { r = 0.93, g = 0.32, b = 0.1, a = 1 },
    ["headerColorUseClass"] = false,
    ["headerDividerColor"] = { r = 0.92, g = 0.72, b = 0.02, a = 0.85 },
    ["headerSizeDelta"] = 4,
    ["headerBar"] = false,
    ["headerBarColor"] = { r = 0.8, g = 0.6, b = 0.2, a = 0.85 },
    ["headerBarHeight"] = 22,
    ["headerBarStyle"] = 1,
    ["headerBarSoftEdges"] = false,
    ["headerBarSoftEdgeStrength"] = 10,
    ["zoneHeaderSizeDelta"] = 2,
    ["zoneHeaderColor"] = { r = 1, g = 0.82, b = 0, a = 1 },
    ["zoneHeaderColorUseClass"] = false,
    ["zoneLabelColor"] = UNSET,
    ["zoneHeaderBar"] = false,
    ["zoneHeaderBarColor"] = { r = 0.8, g = 0.6, b = 0.2, a = 0.85 },
    ["zoneHeaderDivider"] = false,
    ["zoneHeaderDividerColor"] = { r = 0.92, g = 0.72, b = 0.02, a = 0.85 },
    ["zoneHeaderIndent"] = 8,
    ["blockSpacing"] = 2,
    ["lineSpacing"] = 0,
    ["headerSpacing"] = 0,
    ["blockLayout"] = "classic",
    ["cardColor"] = { r = 0.09, g = 0.1, b = 0.12, a = 0.73 },
    ["cardBorderColor"] = { r = 0, g = 0, b = 0, a = 0.45 },
    ["cardBorderSize"] = 1,
    ["cardPadding"] = 6,
    ["cardTintByType"] = false,
    ["cardTintCampaign"] = { r = 0.2, g = 0.14, b = 0.04, a = 0.8 },
    ["cardTintLegendary"] = { r = 0.24, g = 0.12, b = 0.01, a = 0.8 },
    ["cardTintDungeon"] = { r = 0.02, g = 0.11, b = 0.2, a = 0.8 },
    ["cardTintRaid"] = { r = 0.02, g = 0.15, b = 0.03, a = 0.8 },
    ["scenarioCard"] = true,
    ["showBackground"] = false,
    ["backgroundColor"] = { r = 0, g = 0, b = 0, a = 0.6 },
    ["backgroundHoverAlpha"] = 0,
    ["showBorder"] = false,
    ["borderColor"] = { r = 0.635, g = 0, b = 0.039, a = 1 },
    ["borderSize"] = 1,
    ["scrollBarBg"] = true,
    ["scrollBarBgColor"] = { r = 0.6, g = 0.6, b = 0.65, a = 0.25 },
    ["scrollBarTexture"] = "",
    ["skinScrollBar"] = false,
    ["scrollBarThumbColor"] = { r = 0.6, g = 0.6, b = 0.65, a = 0.9 },
    ["scrollBarThumbWidth"] = 8,
    ["hideScrollArrows"] = false,
    ["scrollBarWidth"] = 16,
    ["hideScrollBar"] = false,
    ["showLevelInTracker"] = false,
    ["zoneHeaders"] = false,
    ["dungeonHeader"] = false,
    ["dungeonHeaderLast"] = false,
    ["trackerGrowth"] = "fixed",
    ["showProgressBars"] = true,
    ["showQuestProgressBars"] = true,
    ["showScenarioProgressBars"] = true,
    ["progressBar.height"] = 16,
    ["progressBar.showBackground"] = true,
    ["progressBar.showBorder"] = true,
    ["progressBar.barColor"] = { r = 0.26, g = 0.42, b = 1, a = 1 },
    ["progressBar.backgroundColor"] = { r = 0.04, g = 0.07, b = 0.18, a = 0.9 },
    ["progressBar.borderColor"] = { r = 0, g = 0, b = 0, a = 0.9 },
    ["progressBar.barTexture"] = UNSET,
    ["showZoneProgressBar"] = false,
    ["zoneProgressBar.barColor"] = { r = 0.26, g = 0.42, b = 1, a = 1 },
    ["zoneProgressBar.borderColor"] = { r = 0.635, g = 0, b = 0.039, a = 1 },
    ["zoneProgressBar.headerColor"] = { r = 0.93, g = 0.32, b = 0.1, a = 1 },
    ["zoneProgressBar.countColor"] = { r = 0.92, g = 0.72, b = 0.02, a = 1 },
    ["zoneProgressBar.showBorder"] = true,
    ["zoneProgressBar.showBackground"] = true,
    ["zoneProgressBar.backgroundColor"] = UNSET,
    ["zoneProgressBar.font"] = UNSET,
    ["zoneProgressBar.barTexture"] = UNSET,
    ["scenarioBonusHUD.enabled"] = false,
    ["scenarioBonusHUD.showBorder"] = true,
    ["scenarioBonusHUD.showBackground"] = true,
    ["scenarioBonusHUD.borderColor"] = { r = 0.635, g = 0, b = 0.039, a = 1 },
    ["scenarioBonusHUD.backgroundColor"] = UNSET,
    ["showQuestTypeTag"] = UNSET,
    ["showZoneTag"] = false,
    ["showObjectiveNumbers"] = true,
    ["objectiveCountsRight"] = false,
    ["objectiveCountsAt"] = UNSET,
    ["showQuestID"] = false,
    ["showQuestXP"] = false,
    ["showQuestDistance"] = false,
    ["showQuestChain"] = false,
    ["showQuestText"] = false,
    ["otherAddonTooltipLines"] = UNSET,
    ["showRecentlyAddedTag"] = true,
    ["showFoldButtons"] = false,
    ["simplifyMode"] = false,
    ["hideFinishedObjectives"] = false,
    ["autoMinimizeFinished"] = false,
    ["showHandInText"] = true,
    ["simplifyGroups.achievements"] = UNSET,
    ["compactMode"] = false,
    ["compactTags"] = true,
    ["compactFinished"] = true,
    ["compactOneLine"] = true,
    ["compactTagColor"] = UNSET,
    ["showQuestTotal"] = true,
    ["stickySectionHeaders"] = true,
    ["showOptionsIcon"] = true,
    ["showSortButton"] = false,
    ["showFilterButton"] = false,
    ["showLogCount"] = false,
    ["buttonSize"] = 13,
    ["buttonsOnMouseover"] = false,
    ["showMinimizeButton"] = false,
}

-- What each preset changes from BASE, from profiles dialed in game, beside the game's own tracker for Forever and Modern.
Presets.OVERLAY = {
    forever = {
        ["font"] = "WoW Default (Friz Quadrata)",
        ["fontSize"] = 13.5,
        ["fontOutline"] = "",
        ["textShadow"] = true,
        ["textShadowStrength"] = 1,
        ["titleColorMode"] = "difficulty",
        ["difficultyFinishedColor"] = true,
        ["newTagColor"] = { r = 1, g = 0.1647058874368668, b = 0.1764705926179886, a = 1 },
        ["objectiveColor"] = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
        ["countColorNone"] = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
        ["countColorPartial"] = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
        ["countColorDone"] = { r = 0.6549019813537598, g = 0.6549019813537598, b = 0.6549019813537598, a = 1 },
        ["finishedObjectiveColor"] = { r = 0.5490196347236633, g = 0.5490196347236633, b = 0.5490196347236633, a = 1 },
        ["headerColor"] = { r = 0.9215686321258545, g = 0.7215686440467835, b = 0.01960784383118153, a = 1 },
        ["headerDividerColor"] = { r = 0.2274509817361832, g = 0.1725490242242813, b = 0.05882352963089943, a = 0.9756945967674255 },
        ["headerSizeDelta"] = 5,
        ["headerBar"] = true,
        ["headerBarColor"] = { r = 0.2627451121807098, g = 0.196078434586525, b = 0.06666667014360428, a = 0.3854165375232697 },
        ["headerBarHeight"] = 20,
        ["headerBarSoftEdges"] = true,
        ["blockSpacing"] = 4.5,
        ["lineSpacing"] = 4,
        ["headerSpacing"] = 3,
        ["hideScrollBar"] = true,
        ["showLevelInTracker"] = true,
        ["showQuestTypeTag"] = true,
        ["otherAddonTooltipLines"] = true,
        ["simplifyGroups.achievements"] = false,
    },
    modern = {
        ["font"] = "WoW Default (Friz Quadrata)",
        ["fontSize"] = 13.5,
        ["fontOutline"] = "",
        ["textShadow"] = true,
        ["textShadowStrength"] = 1,
        ["titleColorMode"] = "original",
        ["difficultyFinishedColor"] = true,
        ["newTagColor"] = { r = 1, g = 0.1098039299249649, b = 0.2313725650310516, a = 1 },
        ["objectiveColor"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorNone"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorPartial"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorHalf"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorMost"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["finishedObjectiveColor"] = { r = 0.7450980544090271, g = 0.7450980544090271, b = 0.7450980544090271, a = 1 },
        ["headerColor"] = { r = 0.9333333969116211, g = 0.7647059559822083, b = 0, a = 1 },
        ["headerDividerColor"] = { r = 1, g = 0.8196079134941101, b = 0, a = 0.5251736044883728 },
        ["headerSizeDelta"] = 0,
        ["headerBar"] = true,
        ["headerBarColor"] = { r = 0.2627451121807098, g = 0.1960784494876862, b = 0.06666667014360428, a = 0.6423608660697937 },
        ["headerBarHeight"] = 26,
        ["headerBarSoftEdges"] = true,
        ["headerBarSoftEdgeStrength"] = 8,
        ["blockSpacing"] = 7,
        ["lineSpacing"] = 5,
        ["headerSpacing"] = 6,
        ["hideScrollBar"] = true,
        ["progressBar.height"] = 14,
        ["showQuestTypeTag"] = false,
        ["hideFinishedObjectives"] = true,
        ["showQuestTotal"] = false,
    },
    classcolor = {
        ["font"] = "WoW Default (Friz Quadrata)",
        ["fontSize"] = 13,
        ["textShadow"] = true,
        ["textShadowStrength"] = 1.5,
        ["titleColorMode"] = "class",
        ["difficultyFinishedColor"] = true,
        ["newTagColor"] = { r = 1, g = 0.1647058874368668, b = 0.1764705926179886, a = 1 },
        ["objectiveColor"] = { r = 0.85, g = 0.85, b = 0.85, class = true },
        ["countColorNone"] = { r = 1, g = 0.3137254901960784, b = 0.3137254901960784, class = true },
        ["countColorPartial"] = { r = 0.9333333333333334, g = 0.6666666666666666, b = 0, class = true },
        ["countColorDone"] = { r = 0.26666666666666666, g = 1, b = 0.26666666666666666, class = true },
        ["finishedObjectiveColor"] = { r = 0.95686274766922, g = 0.5490196347236633, b = 0.729411780834198, a = 1, class = true },
        ["headerColorUseClass"] = true,
        ["headerDividerColor"] = { r = 0.92, g = 0.72, b = 0.02, a = 0.85, class = true },
        ["headerSizeDelta"] = 6,
        ["headerBar"] = true,
        ["headerBarColor"] = { r = 0.8, g = 0.6, b = 0.2, a = 0.85, class = true },
        ["headerBarSoftEdges"] = true,
        ["zoneHeaderColorUseClass"] = true,
        ["zoneHeaderBar"] = true,
        ["zoneHeaderBarColor"] = { r = 0.8, g = 0.6, b = 0.2, a = 0.85, class = true },
        ["zoneHeaderDivider"] = true,
        ["zoneHeaderDividerColor"] = { r = 0.92, g = 0.72, b = 0.02, a = 0.85, class = true },
        ["hideScrollBar"] = true,
        ["showLevelInTracker"] = true,
        ["zoneHeaders"] = true,
        ["dungeonHeader"] = true,
        ["dungeonHeaderLast"] = true,
        ["showZoneProgressBar"] = true,
        ["zoneProgressBar.barColor"] = { r = 0.26, g = 0.42, b = 1, a = 1, class = true },
        ["zoneProgressBar.borderColor"] = { r = 0.635, g = 0, b = 0.039, a = 1, class = true },
        ["zoneProgressBar.headerColor"] = { r = 0.93, g = 0.32, b = 0.1, a = 1, class = true },
        ["zoneProgressBar.countColor"] = { r = 0.92, g = 0.72, b = 0.02, a = 1, class = true },
        ["zoneProgressBar.showBorder"] = false,
        ["zoneProgressBar.showBackground"] = false,
        ["zoneProgressBar.barTexture"] = "EQ Glow",
        ["showQuestTypeTag"] = true,
        ["showZoneTag"] = true,
        ["otherAddonTooltipLines"] = true,
        ["showHandInText"] = false,
        ["simplifyGroups.achievements"] = false,
        ["compactFinished"] = false,
        ["compactOneLine"] = false,
        ["showSortButton"] = true,
        ["showFilterButton"] = true,
        ["showLogCount"] = true,
        ["buttonSize"] = 12,
    },
    minimum = {
        ["font"] = "WoW Default (Friz Quadrata)",
        ["fontSize"] = 13.5,
        ["fontOutline"] = "",
        ["textShadow"] = true,
        ["textShadowStrength"] = 1,
        ["titleColorMode"] = "original",
        ["difficultyFinishedColor"] = true,
        ["newTagColor"] = { r = 1, g = 0.1098039299249649, b = 0.2313725650310516, a = 1 },
        ["objectiveColor"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorNone"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorPartial"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorHalf"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["countColorMost"] = { r = 0.8274510502815247, g = 0.8274510502815247, b = 0.8274510502815247, a = 1 },
        ["finishedObjectiveColor"] = { r = 0.7450980544090271, g = 0.7450980544090271, b = 0.7450980544090271, a = 1 },
        ["headerColor"] = { r = 0.9333333969116211, g = 0.7647059559822083, b = 0, a = 1 },
        ["headerDividerColor"] = { r = 1, g = 0.8196079134941101, b = 0, a = 0.5251736044883728 },
        ["headerSizeDelta"] = 0,
        ["headerBarColor"] = { r = 0.2627451121807098, g = 0.1960784494876862, b = 0.06666667014360428, a = 0.6423608660697937 },
        ["headerBarHeight"] = 26,
        ["headerBarSoftEdges"] = true,
        ["headerBarSoftEdgeStrength"] = 8,
        ["hideScrollBar"] = true,
        ["showProgressBars"] = false,
        ["progressBar.height"] = 14,
        ["showQuestTypeTag"] = false,
        ["showRecentlyAddedTag"] = false,
        ["simplifyMode"] = true,
        ["hideFinishedObjectives"] = true,
        ["autoMinimizeFinished"] = true,
        ["showHandInText"] = false,
        ["simplifyGroups.achievements"] = true,
        ["compactMode"] = true,
        ["showQuestTotal"] = false,
        ["buttonSize"] = 11,
        ["buttonsOnMouseover"] = true,
    },
    loaded = {
        ["font"] = "WoW Default (Friz Quadrata)",
        ["fontSize"] = 13.5,
        ["fontOutline"] = "",
        ["textShadow"] = true,
        ["textShadowStrength"] = 1,
        ["titleColorMode"] = "difficulty",
        ["overrideCompleteGreen"] = false,
        ["newTagColor"] = { r = 1, g = 0.1647058874368668, b = 0.1764705926179886, a = 1 },
        ["objectiveColor"] = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
        ["countColorNone"] = { r = 1, g = 1, b = 1, a = 1 },
        ["countColorPartial"] = { r = 1, g = 0.9411764740943909, b = 0.5490196347236633, a = 1 },
        ["countColorHalf"] = { r = 1, g = 0.8196078538894653, b = 0, a = 1 },
        ["countColorMost"] = { r = 0.7058823704719544, g = 0.9411764740943909, b = 0.3137255012989044, a = 1 },
        ["countColorDone"] = { r = 0.26666666666666666, g = 1, b = 0.26666666666666666, a = 1 },
        ["finishedObjectiveColor"] = { r = 0.2666666805744171, g = 1, b = 0.2666666805744171, a = 1 },
        ["headerColor"] = { r = 0.9215686321258545, g = 0.7215686440467835, b = 0.01960784383118153, a = 1 },
        ["headerDividerColor"] = { r = 0.2274509817361832, g = 0.1725490242242813, b = 0.05882352963089943, a = 0.9756945967674255 },
        ["headerSizeDelta"] = 5,
        ["headerBar"] = true,
        ["headerBarColor"] = { r = 0.2627451121807098, g = 0.196078434586525, b = 0.06666667014360428, a = 0.3854165375232697 },
        ["headerBarHeight"] = 26,
        ["headerBarStyle"] = 2,
        ["headerBarSoftEdges"] = true,
        ["zoneHeaderColor"] = { r = 0.9803921580314636, g = 0.7333333492279053, b = 0.2431372553110123, a = 1 },
        ["zoneHeaderBar"] = true,
        ["zoneHeaderBarColor"] = { r = 0.2431372553110123, g = 0.1803921610116959, b = 0.05882352963089943, a = 0.8500000238418579 },
        ["zoneHeaderDivider"] = true,
        ["zoneHeaderDividerColor"] = { r = 0.2274509817361832, g = 0.1725490242242813, b = 0.05882352963089943, a = 0.9973961710929871 },
        ["zoneHeaderIndent"] = 0,
        ["blockSpacing"] = 4.5,
        ["lineSpacing"] = 3,
        ["headerSpacing"] = 2,
        ["hideScrollBar"] = true,
        ["showLevelInTracker"] = true,
        ["zoneHeaders"] = true,
        ["dungeonHeader"] = true,
        ["dungeonHeaderLast"] = true,
        ["showZoneProgressBar"] = true,
        ["zoneProgressBar.borderColor"] = { r = 0.635, g = 0, b = 0.039, a = 1, class = true },
        ["zoneProgressBar.headerColor"] = { r = 0.9215686321258545, g = 0.7215686440467835, b = 0.01960784383118153, a = 1 },
        ["zoneProgressBar.countColor"] = { r = 0.9215686321258545, g = 0.7215686440467835, b = 0.01960784383118153, a = 1 },
        ["zoneProgressBar.showBorder"] = false,
        ["zoneProgressBar.showBackground"] = false,
        ["zoneProgressBar.barTexture"] = "EQ Glow",
        ["scenarioBonusHUD.enabled"] = true,
        ["scenarioBonusHUD.showBorder"] = false,
        ["showQuestTypeTag"] = true,
        ["showZoneTag"] = true,
        ["showQuestXP"] = true,
        ["showQuestDistance"] = true,
        ["showQuestChain"] = true,
        ["showQuestText"] = true,
        ["otherAddonTooltipLines"] = true,
        ["showFoldButtons"] = true,
        ["simplifyGroups.achievements"] = false,
        ["compactFinished"] = false,
        ["compactOneLine"] = false,
        ["showSortButton"] = true,
        ["showFilterButton"] = true,
        ["showLogCount"] = true,
        ["buttonSize"] = 12,
    },
    olddefault = {},
}

Presets.PRESET_KEYS = {}
Presets.STYLE_KEYS = {}
for _, k in ipairs(Presets.STYLE_LIST) do
    Presets.PRESET_KEYS[#Presets.PRESET_KEYS + 1] = k
    Presets.STYLE_KEYS[k] = true
end
for _, k in ipairs(Presets.OTHER_LIST) do Presets.PRESET_KEYS[#Presets.PRESET_KEYS + 1] = k end

Presets.ORDER = { "forever", "modern", "classcolor", "minimum", "loaded", "olddefault" }

Presets.NAMES = {
    forever    = L["Forever"],
    modern     = L["Modern"],
    classcolor = L["Class Color"],
    minimum    = L["Minimum"],
    loaded     = L["Loaded"],
    olddefault = L["Old Default"],
}

Presets.TIPS = {
    forever    = L["Looks like WoW Forever's own quest tracker. The default look."],
    modern     = L["Looks like the retail quest tracker."],
    classcolor = L["Your class color on headers, titles and counts, with zone headers."],
    minimum    = L["The least on screen: the next objective of each quest, short tags, no header bars."],
    loaded     = L["Every option on, To-Do Mode included."],
    olddefault = L["The default look before 2.27.0."],
}

local function copy(v)
    if type(v) ~= "table" or v == UNSET then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = x end
    return out
end

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deepCopy(x) end
    return out
end

local function setPath(t, path, v)
    local parent, last = t, nil
    for part in path:gmatch("[^%.]+") do
        if last then
            if type(parent[last]) ~= "table" then
                if v == nil then return end
                parent[last] = {}
            end
            parent = parent[last]
        end
        last = part
    end
    parent[last] = v
end

-- Every preset key, the overlay's value or else BASE's, as fresh copies.
function Presets:Look(id)
    local overlay = self.OVERLAY[id]
    if not overlay then return nil end
    local out = {}
    for _, path in ipairs(self.PRESET_KEYS) do
        local v = overlay[path]
        if v == nil then v = self.BASE[path] end
        out[path] = copy(v)
    end
    return out
end

-- Written whole, so the first session draws the preset whatever the shipped look is. AceDB strips a value equal
-- to its default at logout, so a later change of default moves this profile too and needs a split of its own.
function Presets:Build(id, snapshot)
    local look = self:Look(id)
    if not look then return nil end
    local out = deepCopy(snapshot or {})
    out.tracker = out.tracker or {}
    for path, v in pairs(look) do
        if v == UNSET then setPath(out.tracker, path, nil) else setPath(out.tracker, path, v) end
    end
    -- To-Do Mode is the player's, but Loaded means every option on.
    if id == "loaded" then out.tracker.todoMode = true end
    return out
end

-- A new profile through Import's path, which keeps the left-out settings, switches to the profile and reloads.
function Presets:Apply(id, name)
    local Transfer = ns:GetModule("Transfer")
    local built = Transfer and self:Build(id, Transfer:Snapshot())
    if not built then return end
    -- Loaded ticks the +/- box, which would fold this character's kept hand folds again,
    -- and its To-Do view shows every quest.
    if id == "loaded" then
        local char = ns:GetModule("DB"):Char()
        if char then
            char.folded = {}
            char.todoView = "all"
        end
    end
    Transfer:Apply(built, name, true)
end
