local _, ns = ...

local QR = ns:RegisterModule("QuestRewards", {})

local EQUIP_SLOTS = {
    INVTYPE_HEAD           = { "HEADSLOT" },
    INVTYPE_NECK           = { "NECKSLOT" },
    INVTYPE_SHOULDER       = { "SHOULDERSLOT" },
    INVTYPE_CLOAK          = { "BACKSLOT" },
    INVTYPE_CHEST          = { "CHESTSLOT" },
    INVTYPE_ROBE           = { "CHESTSLOT" },
    INVTYPE_WAIST          = { "WAISTSLOT" },
    INVTYPE_LEGS           = { "LEGSSLOT" },
    INVTYPE_FEET           = { "FEETSLOT" },
    INVTYPE_WRIST          = { "WRISTSLOT" },
    INVTYPE_HAND           = { "HANDSSLOT" },
    INVTYPE_FINGER         = { "FINGER0SLOT", "FINGER1SLOT" },
    INVTYPE_TRINKET        = { "TRINKET0SLOT", "TRINKET1SLOT" },
    INVTYPE_WEAPON         = { "MAINHANDSLOT", "SECONDARYHANDSLOT" },
    INVTYPE_2HWEAPON       = { "MAINHANDSLOT" },
    INVTYPE_WEAPONMAINHAND = { "MAINHANDSLOT" },
    INVTYPE_WEAPONOFFHAND  = { "SECONDARYHANDSLOT" },
    INVTYPE_RANGED         = { "MAINHANDSLOT" },
    INVTYPE_RANGEDRIGHT    = { "MAINHANDSLOT" },
    INVTYPE_SHIELD         = { "SECONDARYHANDSLOT" },
    INVTYPE_HOLDABLE       = { "SECONDARYHANDSLOT" },
}

-- An equipLoc token IS the name of a Blizzard global string, so the client already holds
-- the slot name in the player's own language. That beats a hand-maintained table wrapped
-- in L: it is right in every locale rather than the ones we ship, it matches the wording
-- on the item tooltip being compared against, and it keeps ~20 phrases out of the manifest.
-- It also removes L["Back"] for the cloak slot, which a translator with no context would
-- have rendered as the navigation word - the exact defect this port found in EQ.
local function slotLabel(equipLoc)
    return (equipLoc and _G[equipLoc]) or ""
end

local lines, pool = {}, {}

