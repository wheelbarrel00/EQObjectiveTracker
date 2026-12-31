local _, ns = ...

local Style = ns:RegisterModule("TooltipStyle", {})
local Util  = ns.Util

-- TinyTooltip has no call for other addons. These are the steps it runs on its own tooltips, in its order, the
-- same in its Forever, Remake and Retrofit versions.
local TINY_STEPS = {
    { "tooltip.scale", "scale" },
    { "tooltip.style.mask", "mask" },
    { "tooltip.style.bgfile", "bgfile" },
    { "tooltip.style.border.corner", "borderCorner" },
    { "tooltip.style.border.size", "borderSize" },
    { "tooltip.style.border.color", "borderColor", true },
    { "tooltip.style.background", "background", true },
}
local TINY_CORNERS = {
    defaultTopLeft = "TOPLEFT", defaultBottomLeft = "BOTTOMLEFT",
    defaultTopRight = "TOPRIGHT", defaultBottomRight = "BOTTOMRIGHT",
}

local function tinyGeneral()
    local tiny = _G.TinyTooltip
    local db = type(tiny) == "table" and tiny.db
    local general = type(db) == "table" and db.general
    return type(general) == "table" and general or nil
end

local function tinyTrigger(...)
    local events = _G.LibStub and _G.LibStub("LibEvent.7000", true)
    if not (events and events.trigger) then return false end
    local ok, err = pcall(events.trigger, events, ...)
    if not ok then Style._error = tostring(err) end
    return ok
end

local function adoptTiny(tip, general)
    tinyTrigger("tooltip.style.init", tip)
    for _, step in ipairs(TINY_STEPS) do
        local value = general[step[2]]
        if step[3] then
            if type(value) == "table" then tinyTrigger(step[1], tip, unpack(value)) end
        else
            tinyTrigger(step[1], tip, value)
        end
    end
    -- Retrofit leaves the game's border up under its own, and a failed init can leave it hidden. Remake draws on it.
    if tip.NineSlice and not tip._tinyNativeStyle then tip.NineSlice:SetShown(not tip.style) end
end

local function tipTacAddon()
    local tipTac = _G.TipTac
    if type(tipTac) == "table" and type(tipTac.AddModifiedTipExtended) == "function" then return tipTac end
end

local function adopt(tip)
    Style._looked = true
    local tipTac = tipTacAddon()
    if tipTac then
        Style._kind = "TipTac"
        local ok, err = pcall(tipTac.AddModifiedTipExtended, tipTac, tip,
                              { applyAppearance = true, applyScaling = true, applyAnchor = true })
        if not ok then Style._error = tostring(err) end
        return
    end
    local general = tinyGeneral()
    if general then
        Style._kind = "TinyTooltip"
        adoptTiny(tip, general)
    end
end

-- TipTac can be set to draw no background, and EQOT's own fill stays then.
local function dress(tip)
    if not Style._ready then return end
    if not Style._looked then adopt(tip) end
    local drawn = (Style._kind == "TipTac" and tip.backdropInfo)
        or (Style._kind == "TinyTooltip" and (tip.style or tip._tinyNativeStyle))
    tip.eqotBG:SetShown(not drawn)
end

local follower
local function follow(tip, owner, point, x, y)
    if not follower then
        follower = CreateFrame("Frame")
        follower:SetScript("OnUpdate", function(self)
            if not self.tip:IsShown() or self.tip:GetOwner() ~= self.owner then
                self:Hide()
                return
            end
            self:Move()
        end)
        function follower:Move()
            local cx, cy = GetCursorPosition()
            local scale = self.tip:GetEffectiveScale()
            self.tip:ClearAllPoints()
            self.tip:SetPoint(self.point, UIParent, "BOTTOMLEFT", cx / scale + self.x, cy / scale + self.y)
        end
    end
    follower.tip, follower.owner = tip, owner
    follower.point, follower.x, follower.y = point, x, y
    follower:Move()
    follower:Show()
end

local function placeAtCursor(tip, owner, anchor)
    local remake = tip._tinyNativeStyle
    local point = anchor.cp or "BOTTOM"
    local x, y = tonumber(anchor.cx) or 0, tonumber(anchor.cy) or (remake and 0 or 20)
    -- Remake keeps the game's own cursor spot until one of the three is changed.
    if remake and point == "BOTTOM" and x == 0 and y == 0 then
        tinyTrigger("tooltip.anchor.cursor", tip, owner)
    else
        follow(tip, owner, point, x, y)
    end
end

local HELD = { alt = IsAltKeyDown, ctrl = IsControlKeyDown, shift = IsShiftKeyDown }

-- TinyTooltip moves the game's shared tooltip alone, so its spot is read from its settings.
local function placeTiny(tip, owner)
    local general = tinyGeneral()
    local anchor = general and general.anchor
    if type(anchor) ~= "table" then return end
    local spot = anchor.position
    if InCombatLockdown() then
        local held = HELD[anchor.modifierShowInCombatKey]
        if anchor.hiddenInCombat and not (held and held()) then
            tip:Hide()
            return
        end
        if anchor.returnInCombat then
            if anchor.x == nil and anchor.y == nil then return end
            spot = "static"
        end
    end
    if spot == "cursorRight" then
        tinyTrigger("tooltip.anchor.cursor.right", tip, owner)
    elseif spot == "cursor" then
        placeAtCursor(tip, owner, anchor)
    elseif spot == "static" then
        tinyTrigger("tooltip.anchor.static", tip, owner, anchor.x, anchor.y, anchor.p)
    elseif TINY_CORNERS[spot] then
        tinyTrigger("tooltip.anchor.default.corner", tip, owner, TINY_CORNERS[spot])
    end
end

-- False when a tooltip addon hid it, so the caller draws nothing.
function Style:Place(tip, owner, beside)
    if follower then follower:Hide() end
    local DB = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    local same = self._ready and cfg and cfg.tooltipPosition == "default"
    -- EllesmereUI moves another addon's tooltip only when it carries this.
    tip.LIKE_GLOBAL_GAMETOOLTIP = same and true or nil
    if not same then
        self._last = "beside"
        tip:SetOwner(owner, beside)
        return true
    end
    if not self._watched then
        self._watched = true
        hooksecurefunc(tip, "Hide", function() self._hid = true end)
    end
    self._hid = false
    GameTooltip_SetDefaultAnchor(tip, owner)
    if self._kind == "TinyTooltip" and not self._hid then placeTiny(tip, owner) end
    self._last = self._hid and "kept hidden" or "same place"
    return not self._hid
end

function Style:OnEnable()
    Util.DressTooltip = dress
    -- Before TipTac's own login pass. Asked later, it sets up the game's tooltips again from EQOT's call.
    if tipTacAddon() then adopt(Util.Tooltip()) end
    -- A frame later, since one TinyTooltip version only reads its saved settings at this event.
    ns:GetModule("Events"):On("PLAYER_ENTERING_WORLD", function()
        C_Timer.After(0, function() self._ready = true end)
    end)
end

function Style:DebugLine()
    return ("tooltip style: %s, last row tooltip %s%s"):format(
        self._ready and (self._kind or "none") or "not ready", self._last or "none yet",
        self._error and (", error " .. self._error) or "")
end
