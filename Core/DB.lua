local _, ns = ...

local DB = ns:RegisterModule("DB", {})

-- Plain left and right stay the row's own clicks.
ns.CLICK_SHORTCUTS = { "none", "shiftleft", "ctrlleft", "altleft", "shiftright", "ctrlright", "altright", "middle" }
ns.CLICK_ACTIONS   = { "clickOpenLog", "clickUntrack", "clickShare", "clickLink", "clickPin", "clickFold" }

-- Key names under profile.tracker and profile.general are deliberately identical to
-- Everything Quests so the future EQ config import stays a filtered table copy rather
-- than a semantic translation. Do not rename these for taste.
DB.defaults = {
    profile = {
        general = {
            lockTracker      = false,
            hideInCombat     = false,
            hideInInstances  = false,
            hideOnMapOpen    = false,
            hideInMythicPlus = false,
            hideInPetBattles = false,
            hideWhileResting = false,
            -- New keys under hideInInstances, each true so the main box hides in every instance as it always has.
            hideInstanceDungeons  = true,
            hideInstanceRaids     = true,
            hideInstanceScenarios = true,
            hideInstancePvP       = true,
            -- Counted by Tracker:Render and read by UI/Visibility.lua. New key, so no stored
            -- value exists for a default to silently overrule - see the AceDB note below.
            hideWhenNoQuests = false,
            minimizeInCombat    = false,
            minimizeInInstances = false,
            autoTrackAccepted = true,
            restoreSuperTrackOnLogin = true,
            -- A NEW key defaulting to false is safe. This is not the AceDB default-flip
            -- trap, which is about CHANGING an existing default and silently reverting
            -- everyone who chose the old value. The companion global.questieTrackerPrompted
            -- has no default because it is only ever written true.
            hideQuestieTracker = false,
            useBlizzardTracker = false,
            -- A new key, so a false default reverts nobody. Its companions global.gamepadPromptAnswered
            -- and global.gamepadPromptAsks are absence flags and get no default.
            blizzardTrackerOnGamepad = false,
        },
        tracker = {
            anchor        = "TOPRIGHT",
            relativePoint = "TOPRIGHT",
            -- In UIParent units, NOT the frame's own scaled space. Tracker divides by the
            -- live scale on apply and multiplies on save, so the tracker grows in place
            -- rather than sliding when the scale slider moves.
            xOffset       = -85,
            yOffset       = -200,
            width         = 305,
            maxHeight     = 600,
            scale         = 1.0,

            trackerAlpha      = 1.0,
            trackerAlphaHover = true,
            trackerAlphaFocus = true,
            trackerAlphaCombat = false,
            -- Seconds, the fixed hold and fade before 2.32.0.
            fadeHoldTime      = 0.5,
            fadeDuration      = 0.2,

            pulseOnFinish       = false,
            pulseHoldTime       = 4,
            highlightOnProgress = false,
            fadeOtherQuests     = false,
            itemButtonsOnMouseover = false,

            questSoundEnabled    = true,
            questCompleteSound   = "EQ: Work Complete",
            -- Its own pair rather than sharing the two above, so accept and complete can be set
            -- apart or either switched off. Off, because this reaches players who already have
            -- the complete sound switched off and a new noise nobody asked for is worse.
            questAcceptSoundEnabled = false,
            questAcceptSound        = "EQ: Quest Ding",
            -- The hand in used to be reached only by accident, as the chat line standing in for
            -- the objectives sound. It has its own event and its own pair now, and it ships off
            -- because it is a moment nobody was being told about on purpose.
            questTurnInSoundEnabled = false,
            -- Deliberately NOT the objectives sound above. Its own tooltip promises the two
            -- moments can be told apart, and a player who switches this on and leaves the seed
            -- alone would hear one voice line at the last objective and again at the quest
            -- giver. The scan walks both quest log surfaces, so that is every flavor, not just
            -- Classic where the accident used to live.
            questTurnInSound        = "EQ: Ready Check",
            -- Off, like the two pairs above. Progress plays on every step, so its seed is a short
            -- click.
            objectiveDoneSoundEnabled     = false,
            objectiveDoneSound            = "EQ: Quest Open",
            objectiveProgressSoundEnabled = false,
            objectiveProgressSound        = "EQ: Tick",
            soundChannel                  = "Master",

            showOnlyWatched      = true,
            sortMode             = "zone",
            sortReverse          = false,
            sortFinishedLast     = false,
            sortMarkedFirst      = false,
            showWorldQuestFaction = false,
            autoTrackAchievements = false,
            manualOrder          = {},
            simplifyMode         = false,
            hideFinishedObjectives = false,
            autoMinimizeFinished = false,
            showHandInText = true,
            showFoldButtons      = false,
            compactMode          = false,
            compactTags          = true,
            compactFinished      = true,
            compactOneLine       = true,
            simplifyGroups       = {},

            -- Since 2.27.0 the defaults draw the Forever preset's look, all but its Finished Objective Color and,
            -- on retail, its type tags. Core/Presets.lua keeps the old look as Old Default, and Core/Migrate.lua's
            -- split keeps it for every profile that changed its look before.
            font               = "WoW Default (Friz Quadrata)",
            fontSize           = 13.5,
            fontOutline        = "",
            titleSizeDelta     = 0,
            textShadow         = true,
            textShadowColor    = { r = 0, g = 0, b = 0, a = 1 },
            textShadowStrength = 1,

            scenarioBanner             = true,
            scenarioTextShadow         = true,
            scenarioTextShadowColor    = { r = 0, g = 0, b = 0, a = 1 },
            scenarioTextShadowStrength = 1,
            scenarioTextAlign          = "CENTER",
            scenarioTextSizeDelta      = 0,
            scenarioFontSize           = 13,
            -- Seeded to the old hardcoded values. Retuning hands players a color they never picked.
            scenarioTitleColor         = { r = 0.93, g = 0.32, b = 0.10, a = 1 },
            scenarioTitleSizeDelta     = 4,

            blockSpacing         = 4.5,
            lineSpacing          = 4,
            headerSpacing        = 3,

            blockLayout          = "classic",
            cardColor            = { r = 0.09, g = 0.10, b = 0.12, a = 0.73 },
            cardBorderColor      = { r = 0.00, g = 0.00, b = 0.00, a = 0.45 },
            cardBorderSize       = 1,
            cardPadding          = 6,
            cardTintByType       = false,
            cardTintCampaign     = { r = 0.20, g = 0.14, b = 0.04, a = 0.80 },
            cardTintLegendary    = { r = 0.24, g = 0.12, b = 0.01, a = 0.80 },
            cardTintDungeon      = { r = 0.02, g = 0.11, b = 0.20, a = 0.80 },
            cardTintRaid         = { r = 0.02, g = 0.15, b = 0.03, a = 0.80 },
            scenarioCard         = true,

            showBackground     = false,
            backgroundColor    = { r = 0, g = 0, b = 0, a = 0.6 },
            backgroundHoverAlpha = 0,
            showBorder         = false,
            borderColor        = { r = 0.635, g = 0.000, b = 0.039, a = 1 },
            borderSize         = 1,

            headerColor        = { r = 0.9215686321258545, g = 0.7215686440467835, b = 0.01960784383118153, a = 1 },
            headerDividerColor = { r = 0.2274509817361832, g = 0.1725490242242813, b = 0.05882352963089943,
                                   a = 0.9756945967674255 },
            headerSizeDelta    = 5,
            headerColorUseClass = false,

            headerBar            = true,
            headerBarColor       = { r = 0.2627451121807098, g = 0.196078434586525, b = 0.06666667014360428,
                                     a = 0.3854165375232697 },
            headerBarHeight      = 20,
            headerBarStyle       = 1,
            headerBarSoftEdges   = true,
            headerBarSoftEdgeStrength = 10,

            zoneHeaders             = false,
            zoneHeaderOrder         = "current",
            dungeonHeader           = false,
            dungeonHeaderLast       = false,
            zoneHeaderSizeDelta     = 2,
            zoneHeaderColor         = { r = 1, g = 0.82, b = 0, a = 1 },
            zoneHeaderColorUseClass = false,
            zoneHeaderBar           = false,
            zoneHeaderBarColor      = { r = 0.80, g = 0.60, b = 0.20, a = 0.85 },
            zoneHeaderDivider       = false,
            zoneHeaderDividerColor  = { r = 0.92, g = 0.72, b = 0.02, a = 0.85 },
            zoneHeaderIndent        = 8,

            scrollBarBg          = true,
            scrollBarBgColor     = { r = 0.60, g = 0.60, b = 0.65, a = 0.25 },
            scrollBarTexture     = "",
            hideScrollBar        = true,
            skinScrollBar        = false,
            scrollBarThumbColor  = { r = 0.60, g = 0.60, b = 0.65, a = 0.90 },
            scrollBarThumbWidth  = 8,
            hideScrollArrows     = false,
            scrollBarWidth       = 16,
            showZoneTag          = false,
            showObjectiveNumbers = true,
            -- objectiveCountsAt (2.32.0) has no default: unset, Row reads this box it replaced.
            objectiveCountsRight = false,
            -- A NEW key, so nobody has a stored value a default could silently revert.
            -- On matches the default tracker, which draws a real bar for these.
            showProgressBars     = true,
            -- The two halves under that master. Both are NEW keys and showProgressBars keeps
            -- the meaning it shipped with, which is the whole reason the split is shaped this
            -- way: a player who had already switched bars off stays off on both halves rather
            -- than having the scenario one silently handed back to them.
            showQuestProgressBars    = true,
            showScenarioProgressBars = true,
            -- Also a NEW key. Blizzard shows these inside the tracker EQOT hides, so on
            -- is what restores what the stock tracker was already showing.
            showTrackerWidgets   = true,
            -- A NEW key, on for the same reason: the key timer is Blizzard's too, and goes
            -- with the tracker EQOT hides.
            showMythicPlusTimer  = true,
            -- On, as the default tracker shows both (the author, 2026-10-17). Neither shipped off.
            showDelveLives       = true,
            showNemesisGroups    = true,
            showQuestTotal       = true,
            stickySectionHeaders = true,
            showLevelInTracker   = true,
            -- No showQuestTypeTag: an AceDB default would answer every unset read, and unset reads each
            -- client's own default through the quests provider (off on retail).
            showQuestID          = false,
            showQuestXP          = false,
            showQuestDistance    = false,
            showQuestChain       = false,
            showQuestTooltips    = true,
            tooltipPosition      = "row",
            showQuestText        = false,
            showRecentlyAddedTag = true,
            showOptionsIcon      = true,
            showSortButton       = false,
            showFilterButton     = false,
            showLogCount         = false,
            buttonSize           = 13,
            buttonBarBottom      = false,
            trackerGrowth        = "fixed",
            buttonsOnMouseover   = false,
            showMinimizeButton   = false,
            splitQuestClick      = false,
            questDetailsWindow   = true,
            clickToUnfocus       = false,
            clickOpenLog         = "none",
            -- Shift with the left button untracked before shortcuts could be bound.
            clickUntrack         = "shiftleft",
            clickShare           = "none",
            clickLink            = "none",
            clickPin             = "none",
            clickFold            = "none",
            -- On is the game's own behavior: it focuses a quest accepted while nothing is focused.
            focusAcceptedQuests  = true,
            showItemButtons       = true,
            showQuestPopups       = true,
            colorByDifficulty     = true,
            titleColorUseClass    = false,
            overrideCompleteGreen = true,
            -- A new key, so a true default reverts nobody. Under By difficulty it keeps a finished quest in its color.
            difficultyFinishedColor = true,
            -- Left unset on purpose: Util.TitleColorMode reads a set override as Custom color, and
            -- Clear stores nil, which an AceDB default would read back over.
            titleColorOverride    = nil,
            -- The objective text, its X/Y count and the NEW tag, in the Forever preset's grays and red.
            objectiveColor     = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
            countColorNone     = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
            countColorPartial  = { r = 0.7921568751335144, g = 0.7921568751335144, b = 0.7921568751335144, a = 1 },
            countColorDone     = { r = 0.6549019813537598, g = 0.6549019813537598, b = 0.6549019813537598, a = 1 },
            newTagColor        = { r = 1, g = 0.1647058874368668, b = 0.1764705926179886, a = 1 },
            -- finishedObjectiveColor is left unset: a finished line then takes the title color when
            -- Use title color for completed quests is on and the mode gives one, else the done color.
            -- finishedQuestColor is unset for the same reason, so a finished title keeps its old rules.
            -- dailyQuestColor, weeklyQuestColor and pvpQuestColor are unset too: until one is picked, no title changes.
            -- zoneLabelColor is unset too, so the label keeps its light blue.
            -- countColorHalf and countColorMost are unset too: until one is picked, a count half or seven
            -- tenths done takes the step below it, so no count changes color.
            -- titleColorMode must never get a default either. Absent, Util.TitleColorMode reads it
            -- off the three title keys, so a default would read every old profile as that default.

            filters = {
                showNormal      = true,
                showDaily       = true,
                showWeekly      = true,
                showScheduled   = true,
                showCampaign    = true,
                showWorld       = true,
                showBonus       = true,
                onlyCurrentZone = false,
                campaignAnyZone = false,
            },

            -- The pick (char.todoView), the four show boxes, todoShowNames, todoCountSizeDelta and todoCountsLeft
            -- have no default: absent reads as the unfinished view, every count and name shown, the header count's
            -- own size and the counts at the left edge while the names are off.
            todoMode            = false,
            todoColorUnfinished = { r = 238 / 255, g = 170 / 255, b = 0 },
            todoColorReady      = { r = 68 / 255, g = 1, b = 68 / 255 },
            todoColorHere       = { r = 1, g = 1, b = 1 },
            todoColorAll        = { r = 0.6, g = 0.6, b = 0.6 },

            -- positionInScreenUnits is deliberately NOT defaulted here, and must never be.
            -- Its ABSENCE is what marks a profile whose xOffset and yOffset predate the
            -- units change above, and Core/Migrate.lua converts on that. Give it a default
            -- and every unconverted profile silently reads as already converted.

            -- sectionOrder is deliberately NOT defaulted here, and must never be. AceDB
            -- merges an array default per index and strips matching indices at logout, so a
            -- saved order returns as a sparse fragment and any later change to the default's
            -- shape silently reinterprets it. Sections.DEFAULT_ORDER holds it instead.
            sectionsHidden = {},
            -- Every section on tab 1 until moved. The map's default must stay empty: tab 1 is
            -- stored as nothing, so a default entry would come back over a player's tab 1.
            showTabs       = false,
            sectionTab     = {},
            -- The strip's look before it could be styled, as UI/Tracker.lua's TAB_COLORS and TAB_SIZES have it.
            tabLineColor         = { r = 0.92, g = 0.72, b = 0.02, a = 1 },
            tabLineSize          = 2,
            tabInactiveLineColor = { r = 1, g = 1, b = 1, a = 0.15 },
            tabActiveColor       = { r = 0, g = 0, b = 0, a = 0.35 },
            tabInactiveColor     = { r = 0, g = 0, b = 0, a = 0.15 },
            tabActiveTextColor   = { r = 1, g = 1, b = 1, a = 1 },
            tabInactiveTextColor = { r = 0.6, g = 0.6, b = 0.6, a = 1 },
            tabTextSize          = 10,
            tabHeight            = 18,

            showZoneProgressBar  = false,
            zoneProgressLocation = "floating",
            zoneProgressBar = {
                point = "CENTER", relPoint = "CENTER", x = 0, y = 220,
                scale = 1.0,
                locked = false,
                showBorder = true,
                showBackground = true,
                -- Real defaults rather than fallbacks synthesized in the options getter. A
                -- picker snapshots its getter for the Cancel restore, so a synthesized value
                -- gets written on Cancel, and a key absent from here can never be stripped
                -- back out at logout. Values match the fallbacks in UI/ZoneProgressBar.lua.
                -- backgroundColor is deliberately still unset, so the backdrop keeps its
                -- locked/unlocked alpha fade until the user picks a color.
                barColor    = { r = 0.26,  g = 0.42,  b = 1.00,  a = 1 },
                borderColor = { r = 0.635, g = 0.000, b = 0.039, a = 1 },
                headerColor = { r = 0.93,  g = 0.32,  b = 0.10,  a = 1 },
                countColor  = { r = 0.92,  g = 0.72,  b = 0.02,  a = 1 },
            },

            -- ONE style block shared by the quest row bars, the scenario criteria bars and the
            -- event widget bars, which all draw identically. Splitting the styling as well as
            -- the switches would mean setting the same seven controls three times over just to
            -- keep the look they already have. Real defaults rather than fallbacks synthesized
            -- in the options getter, for the reason the zone bar's block above gives.
            -- barTexture is deliberately unset: Media falls back to Blizzard's own.
            progressBar = {
                height          = 16,
                showBackground  = true,
                showBorder      = true,
                barColor        = { r = 0.26, g = 0.42, b = 1.00, a = 1 },
                backgroundColor = { r = 0.04, g = 0.07, b = 0.18, a = 0.9 },
                borderColor     = { r = 0.00, g = 0.00, b = 0.00, a = 0.9 },
            },

            scenarioBonusHUD = {
                enabled = false,
                point = "CENTER", relPoint = "CENTER", x = 0, y = -120,
                scale = 1.0,
                locked = false,
                showBorder = true,
                showBackground = true,
                -- A real default rather than a fallback synthesized in the options getter,
                -- for the reason the zone bar's block above gives. backgroundColor is
                -- deliberately still unset, so the backdrop keeps its locked/unlocked alpha
                -- fade until the user picks a color.
                borderColor = { r = 0.635, g = 0.000, b = 0.039, a = 1 },
            },

            autoListZoneWorldQuests      = true,
            keepStartedWorldQuests       = false,
            worldQuestsPosition          = "bottom",
            worldQuestsPinnedMaxFraction = 0.40,
            worldQuestsHeightOverride    = false,
            worldQuestsHeight            = 200,
        },
    },
    char = {
        sectionsCollapsed  = {},
        zonesCollapsed     = {},
        hiddenZones        = {},
        folded             = {},
        pinned             = {},
        trackedWorldQuests = {},
    },
    global = {
        -- lookSplit, 2.27.0's mark that the split ran, is an absence flag and gets no default. Resets keep it as they
        -- keep schemaVersion: a second split would lay the old look over profiles saved against the new defaults.
        schemaVersion       = 1,
        optionsWindowScale  = 1.0,
        -- What's New's markers whatsNewSeen, whatsNewAnnounced and whatsNewIntroShown are absence flags and get no
        -- default: with no marker, every release after 2.14.0 counts as unread.
        whatsNewMode        = "popup",
    },
}