local function reset()
    for i = #lines, 1, -1 do
        pool[#pool + 1] = lines[i]
        lines[i] = nil
    end
end

local function push(kind)
    local e = tremove(pool) or {}
    e.kind = kind
    e.text, e.done, e.amount                 = nil, nil, nil
    e.name, e.count, e.quality               = nil, nil, nil
    e.ilvl, e.showIlvl, e.slotLabel          = nil, nil, nil
    e.cmpEmpty, e.cmpLowest                  = nil, nil
    e.link, e.slot, e.index                  = nil, nil, nil
    lines[#lines + 1] = e
    return e
end

local _slotID = {}
local function slotID(name)
    local id = _slotID[name]
    if id == nil then
        id = (GetInventorySlotInfo and GetInventorySlotInfo(name)) or false
        _slotID[name] = id
    end
    return id or nil
end

local function equipLocOf(itemID)
    if not itemID then return nil end
    local instant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not instant then return nil end
    return select(4, instant(itemID))
end

local function detailedIlvl(link)
    if not (link and C_Item and C_Item.GetDetailedItemLevelInfo) then return nil end
    return C_Item.GetDetailedItemLevelInfo(link)
end

local function lowestEquipped(equipLoc)
    local slots = EQUIP_SLOTS[equipLoc]
    if not slots then return nil, false end
    local lowest, hasEmpty
    for i = 1, #slots do
        local id = slotID(slots[i])
        if id then
            local link = GetInventoryItemLink and GetInventoryItemLink("player", id)
            if link then
                local il = detailedIlvl(link)
                if il and (not lowest or il < lowest) then lowest = il end
            else
                hasEmpty = true
            end
        end
    end
    return lowest, hasEmpty and true or false
end

local function addItem(questID, kind, index, name, count, quality, itemID, rewardIlvl, link)
    local equipLoc = equipLocOf(itemID)
    if not rewardIlvl then
        -- nil asks the client now. false means no link to use, read by a sweep or not, and a hover must not ask.
        if link == nil then link = GetQuestLogItemLink and GetQuestLogItemLink(kind, index, questID) end
        if link then rewardIlvl = detailedIlvl(link) end
    end

    local e = push("item")
    e.name, e.count, e.quality, e.ilvl = name, count, quality, rewardIlvl
    e.link, e.slot, e.index = link or nil, kind, index
    e.showIlvl = (equipLoc and EQUIP_SLOTS[equipLoc] and rewardIlvl and rewardIlvl > 0) and true or false

    if equipLoc and rewardIlvl and rewardIlvl > 0 and EQUIP_SLOTS[equipLoc] then
        local lowest, hasEmpty = lowestEquipped(equipLoc)
        e.cmpEmpty  = hasEmpty
        e.cmpLowest = (not hasEmpty) and lowest or nil
        e.slotLabel = slotLabel(equipLoc)
    end
end

-- Total by construction, as EQ's Util.QuestTitle(id, true) is: a bonus step's reward quest
-- is a hidden container whose name streams in late, and the tooltip header is drawn once on
-- hover with no re-show, so returning nil leaves a blank line there for the whole hover.
function QR:Title(questID)
    if questID then
        if C_QuestLog and C_QuestLog.GetTitleForQuestID then
            local t = C_QuestLog.GetTitleForQuestID(questID)
            if t and t ~= "" then return t end
        end
        if QuestUtils_GetQuestName then
            local n = QuestUtils_GetQuestName(questID)
            if n and n ~= "" then return n end
        end
        if ns.Has.TaskQuestInfo then
            local t = C_TaskQuest.GetQuestInfoByQuestID(questID)
            if t and t ~= "" then return t end
        end
    end
    return "Quest #" .. tostring(questID)
end

-- A world quest's faction, and whether it no longer rewards: capped or at the top renown, unless it
-- is a Paragon faction. Nil for an ordinary quest. Retail 12 has neither GetQuestFactionID nor
-- C_FactionInfo, and names the faction through the task quest call and C_Reputation (2026-12-02).
function QR:Faction(questID)
    if not questID then return nil end
    local id, capped
    if C_TaskQuest and C_TaskQuest.GetQuestInfoByQuestID then
        local _, fid, cap = C_TaskQuest.GetQuestInfoByQuestID(questID)
        id, capped = fid, cap
    end
    if not id and C_QuestLog and C_QuestLog.GetQuestFactionID then id = C_QuestLog.GetQuestFactionID(questID) end
    if type(id) ~= "number" or id <= 0 then return nil end
    local Rep, Info = C_Reputation, C_FactionInfo
    local data = (Rep and Rep.GetFactionDataByID and Rep.GetFactionDataByID(id))
        or (Info and Info.GetFactionDataByID and Info.GetFactionDataByID(id))
    local name = data and data.name
    if type(name) ~= "string" or name == "" then return nil end
    local Major = C_MajorFactions
    local spent = capped == true or (Major and Major.HasMaximumRenown and Major.HasMaximumRenown(id) == true) or false
    if spent and Rep and Rep.IsFactionParagon and Rep.IsFactionParagon(id) == true then spent = false end
    return name, spent
end

-- The gray line EQ puts under a world quest's title in the reward tooltip.
function QR:FactionName(questID)
    return (self:Faction(questID))
end

-- Measured on Era 1.15.9: GetQuestLogRewardXP ignores its argument and answers for the SELECTED
-- entry, so XP is read with the selection moved and put back, never from a hover. The questID is
-- still passed because TBC is unmeasured. Split on the flavor flag, since retail has it too.
local xpBySelection = not ns.Has.QuestLog

-- A quest pays less once the player outlevels it, so every stored figure belongs to one level.
local xpCache, xpLevel = {}, nil

-- A refused read stores nothing, so without a wait it would move the selection again on every
-- pass. The wait is chosen, not measured.
local XP_RETRY_S = 30
local xpRefusedAt = {}
local xpStats = { sweeps = 0, reads = 0, refused = 0, unrestored = 0 }

-- Era's choice rewards and item links answer for the selection too (measured 2026-10-20), so the
-- sweep reads them while the selection sits on the quest. A read missing an item's name or link is
-- kept and asked again after the same wait.
local itemCache, itemRetryAt = {}, {}

-- The quest log's own text: the short paragraph (what to do, who to go back to) and the story, kept for the
-- session. Era and TBC answer for the selected quest, so the sweep reads them there. Retail and Forever
-- read the quest at a log index (measured on Forever), so nothing is selected.
local textSummary, textStory = {}, {}
local textStats = { reads = 0, refused = 0 }

-- Tested for a secret before the compare, since a secret value raises when compared.
local function usableText(s)
    local secret = _G.issecretvalue
    return type(s) == "string" and not (secret and secret(s)) and s ~= ""
end

-- A nil index reads the selected quest. Answers whether either part was kept.
local function readText(id, index)
    local okText, story, summary
    if index then
        okText, story, summary = pcall(GetQuestLogQuestText, index)
    else
        okText, story, summary = pcall(GetQuestLogQuestText)
    end
    local kept = false
    if okText then
        if usableText(summary) then textSummary[id], kept = summary, true end
        if usableText(story) then textStory[id], kept = story, true end
    end
    if kept then textStats.reads = textStats.reads + 1 else textStats.refused = textStats.refused + 1 end
    return kept
end

local function textWanted()
    local DB = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    return cfg ~= nil and cfg.showQuestText == true
end

local function readItems(id)
    local held, complete = { links = {}, choices = {} }, true
    local okN, n = pcall(GetNumQuestLogRewards, id)
    for i = 1, (okN and tonumber(n) or 0) do
        local okL, link = pcall(GetQuestLogItemLink, "reward", i, id)
        held.links[i] = okL and link or false
        if not held.links[i] then complete = false end
    end
    local okC, c = pcall(GetNumQuestLogChoices, id)
    for i = 1, (okC and tonumber(c) or 0) do
        local okI, name, _, count, quality, _, itemID = pcall(GetQuestLogChoiceInfo, i, id)
        if okI and name and name ~= "" then
            local okL, link = pcall(GetQuestLogItemLink, "choice", i, id)
            held.choices[#held.choices + 1] = { name = name, count = count, quality = quality,
                                                itemID = itemID, link = okL and link or false }
            if not (okL and link) then complete = false end
        else
            complete = false
        end
    end
    return held, complete
end

-- The confirm checks where the selection landed, and this that the row there still holds the quest.
local function rowHolds(index, id)
    if type(GetQuestLogTitle) ~= "function" then return true end
    local ok, _, _, _, _, _, _, _, rowID = pcall(GetQuestLogTitle, index)
    return not ok or rowID == id
end

local function waiting(questID, clock)
    local at = xpRefusedAt[questID]
    return at ~= nil and clock - at < XP_RETRY_S
end

local function needsRead(questID, clock)
    if waiting(questID, clock) then return false end
    if xpCache[questID] == nil then return true end
    local at = itemRetryAt[questID]
    return at ~= nil and clock - at >= XP_RETRY_S
end

-- No figure at the cap, as Blizzard's XP alerts show none. Retail and Forever ask GameRulesUtil, Era and TBC
-- a global of the same name.
function QR:AtLevelCap()
    local rules = _G.GameRulesUtil
    local atCap = (rules and rules.IsPlayerAtEffectiveMaxLevel) or _G.IsPlayerAtEffectiveMaxLevel
    local okCap, capped = pcall(atCap)
    return okCap and capped == true
end

-- The figure a title shows on Classic. Read from the store only, and only while it belongs to this level.
function QR:StoredXP(questID)
    if xpLevel ~= UnitLevel("player") or self:AtLevelCap() then return nil end
    return xpCache[questID]
end

function QR:NeedsXP(questID)
    if not xpBySelection then return false end
    if xpLevel ~= UnitLevel("player") then return true end
    return needsRead(questID, GetTime())
end

-- Read to n, never #, because the caller reuses both arrays.
function QR:CollectXP(indices, ids, n)
    if not (xpBySelection and n > 0) then return end
    if type(GetQuestLogRewardXP) ~= "function" or type(SelectQuestLogEntry) ~= "function" then
        return
    end
    local okBefore, before = pcall(GetQuestLogSelection)
    if not (okBefore and type(before) == "number") then return end

    local level = UnitLevel("player")
    if xpLevel ~= level then
        wipe(xpCache)
        wipe(xpRefusedAt)
        xpLevel = level
    end

    xpStats.sweeps = xpStats.sweeps + 1
    local clock = GetTime()
    local moved = false
    for k = 1, n do
        local index, id = indices[k], ids[k]
        if needsRead(id, clock) then
            moved = true
            pcall(SelectQuestLogEntry, index)
            -- Confirmed rather than assumed, because a figure read while the selection sat
            -- elsewhere belongs to another quest.
            local okSel, sel = pcall(GetQuestLogSelection)
            local okXP, xp
            if okSel and sel == index and rowHolds(index, id) then okXP, xp = pcall(GetQuestLogRewardXP, id) end
            if okXP and type(xp) == "number" then
                xpCache[id] = xp
                local items, complete = readItems(id)
                -- A read with no text is asked again only while a player wants it shown.
                if not readText(id) and textWanted() then complete = false end
                itemCache[id] = items
                itemRetryAt[id] = (not complete) and clock or nil
                xpRefusedAt[id] = nil
                xpStats.reads = xpStats.reads + 1
            else
                xpRefusedAt[id] = clock
                xpStats.refused = xpStats.refused + 1
            end
        end
    end

    if moved then
        pcall(SelectQuestLogEntry, before)
        local okAfter, after = pcall(GetQuestLogSelection)
        if not (okAfter and after == before) then xpStats.unrestored = xpStats.unrestored + 1 end
    end
end

-- 0 wherever the game cannot draw the party's progress (Era and TBC have no GetQuestPartyProgress),
-- so those clients never draw the heading.
function QR:PartyOnQuest(questID)
    if not (type(IsInGroup) == "function" and type(GetNumSubgroupMembers) == "function"
            and C_QuestLog and C_QuestLog.IsUnitOnQuest
            and C_TooltipInfo and C_TooltipInfo.GetQuestPartyProgress and IsInGroup()) then
        return 0
    end
    local n = 0
    for i = 1, GetNumSubgroupMembers() or 0 do
        if C_QuestLog.IsUnitOnQuest("party" .. i, questID) then n = n + 1 end
    end
    return n
end

-- In a group, a quest log quest the game will not let you share. Retail and Forever only: Era and TBC ask through
-- the log's selection, which a hover never moves.
function QR:CannotShare(questID)
    local log = C_QuestLog
    if not (ns.Has.QuestLog and log.IsPushableQuest and log.GetLogIndexForQuestID
            and type(IsInGroup) == "function" and IsInGroup()) then
        return false
    end
    local index = log.GetLogIndexForQuestID(questID)
    local info = index and log.GetInfo(index)
    if not info or info.isTask or info.isHidden then return false end
    return not log.IsPushableQuest(questID)
end

-- Retail and Forever read a quest with nothing stored on the hover, by log index. Era and TBC answer from
-- the sweep's store alone, since their call reads the selection.
function QR:QuestText(questID)
    if not xpBySelection and textWanted() and textSummary[questID] == nil and textStory[questID] == nil then
        local log = C_QuestLog
        local index = log and log.GetLogIndexForQuestID and log.GetLogIndexForQuestID(questID)
        local info = index and log.GetInfo and log.GetInfo(index)
        -- A world quest or bonus objective sits in the log as a task, and a hidden log quest is never a quest row.
        if index and not (info and (info.isTask or info.isHidden)) then readText(questID, index) end
    end
    return textSummary[questID], textStory[questID]
end

local function logIndex(questID)
    local log = C_QuestLog
    return log and log.GetLogIndexForQuestID and type(questID) == "number" and log.GetLogIndexForQuestID(questID) or nil
end

function QR:InLog(questID)
    return logIndex(questID) ~= nil
end

-- The Quest Details window's text, read by log index whatever the tooltip's box says and kept nowhere.
function QR:DetailsText(questID)
    if xpBySelection then return nil, nil end
    local index = logIndex(questID)
    if not index then return nil, nil end
    local okText, story, summary = pcall(GetQuestLogQuestText, index)
    if not okText then return nil, nil end
    return usableText(summary) and summary or nil, usableText(story) and story or nil
end

-- For a reward the window hovers: the link Lines kept, else the client's answer now.
function QR:ItemLink(questID, line)
    if type(line) ~= "table" then return nil end
    if line.link then return line.link end
    if xpBySelection or not (line.slot and line.index and GetQuestLogItemLink) then return nil end
    local okLink, link = pcall(GetQuestLogItemLink, line.slot, line.index, questID)
    return okLink and link or nil
end

function QR:TextLine()
    local held = 0
    for _ in pairs(textStory) do held = held + 1 end
    for id in pairs(textSummary) do
        if textStory[id] == nil then held = held + 1 end
    end
    return ("quest text: %s | %d held, %d read, %d refused"):format(textWanted() and "on" or "off", held,
        textStats.reads, textStats.refused)
end

function QR:DebugLine()
    if not xpBySelection then return nil end
    local figures, refusals = 0, 0
    for _ in pairs(xpCache) do figures = figures + 1 end
    for _ in pairs(xpRefusedAt) do refusals = refusals + 1 end
    return ("reward xp: read by selection | %d figures held at level %s, player %s, %d refusals held | %d sweep(s), %d read, %d refused, %d not restored"):format(
        figures, tostring(xpLevel), tostring(UnitLevel("player")), refusals,
        xpStats.sweeps, xpStats.reads, xpStats.refused, xpStats.unrestored)
end

-- Structured rather than pre-formatted: the color and the indent are the renderer's, which
-- is what keeps every escape sequence out of this layer. Valid until the next call.
function QR:Lines(questID)
    reset()
    if not questID then return lines end

    if C_QuestLog and C_QuestLog.GetQuestObjectives then
        local objs = C_QuestLog.GetQuestObjectives(questID)
        for i = 1, (objs and #objs or 0) do
            local o = objs[i]
            if o and o.text and o.text ~= "" then
                local e = push("objective")
                e.text = o.text
                e.done = o.finished and true or false
            end
        end
    end

    -- Only while the data is missing: the details window reads Lines on every quest log update.
    if C_TaskQuest and C_TaskQuest.RequestPreloadRewardData
       and not (HaveQuestRewardData and HaveQuestRewardData(questID)) then
        C_TaskQuest.RequestPreloadRewardData(questID)
    end

    local money = GetQuestLogRewardMoney and GetQuestLogRewardMoney(questID) or 0
    if money and money > 0 then
        push("money").amount = money
    end

    local xp
    if xpBySelection then
        if xpLevel == UnitLevel("player") then xp = xpCache[questID] end
    else
        xp = GetQuestLogRewardXP and GetQuestLogRewardXP(questID) or 0
    end
    if xp and xp > 0 then
        push("xp").amount = xp
    end

    local held = xpBySelection and itemCache[questID] or nil
    local numItems = GetNumQuestLogRewards and GetNumQuestLogRewards(questID) or 0
    for i = 1, numItems do
        local name, _, count, quality, _, itemID, ilvl = GetQuestLogRewardInfo(i, questID)
        if name then
            local link
            if xpBySelection then link = held and held.links[i] or false end
            addItem(questID, "reward", i, name, count, quality, itemID, ilvl, link)
        end
    end

    if xpBySelection then
        local choices = held and held.choices
        if choices and #choices > 0 then
            push("choices")
            for i = 1, #choices do
                local c = choices[i]
                addItem(questID, "choice", i, c.name, c.count, c.quality, c.itemID, nil, c.link)
            end
        end
    else
        local numChoices = GetNumQuestLogChoices and GetNumQuestLogChoices(questID) or 0
        if numChoices and numChoices > 0 then
            push("choices")
            for i = 1, numChoices do
                local name, _, count, quality, _, itemID = GetQuestLogChoiceInfo(i, questID)
                if name then addItem(questID, "choice", i, name, count, quality, itemID, nil) end
            end
        end
    end

    local currencies = C_QuestLog and C_QuestLog.GetQuestRewardCurrencies
                       and C_QuestLog.GetQuestRewardCurrencies(questID)
    for i = 1, (currencies and #currencies or 0) do
        local c = currencies[i]
        if c and c.name then
            local e = push("currency")
            e.name  = c.name
            e.count = c.totalRewardAmount
        end
    end

    return lines
end
