local _, ns = ...

local Pulse = ns:RegisterModule("Pulse", {})

-- Two swings of the tracker's edge. Pulse Hold counts a faded tracker's stay at full from the pulse's start.
local PULSE_TIME = 1.2
local PULSE_PEAK = 0.9
local HOLD_TIME  = 4
local MIN_HOLD   = 1
local MAX_HOLD   = 30
local EDGE       = 2
local FILL_ALPHA = 0.12
-- The band behind a quest that moved, fading out over GLOW_TIME. A quest the game auto-tracks on progress
-- may be drawn a moment after the change, so its row is looked for until FIND_TIME has passed.
local GLOW_TIME  = 10
local GLOW_PEAK  = 0.5
local FIND_TIME  = 1
local GLOW_TEXTURE = "Interface\\QuestFrame\\UI-QuestTitleHighlight"
local GOLD_R, GOLD_G, GOLD_B = 1, 0.82, 0

-- The providers that draw a quest by its quest id.
local PROVIDERS = { "quests", "worldquests" }

local glows = {}
local pulseAt
-- Finished quests not drawn yet, looked for until FIND_TIME has passed, as a highlight looks for its row.
local waitAt
local waitIds = {}
local claimed, stale = {}, {}
local outline, driver
local stats = { pulses = 0, highlights = 0 }

local function cfg()
    return ns:GetModule("DB"):Tracker()
end

local function holdTime()
    local t = cfg()
    local v = t and tonumber(t.pulseHoldTime)
    if not v or v ~= v then return HOLD_TIME end
    return math.max(MIN_HOLD, math.min(MAX_HOLD, v))
end

local function trackerFrame()
    local Tracker = ns:GetModule("Tracker")
    return Tracker and Tracker.frame
end

local function rowFor(id)
    local RowPool = ns:GetModule("RowPool")
    for i = 1, #PROVIDERS do
        local row = RowPool:Find(PROVIDERS[i], id)
        if row then return row end
    end
end

local function glowOf(row)
    local tex = row.eqotGlow
    if not tex then
        tex = row:CreateTexture(nil, "BACKGROUND", nil, 7)
        tex:SetTexture(GLOW_TEXTURE)
        tex:SetBlendMode("ADD")
        tex:SetVertexColor(GOLD_R, GOLD_G, GOLD_B)
        tex:SetAllPoints(row)
        row.eqotGlow = tex
    end
    return tex
end

local function dropGlow(id)
    local g = glows[id]
    if g and g.row and g.row.eqotGlow then g.row.eqotGlow:Hide() end
    glows[id] = nil
end

-- Built at enable, so nothing is created on the event that fires a pulse. Nothing anchors to it and it holds
-- no button, so it never joins the secure family.
local function buildOutline(f)
    local o = CreateFrame("Frame", nil, f)
    o:SetPoint("TOPLEFT", f, "TOPLEFT")
    o:SetPoint("TOPRIGHT", f, "TOPRIGHT")
    o:SetFrameLevel(f:GetFrameLevel() + 19)
    o:Hide()
    local fill = o:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, FILL_ALPHA)
    fill:SetBlendMode("ADD")
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", false }, { "BOTTOMLEFT", "BOTTOMRIGHT", false },
                            { "TOPLEFT", "BOTTOMLEFT", true }, { "TOPRIGHT", "BOTTOMRIGHT", true } }) do
        local edge = o:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 1)
        edge:SetPoint(side[1])
        edge:SetPoint(side[2])
        if side[3] then edge:SetWidth(EDGE) else edge:SetHeight(EDGE) end
    end
    return o
end

