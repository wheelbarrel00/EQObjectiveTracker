local _, ns = ...

local Entry    = ns:GetModule("Entry")
local Registry = ns:GetModule("Registry")
local L        = ns.L

-- Midnight can hand back "secret values" that still report an ordinary type and then error the
-- moment tainted code matches them
local _issecret = _G.issecretvalue

local STATE, LINE, ICON = Entry.STATE, Entry.LINE, Entry.ICON

local WorldQuests = {
    id       = "worldquests",
    groups   = { "worldquests", "bonusobjectives" },
    -- Ahead of the quests provider on purpose. A world quest you are standing inside is
    -- also in the quest log, so both providers emit it - and in EQ a world quest always
    -- belongs to its own section, never to Quests. Claiming first is what guarantees
    -- that, regardless of the quest section's filter settings.
    priority = 5,
    idSpace  = "quest",
    tags     = { "worldquest", "bonus" },
    filterCategories = true,
}

local FALLBACK_ATLAS = "Worldquest-icon"
local MAP_DEPTH      = 5

local store = Entry.NewStore({
    groupID   = "worldquests",
    icon      = { kind = ICON.WORLDQUEST },
    tags      = {},
    isTracked = true,
})

local candidates, seen, watched = {}, {}, {}
-- Marked for every id a map list carries, INCLUDING one that push has already seen, because
-- this answers "is it still out there" rather than "who found it first".
local onMap = {}
local sourceStats = { watched = 0, autozone = 0, inzone = 0, questlog = 0, supertrack = 0,
                      tasktable = 0, wq = 0, bonus = 0, logOwned = 0 }
local currentSource
-- Values only, formatted on demand in DebugLine. GetEntries runs on the render path, so
-- building the strings here would allocate on every repaint for a line nobody has asked for.
local rawZoneList, autoListOn = 0, false
-- Whether any map list came back this pass at all. A cold client answers nil for every map,
-- which is not the same answer as a map that legitimately carries nothing.
local mapListRead = false
-- The map the zone list was actually read from, which is not the map underfoot whenever
-- the zone-list walk below climbed out of a sub-area. On the one line a "my world quests are wrong"
-- report is read from, that difference is the whole answer.
local zoneListMap, zoneListClimbed = nil, false
local detailN = 0
local detailID, detailKind, detailMins, detailNamed = {}, {}, {}, {}
local detailLive = {}

local superTracked = 0

