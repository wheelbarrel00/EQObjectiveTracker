local _, ns = ...

-- The public surface another addon reaches through _G.EQObjectiveTracker. EQOT declares no
-- dependency on anything, so every list here is empty in the standalone case.
--
-- Registrations carry an entry ID and a provider ID, never the entry table itself - entries are
-- rebuilt on every quest event and handing one to a foreign addon would leak a table that is
-- invalid by the time it is read.
local API = ns:RegisterModule("API", {})

API.headerIcons     = {}
API.menuItems       = {}
API.focusListeners  = {}
API.layoutListeners = {}
API.zoneCounters    = {}
API.distanceSources = {}
API.chainSources    = {}
API.zoneSources     = {}

local function slotFor(list, id)
    for i = 1, #list do
        if list[i].id == id then return i end
    end
    return #list + 1
end

-- order runs RIGHT TO LEFT from the cogwheel, which is always rightmost and EQOT's own: the
-- lowest order sits immediately left of it. Explicit rather than registration order, so an
-- icon that is removed and re-added comes back in the same place instead of jumping to the end.
function API:AddHeaderIcon(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.onClick) ~= "function" or type(spec.texture) ~= "string" then return false end
    self.headerIcons[slotFor(self.headerIcons, spec.id)] = {
        id      = spec.id,
        texture = spec.texture,
        -- A string only, since the header icon would call a function on every hover, unprotected.
        tooltip = type(spec.tooltip) == "string" and spec.tooltip or nil,
        onClick = spec.onClick,
        dbKey   = spec.dbKey,
        order   = tonumber(spec.order) or 999,
    }
    table.sort(self.headerIcons, function(a, b)
        if a.order == b.order then return a.id < b.id end
        return a.order < b.order
    end)
    local Tracker = ns:GetModule("Tracker")
    if Tracker and Tracker.RebuildHeaderIcons then Tracker:RebuildHeaderIcons() end
    return true
end

function API:RemoveHeaderIcon(id)
    for i = #self.headerIcons, 1, -1 do
        if self.headerIcons[i].id == id then table.remove(self.headerIcons, i) end
    end
    local Tracker = ns:GetModule("Tracker")
    if Tracker and Tracker.RebuildHeaderIcons then Tracker:RebuildHeaderIcons() end
end

function API:HeaderIcons()
    return self.headerIcons
end

-- order interleaves with the provider's own items, which are spaced by ten so a caller can
-- land between any two of them.
-- label is required, not optional: MenuItemsFor drops an item without one, so accepting it
-- here would hand a caller true for a registration that can never render.
function API:AddMenuItem(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.onClick) ~= "function" or type(spec.label) ~= "string" then return false end
    self.menuItems[slotFor(self.menuItems, spec.id)] = {
        id         = spec.id,
        providerID = spec.providerID,
        label      = spec.label,
        order      = tonumber(spec.order) or 999,
        shouldShow = spec.shouldShow,
        onClick    = spec.onClick,
    }
    return true
end

function API:RemoveMenuItem(id)
    for i = #self.menuItems, 1, -1 do
        if self.menuItems[i].id == id then table.remove(self.menuItems, i) end
    end
end

function API:MenuItemsFor(providerID, entryID, out)
    out = out or {}
    for i = 1, #self.menuItems do
        local it = self.menuItems[i]
        if not it.providerID or it.providerID == providerID then
            local show = true
            if it.shouldShow then
                local ok, res = pcall(it.shouldShow, providerID, entryID)
                show = ok and res and true or false
            end
            if show and it.label then
                out[#out + 1] = {
                    id = it.id, kind = "button", label = it.label,
                    order = it.order, external = it,
                }
            end
        end
    end
    return out
end

-- Announced when the tracker's focused row changes: EQOT owns the focus, a listener owns
-- whatever it points at. Only Data/Focus.lua fires this: on Era and TBC from a click, on retail
-- and WoW Forever from super-track.
-- Registering here on every flavor is deliberate - a call that exists on one flavor and is nil
-- on another is the trap, not the courtesy.
function API:AddFocusListener(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.onFocus) ~= "function" then return false end
    self.focusListeners[slotFor(self.focusListeners, spec.id)] = {
        id = spec.id, onFocus = spec.onFocus,
    }
    return true
end