local function step()
    local now = GetTime()
    local busy = false
    if waitAt then
        local hit = false
        if now - waitAt < FIND_TIME then
            for id in pairs(waitIds) do
                if rowFor(id) then hit = true break end
            end
        end
        if hit or now - waitAt >= FIND_TIME then
            waitAt = nil
            wipe(waitIds)
        else
            busy = true
        end
        if hit then Pulse:Fire(now) end
    end
    if pulseAt then
        local t = now - pulseAt
        if t >= PULSE_TIME then
            pulseAt = nil
            outline:Hide()
        else
            outline:SetAlpha(PULSE_PEAK * math.abs(math.sin(2 * math.pi * t / PULSE_TIME)))
            busy = true
        end
    end
    -- A band leaves a row only once no glow claims that row this step, so two quests trading rows never blink.
    wipe(claimed)
    local nStale = 0
    for id, g in pairs(glows) do
        local t = now - g.at
        local row = rowFor(id)
        if g.row and g.row ~= row then
            nStale = nStale + 1
            stale[nStale] = g.row
        end
        g.row = row
        if t >= GLOW_TIME or (not row and (g.seen or t >= FIND_TIME)) then
            if row then
                nStale = nStale + 1
                stale[nStale] = row
            end
            glows[id] = nil
        elseif row then
            g.seen = true
            claimed[row] = true
            if not g.lit then
                g.lit = true
                stats.highlights = stats.highlights + 1
            end
            local tex = glowOf(row)
            tex:SetAlpha(GLOW_PEAK * (1 - t / GLOW_TIME))
            tex:Show()
            busy = true
        else
            busy = true
        end
    end
    for i = 1, nStale do
        local row = stale[i]
        stale[i] = nil
        if not claimed[row] and row.eqotGlow then row.eqotGlow:Hide() end
    end
    if not busy then driver:Hide() end
end

local function run()
    if not driver then
        driver = CreateFrame("Frame")
        driver:SetScript("OnUpdate", step)
    end
    driver:Show()
end

-- As tall as the list bounds, so an empty box below the list is left out wherever the bounds leave it out.
function Pulse:Fire(now)
    local f = trackerFrame()
    if not f or f._eqotHidden or not f:IsShown() then return end
    if not outline then outline = buildOutline(f) end
    local Tracker = ns:GetModule("Tracker")
    local h = Tracker.DrawnHeight and Tracker:DrawnHeight()
    if not h or h <= 0 then return end
    outline:SetHeight(h)
    outline:SetAlpha(0)
    outline:Show()
    pulseAt = now
    stats.pulses = stats.pulses + 1
    local V = ns:GetModule("Visibility")
    if V and V.Wake then V:Wake(holdTime()) end
    run()
end

-- From QuestSound's scan: ids[1..n] are the quests the log does not hide that moved, and finished[id] is set
-- for each that finished or finished an objective. Only one the tracker draws pulses it.
function Pulse:Moved(ids, n, finished)
    local t = cfg()
    if not t then return end
    local now = GetTime()
    if t.highlightOnProgress == true then
        for i = 1, n do
            local id = ids[i]
            local g = glows[id]
            if g then
                g.at = now
                g.lit = nil
            else
                glows[id] = { at = now }
            end
        end
        if n > 0 then run() end
    end
    if finished and next(finished) ~= nil and t.pulseOnFinish == true then
        local hit = false
        for id in pairs(finished) do
            if rowFor(id) then hit = true break end
        end
        if hit then
            waitAt = nil
            wipe(waitIds)
            self:Fire(now)
        else
            for id in pairs(finished) do waitIds[id] = true end
            waitAt = now
            run()
        end
    end
end

-- Unticking a box ends what it started at once.
function Pulse:StopHighlights()
    for id in pairs(glows) do dropGlow(id) end
end

function Pulse:StopPulse()
    pulseAt = nil
    waitAt = nil
    wipe(waitIds)
    if outline then outline:Hide() end
    local V = ns:GetModule("Visibility")
    if V and V.EndWake then V:EndWake() end
end

function Pulse:DebugLine()
    local t = cfg() or {}
    local glowing = 0
    for _ in pairs(glows) do glowing = glowing + 1 end
    return ("pulse: pulse %s, hold %gs, highlight %s | pulses %d, highlights %d, glowing %d, pulsing %s"):format(
        t.pulseOnFinish == true and "on" or "off", holdTime(), t.highlightOnProgress == true and "on" or "off",
        stats.pulses, stats.highlights, glowing, tostring(pulseAt ~= nil))
end

function Pulse:OnEnable()
    local f = trackerFrame()
    if f and not outline then outline = buildOutline(f) end
    local QuestSound = ns:GetModule("QuestSound")
    if QuestSound and QuestSound.SetMoveListener then
        QuestSound:SetMoveListener(function(ids, n, finished) Pulse:Moved(ids, n, finished) end)
    end
end
