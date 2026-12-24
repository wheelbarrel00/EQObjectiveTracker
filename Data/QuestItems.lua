local _, ns = ...

local QuestItems = ns:RegisterModule("QuestItems", {})

-- The layering seam for the secure quest-item buttons, the same shape as
-- Scenarios:GetBanner. UI/ItemButtons.lua owns the frame and calls no quest API of its
-- own, and this file touches no frame.

-- Ceiling for the Classic quest log walk, matching the provider. GetNumQuestLogEntries counts
-- only the visible rows there, so it drops to the header count when the player collapses one.
local MAX_LOG_INDEX = 75

-- Whichever resolver this client has. The Classic global answers 0 rather than nil for a quest
-- that is not in the log.
local function logIndex(questID)
    if not (questID and ns.Has.QuestSpecialItem) then return nil end
    local i
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        i = C_QuestLog.GetLogIndexForQuestID(questID)
    else
        i = GetQuestLogIndexByID(questID)
    end
    if not i or i == 0 then return nil end
    return i
end

function QuestItems:Available()
    return ns.Has.QuestSpecialItem
end

function QuestItems:Get(questID)
    local idx = logIndex(questID)
    if not idx then return nil end
    local link, icon, charges = GetQuestLogSpecialItemInfo(idx)
    if not (link and icon) then return nil end
    return link, icon, charges, idx
end

-- Classic has no IsComplete. Its flag is the title call's sixth value: 1 finished, -1 failed.
local function flagged(done)
    return (done and done ~= 0 and done ~= -1) and true or false
end

local function finished(questID, idx)
    if ns.Has.QuestIsComplete then return C_QuestLog.IsComplete(questID) == true end
    if type(GetQuestLogTitle) ~= "function" then return false end
    local _, _, _, _, _, done = GetQuestLogTitle(idx)
    return flagged(done)
end

-- Blizzard's rule: a finished quest drops its item unless the fourth value keeps it.
local function keepsItem(idx)
    local _, _, _, keep = GetQuestLogSpecialItemInfo(idx)
    return keep
end

-- The item's link while the quest needs it, else nil. Notes nothing, so asking cannot end Has's hold.
function QuestItems:Needed(questID)
    local link, _, _, idx = self:Get(questID)
    if link and (not finished(questID, idx) or keepsItem(idx)) then return link end
    return nil
end

local showing, held = {}, false

-- Whether the quest gets an item button. One that finishes in a fight keeps it until the fight ends, since the
-- button cannot be hidden before then and the title would run under it.
function QuestItems:Has(questID)
    local shows = self:Needed(questID) ~= nil
    if not shows and showing[questID] and InCombatLockdown() and self:Get(questID) then
        shows, held = true, true
    end
    showing[questID] = shows or nil
    return shows
end

-- True once after a fight that held a finished quest's item, so the provider reads its quests again.
function QuestItems:Release()
    local was = held
    held = false
    return was
end

-- Diagnostic for /eqot status. Counts every quest in the log that has a usable item,
-- whatever the tracker is currently showing, so a zero tells "no quest has one" apart from
-- "the one that does is filtered out". The loop index IS the log index the API wants. The second answer
-- counts the finished ones that no longer need theirs.
function QuestItems:CountInLog()
    if not ns.Has.QuestSpecialItem then return 0, 0 end
    local n, done = 0, 0
    local function count(i, isDone)
        local link, icon = GetQuestLogSpecialItemInfo(i)
        if not (link and icon) then return end
        n = n + 1
        if isDone and not keepsItem(i) then done = done + 1 end
    end
    if ns.Has.QuestLog then
        for i = 1, C_QuestLog.GetNumQuestLogEntries() do
            local info = C_QuestLog.GetInfo(i)
            -- World quests are skipped: they render in their own region, which gets no buttons,
            -- so counting them would read as a filter problem rather than correct behavior.
            if info and not info.isHeader and not info.isHidden
               and not (C_QuestLog.IsWorldQuest and C_QuestLog.IsWorldQuest(info.questID)) then
                count(i, finished(info.questID, i))
            end
        end
    elseif type(GetQuestLogTitle) == "function" then
        for i = 1, MAX_LOG_INDEX do
            local title, _, _, isHeader, _, isComplete = GetQuestLogTitle(i)
            if not title then break end
            if not isHeader then count(i, flagged(isComplete)) end
        end
    end
    return n, done
end

function QuestItems:Cooldown(questID)
    local idx = logIndex(questID)
    if not (idx and GetQuestLogSpecialItemCooldown) then return nil end
    return GetQuestLogSpecialItemCooldown(idx)
end

-- IsQuestLogSpecialItemInRange answers 0 out of range, 1 in range, and nil for an item
-- with no range concept at all. The nil case must not read as out of range or every
-- non-targeted quest item paints red.
function QuestItems:InRange(questID)
    local idx = logIndex(questID)
    if not (idx and IsQuestLogSpecialItemInRange) then return nil end
    local r = IsQuestLogSpecialItemInRange(idx)
    if r == nil then return nil end
    return r ~= 0
end