function API:RemoveFocusListener(id)
    for i = #self.focusListeners, 1, -1 do
        if self.focusListeners[i].id == id then table.remove(self.focusListeners, i) end
    end
end

-- entryID is nil when focus was CLEARED, and providerID still names the provider that lost it.
-- pcall'd because this runs inside the click or event that set the focus, so a foreign addon
-- erroring here would otherwise take that handler down with it.
--
-- Walked backwards because a one-shot listener unregistering itself from its own callback is an
-- ordinary thing to write, and table.remove would shift an unvisited entry into a slot the
-- forward loop had already passed - silently skipping it.
function API:NotifyFocus(providerID, entryID)
    local list = self.focusListeners
    for i = #list, 1, -1 do
        local it = list[i]
        if it then pcall(it.onFocus, providerID, entryID) end
    end
end

function API:GetFocus()
    local Focus = ns:GetModule("Focus")
    if not Focus then return nil, nil end
    return Focus:Get()
end

-- For an addon that keeps its own frames clear of the quest list (Shortest Path Forever's journey
-- column). Left, right, top and bottom in UIParent units, or nil while nothing is drawn.
function API:GetListBounds()
    local Tracker = ns:GetModule("Tracker")
    if not Tracker then return nil end
    return Tracker:ListBounds()
end

local layoutQueued = false
local lastL, lastR, lastT, lastB

function API:AddLayoutListener(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.onLayout) ~= "function" then return false end
    self.layoutListeners[slotFor(self.layoutListeners, spec.id)] = {
        id = spec.id, onLayout = spec.onLayout,
    }
    -- Nothing flushes while no one listens, so the last answer can be stale: the next flush calls everyone.
    lastL = false
    return true
end

function API:RemoveLayoutListener(id)
    for i = #self.layoutListeners, 1, -1 do
        if self.layoutListeners[i].id == id then table.remove(self.layoutListeners, i) end
    end
end

-- One flush a frame later however many calls came first, and silent unless the answer moved or a
-- listener was added, since a render runs on every quest event. Walked backwards for the reason
-- NotifyFocus is.
local function flushLayout()
    layoutQueued = false
    local list = API.layoutListeners
    local l, r, t, b = API:GetListBounds()
    if l == lastL and r == lastR and t == lastT and b == lastB then return end
    lastL, lastR, lastT, lastB = l, r, t, b
    for i = #list, 1, -1 do
        local it = list[i]
        if it then pcall(it.onLayout) end
    end
end

-- Shortest Path Forever runs no timer of its own, so whatever moves, sizes or hides the list calls this.
function API:NotifyLayout()
    if layoutQueued or #self.layoutListeners == 0 then return end
    layoutQueued = true
    C_Timer.After(0, flushLayout)
end

-- For an addon that can count a zone's quests where the game has no questlines (Everything Quests
-- on WoW Forever). count(mapID) gets the map the zone walk answers (a cave gives the Zone around
-- it, a map with no Zone above gives itself) and answers done, total, or nil for a zone it does
-- not know. Counters are asked before the Midnight routing.
function API:AddZoneCounter(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.count) ~= "function" then return false end
    self.zoneCounters[slotFor(self.zoneCounters, spec.id)] = { id = spec.id, count = spec.count }
    self:ZoneCountChanged()
    return true
end

function API:RemoveZoneCounter(id)
    for i = #self.zoneCounters, 1, -1 do
        if self.zoneCounters[i].id == id then table.remove(self.zoneCounters, i) end
    end
    self:ZoneCountChanged()
end

-- In registration order, nil passing the zone on. A raise or a malformed answer reads as nil, so
-- another addon's bug costs its bar and never the render.
function API:CountZone(mapID)
    self.zoneCounterError = nil
    local list = self.zoneCounters
    for i = 1, #list do
        -- A counter may remove itself or another while it counts, which shortens the list.
        local it = list[i]
        if it then
            local okCall, done, total = pcall(it.count, mapID)
            if not okCall then
                -- tostring on a raised table can raise again, outside the pcall.
                self.zoneCounterError = it.id .. " raised: " .. (type(done) == "string" and done or type(done))
            elseif type(done) == "number" and type(total) == "number" and total >= 0 and total < math.huge then
                total = math.floor(total)
                -- done ~= done holds only for a NaN, and <= catches a -0 that would print as "-0".
                if done ~= done or done <= 0 then done = 0 elseif done > total then done = total
                else done = math.floor(done) end
                return done, total, it.id
            end
        end
    end
    return nil
