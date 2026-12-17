local _, ns = ...

-- Under WoW Forever's Gamepad UI, LB+RB+D-pad Up, /eqot pad or its key binding
-- hand the tracker to the game's gamepad focus, the route the game documents for an addon window
-- (FrameShown, accepted from addon code out of combat). The D-pad walks the drawn quests and their item
-- buttons, A follows a quest or uses an item, B leaves. In a fight it only lets go of the gamepad.
local GamepadNav = ns:RegisterModule("GamepadNav", {})
local L = ns.L

local MESSAGES = {
    off       = L["The Gamepad UI is off."],
    combat    = L["You cannot move the gamepad cursor into the tracker while in combat."],
    hidden    = L["The tracker is hidden."],
    minimized = L["The tracker is minimized."],
    empty     = L["No quests to follow."],
}

local handed, open, hookInstalled, hooked = false, false, false, false
local last = "-"
local ids, provs, rows = {}, {}, {}
local count = 0
local index, itemOf, rowOf = {}, {}, {}
local wired = setmetatable({}, { __mode = "k" })
local selected, flushQueued = nil, false

local function manager()
    local GM = _G.GamepadMode
    return GM and GM.FrameControlsManager
end

local function smartNav()
    return _G.SmartNavigation
end

local function trackerFrame()
    local T = ns:GetModule("Tracker")
    return T and T.frame
end

local function restricted()
    if InCombatLockdown() then return true end
    local R = _G.C_RestrictedActions
    local kinds = _G.Enum and _G.Enum.AddOnRestrictionType
    if not (R and R.IsAddOnRestrictionActive and kinds and kinds.Combat) then return false end
    return R.IsAddOnRestrictionActive(kinds.Combat) == true
end

local function listed(M, f)
    local shown = M.shownFrames
    if type(shown) ~= "table" then return false end
    for i = 1, #shown do
        if shown[i] == f then return true end
    end
    return false
end

local function build()
    local T = ns:GetModule("Tracker")
    count = (T and T:FollowOrder(ids, provs, rows)) or 0
    for i = count + 1, #rows do rows[i] = nil end
    wipe(index)
    wipe(itemOf)
    wipe(rowOf)
    local IB = ns:GetModule("ItemButtons")
    local buttons = IB and IB.buttons
    for i = 1, count do
        local row = rows[i]
        index[row] = i
        local b = buttons and buttons[ids[i]]
        if b and b:IsShown() then
            itemOf[row] = b
            rowOf[b] = row
        end
    end
end

-- true keeps the cursor where it is: the walk ends at the first and last quest, and nothing else in the
-- tracker is reachable.
local function neighbor(frame, dir)
    local row = rowOf[frame] or frame
    local i = index[row]
    if not i then return true end
    if dir == "up" then return rows[i - 1] or true end
    if dir == "down" then return rows[i + 1] or true end
    if frame == row then return (dir == "right" and itemOf[row]) or true end
    return (dir == "left" and row) or true
end

local function flush()
    flushQueued = false
    local frame = selected
    if not frame then return end
    local row = rowOf[frame] or frame
    if not index[row] then return end
    ns:GetModule("Tracker"):ScrollRowIntoView(row)
    if frame == row then ns:GetModule("Row"):PadEnter(row) end
end

-- The game calls these from inside its own secure work, where a call back into it would re-enter it, so
-- they only note the frame and finish on the next frame.
local function padSelect(frame)
    selected = frame
    if not flushQueued then
        flushQueued = true
        C_Timer.After(0, flush)
    end
end

local function padDeselect(frame)
    if index[frame] then ns:GetModule("Row"):PadLeave(frame) end
end

local function padClick(row)
    local e = index[row] and row._entry
    if not e or ns:GetModule("Tracker"):IsClickThrough() then return end
    local Focus = ns:GetModule("Focus")
    local _, followed = Focus:Get()
    ns:GetModule("FollowWalk"):Follow(e.providerID, e.id)
    if followed == e.id then Focus:Resend() end
    last = "followed"
end

