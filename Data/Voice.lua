local _, ns = ...

local Voice = ns:RegisterModule("Voice", {})

local LOGIN_RECHECK = 5
local SETTLE_AFTER = 15

local started = false
local stats = { plays = 0, stops = 0, rows = 0 }
local listeners = {}
local handles = {}
-- Quest id to whether Spoken has its story. Spoken builds tables on every ask, and Feed asks per shown quest per pass.
-- A no is kept only once the packs have loaded, which Spoken does one per frame after login.
local stories = {}
local settled = false

local function forget()
    for k in pairs(stories) do stories[k] = nil end
end

-- Spoken's Public calls only: its other functions may change in any release.
local function spoken()
    local s = Spoken
    if type(s) ~= "table" or type(s.IsCompatible) ~= "function" then return nil end
    local okCall, yes = pcall(s.IsCompatible, s, 1)
    if not (okCall and yes == true) then return nil end
    return s
end

local function call(s, name, ...)
    local okCall, res = pcall(s[name], s, ...)
    if not okCall then
        Voice._raised = tostring(res)
        return nil
    end
    return res
end

local function ask(name, ...)
    local s = spoken()
    if not (s and type(s[name]) == "function") then return nil end
    return call(s, name, ...)
end

-- Spoken's docs say to ask a story again on each of its events, so every event drops what was kept.
local function fire(what)
    forget()
    local handler = geterrorhandler()
    for i = 1, #listeners do
        local fn = listeners[i]
        xpcall(function() fn(what) end, handler)
    end
end

-- A Spoken older than the call shows its buttons, as Spoken reads a place never switched off.
local function readsTrue(name, ...)
    local s = spoken()
    if not s then return false end
    if type(s[name]) ~= "function" then return true end
    return call(s, name, ...) == true
end

-- The UI's hook: "audio" when the queue moved, "switched" when what is shown may have changed.
function Voice:Listen(fn)
    if type(fn) == "function" then listeners[#listeners + 1] = fn end
end

-- place is Spoken's "tracker" (the rows) or "quest-log" (the details window).
function Voice:Shown(place)
    if not started then return false end
    return readsTrue("IsPartOn", "quests") and readsTrue("ShowsPlayButtons", place or "tracker")
end

-- Asked per quest after Shown, which the caller reads once a pass.
function Voice:Has(questID)
    if not started or type(questID) ~= "number" then return false end
    local known = stories[questID]
    if known == nil then
        known = ask("HasStory", "quest", questID) == true
        if known or settled then stories[questID] = known end
    end
    return known
end

function Voice:IsPlaying(questID)
    if not started or type(questID) ~= "number" then return false end
    return ask("IsPlayingStory", "quest", questID) == true
end

-- StopStory answers true for a story speaking or still waiting in Spoken's queue, so a second click cancels either.
function Voice:Toggle(questID)
    if not self:Has(questID) then return end
    if ask("StopStory", "quest", questID) == true then
        stats.stops = stats.stops + 1
    else
        ask("PlayStory", "quest", questID)
        stats.plays = stats.plays + 1
    end
    fire("audio")
end

function Voice:NoteRows(n)
    stats.rows = n or 0
end

function Voice:OnEnable()
    started = true
    local function settle()
        settled = true
        fire("switched")
    end
    local s = spoken()
    if s and type(s.RegisterCallback) == "function" then
        local events = {
            AUDIO_CHANGED = "audio",
            PART_SWITCHED = "switched",
            PLAY_BUTTONS_SWITCHED = "switched",
        }
        for event, what in pairs(events) do
            local okCall, handle = pcall(s.RegisterCallback, s, event, function() fire(what) end)
            if okCall then handles[#handles + 1] = handle end
        end
        -- Not one of Spoken's Public events, though its own tracker button listens to it. SETTLE_AFTER covers a rename.
        local okCall, handle = pcall(s.RegisterCallback, s, "VOICE_PACKS_LOADED", settle)
        if okCall then handles[#handles + 1] = handle end
    end
    -- Spoken's docs name no event for every change to a story's answer, so it is asked again after login.
    if C_Timer and C_Timer.After then
        C_Timer.After(LOGIN_RECHECK, function() fire("switched") end)
        C_Timer.After(SETTLE_AFTER, settle)
    end
    local Events = ns:GetModule("Events")
    if Events then
        for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN" }) do Events:On(event, forget) end
    end
end

function Voice:DebugLine()
    if not started then return "spoken: off" end
    local s = spoken()
    if not s then
        return ("spoken: %s"):format(Spoken == nil and "not loaded" or "not compatible")
    end
    return ("spoken: API %s (%s), quests part %s, tracker buttons %s, quest log buttons %s, %d callbacks, packs %s | voiced rows %d, %d plays, %d stops | last raise %s")
        :format(tostring(s.API_VERSION), tostring(s.ADDON_VERSION),
            readsTrue("IsPartOn", "quests") and "on" or "off",
            readsTrue("ShowsPlayButtons", "tracker") and "on" or "off",
            readsTrue("ShowsPlayButtons", "quest-log") and "on" or "off", #handles, settled and "loaded" or "loading",
            stats.rows, stats.plays, stats.stops, tostring(self._raised or "none"))
end