local function push(qid)
    if qid and not seen[qid] then
        seen[qid] = true
        candidates[#candidates + 1] = qid
        if currentSource then sourceStats[currentSource] = sourceStats[currentSource] + 1 end
    end
end

local detailBuf = {}

function WorldQuests:DebugLine()
    local m = ns.Has.Map and C_Map.GetBestMapForUnit("player")
    -- Named rather than counted: a watched quest kept because nothing could answer for it
    -- reads /blind below, and this says which of the two reasons applied.
    local liveness = (not mapListRead) and "blind, no map list read"
                     or (IsInInstance and (IsInInstance())) and "blind, in an instance"
                     or "readable"
    for i = 1, detailN do
        detailBuf[i] = ("%d:%s%s%s%s"):format(detailID[i], detailKind[i],
            detailMins[i] and ("/" .. detailMins[i] .. "m") or "",
            detailLive[i] or "",
            detailNamed[i] and "" or "/noname")
    end
    return ("sources: watched %d, zone-list %d, in-zone %d, quest log %d, tasks %d, super-track %d   map %s\n      kinds: %d real world quests, %d task/bonus, %d normal log quests (left to Quests)\n      autoList %s, list map %s%s, raw map list %d, liveness %s, api IsWorldQuest=%s IsQuestWorldQuest=%s time=%s tasks=%s\n      candidates: %s")
        :format(sourceStats.watched, sourceStats.autozone, sourceStats.inzone,
                sourceStats.questlog, sourceStats.tasktable, sourceStats.supertrack, tostring(m),
                sourceStats.wq, sourceStats.bonus, sourceStats.logOwned,
                tostring(autoListOn), tostring(zoneListMap),
                zoneListClimbed and " (climbed)" or "", rawZoneList, liveness,
                tostring(C_QuestLog.IsWorldQuest ~= nil),
                tostring(QuestUtils_IsQuestWorldQuest ~= nil),
                tostring(ns.Has.WorldQuestTime and true or false),
                tostring(ns.Has.TasksTable and ns.Has.TaskInfo or false),
                detailN > 0 and table.concat(detailBuf, "  ", 1, detailN) or "none")
end

-- Blizzard's own tracker always draws what the player is super-tracking, and an arrow on
-- screen is the player asking for exactly that. The other four sources can only find a world
-- quest that is watched, on a map underfoot, or in the log, so one super-tracked from the map
-- and then flown away from was the shape none of them could see.
local function addSuperTracked()
    superTracked = 0
    if not ns.Has.SuperTrack then return end
    local qid = C_SuperTrack.GetSuperTrackedQuestID()
    -- Nothing super-tracked answers 0, and 0 is truthy in Lua. A super-tracked quest that is
    -- not a world quest is dropped by the kind test in the walk below, exactly as an ordinary
    -- log quest already is, so this cannot take one away from the Quests provider.
    if qid and qid > 0 then
        superTracked = qid
        push(qid)
    end
end

local function addWatched()
    wipe(watched)
    if not ns.Has.WorldQuests then return end
    for i = 1, (C_QuestLog.GetNumWorldQuestWatches() or 0) do
        local qid = C_QuestLog.GetQuestIDForWorldQuestWatchIndex(i)
        if qid then
            watched[qid] = true
            push(qid)
        end
    end
end

-- C_TaskQuest.GetQuestsForPlayerByMapID was renamed to GetQuestsOnMap - try the new
-- name first, since the old one is gone on current retail.
-- Both walks read through here, so the readable flag is set here and a third one cannot forget.
local function taskQuestsForMap(mapID)
    if not (C_TaskQuest and mapID) then return nil end
    local list
    if C_TaskQuest.GetQuestsOnMap then
        list = C_TaskQuest.GetQuestsOnMap(mapID)
    elseif C_TaskQuest.GetQuestsForPlayerByMapID then
        list = C_TaskQuest.GetQuestsForPlayerByMapID(mapID)
    end
    if list then mapListRead = true end
    return list
end

-- The bound both walks below need, and it is the one Quests:currentZoneSet already uses.
-- A continent answers with every in-progress task quest on it, so the climb stops at the
-- first Zone and refuses a parent above zone level. Midnight DOES nest zones - measured
-- 2026-09-05: 2393 Silvermoon City (Zone) inside 2395 Eversong Woods (Zone) inside 2537
-- Quel'Thalas (Continent) - and climbing through one was tried and REVERTED: it did not fix
-- the late-listing world quest it was written for, and it would start listing the enclosing
-- zone's quests while the player stands in a city inside it. Returns nil when there is
-- nowhere to go.
local function zoneParent(mapID)
    if not (C_Map.GetMapInfo and mapID and mapID > 0) then return nil end
    local ZONE = Enum and Enum.UIMapType and Enum.UIMapType.Zone
    local info = C_Map.GetMapInfo(mapID)
    if not info or info.mapType == ZONE then return nil end
    -- The top of a hierarchy answers parentMapID 0, and 0 is truthy in Lua.
    local parent = info.parentMapID
    if not parent or parent <= 0 then return nil end
    local pinfo = C_Map.GetMapInfo(parent)
    if ZONE and pinfo and pinfo.mapType and pinfo.mapType < ZONE then return nil end
    return parent
end

-- Walks the current map and its parents: a world quest you are standing inside is often
-- registered on a parent map rather than the one you are on. Bounded by hop count alone this
-- reached a continent within two hops on a Midnight zone, and a continent's list is every
-- in-progress task quest on it, which is how quests from a zone the player had left kept
-- refilling this section. zoneParent bounds it by map TYPE, which is the half that was missing.
local function addInZoneTaskQuests()
    if not ns.Has.Map then return end
    local m = C_Map.GetBestMapForUnit("player")
    for _ = 1, MAP_DEPTH do
        if not m or m <= 0 then break end
        local list = taskQuestsForMap(m)
        for i = 1, (list and #list or 0) do
            local q = list[i]
            local qid = q and (q.questId or q.questID)
            if qid then
                onMap[qid] = true
                if q.inProgress then push(qid) end
            end
        end
        m = zoneParent(m)
    end
end

local function addQuestLogTaskQuests()
    if not ns.Has.QuestLog then return end
    for i = 1, (C_QuestLog.GetNumQuestLogEntries() or 0) do
        local info = C_QuestLog.GetInfo(i)
        if info and info.questID and not info.isHeader and not info.isHidden then
            if info.isTask or info.isBounty
               or (QuestUtils_IsQuestWorldQuest and QuestUtils_IsQuestWorldQuest(info.questID)) then
                push(info.questID)
            end
        end
    end
end

local function isWorldQuest(qid)
    if C_QuestLog.IsWorldQuest and C_QuestLog.IsWorldQuest(qid) then return true end
    if QuestUtils_IsQuestWorldQuest and QuestUtils_IsQuestWorldQuest(qid) then return true end
    return false
end

-- The only source that can see a BONUS OBJECTIVE: 95580 is in the quest log only as a HIDDEN
-- entry, so addQuestLogTaskQuests's not info.isHidden gate excludes it and no map list carries
-- it. World quests are skipped, as Blizzard skips them here, which also keeps this from listing
-- them for a player who has autoListZoneWorldQuests switched off.
local function addTaskTableQuests()
    if not (ns.Has.TasksTable and ns.Has.TaskInfo) then return end
    local ok, tasks = pcall(GetTasksTable)
    if not ok or type(tasks) ~= "table" then return end
    for i = 1, #tasks do
        local qid = tasks[i]
        if qid and not isWorldQuest(qid) then
            -- Blizzard's own gate. GetTaskInfo answers nil for every field until the player is
            -- inside the area, which is what separates a live bonus objective from one merely
            -- registered nearby. The truth test is guarded rather than only the call, for the
            -- reason taskIsActive records.
            local infoOK, isInArea, _, numObjectives = pcall(GetTaskInfo, qid)
            local secret = _issecret and (_issecret(isInArea) or _issecret(numObjectives))
            if infoOK and not secret and numObjectives and isInArea then push(qid) end
        end
    end
end

-- Lists every world quest on the map you are standing in, watched or not. No inProgress
-- gate, which is what makes unstarted ones appear.
--
-- The climb runs ONLY when the map underfoot answers an EMPTY list, so a map that already
-- lists something is never second-guessed. A sub-area - a cave, a building, an island's own
-- map - answers empty while the zone's world quests sit one level up, which is what left
-- this section blank while the player stood inside a quest area. zoneParent is what keeps it
-- from reaching a continent.
--
-- An unreadable answer climbs as well as an empty one. This list is added to, never filtered
-- against, so there is no fail-open contract to hold here the way Quests:IsCurrentZone has
-- one - trying the parent can only find more, and finding nothing costs the same either way.
local function addZoneWorldQuests()
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    -- Cleared before every early return, not just on the path that fills it. Left to go stale
    -- it reports a PREVIOUS pass's map on the one line a "my world quests are wrong" report is
    -- read from, which is the same trap Quests:currentZoneSet records for its zone suffix.
    zoneListMap, zoneListClimbed = nil, false
    autoListOn = (cfg and cfg.autoListZoneWorldQuests) and true or false
    if not autoListOn then return end
    if not ns.Has.Map then return end
    local m = C_Map.GetBestMapForUnit("player")
    if not m or m <= 0 then return end
    zoneListMap = m

    local list = taskQuestsForMap(m)
    for _ = 1, MAP_DEPTH do
        if list and #list > 0 then break end
        local parent = zoneParent(zoneListMap)
        if not parent then break end
        zoneListMap, zoneListClimbed = parent, true
        list = taskQuestsForMap(parent)
    end

    rawZoneList = list and #list or 0
    for i = 1, (list and #list or 0) do
        local q   = list[i]
        local qid = q and (q.questId or q.questID)
        if qid then
            onMap[qid] = true
            if isWorldQuest(qid) then push(qid) end
        end
    end
end

-- A normal, visible quest log entry belongs to the Quests section. Task and bonus
-- entries do not, even though they are in the log, and neither do world quests.
local function ownedByQuestLog(qid)
    if not C_QuestLog.GetLogIndexForQuestID then return false end
    local idx = C_QuestLog.GetLogIndexForQuestID(qid)
    if not idx then return false end
    local info = C_QuestLog.GetInfo(idx)
    if not info or info.isHidden then return false end
    return not (info.isTask or info.isBounty)
end

local function minutesLeft(questID)
    if not ns.Has.WorldQuestTime then return nil end
    return C_TaskQuest.GetQuestTimeLeftMinutes(questID)
end

-- A liveness question, not a claim. Claims must never be taken against the quest log, because
-- it answers non-nil for hidden task quests - which is exactly what makes it right here.
local function inQuestLog(questID)
    return (C_QuestLog.GetLogIndexForQuestID
            and C_QuestLog.GetLogIndexForQuestID(questID)) and true or false
end

-- All three signals below can fall silent for reasons that have nothing to do with the quest.
-- Measured 2026-08-21 inside The Ring of Glory: a watched lair quest lost all three at once and
-- the row vanished while the default tracker kept it. Whether that is the map lists answering
-- for the instance rather than the world is NOT measured, so this refuses to judge liveness
-- instead of guessing, the same nil-means-cannot-tell contract Quests:IsCurrentZone uses. A map
-- that could not be read at all is refused on the same grounds.
local function cannotTellLiveness()
    if not mapListRead then return true end
    return IsInInstance and (IsInInstance()) or false
end

-- The client's own answer, where every other signal only ever says a quest is timed, in the
-- log, or on a map near the player. Measured 2026-09-03 standing in Voidstorm: the watched
-- lair quest 97128 reported IsActive true with GetQuestZoneID 2512, The Coiled Isle - a live
-- world quest in ANOTHER zone, so it had no timer here, was not in the log and was on no map
-- list. All three said dead.
local function taskIsActive(questID)
    if not ns.Has.TaskQuestActive then return false end
    local ok, active = pcall(C_TaskQuest.IsActive, questID)
    -- The truth test is guarded, not just the call. A Midnight secret value raises when it is
    -- matched, and it would raise HERE rather than inside the pcall - taking stillLive and
    -- GetEntries with it, and Data/Feed.lua calls GetEntries bare, so that is the whole render.
    if not ok or (_issecret and _issecret(active)) then return false end
    return active and true or false
end

-- Liveness for a WATCHED candidate, and it takes five signals rather than one. A quest still
-- on a map list or still in the quest log is live whatever its timer says. Measured on
-- 2026-08-21: quest 97128, a watched lair world quest, reported no minutes at all - not zero,
-- ABSENT - so a minutes-only test read it as an expired ghost and the row vanished while the
-- default tracker still showed it. Not every world quest expires. Measured again inside The
-- Ring of Glory, where the same quest lost the other two signals as well.
--
-- Strictly more permissive than the minutes test it replaces, so nothing that shows today can
-- stop showing. A genuine ghost, judged from a map the client could answer for, still fails.
local function stillLive(questID, mins)
    if mins and mins > 0 then return true end
    if onMap[questID] or inQuestLog(questID) then return true end
    -- Asked before the refusal below, because it is an ANSWER where that is a shrug.
    if taskIsActive(questID) then return true end
    return cannotTellLiveness()
end

-- Both quest providers feed the shared group cache, so this keeps anything EITHER of them
-- still has. Pruning against this provider's entries alone would evict every quest-log answer,
-- the quests provider would re-ask it a second later, and the eye would never settle.
local function groupCacheKeep(qid)
    return store:Get(qid) ~= nil or inQuestLog(qid)
end

local function title(questID)
    if ns.Has.TaskQuestInfo then
        local t = C_TaskQuest.GetQuestInfoByQuestID(questID)
        if t and t ~= "" then return t end
    end
    if C_QuestLog.GetTitleForQuestID then
        local t = C_QuestLog.GetTitleForQuestID(questID)
        if t and t ~= "" then return t end
    end
    return nil
end

local atlasCache = {}

-- The icon is the quest TYPE, not its reward: a pet battle, a profession, a pvp marker.
-- Only a resolved atlas is memoized - tag info streams in late, and caching the fallback
-- would freeze every row on the generic marker for the session.
local function typeAtlas(questID)
    local cached = atlasCache[questID]
    if cached then return cached end
    if not (QuestUtil and QuestUtil.GetWorldQuestAtlasInfo and ns.Has.QuestTagInfo) then
        return FALLBACK_ATLAS
    end
    local tagInfo = C_QuestLog.GetQuestTagInfo(questID)
    if not tagInfo then return FALLBACK_ATLAS end
    local atlas = QuestUtil.GetWorldQuestAtlasInfo(questID, tagInfo, false)
    if not atlas then return FALLBACK_ATLAS end
    atlasCache[questID] = atlas
    return atlas
end

-- The cache and the deferred resolve moved to Data/QuestGroups.lua when the quests provider
-- needed the same answer. The reasons not to call it from a render pass live there.
local function canCreateGroup(questID)
    return ns:GetModule("QuestGroups"):CanCreate(questID)
end

local function fillLines(e, questID, complete)
    Entry.BeginLines(e)
    local objs = ns.Has.QuestObjectives and C_QuestLog.GetQuestObjectives(questID) or nil
    for i = 1, (objs and #objs or 0) do
        local o  = objs[i]
        local ln = Entry.PushLine(e)
        ln.text      = o.text or ""
        ln.completed = o.finished and true or false
        ln.current   = o.numFulfilled
        ln.required  = o.numRequired
        -- A progressbar objective whose denominator is already 100 reports a percentage,
        -- which is what WEIGHTED means. Otherwise the real fill is in NEITHER number and
        -- has to be asked for: quest 92149 reads 0 of 1 while Blizzard draws a filling bar
        -- beside it, and the bar gate refuses a 0/1 for the good reason that it is a yes
        -- or no. Anything neither source can answer for stays the count it always was.
        if o.type == "progressbar" then
            ln.kind = (o.numRequired == 100) and LINE.WEIGHTED or LINE.PROGRESSBAR
            if ln.kind ~= LINE.WEIGHTED then
                -- Carried BESIDE current and required rather than overwriting them. The
                -- bars-off path renders those two as `cur/req`, so rewriting them turned
                -- `0/1 Camp destroyed` into `0/100 Camp destroyed` for anyone with bars
                -- switched off - and a byte-identical off switch is the property that
                -- makes it a real one.
                ln.percent = ns:GetModule("QuestProgress"):Percent(questID)
            end
        end
    end
    if (objs and #objs or 0) == 0 and complete then
        local ln = Entry.PushLine(e)
        ln.text, ln.completed = L["Ready to turn in"], true
    end
    Entry.EndLines(e)
end

function WorldQuests:IsAvailable()
    return (ns.Has.WorldQuests or ns.Has.TaskQuests) and ns.Has.QuestObjectives
end

function WorldQuests:GetEntries()
    local DB = ns:GetModule("DB")
    local cfgNow = DB and DB:Tracker()
    local QR = (cfgNow and cfgNow.showWorldQuestFaction == true) and ns:GetModule("QuestRewards") or nil
    wipe(candidates)
    wipe(seen)
    wipe(onMap)
    sourceStats.watched, sourceStats.inzone, sourceStats.questlog = 0, 0, 0
    sourceStats.autozone, sourceStats.supertrack, sourceStats.tasktable = 0, 0, 0
    sourceStats.wq, sourceStats.bonus, sourceStats.logOwned = 0, 0, 0
    rawZoneList = 0
    mapListRead = false
    detailN = 0
    -- Super-track runs LAST, deliberately. push credits the FIRST source to find an id, so
    -- running it earlier billed every other source's quests to it and the count could not tell
    -- "only super-track found this" from "everything found it". Last, `super-track N` means the
    -- rows that exist for no other reason, which is the whole point of the source. It changes
    -- no behavior: push dedupes on `seen`, and superTracked is set wherever this runs.
    currentSource = "watched";  addWatched()
    currentSource = "autozone"; addZoneWorldQuests()
    currentSource = "inzone";   addInZoneTaskQuests()
    currentSource = "questlog"; addQuestLogTaskQuests()
    -- Ahead of super-track for the same reason super-track runs last: push credits the FIRST
    -- source to find an id, so `tasks N` means the bonus objectives nothing else could see.
    currentSource = "tasktable"; addTaskTableQuests()
    currentSource = "supertrack"; addSuperTracked()
    currentSource = nil

    store:Begin()
    local superID = superTracked

    for i = 1, #candidates do
        local qid  = candidates[i]
        local name = title(qid)
        local mins = minutesLeft(qid)
        local wq       = isWorldQuest(qid)
        -- The map API returns in-progress task-flavored content, which on some maps
        -- includes ordinary quests. Those belong to the quest section, so leave them
        -- there rather than dragging them under a World Quests header.
        local logOwned = (not wq) and ownedByQuestLog(qid) or false

        if wq then
            sourceStats.wq = sourceStats.wq + 1
        elseif logOwned then
            sourceStats.logOwned = sourceStats.logOwned + 1
        else
            sourceStats.bonus = sourceStats.bonus + 1
        end

        if detailN < 10 then
            detailN = detailN + 1
            detailID[detailN]    = qid
            detailKind[detailN]  = wq and "wq" or (logOwned and "log" or "bonus")
            detailMins[detailN]  = mins
            -- Which signal vouched for the candidate, which a bare count could never say.
            -- The map, log and active signals in stillLive's own order. The timer it asks
            -- FIRST is not here at all: it prints as the minutes beside the id.
            -- /active is gated on watched because liveness is only ever JUDGED for a watched
            -- candidate - asking otherwise labels a row nothing judged, and pays an API call
            -- per render to do it.
            -- The marker set has to match the JUDGED set below, or a candidate that was
            -- dropped prints with no verdict at all and the reader cannot tell it from one
            -- that was never judged. Widened with the expiry test when super-track became a
            -- source.
            local judged = watched[qid] or superID == qid
            detailLive[detailN]  = onMap[qid] and "/map"
                                   or inQuestLog(qid) and "/log"
                                   or (judged and taskIsActive(qid)) and "/active"
                                   or (judged and not (mins and mins > 0))
                                      and (cannotTellLiveness() and "/blind" or "/ghost")
                                   or nil
            detailNamed[detailN] = name and true or false
        end

        -- A watched entry nothing vouches for any more is an expired ghost. Liveness cannot
        -- come from IsWorldQuest: that stays true forever once a quest has been one. The
        -- super-tracked one is judged the same way, or the row it now lists would outlive the
        -- quest.
        local expired = (watched[qid] or superID == qid) and not stillLive(qid, mins)

        if name and not expired and not logOwned then
            local complete = ns.Has.QuestIsComplete and C_QuestLog.IsComplete(qid) or false
            local e = store:Acquire(qid)
            e.title     = name
            e.state     = complete and STATE.COMPLETE or STATE.ACTIVE
            e.expiresAt = (mins and mins > 0) and (time() + mins * 60) or nil

            wipe(e.tags)
            if wq then e.tags.worldquest = true else e.tags.bonus = true end
            -- A bonus objective is not a world quest and Blizzard draws it under a header of
            -- its own, so it gets a section of its own here too. Same shape as Quests, which
            -- splits campaign off the same way: one provider, two groups, chosen per entry.
            -- Both have to be DECLARED above or Entry:Validate refuses the entry in debug.
            e.groupID = wq and "worldquests" or "bonusobjectives"
            -- Written on both branches: a pooled entry keeps the store default from whatever
            -- it drew last, and Blizzard gives a bonus objective no icon at all.
            e.icon.kind  = wq and ICON.WORLDQUEST or ICON.NONE

            e.icon.atlas = typeAtlas(qid)
            e.canGroup   = canCreateGroup(qid)
            e.isFocused  = (superID == qid)
            -- Read only while the box is on, and assigned on every fill, since entries are pooled.
            e.faction, e.factionSpent = nil, nil
            if QR and wq then e.faction, e.factionSpent = QR:Faction(qid) end

            fillLines(e, qid, complete)
        end
    end

    local out = store:Finish()

    -- Turn-in and removal miss the way most world quests actually end, which is expiring,
    -- and auto-list-zone memoizes every quest flown past whether or not it is ever accepted.
    -- Pruning against the live set also keeps the recycled-ID hazard the drop handler
    -- describes from surviving the expiry path. Both caches need it for the same reason.
    for qid in pairs(atlasCache) do
        if not store:Get(qid) then atlasCache[qid] = nil end
    end
    ns:GetModule("QuestGroups"):PruneExcept(groupCacheKeep)

    return out
end

function WorldQuests:OnEntryClick(entry, button)
    if button == "RightButton" then
        if ns.Has.WorldQuestWatchAPI then C_QuestLog.RemoveWorldQuestWatch(entry.id) end
        return
    end
    if ns.Has.SuperTrack then
        local DB  = ns:GetModule("DB")
        local cfg = DB and DB:Tracker()
        local again = C_SuperTrack.GetSuperTrackedQuestID ~= nil and C_SuperTrack.GetSuperTrackedQuestID() == entry.id
        if cfg and cfg.clickToUnfocus == true and again then
            C_SuperTrack.SetSuperTrackedQuestID(0)
        else
            C_SuperTrack.SetSuperTrackedQuestID(entry.id)
            -- Unchanged, so Focus would announce nothing: the resend brings back an arrow TomTom took
            -- down on arrival.
            if again then ns:GetModule("Focus"):Resend() end
        end
        if self._notifyDirty then self._notifyDirty() end
    end
end

function WorldQuests:OnEntryGroupFinder(entry)
    ns:GetModule("QuestGroups"):Find(entry.id)
end

local menuOut = {}

-- Shorter than the quest menu because a world quest has no log entry to pin, pop out or
-- abandon - which is exactly the set EQ offers on its own world quest rows.
function WorldQuests:GetEntryMenu(entry)
    local id = entry.id
    -- A bonus objective has no world quest watch, so it is offered neither verb: Track would
    -- dispatch AddWorldQuestWatch at a quest that API does not take, and the row would go on
    -- saying Track however often it was pressed. Asked so an unset groupID keeps today's answer.
    local isWQ = entry.groupID ~= "bonusobjectives"
    local tracked = isWQ and ns.Has.WorldQuests and C_QuestLog.GetQuestWatchType
                    and C_QuestLog.GetQuestWatchType(id) ~= nil

    for i = #menuOut, 1, -1 do menuOut[i] = nil end
    menuOut[#menuOut + 1] = { kind = "title", text = entry.title, order = 0 }
    if isWQ then
        menuOut[#menuOut + 1] = { id = tracked and "untrack" or "track", order = 10 }
    end
    menuOut[#menuOut + 1] = { id = "supertrack", order = 20 }
    if entry.canGroup then menuOut[#menuOut + 1] = { id = "findgroup", order = 25 } end
    menuOut[#menuOut + 1] = { id = "wowhead",    order = 30 }
    return menuOut
end

function WorldQuests:OnEntryMenuSelect(entryID, itemID)
    if itemID == "track" then
        -- Manual: only a manual watch is mirrored into the saved list, so an automatic one
        -- would not survive a reload.
        if ns.Has.WorldQuestWatchAdd then
            -- Literal 1 from Data/WatchPersist.lua: a nil type IS the automatic watch refused above.
            local manual = (Enum and Enum.QuestWatchType and Enum.QuestWatchType.Manual) or 1
            C_QuestLog.AddWorldQuestWatch(entryID, manual)
        end
    elseif itemID == "untrack" then
        if ns.Has.WorldQuestWatchAPI then C_QuestLog.RemoveWorldQuestWatch(entryID) end
    elseif itemID == "supertrack" then
        if ns.Has.SuperTrack then C_SuperTrack.SetSuperTrackedQuestID(entryID) end
    elseif itemID == "findgroup" then
        self:OnEntryGroupFinder({ id = entryID })
    end
    if self._notifyDirty then self._notifyDirty() end
end

-- Answers "why is that world quest not on my tracker" in one reading rather than a round trip
-- per hypothesis. Candidacy is read out of the walk's own `seen` set rather than re-derived, so
-- it cannot disagree with the walk the way a reimplementation would, and every candidate gets a
-- line whether or not a map list carries it. Undocumented, like zoneprobe and widgetprobe.
function WorldQuests:ProbeLines()
    local out = {}
    local function add(fmt, ...)
        out[#out + 1] = select("#", ...) > 0 and fmt:format(...) or fmt
    end

    if not ns.Has.Map then
        add("wqprobe: this client has no map API")
        return out
    end

    -- Rebuilt first so everything below describes THIS moment, and the result is READ: a walk
    -- that raised leaves the previous build's entries in the store, and reporting off those
    -- looks exactly like a healthy reading.
    local okBuild, buildErr = pcall(function() return self:GetEntries() end)
    if not okBuild then
        add("wqprobe: THE REBUILD RAISED, so every verdict below is the PREVIOUS build's: %s",
            tostring(buildErr))
    end

    local cfg = ns:GetModule("DB"):Tracker() or {}
    local flt = cfg.filters or {}
    local hid = cfg.sectionsHidden or {}
    -- showOnlyWatched is deliberately not printed: this provider never writes entry.isTracked,
    -- so the store default of true means that filter can never reject one of these rows. The
    -- three below can, and none of them was reported before.
    add("wqprobe: autoList=%s showWorld=%s showBonus=%s hidden=wq:%s bonus:%s superTracked=%s",
        tostring(autoListOn), tostring(flt.showWorld ~= false),
        tostring(flt.showBonus ~= false), tostring(hid.worldquests == true),
        tostring(hid.bonusobjectives == true),
        tostring(superTracked ~= 0 and superTracked or nil))

    -- Verdicts in the order the walk actually decides, so the FIRST one printed is the cause.
    -- `seen` is the walk's own candidate set, and `store:Get` is what it emitted.
    local function verdict(qid, nm, own, mins)
        if store:Get(qid) then
            return "EMITTED (a category toggle or a hidden section can still keep it off screen)"
        elseif not seen[qid] then return "not a candidate: no source pushed it"
        elseif own then           return "left to the Quests section: a normal log entry"
        elseif not nm then        return "dropped: no title yet"
        elseif not stillLive(qid, mins) then return "dropped: judged expired"
        end
        return "not listed, and no gate here explains it"
    end

    local function report(prefix, qid, ip)
        local okLine, line = pcall(function()
            local nm   = title(qid)
            local wq   = isWorldQuest(qid)
            local own  = (not wq) and ownedByQuestLog(qid) or false
            local mins = minutesLeft(qid)
            return ("%s%s %s | inProgress=%s wq=%s logOwned=%s mins=%s active=%s | %s"):format(
                prefix, tostring(qid), nm or "(no title)", tostring(ip), tostring(wq),
                tostring(own), tostring(mins), tostring(taskIsActive(qid)),
                verdict(qid, nm, own, mins))
        end)
        add(okLine and line or ("%s%s READING THIS QUEST RAISED: %s")
            :format(prefix, tostring(qid), tostring(line)))
    end

    local printed = {}
    local m = C_Map.GetBestMapForUnit("player")
    for _ = 1, MAP_DEPTH do
        if not m or m <= 0 then break end
        local minfo = C_Map.GetMapInfo and C_Map.GetMapInfo(m)
        local list  = taskQuestsForMap(m)
        add("map %s %s (mapType %s): %s entries",
            tostring(m), minfo and minfo.name or "?",
            minfo and tostring(minfo.mapType) or "?",
            list and tostring(#list) or "UNREADABLE")

        for i = 1, (list and #list or 0) do
            local q   = list[i]
            local qid = q and (q.questId or q.questID)
            if qid and not printed[qid] then
                printed[qid] = true
                report("  ", qid, q.inProgress and true or false)
            end
        end
        m = zoneParent(m)
    end

    -- Every tasks-table entry, pushed or not. A bonus objective is on no map list and is in
    -- the quest log only as a hidden entry, so without this the probe prints nothing for one. inArea and objectives
    -- are printed because they are the gate: nil means the player is outside the area.
    -- Gated on BOTH globals, as the source is, or a client carrying only one prints every entry
    -- as though the gate had rejected it.
    if not (ns.Has.TasksTable and ns.Has.TaskInfo) then
        add("tasks table: this client is missing %s",
            not ns.Has.TasksTable and "GetTasksTable" or "GetTaskInfo")
    else
        local okT, tasks = pcall(GetTasksTable)
        add("tasks table: %s entries", (okT and type(tasks) == "table")
            and tostring(#tasks) or "UNREADABLE")
        for i = 1, ((okT and type(tasks) == "table") and #tasks or 0) do
            local qid = tasks[i]
            -- A hole in the table would otherwise reach the client APIs below as a nil id.
            if qid then
                local okLine, line = pcall(function()
                    local infoOK, isInArea, _, numObjectives = pcall(GetTaskInfo, qid)
                    return ("  %s %s | wq=%s inArea=%s objectives=%s | %s"):format(
                        tostring(qid), tostring(title(qid) or "(no title)"),
                        tostring(isWorldQuest(qid)),
                        tostring(infoOK and isInArea), tostring(infoOK and numObjectives),
                        store:Get(qid) and "EMITTED"
                            or (seen[qid] and "a candidate, not emitted") or "not pushed")
                end)
                add(okLine and line
                    or ("  %s READING THIS TASK RAISED: %s"):format(tostring(qid), tostring(line)))
                -- Deliberately NOT marked printed. The candidates block below is what carries
                -- verdict(), and a bonus objective dropped before emit is exactly the candidate
                -- somebody needs the reason for.
            end
        end
    end

    -- The candidates no map list carries: watched, super-tracked, or found in the quest log. A
    -- probe that walked the map lists alone printed nothing at all for these, which is the one
    -- shape the super-track source was added for.
    local off = 0
    for i = 1, #candidates do
        local qid = candidates[i]
        if not printed[qid] then
            if off == 0 then add("candidates on no map list:") end
            off = off + 1
            printed[qid] = true
            report("  ", qid, "n/a")
        end
    end
    if off == 0 then add("candidates on no map list: none") end

    add("counts: %s", self:DebugLine())
    return out
end

function WorldQuests:Enable(notifyDirty)
    local Events = ns:GetModule("Events")

    -- Quest IDs get recycled, so drop the atlas or the next quest under that ID
    -- inherits this one's icon
    local function drop(_, questID)
        if questID then
            atlasCache[questID] = nil
            ns:GetModule("QuestGroups"):Forget(questID)
        end
        notifyDirty()
    end

    -- The resolve lands a second after the render that asked for it, so without this the eye
    -- never reaches the screen until some unrelated quest event happens by.
    ns:GetModule("QuestGroups"):OnResolved(notifyDirty)

    Events:On("QUEST_TURNED_IN",           drop)
    Events:On("QUEST_REMOVED",             drop)
    Events:On("QUEST_WATCH_LIST_CHANGED",  notifyDirty)
    Events:On("QUEST_LOG_UPDATE",          notifyDirty)
    Events:On("SUPER_TRACKING_CHANGED",    notifyDirty)
    Events:On("TASK_PROGRESS_UPDATE",      notifyDirty)
    -- A world quest becomes in-progress when the player walks into its area, and nothing here
    -- noticed until 2026-09-05: the row waited for QUEST_LOG_UPDATE to come round, 18 to 30
    -- seconds later. /eqot wqprobe read LISTED off the entry store while the tracker was empty,
    -- so the entry existed and only the repaint was missing.
    -- Debounced on its own key because this fires freely while traveling and GetEntries here
    -- rebuilds unconditionally, roughly 90 KB a time. Two seconds rather than one: at one the
    -- row landed about two seconds AHEAD of Blizzard's own tracker, which is margin this does
    -- not need, and the wider window halves the churn.
    Events:On("QUEST_POI_UPDATE", function()
        Events:Debounce("eqot.wqPoi", 2.0, notifyDirty)
    end)
    Events:On("QUEST_ACCEPTED",            notifyDirty)
    Events:On("ZONE_CHANGED_NEW_AREA",     notifyDirty)
    Events:On("PLAYER_ENTERING_WORLD",     notifyDirty)
    -- Re-read once a fight ends. Combat is where the tracker is most often hidden by a
    -- visibility rule and where renders are skipped, so the map lists are most likely stale
    -- exactly then.
    Events:On("PLAYER_REGEN_ENABLED",      notifyDirty)
end

Registry:Register(WorldQuests)