-- Once per row or item button, out of combat: the neighbors are functions, read when the D-pad is pressed, so a
-- render that moves the rows needs no new links.
local function wire(frame, isRow)
    if wired[frame] then return end
    local dirs = _G.SMART_NAV_INPUT_DIRECTION
    local add = _G.SmartNavigation_AddJumpNavigationOverride
    if not (dirs and add) then return end
    wired[frame] = true
    for _, key in ipairs({ "up", "down", "left", "right" }) do
        local dir = dirs[key:upper()]
        if dir then add(frame, dir, function() return neighbor(frame, key) end) end
    end
    frame.OnSmartNavSelect = padSelect
    frame.OnSmartNavDeselect = padDeselect
    if isRow then frame.OnSmartNavClick = padClick end
end

local function wireAll()
    for i = 1, count do
        local row = rows[i]
        wire(row, true)
        if itemOf[row] then wire(itemOf[row], false) end
    end
end

local function target()
    local _, followed = ns:GetModule("Focus"):Get()
    for i = 1, count do
        if ids[i] == followed then return rows[i] end
    end
    return rows[1]
end

local function setHold(v)
    local V = ns:GetModule("Visibility")
    if V and V.SetPadHold then V:SetPadHold(v) end
end

function GamepadNav:Handed()
    return handed
end

-- HUD Mode hides every window handed to the game with a real Hide, the tracker included, and once handed
-- nothing in the tracker's own rules hides it that way. Deferred: a Show inside the game's hide loop would
-- keep the tracker on its list, and the loop would never end.
local function onTrackerHide(f)
    C_Timer.After(0, function()
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.padReshow", function()
            local V = ns:GetModule("Visibility")
            if V and not f:IsShown() then V:Apply() end
        end)
    end)
end

-- Why the tracker cannot take the gamepad now, or nil with the walk built.
function GamepadNav:Blocked()
    local Gamepad = ns:GetModule("Gamepad")
    local M, SN = manager(), smartNav()
    if not (Gamepad and Gamepad:LiveOn() and M and M.FrameShown and SN and SN.SetTargetButtonForFrame) then
        return "off"
    end
    if restricted() then return "combat" end
    local f = trackerFrame()
    if not f or f._eqotHidden or not f:IsShown() then return "hidden" end
    local Minimize = ns:GetModule("Minimize")
    if Minimize and Minimize.IsMinimized and Minimize:IsMinimized() then return "minimized" end
    build()
    if count == 0 then return "empty" end
    return nil
end

-- quiet: from the shortcut, which says nothing when it cannot act, as the game's does for its tracker.
function GamepadNav:Open(quiet)
    if not self._started then
        local Gamepad = ns:GetModule("Gamepad")
        if not quiet and not (Gamepad and Gamepad:LiveOn()) then ns:Print(MESSAGES.off) end
        return false
    end
    local why = self:Blocked()
    if why then
        last = "refused: " .. why
        if not quiet then ns:Print(MESSAGES[why]) end
        return false
    end
    local f, M, SN = trackerFrame(), manager(), smartNav()
    wireAll()
    f.SmartNavigationCloseHandler = GamepadNav._closeHandler
    f.FocusGamepad = GamepadNav._focused
    f.UnfocusGamepad = GamepadNav._unfocused
    if not handed then f:HookScript("OnHide", onTrackerHide) end
    handed = true
    -- The manager does not focus again a frame it still lists, which a dropped focus can leave behind.
    if listed(M, f) then M:FrameHidden(f) end
    local shown = M:FrameShown(f)
    SN:SetTargetButtonForFrame(f, target())
    last = shown == true and "opened" or ("opened, the game answered " .. tostring(shown))
    return true
end

-- force: inside the combat restriction's own event, the last moment the game accepts the release.
function GamepadNav:Close(reason, force)
    open = false
    selected = nil
    setHold(false)
    if not handed then return end
    last = reason or last
    if restricted() and not force then return end
    local f, M, SN = trackerFrame(), manager(), smartNav()
    if not f then return end
    if M and M.FrameHidden and listed(M, f) then M:FrameHidden(f) end
    -- FrameHidden leaves the panel listed, and while it is, every frame created under the tracker asks the
    -- game to look for buttons again, which it refuses in a fight with the blocked-action message.
    if SN and SN.GetPanelInfo and SN.RemovePanelInfo and SN:GetPanelInfo(f, true) then SN:RemovePanelInfo(f) end
