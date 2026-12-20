local addonName, ns = ...

_G.EQObjectiveTracker = ns
ns.NAME    = addonName
ns.VERSION = "2.40.0"

ns.modules     = {}
ns.moduleOrder = {}

function ns:RegisterModule(name, tbl)
    if self.modules[name] then
        error(("EQOT: module %q already registered"):format(name))
    end
    tbl = tbl or {}
    self.modules[name] = tbl
    self.moduleOrder[#self.moduleOrder + 1] = name
    return tbl
end

function ns:GetModule(name)
    return self.modules[name]
end

function ns:Print(...)
    print("|cffEBB706EQObjectiveTracker|r:", ...)
end

-- The client offers no way to open a browser, so a link is handed over as selectable text.
function ns:ShowURL(url)
    local D = self:GetModule("Dialog")
    if not (D and url) then return end
    local L = self.L
    D:Show({
        title            = "EQ Objective Tracker",
        -- Escaped em dash, not a literal: this file stays ASCII, and the port tool compares
        -- decoded bytes, so this still matches EQ's key and inherits its three translations.
        text             = L["Copy the link below (it's pre-selected \226\128\148 just press Ctrl+C):"],
        button1          = L["Close"],
        hasEditBox       = true,
        editBoxText      = url,
        highlightEditBox = true,
        -- So a stray key cannot change the link before it is copied.
        readOnly         = true,
        closeOnCopy      = true,
    })
end

-- One community server across every addon by this author. EQ titles this dialog with its
-- own name, so the faithful mirror is this addon's own name - and a standalone user who has
-- never installed EQ must not be shown another addon's branding.
ns.DISCORD_URL = "https://discord.gg/vm8K2WfQUE"

function ns:ShowDiscord()
    local D = self:GetModule("Dialog")
    if not D then return end
    local L = self.L
    D:Show({
        title            = "EQ Objective Tracker",
        text             = L["Join the community for help, feedback, and updates.\nCopy the invite below (it's pre-selected \226\128\148 just press Ctrl+C):"],
        button1          = L["Close"],
        hasEditBox       = true,
        editBoxText      = self.DISCORD_URL,
        highlightEditBox = true,
        readOnly         = true,
        closeOnCopy      = true,
    })
end

-- Modules whose OnEnable is skipped this session, for bisecting a fault to one subsystem.
-- Driven by /eqot disable and persisted per account, so a reload keeps the choice. Core
-- plumbing is never skippable - dropping DB or Events breaks the addon rather than the test.
local NEVER_SKIP = {
    Entry = true, Registry = true, Feed = true, DB = true, Events = true,
    Media = true, Migrate = true, Commands = true, Tracker = true,
}

-- Off while Blizzard's own tracker is in use: each one would double it, fight it for its watch
-- list, draw only inside the tracker window, or hide another addon's tracker. What stays is what
-- does not clash - Focus for Everything Quests' arrow, the quest sounds and their cache, the zone
-- bar, the flight map, the options window, What's New, AutoTrack, which keeps Classic's own set
-- current for the way back, Fold, which forgets the folds of quests that left the log, Filter, which
-- only notes the quests that left it, LogCount, which only marks its count stale, and the Gamepad UI's
-- questions and quest item key, which work with Blizzard's tracker. WorldQuestKeep goes too, since the
-- options never build its box then and a saved tick would keep adding watches nobody can turn off. Pulse
-- draws on EQOT's tracker only, GamepadNav walks it, and QuestDetails, Voice and Chain serve its rows.
-- Tracker is in NEVER_SKIP and stands down in its own OnEnable.
local STAND_DOWN = {
    Blizzard = true, QuestLogChecks = true, QuestieCoexist = true, EllesmereCoexist = true,
    ScenarioBonus = true, ScenarioBonusHUD = true, ScenarioSpells = true,
    Widgets = true, WidgetBlock = true, Visibility = true,
    SuperTrackPersist = true, WatchPersist = true,
    WorldQuestKeep = true, Pulse = true,
    Minimize = true, GamepadNav = true,
    QuestDetails = true, Voice = true, Chain = true,
}

-- Latched by DB:OnInitialize, so it reads false until then and never changes mid-session.
function ns:UsesBlizzardTracker()
    return self._blizzardTracker == true
end

function ns:IsStandingDown(name)
    return self:UsesBlizzardTracker() and STAND_DOWN[name] == true
end

-- Read straight off the saved variable rather than through DB, so it answers correctly
-- before AceDB has initialized and from inside a module's own load-time code.
function ns:SafeMode()
    local db = _G.EQObjectiveTrackerDB
    return (db and db.global and db.global.safeMode) and true or false
end

-- An explicit enable outranks safe mode. Without that the bisection tool could turn
-- everything off and then never bring one subsystem back to test it, while reporting that it
-- had - which is the whole workflow the tool exists for.
function ns:IsModuleDisabled(name)
    if NEVER_SKIP[name] then return false end
    -- Ahead of the explicit enable, which a past bisection can leave set: a suppression
    -- enabled over Blizzard's tracker would leave the player with no tracker at all.
    if self:IsStandingDown(name) then return true end
    local db = _G.EQObjectiveTrackerDB
    local g  = db and db.global
    if g and g.enabledModules and g.enabledModules[name] then return false end
    if self:SafeMode() then return true end
    return (g and g.disabledModules and g.disabledModules[name]) and true or false
end

-- Providers are a separate axis: Registry itself must stay enabled or Feed has nothing to
-- iterate, but each provider can be marked unavailable so it registers no events and makes
-- no game API calls at all.
function ns:IsProviderDisabled(id)
    if self:UsesBlizzardTracker() then return true end
    local db = _G.EQObjectiveTrackerDB
    local g  = db and db.global
    if g and g.enabledProviders and g.enabledProviders[id] then return false end
    if self:SafeMode() then return true end
    return (g and g.disabledProviders and g.disabledProviders[id]) and true or false
end

function ns:SkippableModules()
    local out = {}
    for _, name in ipairs(self.moduleOrder) do
        if not NEVER_SKIP[name] and self.modules[name].OnEnable then
            out[#out + 1] = name
        end
    end
    return out
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
    for _, name in ipairs(ns.moduleOrder) do
        local m = ns.modules[name]
        if m.OnInitialize then xpcall(m.OnInitialize, geterrorhandler(), m) end
    end
    ns.skipped = {}
    for _, name in ipairs(ns.moduleOrder) do
        local m = ns.modules[name]
        if m.OnEnable then
            -- Not listed as skipped: that line is the bisection warning, and a player who chose
            -- Blizzard's tracker would otherwise read it at every login.
            if ns:IsStandingDown(name) then
                ns.stoodDown = (ns.stoodDown or 0) + 1
            elseif ns:IsModuleDisabled(name) then
                ns.skipped[#ns.skipped + 1] = name
            else
                xpcall(m.OnEnable, geterrorhandler(), m)
            end
        end
    end
    if #ns.skipped > 0 then
        ns:Print("|cffff5555disabled this session:|r " .. table.concat(ns.skipped, ", "))
    end
end)