local APPEARANCE_KEYS = {
    "font", "titleFont", "headerFont", "zoneHeaderFont", "fontSize", "fontOutline", "titleSizeDelta",
    "textShadow", "textShadowColor", "textShadowStrength",
    "scenarioBanner", "scenarioTextShadow", "scenarioTextShadowColor", "scenarioTextShadowStrength",
    "scenarioTextAlign", "scenarioTextSizeDelta", "scenarioFontSize",
    "scenarioTitleColor", "scenarioTitleSizeDelta",
    "titleColorOverride", "overrideCompleteGreen", "difficultyFinishedColor", "headerColor",
    "headerDividerColor", "headerSizeDelta",
    "titleColorUseClass", "headerColorUseClass",
    -- Both, or a reset could land on Gold: the mode is read off colorByDifficulty while unset.
    "titleColorMode", "colorByDifficulty",
    "objectiveColor", "countColorNone", "countColorPartial", "countColorHalf", "countColorMost",
    "countColorDone", "finishedObjectiveColor",
    "finishedQuestColor", "newTagColor",
    "dailyQuestColor", "weeklyQuestColor", "pvpQuestColor",
    "headerBar", "headerBarColor", "headerBarHeight", "headerBarStyle",
    "headerBarSoftEdges", "headerBarSoftEdgeStrength",
    -- The look only. The two switches and the two orders stay out, for the zone bar's reason below.
    "zoneHeaderSizeDelta", "zoneHeaderColor", "zoneHeaderColorUseClass", "zoneHeaderBar",
    "zoneHeaderBarColor", "zoneHeaderDivider", "zoneHeaderDividerColor", "zoneHeaderIndent",
    "zoneLabelColor",
    -- The tabs' look. Show section tabs stays out, as the zone headers' switch does.
    "tabLineColor", "tabLineSize", "tabInactiveLineColor", "tabActiveColor", "tabInactiveColor",
    "tabActiveTextColor", "tabInactiveTextColor", "tabTextSize", "tabHeight",
    "blockSpacing", "lineSpacing", "headerSpacing", "scale", "trackerGrowth",
    "trackerAlpha", "trackerAlphaHover", "trackerAlphaFocus", "trackerAlphaCombat", "fadeHoldTime", "fadeDuration",
    "pulseOnFinish", "pulseHoldTime", "highlightOnProgress",
    "fadeOtherQuests",
    "blockLayout", "cardColor", "cardBorderColor", "cardBorderSize", "cardPadding",
    "cardTintByType", "cardTintCampaign", "cardTintLegendary", "cardTintDungeon", "cardTintRaid",
    "scenarioCard",
    "showBackground", "backgroundColor", "backgroundHoverAlpha", "showBorder", "borderColor", "borderSize",
    "scrollBarBg", "scrollBarBgColor", "scrollBarTexture", "skinScrollBar",
    "scrollBarThumbColor", "scrollBarThumbWidth", "hideScrollArrows", "scrollBarWidth",
    -- showZoneProgressBar and zoneProgressLocation belong on this tab but must NOT be here:
    -- they default to off and floating, so clearing them switches a configured bar off and
    -- undocks it. hideScrollBar is cleared too, which gives the default look's hidden bar.
    "hideScrollBar",
    -- Same test as hideScrollBar rather than the zone bar's: all three default to ON, so
    -- clearing re-enables the bars instead of switching a configured one off.
    "showProgressBars", "showQuestProgressBars", "showScenarioProgressBars",
}