end

-- B, through the game's close: handled here, and the release waits a frame to stay out of the game's own call.
function GamepadNav._closeHandler()
    C_Timer.After(0, function() GamepadNav:Close("left") end)
    return true
end

-- Another window took the gamepad, or it went back to the game: the hold goes, the panel stays for a return.
function GamepadNav._unfocused()
    open = false
    selected = nil
    setHold(false)
end

-- The game focusing the tracker, on the way in or back from another window. It hands focus back to a
-- tracker hidden by alpha, which still reads shown, so the next frame checks it.
function GamepadNav._focused()
    open = true
    setHold(true)
    C_Timer.After(0, function() GamepadNav:Refresh() end)
end

-- After each render and visibility change: lets go of a tracker that hid or emptied, and moves the cursor
-- off a quest that left the list.
function GamepadNav:Refresh()
    if not open then
        -- Left without B, the tracker stays on the game's list to be focused again.
        local M, f = manager(), trackerFrame()
        if handed and M and f and listed(M, f) and self:Blocked() then self:Close("closed") end
        return
    end
    if self:Blocked() then
        self:Close("closed")
        return
    end
    wireAll()
    local SN = smartNav()
    local cur = SN.GetCurrentButton and SN:GetCurrentButton()
    if not (cur and (index[cur] or rowOf[cur])) then SN:SetTargetButtonForFrame(trackerFrame(), target()) end
end

local function onShortcut(_, _, down)
    if not down then return end
    local OT = _G.ObjectiveTrackerFrame
    if OT and OT:IsShown() then return end
    GamepadNav:Open(true)
end

-- The game rebuilds the button's click script whenever it sets the bar up, which drops a hook, so the hook
-- goes back on after each setup. Never in a fight, where the button is protected.
local function hookButton(bar)
    local b = bar and bar.dpadTopButton
    if not (b and b.HookScript) then return end
    if InCombatLockdown() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.padShortcut", function() hookButton(bar) end)
        return
    end
    hooked = pcall(b.HookScript, b, "OnClick", onShortcut)
end

local function installHook()
    if hookInstalled then return end
    local main = _G.GamepadMainActionBarFrame
    local bar = main and main.PageUnit and main.PageUnit.ShortcutsActionBar
    if not (bar and type(bar.SetUpDpadTop) == "function" and bar.dpadTopButton) then return end
    hookInstalled = true
    hooksecurefunc(bar, "SetUpDpadTop", hookButton)
    hookButton(bar)
end

function GamepadNav:OnEnable()
    local Gamepad = ns:GetModule("Gamepad")
    if not (Gamepad and Gamepad:Supported()) then return end
    self._started = true
    local Events = ns:GetModule("Events")
    installHook()
    Events:On("PLAYER_ENTERING_WORLD", installHook)
    Events:On("INPUT_DEVICE_INTERFACE_TRANSITION", function(_, newMode)
        installHook()
        local types = _G.Enum and _G.Enum.InputDeviceInterfaceType
        if types and newMode ~= types.Gamepad then GamepadNav:Close("closed: off") end
    end)
    Events:On("ADDON_RESTRICTION_STATE_CHANGED", function(_, kind, state)
        local E = _G.Enum
        local kinds, states = E and E.AddOnRestrictionType, E and E.AddOnRestrictionState
        if not (kinds and states) then return end
        if kind == kinds.Combat and state == states.Activating then GamepadNav:Close("closed: combat", true) end
    end)
end

function GamepadNav:DebugLine()
    return ("gamepad nav: shortcut %s, handed %s, open %s, quests %d, last %s"):format(
        hooked and "hooked" or (hookInstalled and "not hooked" or "not found"),
        handed and "yes" or "no", open and "yes" or "no", count, last)
end
