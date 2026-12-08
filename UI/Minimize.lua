local _, ns = ...
local L = ns.L

local Minimize = ns:RegisterModule("Minimize", {})

-- A rule's own fold lives for the session only, so a reload inside an instance folds again from the
-- rule rather than from a saved state that would outlast leaving.
local byRule  = false
local ruleWas = false

local function char()
    local DB = ns:GetModule("DB")
    return DB and DB:Char()
end

-- Only Visibility lets go of the folded list's mouse, so the fold needs both modules.
function Minimize:Available()
    return not (ns:IsModuleDisabled("Minimize") or ns:IsModuleDisabled("Visibility"))
end

function Minimize:IsMinimized()
    if not self:Available() then return false end
    local c = char()
    return (c and c.trackerMinimized == true) or byRule
end

function Minimize:ByRule()
    return byRule
end

-- A rule folds only when it starts and opens only what it folded, so a click made in between wins
-- until the situation ends.
function Minimize:Update(active)
    active = active and true or false
    if active and not ruleWas then
        if not self:IsMinimized() then byRule = true end
    elseif not active and ruleWas then
        -- Held, the box cannot grow until the fight ends, so the rule's fold waits for the next look after it.
        if self:Held() then return end
        byRule = false
    end
    ruleWas = active
end

function Minimize:Apply()
    local V = ns:GetModule("Visibility")
    if V and V._started then
        V:Apply()
        return
    end
    local Tracker = ns:GetModule("Tracker")
    if Tracker and Tracker.ApplyMinimized then Tracker:ApplyMinimized() end
end

-- A box folded before the fight cannot grow in one once a secure button is out.
function Minimize:Held()
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    local IB = ns:GetModule("ItemButtons")
    return (f and f._foldLaid and IB and IB.Locked and IB:Locked()) and true or false
end

function Minimize:Set(minimized)
    local c = char()
    if not (c and self:Available()) then return end
    if not minimized and self:IsMinimized() and self:Held() then
        ns:Print(L["You cannot expand the tracker in combat while a quest item or spell button is out."])
        return
    end
    c.trackerMinimized = minimized and true or nil
    if not minimized then byRule = false end
    self:Apply()
end

function Minimize:Toggle()
    self:Set(not self:IsMinimized())
end

function Minimize:OnEnable()
    self:Apply()
end

function Minimize:DebugLine()
    local c = char()
    local g = ns:GetModule("DB"):General() or {}
    local T = ns:GetModule("DB"):Tracker() or {}
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    return ("minimize: saved %s, rule %s (combat %s, instances %s, active %s) | drawn %s, laid %s | button %s")
        :format(tostring((c and c.trackerMinimized == true) or false), tostring(byRule),
                tostring(g.minimizeInCombat == true), tostring(g.minimizeInInstances == true), tostring(ruleWas),
                tostring((f and f._eqotMinimized) and true or false), tostring(f and f._foldLaid or "none"),
                T.showMinimizeButton == true and "on" or "off")
end