-- Clearing a key lets AceDB re-apply its default. Left alone by design: the zone bar's saved
-- position, and zoneHeaders, zoneHeaderOrder, dungeonHeader, dungeonHeaderLast, showTabs,
-- showZoneProgressBar and zoneProgressLocation, kept out of the list above, because clearing one
-- of those switches a configured feature off, undocks it or reorders it rather than restoring a look.
function DB:ResetTrackerAppearance()
    local prof = self:Tracker()
    if not prof then return end
    for _, k in ipairs(APPEARANCE_KEYS) do prof[k] = nil end
    local zb = prof.zoneProgressBar
    if zb then
        zb.showBackground, zb.showBorder, zb.scale = nil, nil, nil
        zb.borderColor, zb.headerColor, zb.countColor, zb.font = nil, nil, nil, nil
        zb.barTexture, zb.barColor, zb.backgroundColor = nil, nil, nil
    end
    -- The switches live in APPEARANCE_KEYS, so only the STYLE block is left to clear here.
    -- Clearing restores the default look rather than blanking a bar: every key has a visible
    -- default except barTexture, which has none and falls back to Blizzard's in Core/Media.lua.
    local pb = prof.progressBar
    if pb then
        pb.height, pb.showBackground, pb.showBorder = nil, nil, nil
        pb.barTexture, pb.barColor = nil, nil
        pb.backgroundColor, pb.borderColor = nil, nil
    end
    -- Only the HUD's LOOK. The switch is spared for the reason showZoneProgressBar is:
    -- enabled defaults OFF, so clearing it would switch a configured feature off rather than
    -- restore a default look. The saved position and the lock are spared as position state,
    -- per the note on this function - clearing those WOULD restore a default, and would move
    -- every user's HUD back to the middle of their screen.
    local sb = prof.scenarioBonusHUD
    if sb then
        sb.showBackground, sb.showBorder, sb.scale = nil, nil, nil
        sb.backgroundColor, sb.borderColor = nil, nil
    end
