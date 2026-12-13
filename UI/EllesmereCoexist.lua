local _, ns = ...

local Ellesmere = ns:RegisterModule("EllesmereCoexist", {})

-- EllesmereUI's own call for hiding its quest tracker, the one its Mythic+ timer uses. It hides
-- its Custom Quest Tracker window, or without one stops the visibility pass that showed Blizzard's
-- tracker at full alpha on every target change. Asking once a session is enough.
local KEY = "EQObjectiveTracker"

local function trackerWindow()
    return _G.EUI_CustomQuestTracker
end

-- Without the window, only after a loading screen, since EllesmereUI sets its tracker up at its
-- own PLAYER_LOGIN, and only while EQOT hides Blizzard's tracker (/eqot disable Blizzard keeps it
-- on screen). That switch is read once, as it applies only after a reload.
local function wanted(self)
    if type(_G._EQT_SetSuppressed) ~= "function" then return false end
    if trackerWindow() then return true end
    return self._worldSeen == true and self._hidesBlizzard == true
end

local function applyWhenSafe() Ellesmere:Apply() end

local function onWorld()
    Ellesmere._worldSeen = true
    Ellesmere:Apply()
end

function Ellesmere:Apply()
    if self._asked or not wanted(self) then return end
    -- Deferred past a fight, as hiding another addon's tracker has been since 2.10.0.
    if InCombatLockdown() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.ellesmere", applyWhenSafe)
        return
    end
    self._asked = pcall(_G._EQT_SetSuppressed, KEY, true)
end

function Ellesmere:OnEnable()
    self._hidesBlizzard = not ns:IsModuleDisabled("Blizzard")
    ns:GetModule("Events"):On("PLAYER_ENTERING_WORLD", onWorld)
    self:Apply()
end

function Ellesmere:DebugLine()
    return ("ellesmereui: tracker window %s, hide call %s, asked %s"):format(
        trackerWindow() and "present" or "none",
        type(_G._EQT_SetSuppressed) == "function" and "present" or "missing",
        self._asked and "yes" or "no")
end
