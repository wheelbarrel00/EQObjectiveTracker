std = "lua51"
max_line_length = false
exclude_files = { "Libs/**" }

-- The addon namespace is the only global we are allowed to create.
globals = {
    "EQObjectiveTracker",
    "EQObjectiveTrackerDB",
    "EQObjectiveTrackerCharDB",
    "SLASH_EQOT1",
    "SLASH_EQOT2",
    "SlashCmdList",
    "BINDING_HEADER_EQOBJECTIVETRACKER",
    -- Blizzard's own quest log sets .questID on this before showing it, and the pop-out
    -- reads it back, so the field has to be written rather than passed.
    "QuestLogPopupDetailFrame",
}

read_globals = {
    -- Lua-side Blizzard shims
    "wipe", "tremove", "tinsert", "strsplit", "strtrim", "strjoin", "format", "strcmputf8i",
    "CopyTable", "Mixin", "CreateFromMixins", "geterrorhandler", "securecall",
    "date", "time", "bit",

    -- Core UI
    "CreateFrame", "UIParent", "GameTooltip", "GameTooltip_SetDefaultAnchor", "GameFontNormal", "GameFontNormalLarge",
    "GameFontNormalSmall", "GameFontHighlight", "GameFontHighlightSmall", "ObjectiveTrackerHeaderFont",
    "InCombatLockdown", "IsModifiedClick", "GetCursorPosition", "GetTime", "hooksecurefunc",
    -- UISpecialFrames is deliberately NOT here. Putting a frame name in that list taints
    -- Blizzard's panel manager on every Escape press - see CloseOnEscape in Libs/EverythingUI/Kit.lua.
    "RAID_CLASS_COLORS", "GetQuestDifficultyColor", "GetDifficultyColor", "CreateColor",
    "STANDARD_TEXT_FONT",
    "UnitClass", "UnitName", "UnitLevel", "GetRealmName", "GetZoneText", "PlaySound", "ReloadUI",
    -- Locales/*.lua gate on the client language before touching ns.L
    "GetLocale",
    -- Picks which Wowhead site a row menu link opens
    "GetExpansionLevel", "GetBuildInfo",
    -- Blizzard's Classic quest log, whose tracked checkmarks UI/QuestLogChecks.lua repaints.
    -- Core/Util.lua's chat helpers read ChatEdit_GetActiveWindow too, to tell a link click from an ordinary one.
    -- UI/Row.lua reads the three modifier keys to name a click shortcut.
    "QuestLog_Update", "IsShiftKeyDown", "IsControlKeyDown", "IsAltKeyDown", "ChatEdit_GetActiveWindow", "NONE",
    "FauxScrollFrame_GetOffset", "QuestLogListScrollFrame", "ChatFrameUtil",
    -- Data/Providers/QuestsClassic.lua switches an open log to a clicked title with QuestLog_SetSelection
    -- and QuestLog_Update, the pair Blizzard's own title buttons call, and reads whether the log is open.
    "QuestLog_SetSelection", "QuestLogFrame",

    -- A quest link into chat. GetQuestLink is the quest API half and stays in Data/, the chat calls
    -- are the frame half, in Core/Util.lua's chat helpers for UI/.
    "GetQuestLink", "ChatEdit_InsertLink", "ChatFrame_OpenChat",

    -- Everything Quests' saved variable, read one way for the config import. Never its
    -- addon table: EQ depends on EQOT, so EQOT loads first and that table is always nil.
    "EverythingQuestsDB",
    -- The other quest tracker's addon table and its tracker root frame. Read only, for the
    -- coexistence toggle.
    "Questie", "Questie_BaseFrame",
    -- Kerzo's Classic Quest Log: its public API, and its addon table for the tracker click setting and its details page
    -- redraw.
    "KerzosQuestLogAPI", "KerzosQuestLog",
    -- Spoken: its Public API, read by Data/Voice.lua.
    "Spoken",

    -- Namespaced API
    "C_Timer", "C_Map", "C_QuestLog", "C_QuestInfoSystem", "C_CampaignInfo",
    "C_SuperTrack", "C_TaskQuest", "C_ContentTracking", "C_PerksActivities", "C_PlayerInfo",
    -- The Midnight neighborhood initiative, which is what Blizzard draws under its own
    -- ENDEAVORS header. A different system from the Traveler's Log above it.
    "C_NeighborhoodInitiative",
    "C_Scenario", "C_ScenarioInfo", "GetInstanceInfo", "C_Texture", "C_AddOns", "Enum",
    -- Only probed, so the quest tooltip can run other addons' post-calls where the system exists.
    "TooltipDataProcessor",
    "C_VignetteInfo", "C_UnitAuras", "C_UIWidgetManager", "C_Spell",
    "IsInInstance", "C_ChallengeMode", "WorldMapFrame", "C_PetBattles", "IsResting",
    -- The Mythic+ key timer: the world timer it runs on, the current affixes for the sample
    -- key, and the leader check that picks the time's-up tooltip line
    "GetWorldElapsedTimers", "GetWorldElapsedTime", "C_MythicPlus", "UnitIsGroupLeader",
    "C_TradeSkillUI", "C_CurrencyInfo", "C_Item", "C_FactionInfo", "C_Reputation", "C_MajorFactions", "ProfessionsUtil", "QuestUtil",
    "C_LFGList", "LFGListUtil_FindQuestGroup", "C_TaxiMap", "FlightMapFrame",
    "PlaySoundFile", "ERR_QUEST_COMPLETE_S", "C_QuestLine",

    -- Blizzard format strings, used so reagent lines stay localized
    "PROFESSIONS_TRACKER_REAGENT_FORMAT", "PROFESSIONS_TRACKER_REAGENT_COUNT_FORMAT",
    "PROFESSIONS_TRACKER_REAGENT_RANGE_FORMAT", "PROFESSIONS_CRAFTING_FORM_RECRAFTING_HEADER",

    -- Legacy / cross-flavor globals guarded by Core/Compat.lua
    "GetAchievementInfo", "GetAchievementNumCriteria", "GetAchievementCriteriaInfo",
    "GetTrackedAchievements", "RemoveTrackedAchievement", "OpenAchievementFrameToAchievement",
    "ShowAchievementFrameForAchievement",
    "GetQuestLogRewardMoney", "GetNumQuestLogRewards", "GetQuestLogRewardInfo",
    "HaveQuestRewardData", "GetCoinTextureString", "GetQuestLogRewardXP",
    "GetNumQuestLogChoices", "GetQuestLogChoiceInfo", "GetQuestLogItemLink",
    "GetInventorySlotInfo", "GetInventoryItemLink", "GetItemQualityColor",
    "GetItemInfoInstant",
    "GetQuestLogSpecialItemInfo", "GetQuestLogSpecialItemCooldown",
    "IsQuestLogSpecialItemInRange",
    -- The Classic quest log, which is index driven and lives on flat globals rather than
    -- C_QuestLog. Measured present on 1.15.9 and 2.5.6.
    "GetNumQuestLogEntries", "GetQuestLogTitle", "GetQuestLogIndexByID",
    "SelectQuestLogEntry", "GetNumQuestLeaderBoards", "GetQuestLogLeaderBoard",
    "IsQuestWatched", "AddQuestWatch", "RemoveQuestWatch", "GetQuestTagInfo",
    "GetQuestLogSelection",
    -- Quest type tag words, and the parentheses UI/Row.lua puts around any client's tag.
    "ELITE", "GROUP", "CALENDAR_TYPE_DUNGEON", "CALENDAR_TYPE_PVP", "RAID", "PARENS_TEMPLATE",
    -- The repeat words after a quest's title, joined to its type with Blizzard's list separator.
    "DAILY", "WEEKLY", "LIST_DELIMITER",
    -- Blizzard's own Vanilla and TBC QuestWatch_OnLogin walks its watch list with these two.
    "GetNumQuestWatches", "GetQuestIndexForWatch",
    -- The pair Blizzard's own QuestTimerFrame reads. Asking these rather than selecting each
    -- entry and calling GetQuestLogTimeLeft keeps the timer read off the quest log SELECTION.
    "GetQuestTimers", "GetQuestIndexForTimer",

    -- A percentage objective's real fill, and it is a bare global on retail with no C_QuestLog
    -- twin - C_QuestLog.GetQuestProgressBarPercent does not exist.
    "GetQuestProgressBarPercent",
    -- Bare globals with no C_ twin, and the only route to a bonus objective this addon has.
    "GetTasksTable", "GetTaskInfo",
    -- A Blizzard global string, so it is translated on every client and costs the manifest
    -- nothing. Named to match the Bonus Objectives filter rather than the stock tracker,
    -- which draws these under OBJECTIVES_TRACKER_LABEL.
    "TRACKER_HEADER_BONUS_OBJECTIVES",

    -- Read on every flavor, not only Classic. BackdropTemplateMixin guards 13 CreateFrame
    -- template arguments across UI/ and Options/, and QuestWatchFrame is Blizzard's tracker
    -- on Vanilla and TBC where ObjectiveTrackerFrame is retail's. QuestTimerFrame is a THIRD
    -- Blizzard frame, a sibling of neither tracker, drawing a floating countdown of its own.
    "BackdropTemplateMixin", "QuestWatchFrame", "QuestTimerFrame",
    -- The colors Blizzard's own tracker draws titles in, for Original Style.
    "NORMAL_FONT_COLOR", "OBJECTIVE_TRACKER_BLOCK_HEADER_COLOR",

    "GetNumAutoQuestPopUps", "GetAutoQuestPopUp", "RemoveAutoQuestPopUp",
    "ShowQuestComplete", "ShowQuestOffer", "QUEST_WATCH_CLICK_TO_COMPLETE",
    "GetQuestLogCompletionText", "QUEST_WATCH_QUEST_READY", "FAILED",
    "QuestUtils_IsQuestWorldQuest", "QuestUtils_GetQuestName",
    "QuestMapFrame_OpenToQuestDetails", "QuestMapFrame_GetDetailQuestID", "QuestMapFrame", "ToggleQuestLog",
    "GetQuestUiMapID",
    "GetQuestLogQuestText",
    "ObjectiveTrackerFrame",
    "QuestMapFrame_UpdateQuestDetailsButtons",
    "QuestLogPopupDetailFrame_Update",
    "StaticPopup_Show", "StaticPopup_Hide", "StaticPopupDialogs",
    -- Share Quest on every client, and Classic's selection-based share and abandon
    "IsInGroup", "QuestLogPushQuest", "SHARE_QUEST",
    "GetQuestLogPushable", "SetAbandonQuest", "GetAbandonQuestName", "GetAbandonQuestItems",
    -- The party's progress in a quest row's tooltip, retail and WoW Forever
    "GetNumSubgroupMembers", "C_TooltipInfo", "PARTY_QUEST_STATUS_ON",

    -- Libraries
    "LibStub",
}

ignore = {
    "212", -- unused argument, common in event handler signatures
}