end

-- ResetProfile only clears the profile scope, so on its own it leaves the per-character
-- display state and the global settings behind - both of which a user reads as "a setting".
-- trackedWorldQuests is deliberately spared: it mirrors the player's own manual world quest
-- watches, so clearing it untracks their quests rather than restoring a default.
--
-- trackedQuests IS cleared, and to nil rather than to an empty table, because on Classic its
-- ABSENCE is the flag for "nothing decided yet" and absence fails open to every quest tracked.
-- An empty table is the opposite state and would hide the whole log. It clears where
-- trackedWorldQuests does not because the two fail in opposite directions.
--
-- delveRun clears too, and it is not a third exemption: it is the delve HUD's live tally
-- rather than a choice, and absence is already what it reads as "no run in progress". todoView
-- clears too: absent, it reads as the unfinished view, where the switch's tooltip says the mode starts.
function DB:ResetAll()
    if not self.db then return end
    if self.db.ResetProfile then self.db:ResetProfile() end

    local g = self.db.global
    if g then
        g.optionsWindowScale = self.defaults.global.optionsWindowScale
        g.optionsWindowPos   = nil
        -- The bisection axis is not a setting, but a player who ran /eqot disable all and
        -- forgot is looking at an addon with most of it switched off, and this is the button
        -- they reach for. Cleared rather than defaulted: absence is what these five read as
        -- off, and Commands recreates the tables on the next use.
        g.safeMode, g.disabledModules, g.disabledProviders = nil, nil, nil
        g.enabledModules, g.enabledProviders               = nil, nil
        -- The read markers stay, as schemaVersion and lookSplit do, or a reset would show every release since 2.14.0 again.
        g.whatsNewMode          = self.defaults.global.whatsNewMode
        g.whatsNewModeBeforeOff = nil
    end

    local c = self.db.char
    if c then
        c.sectionsCollapsed = {}
        c.zonesCollapsed    = {}
        c.pinned            = {}
        c.folded            = {}
        c.hiddenZones       = {}
        c.pickedZones       = nil
        c.trackedQuests     = nil
        c.delveRun          = nil
        c.todoView          = nil
    end
