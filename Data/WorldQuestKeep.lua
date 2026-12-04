local _, ns = ...

local WorldQuestKeep = ns:RegisterModule("WorldQuestKeep", {})

local MANUAL    = (Enum and Enum.QuestWatchType and Enum.QuestWatchType.Manual) or 1
local DEBOUNCE  = 0.5
local _issecret = _G.issecretvalue

-- On Midnight, entering a world quest's area adds no watch, and a map pin's click adds an Automatic one
-- that following another quest drops (measured 2026-11-29), so a started quest left both trackers on
-- the way out. A Manual watch keeps it until the game drops it or the player untracks it.
local baseline, marked, waiting = {}, {}, {}
local trackedCount = 0
local started = false

local function boxOn()
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    return cfg ~= nil and cfg.keepStartedWorldQuests == true
end

local function isWorldQuest(id)
    if C_QuestLog.IsWorldQuest and C_QuestLog.IsWorldQuest(id) then return true end
    if QuestUtils_IsQuestWorldQuest and QuestUtils_IsQuestWorldQuest(id) then return true end
    return false
end

local function inArea(id)
    local good, here = pcall(GetTaskInfo, id)
    if not good or (_issecret and _issecret(here)) then return false end
    return here and true or false
end

-- Every objective counts, since progress can land on any of them, and finishing one with no count is
-- progress too. Nil while the game has not answered in full, so a late answer never reads as a rise, and
-- always nil for a quest with no objectives, which is never kept.
local function score(id)
    local objs = C_QuestLog.GetQuestObjectives(id)
    if type(objs) ~= "table" or #objs == 0 then return nil end
    local n, bar = 0, false
    for _, o in ipairs(objs) do
        n = n + (tonumber(o.numFulfilled) or 0)
        if o.finished then n = n + 1 end
        if o.type == "progressbar" then bar = true end
    end
    if bar then
        local pct = ns:GetModule("QuestProgress"):PercentQuiet(id)
        if type(pct) ~= "number" then return nil end
        n = n + pct
    end
    return n
end

local function add(id, hadWatch)
    waiting[id] = nil
    local watch = C_QuestLog.GetQuestWatchType(id)
    -- A watch gone since the rise was queued was untracked in the fight, and that untrack stands.
    if hadWatch and watch == nil then
        marked[id] = true
        return
    end
    if not boxOn() or watch == MANUAL then return end
    if not (C_TaskQuest and C_TaskQuest.IsActive and C_TaskQuest.IsActive(id)) then return end
    -- Over an Automatic watch this promotes it.
    C_QuestLog.AddWorldQuestWatch(id, MANUAL)
    -- Marked only once the watch reads Manual, so an add the game refuses is retried on the next rise.
    if C_QuestLog.GetQuestWatchType(id) == MANUAL then
        marked[id] = true
        trackedCount = trackedCount + 1
    end
end

function WorldQuestKeep:Scan()
    if not boxOn() then
        wipe(baseline)
        return
    end
    local good, tasks = pcall(GetTasksTable)
    if not good or type(tasks) ~= "table" then return end
    for i = 1, #tasks do
        local id = tasks[i]
        if id and isWorldQuest(id) and inArea(id) then
            -- Only a Manual watch settles a quest, so an untrack of one sticks. An Automatic watch settles
            -- nothing, since the game drops it once another quest is followed.
            local watch = C_QuestLog.GetQuestWatchType(id)
            if watch == MANUAL then marked[id] = true end
            local now, before = score(id), baseline[id]
            -- The first reading only sets the baseline, so a reload in the area tracks nothing.
            if now ~= nil then
                baseline[id] = now
                if before and now > before and not marked[id] then
                    waiting[id] = true
                    local hadWatch = watch ~= nil
                    ns:GetModule("Events"):RunWhenOutOfCombat("eqot.wqkeep." .. id, function() add(id, hadWatch) end)
                end
            end
        end
    end
end

function WorldQuestKeep:DebugLine()
    if not started then
        return ("keep started world quests: not running, box %s"):format(boxOn() and "on" or "off")
    end
    if not boxOn() then return "keep started world quests: off" end
    local n = 0
    for _ in pairs(waiting) do n = n + 1 end
    return ("keep started world quests: on, tracked %d this session, waiting %d for combat"):format(trackedCount, n)
end

local function scan() WorldQuestKeep:Scan() end

function WorldQuestKeep:OnEnable()
    local Has = ns.Has
    -- WoW Forever has no world quests, and its options build no box to turn this off.
    if not (Has.WorldQuests and Has.TasksTable and Has.TaskInfo and Has.WorldQuestWatchAdd
            and Has.QuestWatchType and Has.QuestObjectives) or ns.ContentLacks("worldquests") then
        return
    end
    started = true
    local Events = ns:GetModule("Events")
    Events:On("QUEST_LOG_UPDATE", function() Events:Debounce("eqot.wqkeep", DEBOUNCE, scan) end)
end