end

local zoneQueued = false

local function flushZone()
    zoneQueued = false
    local ZoneProgress = ns:GetModule("ZoneProgress")
    if ZoneProgress then ZoneProgress:Recount() end
end

-- A counter calls this when its numbers move. The cached count drops a frame later, once however
-- many calls came, and the bar asks again when it next draws.
function API:ZoneCountChanged()
    if zoneQueued then return end
    zoneQueued = true
    C_Timer.After(0, flushZone)
end

-- The setting, not a drawn bar: an instance or a zone with no count still reads true.
function API:ZoneBarShown()
    local t = ns:GetModule("DB"):Tracker()
    return t ~= nil and t.showZoneProgressBar == true
end

-- For an addon that knows where quests are on a client with no distance call of its own (Everything
-- Quests on Classic Era and TBC). distance(questID) answers yards to the quest's nearest point on the
-- player's continent, or nil, which sorts the quest last.
function API:AddDistanceSource(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.distance) ~= "function" then return false end
    self.distanceSources[slotFor(self.distanceSources, spec.id)] = { id = spec.id, distance = spec.distance }
    self.distanceSourceError = nil
    self:DistanceChanged()
    return true
end

function API:RemoveDistanceSource(id)
    for i = #self.distanceSources, 1, -1 do
        if self.distanceSources[i].id == id then table.remove(self.distanceSources, i) end
    end
    self.distanceSourceError = nil
    self:DistanceChanged()
end

-- In registration order, nil passing the quest on. A raise or a bad number reads as nil, so another
-- addon's bug costs that quest its place and never the render. The last raise stays for /eqot status.
function API:DistanceFor(questID)
    local list = self.distanceSources
    for i = 1, #list do
        -- A source may remove itself or another while it answers, which shortens the list, so the
        -- next one can be passed over for this quest. The removal asks for a re-read anyway.
        local it = list[i]
        if it then
            local okCall, d = pcall(it.distance, questID)
            if not okCall then
                self.distanceSourceError = it.id .. " raised: " .. (type(d) == "string" and d or type(d))
            elseif type(d) == "number" and d >= 0 and d < math.huge then
                return d
            end
        end
    end
    return nil
end

local distanceQueued = false

local function flushDistance()
    distanceQueued = false
    local Distance = ns:GetModule("Distance")
    if Distance then Distance:SourceChanged() end
end

-- A source calls this when its answers move while the player stands still. A frame later, however many
-- calls came, the kept answers drop and the next redraw re-reads them. Never call it from inside distance,
-- or the tracker re-reads and redraws without end.
function API:DistanceChanged()
    if distanceQueued then return end
    distanceQueued = true
    C_Timer.After(0, flushDistance)
end

-- For an addon that knows quest chains the game does not (Everything Quests on WoW Forever, Era and TBC).
-- chain(questID) answers the quest's step and the chain's total, or nil to pass the quest on.
function API:AddChainSource(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.chain) ~= "function" then return false end
    self.chainSources[slotFor(self.chainSources, spec.id)] = { id = spec.id, chain = spec.chain }
    self.chainSourceError = nil
    self:ChainChanged()
    return true
end

function API:RemoveChainSource(id)
    for i = #self.chainSources, 1, -1 do
        if self.chainSources[i].id == id then table.remove(self.chainSources, i) end
    end
    self.chainSourceError = nil
    self:ChainChanged()
end

local function wholeNumber(n)
    return type(n) == "number" and n >= 1 and n < math.huge and n == math.floor(n)
end

-- In registration order, as DistanceFor walks: a raise or an answer outside 1 <= step <= total passes the quest on.
function API:ChainFor(questID)
    local list = self.chainSources
    for i = 1, #list do
        local it = list[i]
        if it then
            local okCall, step, total = pcall(it.chain, questID)
            if not okCall then
                self.chainSourceError = it.id .. " raised: " .. (type(step) == "string" and step or type(step))
            elseif wholeNumber(step) and wholeNumber(total) and step <= total then
                return step, total
            end
        end
    end
    return nil
end

local chainQueued = false

local function flushChain()
    chainQueued = false
    local Chain = ns:GetModule("Chain")
    if Chain then Chain:Forget() end
