local _, ns = ...

local Sort = ns:RegisterModule("Sort", {})

-- Every comparator reads only normalized Entry fields, so a new provider is sortable
-- the moment it exists - no comparator ever learns about a content type.
local function byTitle(a, b)
    local ta, tb = a.title or "", b.title or ""
    if ta ~= tb then return ta < tb end
    return tostring(a.id) < tostring(b.id)
end

local function byZone(a, b)
    local za, zb = a.zone or "~", b.zone or "~"
    if za ~= zb then return za < zb end
    return byTitle(a, b)
end

local function byStatus(a, b)
    local ca = (a.state == "complete")
    local cb = (b.state == "complete")
    if ca ~= cb then return ca end
    return byTitle(a, b)
end

-- The average share done of the lines, a line with no count (an achievement criterion) done or not.
-- Finished is whole and failed sorts below every live entry.
local function progressOf(e)
    if e.state == "complete" then return 1 end
    if e.state == "failed" then return -1 end
    local lines = e.lines
    local sum, n = 0, 0
    for i = 1, lines and #lines or 0 do
        local ln = lines[i]
        local share = 0
        if ln.completed then
            share = 1
        elseif ln.percent then
            share = ln.percent / 100
        elseif ln.kind == "weighted" then
            share = (ln.current or 0) / 100
        elseif ln.required and ln.required > 0 then
            share = (ln.current or 0) / ln.required
        end
        sum, n = sum + math.max(0, math.min(1, share)), n + 1
    end
    if n == 0 then return 0 end
    return sum / n
end

local function byProgress(a, b)
    local pa, pb = progressOf(a), progressOf(b)
    if pa ~= pb then return pa > pb end
    return byTitle(a, b)
end

-- Ranked on the tags rather than on entry.frequency, which the two flavors number
-- differently: Classic's flat quest log calls daily 2 and weekly 3 where retail's enum
-- calls them 1 and 2, so a raw descending compare agreed only by accident and retail's
-- fourth member sorted above everything. Only the quest providers tag any of these, so
-- every other group ranks 0 and drops through to byTitle.
local function typeRank(e)
    local t = e.tags
    if not t then return 0 end
    if t.weekly    then return 3 end
    if t.scheduled then return 2 end
    if t.daily     then return 1 end
    return 0
end

local function byType(a, b)
    local ra, rb = typeRank(a), typeRank(b)
    if ra ~= rb then return ra > rb end
    return byTitle(a, b)
end

local function byLevel(a, b)
    local la, lb = a.level or 0, b.level or 0
    if la ~= lb then return la < lb end
    return byTitle(a, b)
end

local function byRecent(a, b)
    local fa, fb = a.addedAt or 0, b.addedAt or 0
    if fa ~= fb then return fa > fb end
    return byTitle(a, b)
end

local INF = math.huge
local distances

-- Pushed by Distance:Sync, which Feed:Build calls just before For, and kept between its re-reads.
-- ManualOrder's is read fresh per build instead, so Feed passes that one as an argument.
function Sort:SetDistances(map)
    distances = map
end

local function byDistance(a, b)
    local da = (distances and distances[a.id]) or INF
    local db = (distances and distances[b.id]) or INF
    if da ~= db then return da < db end
    local za, zb = a.zone or "~", b.zone or "~"
    if za ~= zb then return za < zb end
    return byTitle(a, b)
end

local UNRANKED = 99999
local activeOrder

local function byManual(a, b)
    local ra = (activeOrder and activeOrder[a.id]) or UNRANKED
    local rb = (activeOrder and activeOrder[b.id]) or UNRANKED
    if ra ~= rb then return ra < rb end
    -- Only quest rows are draggable, so every entry in the other groups shares the
    -- unranked fallback. Without this fall-through table.sort sees them all as equal and
    -- leaves their order unspecified, which reshuffles those sections on every repaint.
    return byTitle(a, b)
end

local MODES = {
    zone     = byZone,
    title    = byTitle,
    status   = byStatus,
    progress = byProgress,
    type     = byType,
    level    = byLevel,
    recent   = byRecent,
    manual   = byManual,
    distance = byDistance,
}

-- The same orders with only the main key turned around. Entries the main key cannot tell apart
-- keep the normal order, so same-level quests still read A to Z, and a quest with no known distance
-- stays last either way. Zone has none: with zone headers on a reverse changes nothing, since they
-- order their own zones, and with them off it only flipped the log's headings, so it was left out.
-- Manual is the player's own.
local REVERSED = {
    title = function(a, b)
        local ta, tb = a.title or "", b.title or ""
        if ta ~= tb then return ta > tb end
        return tostring(a.id) < tostring(b.id)
    end,
    status = function(a, b)
        local ca = (a.state == "complete")
        local cb = (b.state == "complete")
        if ca ~= cb then return cb end
        return byTitle(a, b)
    end,
    type = function(a, b)
        local ra, rb = typeRank(a), typeRank(b)
        if ra ~= rb then return ra < rb end
        return byTitle(a, b)
    end,
    progress = function(a, b)
        local pa, pb = progressOf(a), progressOf(b)
        if pa ~= pb then return pa < pb end
        return byTitle(a, b)
    end,
    level = function(a, b)
        local la, lb = a.level or 0, b.level or 0
        if la ~= lb then return la > lb end
        return byTitle(a, b)
    end,
    recent = function(a, b)
        local fa, fb = a.addedAt or 0, b.addedAt or 0
        if fa ~= fb then return fa < fb end
        return byTitle(a, b)
    end,
    distance = function(a, b)
        local da = (distances and distances[a.id]) or INF
        local db = (distances and distances[b.id]) or INF
        if da ~= db then
            if da == INF or db == INF then return db == INF end
            return da > db
        end
        local za, zb = a.zone or "~", b.zone or "~"
        if za ~= zb then return za < zb end
        return byTitle(a, b)
    end,
}

local baseCmp, finishedLast, firstMarked

-- One closure for the session, since the Feed builds an order every pass. Its upvalues are set per
-- call, so like Manual's map a comparator holds only until the next For.
-- The finished rule outranks the game's mark, so a finished quest the game lifts still sorts last.
local function ruled(a, b)
    if finishedLast then
        local ca, cb = a.state == "complete", b.state == "complete"
        if ca ~= cb then return cb end
    end
    if firstMarked then
        local ma = a.tags ~= nil and a.tags.sortFirst == true
        local mb = b.tags ~= nil and b.tags.sortFirst == true
        if ma ~= mb then return ma end
    end
    return baseCmp(a, b)
end

-- rules.finishedLast and rules.markedFirst never apply to Manual, which is the player's own order.
function Sort:For(mode, orderMap, reversed, rules)
    if mode == "manual" then
        activeOrder = orderMap
        return byManual
    end
    activeOrder = nil
    mode = mode or "zone"
    local cmp = (reversed and REVERSED[mode]) or MODES[mode] or byZone
    finishedLast = rules ~= nil and rules.finishedLast == true
    firstMarked = rules ~= nil and rules.markedFirst == true
    if not (finishedLast or firstMarked) then return cmp end
    baseCmp = cmp
    return ruled
end

function Sort:Reversible(mode)
    return REVERSED[mode or "zone"] ~= nil
end

function Sort:Modes()
    return MODES
end
