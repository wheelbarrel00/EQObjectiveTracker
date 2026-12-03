local _, ns = ...

local LogCount = ns:RegisterModule("LogCount", {})

-- The first answer of Era and TBC's count call counts only the rows a collapsed heading leaves
-- visible, so the walk goes by index until a title comes back nil, to Data/QuestSound.lua's ceiling.
local MAX_LOG_INDEX = 75

-- Set by OnEnable, so /eqot disable LogCount stops the count as well as its events.
local enabled = false
local dirty = true
local count, over, surface = nil, 0, "no walk yet"

-- The game's own second count read 31 where this walk counts 19 quests and 6 Warband quests beside 16
-- hidden bounties, and 36 under a limit of 35 another day (retail, 2026-12-02), so it is not the count
-- the limit applies to. On Forever both read 17. Warband quests and callings are counted apart.
local function walkLog()
    local Q = C_QuestLog
    local n, outside = 0, 0
    for i = 1, (Q.GetNumQuestLogEntries()) do
        local info = Q.GetInfo(i)
        if info and info.questID and not (info.isHeader or info.isHidden or info.isTask or info.isBounty) then
            local id = info.questID
            if (Q.IsAccountQuest and Q.IsAccountQuest(id)) or (Q.IsQuestCalling and Q.IsQuestCalling(id)) then
                outside = outside + 1
            else
                n = n + 1
            end
        end
    end
    return n, outside
end

local function walk()
    if ns.Has.QuestLog then
        surface = "C_QuestLog"
        return walkLog()
    end
    if type(GetQuestLogTitle) ~= "function" then
        surface = "none, no quest log api"
        return nil
    end
    surface = "GetQuestLogTitle"
    local n = 0
    for i = 1, MAX_LOG_INDEX do
        local title, _, _, isHeader = GetQuestLogTitle(i)
        if not title then break end
        if not isHeader then n = n + 1 end
    end
    return n, 0
end

function LogCount:Get()
    if not enabled then return nil end
    local cap = C_QuestLog and C_QuestLog.GetMaxNumQuestsCanAccept and C_QuestLog.GetMaxNumQuestsCanAccept()
    if not cap then return nil end
    if dirty then
        count, over = walk()
        dirty = false
    end
    if not count then return nil end
    return count, cap, over
end

function LogCount:DebugLine()
    local n, cap, outside = self:Get()
    if not n then return ("log count: none (%s)"):format(surface) end
    return ("log count: %d/%d +%d via %s"):format(n, cap, outside, surface)
end

function LogCount:OnEnable()
    enabled = true
    local Events = ns:GetModule("Events")
    local function mark() dirty = true end
    Events:On("QUEST_LOG_UPDATE", mark)
    Events:On("QUEST_ACCEPTED", mark)
    Events:On("QUEST_REMOVED", mark)
end