end

-- A source calls this when a chain's answers move, such as on a turn-in. A frame later, however many calls
-- came, the kept answers drop and the next redraw asks again. Never call it from inside chain.
function API:ChainChanged()
    if chainQueued then return end
    chainQueued = true
    C_Timer.After(0, flushChain)
end

-- For an addon that knows where quests are on a client whose map does not (Everything Quests on Classic Era and
-- TBC). inZone(questID, mapID) answers true when the quest's next step is on that map, false when it is
-- elsewhere, or nil to pass the quest on. A quest under your zone's heading counts whatever this answers.
function API:AddZoneSource(spec)
    if type(spec) ~= "table" or type(spec.id) ~= "string" then return false end
    if type(spec.inZone) ~= "function" then return false end
    self.zoneSources[slotFor(self.zoneSources, spec.id)] = { id = spec.id, inZone = spec.inZone }
    self.zoneSourceError = nil
    self:ZonesChanged()
    return true
end

function API:RemoveZoneSource(id)
    for i = #self.zoneSources, 1, -1 do
        if self.zoneSources[i].id == id then table.remove(self.zoneSources, i) end
    end
    self.zoneSourceError = nil
    self:ZonesChanged()
end

-- In registration order, the first true or false wins. Asked with the player's own map, and never without one.
function API:InZone(questID)
    local list = self.zoneSources
    if #list == 0 or not (C_Map and C_Map.GetBestMapForUnit) then return nil end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID or mapID <= 0 then return nil end
    for i = 1, #list do
        local it = list[i]
        if it then
            local okCall, here = pcall(it.inZone, questID, mapID)
            if not okCall then
                self.zoneSourceError = it.id .. " raised: " .. (type(here) == "string" and here or type(here))
            elseif type(here) == "boolean" then
                return here
            end
        end
    end
    return nil
end

local zonesQueued = false

local function flushZones()
    zonesQueued = false
    local Tracker = ns:GetModule("Tracker")
    if Tracker and Tracker.Refresh then Tracker:Refresh() end
end

-- A source calls this when its answers move. No answer is kept, so a redraw a frame later asks again. Never call
-- it from inside inZone, or the tracker redraws without end.
function API:ZonesChanged()
    if zonesQueued then return end
    zonesQueued = true
    C_Timer.After(0, flushZones)
end

-- Two answers on purpose: the mode this session runs in, fixed at login, and the saved choice,
-- which only a reload applies. A caller reading Blizzard's watch list needs the first.
function API:UsesBlizzardTracker()
    return ns:UsesBlizzardTracker()
end

-- Why this session runs Blizzard's tracker: "setting", "gamepad" (the Gamepad UI box), or nil when it does not.
-- Fixed at login like UsesBlizzardTracker, so Everything Quests can show the Gamepad UI case on its mirrored box.
function API:BlizzardTrackerReason()
    return ns._blizzardTrackerWhy
end

function API:GetBlizzardTrackerSetting()
    local gen = ns:GetModule("DB"):General()
    return (gen and gen.useBlizzardTracker == true) and true or false
end

function API:SetBlizzardTrackerSetting(on)
    local gen = ns:GetModule("DB"):General()
    if not gen then return false end
    gen.useBlizzardTracker = on and true or false
    return true
end

function API:DebugLine()
    local providerID, entryID = self:GetFocus()
    local Focus = ns:GetModule("Focus")
    local follows = Focus and Focus:FollowsSuperTrack()
    local l, r, t, b = self:GetListBounds()
    local list = l and ("%.0f,%.0f,%.0f,%.0f"):format(l, r, t, b) or "none"
    return ("api: %d header icon(s), %d menu item(s), %d focus listener(s), %d layout listener(s)"
            .. ", %d zone counter(s), %d distance source(s), %d chain source(s), %d zone source(s)%s"
            .. " | focus %s:%s%s | list %s")
        :format(#self.headerIcons, #self.menuItems, #self.focusListeners, #self.layoutListeners,
                #self.zoneCounters, #self.distanceSources, #self.chainSources, #self.zoneSources,
                self.zoneSourceError and (" (" .. self.zoneSourceError .. ")") or "",
                tostring(providerID), tostring(entryID),
                follows and ", follows super-track" or "", list)
end