end

function DB:OnInitialize()
    -- The saved variable global exists only once this addon has written one, so its absence
    -- is what marks a genuinely first run. That is the only safe moment to import EQ's
    -- config: overwriting a profile somebody has already tuned is indistinguishable from
    -- data loss. Must be read BEFORE AceDB:New, which creates the table.
    local freshInstall = (_G.EQObjectiveTrackerDB == nil)
    self.freshInstall = freshInstall

    -- Ships off on Classic by the author's decision. The original reason has since been removed
    -- by the addon owning its own tracked set: there is no five-quest cap any more and auto-track
    -- works there. What remains is that an existing Classic character has never had a tracked set
    -- of their own, so defaulting the filter ON would hide a log nobody had opted into.
    -- Capability gated rather than flavor gated, and written before AceDB:New, which takes this
    -- table by reference.
    if not ns.Has.QuestWatchAPI then
        self.defaults.profile.tracker.showOnlyWatched = false
    end

    local Migrate = ns:GetModule("Migrate")
    if Migrate and Migrate.SplitLook then Migrate:SplitLook(_G.EQObjectiveTrackerDB) end

    self.db = LibStub("AceDB-3.0"):New("EQObjectiveTrackerDB", self.defaults, true)
    ns.db = self.db

    if Migrate and Migrate.Run then Migrate:Run(self.db, freshInstall) end

    -- Latched for the session. Suppressing Blizzard's tracker cannot be undone live, so a change
    -- waits for the reload it asks for.
    local gen = self.db.profile.general
    local Gamepad = ns:GetModule("Gamepad")
    if gen.useBlizzardTracker == true then
        ns._blizzardTrackerWhy = "setting"
    elseif gen.blizzardTrackerOnGamepad == true and Gamepad and Gamepad:SavedOn() then
        ns._blizzardTrackerWhy = "gamepad"
    else
        ns._blizzardTrackerWhy = nil
    end
    ns._blizzardTracker = ns._blizzardTrackerWhy ~= nil
end

function DB:Profile()
    return self.db and self.db.profile
end

function DB:Tracker()
    return self.db and self.db.profile and self.db.profile.tracker
end

function DB:General()
    return self.db and self.db.profile and self.db.profile.general
end

function DB:Char()
    return self.db and self.db.char
end

function DB:Global()
    return self.db and self.db.global
end
