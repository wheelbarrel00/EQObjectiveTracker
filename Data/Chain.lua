local _, ns = ...

local Chain = ns:RegisterModule("Chain", {})

local RETRY_MAX   = 5
local RETRY_DELAY = 2

local started = false
-- Quest id to its step, or false for no chain, kept until the quest leaves the log or an answer moves.
local steps, totals = {}, {}
-- Retail misses: how many, and the retry round each was asked in, since quest line data streams in after login.
local misses, missRound = {}, {}
local round, retryQueued = 0, false
local dirtyListeners = {}

function Chain:OnDirty(fn)
    dirtyListeners[#dirtyListeners + 1] = fn
end

local function fireDirty()
    for i = 1, #dirtyListeners do
        local ok, err = pcall(dirtyListeners[i])
        if not ok then geterrorhandler()(err) end
    end
end

local function forget(questID)
    if type(questID) == "number" then
        steps[questID], totals[questID], misses[questID], missRound[questID] = nil, nil, nil, nil
    else
        wipe(steps)
        wipe(totals)
        wipe(misses)
        wipe(missRound)
    end
end

-- Forever's quest lines are empty for its quests, so only a source answers there.
local function gameReads()
    local QL = C_QuestLine
    return not ns.IsForever() and QL ~= nil and QL.GetQuestLineInfo ~= nil and QL.GetQuestLineQuests ~= nil
end

-- No map id: with the quest's own map the call found fewer lines in a measured retail log.
local function gameChain(questID)
    local info = C_QuestLine.GetQuestLineInfo(questID)
    local lineID = type(info) == "table" and info.questLineID
    if not lineID then return nil end
    local list = C_QuestLine.GetQuestLineQuests(lineID)
    if type(list) ~= "table" then return nil end
    for i = 1, #list do
        if list[i] == questID then return i, #list end
    end
    return nil
end

local function retryLater()
    if retryQueued or not (C_Timer and C_Timer.After) then return end
    retryQueued = true
    C_Timer.After(RETRY_DELAY, function()
        retryQueued = false
        round = round + 1
        fireDirty()
    end)
end

-- A source first, then the game's quest line. A miss on retail is asked again in later rounds.
function Chain:For(questID)
    if not started or type(questID) ~= "number" then return nil end
    local kept = steps[questID]
    if kept ~= nil then
        if kept then return kept, totals[questID] end
        return nil
    end
    if misses[questID] and missRound[questID] == round then return nil end
    local API = ns:GetModule("API")
    local step, total
    if API then step, total = API:ChainFor(questID) end
    if not step and gameReads() then
        step, total = gameChain(questID)
        if not step then
            local n = (misses[questID] or 0) + 1
            if n <= RETRY_MAX then
                misses[questID], missRound[questID] = n, round
                retryLater()
                return nil
            end
        end
    end
    misses[questID], missRound[questID] = nil, nil
    steps[questID], totals[questID] = step or false, total
    return step, total
end

-- The API's flush, a frame after a source is added or removed or says its answers moved, and the box's tick.
function Chain:Forget()
    forget()
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    if cfg and cfg.showQuestChain == true then fireDirty() end
end

-- Whether this client counts from the game's quest lines, so the options can say a source is needed elsewhere.
function Chain:FromGame()
    return gameReads()
end

function Chain:OnEnable()
    started = true
    local Events = ns:GetModule("Events")
    if Events then
        Events:On("QUEST_REMOVED", function(_, id) forget(id) end)
        Events:On("QUEST_TURNED_IN", function(_, id) forget(id) end)
    end
end

function Chain:DebugLine()
    if not started then return "chain: off" end
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    local kept, none, waiting = 0, 0, 0
    for _, s in pairs(steps) do
        if s then kept = kept + 1 else none = none + 1 end
    end
    for _ in pairs(misses) do waiting = waiting + 1 end
    local API = ns:GetModule("API")
    local sources = API and API.chainSources and #API.chainSources or 0
    return ("chain: box %s, %d source(s), game %s | %d kept, %d with none, %d waiting (round %d) | last raise %s")
        :format((cfg and cfg.showQuestChain == true) and "on" or "off", sources,
            gameReads() and "read" or "not read", kept, none, waiting, round,
            tostring(API and API.chainSourceError or "none"))
end
