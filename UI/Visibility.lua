local _, ns = ...

local Visibility = ns:RegisterModule("Visibility", {})

local function cfg()
    return ns:GetModule("DB"):General()
end

local function inCombat()
    -- PLAYER_REGEN_DISABLED fires just before InCombatLockdown reports true, so the
    -- event-tracked flag has to count as well or the first hide lands a frame late.
    return InCombatLockdown() or Visibility._inCombat == true
end

local function inMythicPlus()
    if not ns.Has.MythicPlus then return false end
    return C_ChallengeMode.IsChallengeModeActive() and true or false
end

-- The kinds a box under Hide tracker in instances can spare. A kind not listed here follows the main box
-- alone, as every instance did before the boxes.
local INSTANCE_KIND = {
    party = "hideInstanceDungeons", raid = "hideInstanceRaids", scenario = "hideInstanceScenarios",
    pvp = "hideInstancePvP", arena = "hideInstancePvP",
}

local function instanceHides(g)
    if not (g.hideInInstances and IsInInstance) then return false end
    local inside, kind = IsInInstance()
    if not inside then return false end
    local key = INSTANCE_KIND[kind]
    return key == nil or g[key] ~= false
end

local function inPetBattle()
    return ns.Has.PetBattles and C_PetBattles.IsInBattle() and true or false
end

local function minimized()
    local M = ns:GetModule("Minimize")
    return M ~= nil and M:IsMinimized()
end

-- The Gamepad UI hooks the OnHide of a frame it was handed for the session, and refuses that hook in a
-- fight with the blocked-action message when addon code did the hiding.
local function padHanded()
    local G = ns:GetModule("GamepadNav")
    return G ~= nil and G:Handed()
end

local function minimizeRule(g)
    g = g or {}
    if g.minimizeInCombat and inCombat() then return true end
    return (g.minimizeInInstances and IsInInstance and (IsInInstance())) and true or false
end

-- Installed lazily, and ONLY once the map rule is actually switched on, because a Blizzard
-- frame should not be hooked for a feature the player has switched off. That is hygiene and
-- NOT a fix for anything: this was made lazy while chasing the SetPassThroughButtons blocked
-- action on 2026-07-30 and was then exonerated, since the error reproduced with the hook
-- never installed. hooksecurefunc rather than HookScript, because that is the taint-safe way
-- to watch a Blizzard frame. Once taken the hook stays for the session, which is harmless.
local function ensureMapHook()
    if Visibility._mapHooked then return end
    local g = cfg()
    if not (g and g.hideOnMapOpen and WorldMapFrame) then return end
    Visibility._mapHooked = true
    -- Deferred by a frame, and coalesced so a fast toggle cannot queue a second one. The hook
    -- runs inside WorldMapFrame:Show, so Apply mutated frames there - alpha, Show and Hide, the
    -- item buttons' mouse, and EnableMouse on the scroll bar and its children. A v1.11.0 user
    -- who had never seen one before reported a blocked SetPassThroughButtons on a map pin, and
    -- v1.11.0 is what added that EnableMouse call. No taint log was taken, so the mechanism is
    -- inferred from that window alone. Same deferral as UI/Blizzard.lua. This does NOT reopen
    -- the exoneration above: that one was measured against the 2026-07-30 report, which
    -- reproduced with this hook never installed and before the EnableMouse call existed.
    local function onMapToggle()
        if Visibility._mapPending then return end
        Visibility._mapPending = true
        C_Timer.After(0, function()
            Visibility._mapPending = nil
            Visibility:Apply()
        end)
    end
    hooksecurefunc(WorldMapFrame, "Show", onMapToggle)
    hooksecurefunc(WorldMapFrame, "Hide", onMapToggle)
end

-- How many quest and campaign rows the last render drew. NIL until a render has actually
-- counted, so the empty rule cannot hide a tracker on the strength of a question nobody has
-- answered yet - a login reads nil, which is not zero, and the tracker stays up.
local questRows

-- The manual hide is folded in here so one function owns every reason the tracker is not
-- on screen, and /eqot toggle never has to fight an event that repaints it.
--
-- The reason comes back with the answer because ONE of them, the empty rule, still needs the
-- tracker to keep rendering while it is hidden - see Tracker:Render. It is tested LAST so any
-- other reason wins the label, or a combat hide would let the render through as well.
local function shouldHide(f)
    if f._eqotUserHidden then return true, "user" end
    local g = cfg()
    if not g then return false end
    if g.hideInCombat     and inCombat()                                then return true, "combat" end
    if instanceHides(g)                                                 then return true, "instance" end
    if g.hideInMythicPlus and inMythicPlus()                            then return true, "mythicplus" end
    if g.hideInPetBattles and inPetBattle()                             then return true, "petbattle" end
    if g.hideWhileResting and IsResting and IsResting()                 then return true, "resting" end
    if g.hideOnMapOpen    and WorldMapFrame and WorldMapFrame:IsShown() then return true, "map" end
    if g.hideWhenNoQuests and questRows == 0                            then return true, "noquests" end
    return false
end

-- The hide below owns alpha 0 and the opacity option owns every alpha a SHOWN tracker has, so
-- the two can never disagree about the frame.
-- Fade Duration and Mouseover Hold in seconds when the profile holds no usable value, then each slider's top.
local FADE_TIME  = 0.2
local HOLD_TIME  = 0.5
local MAX_FADE   = 2
local MAX_HOLD   = 5
local HOVER_POLL = 0.05
-- A faded tracker still takes clicks, so no stored value may make it invisible.
local MIN_ALPHA  = 0.1

-- bg is how far Background on Mouseover has taken the fill, 0 at rest and 1 under the mouse.
-- wakeUntil is when a pulse's stay at full opacity ends, fightUntil the same after a fight with Full opacity in combat.
-- items is how far Show quest item buttons only on mouseover has brought the buttons in, 1 while the box is off.
local fade = { current = 1, over = false, leftAt = nil, poll = 0, bg = 0, wakeUntil = nil, fightUntil = nil, items = 1,
    pad = false }
local focusRow, focusQuestID
local exemptRow, exemptButton
local driver
-- Set while a combat event's Apply runs, so the fight's start and end fade rather than jump.
local turning = false

local function appearance()
    return ns:GetModule("DB"):Tracker()
end

local function fadeLevel()
    local t = appearance()
    local a = t and tonumber(t.trackerAlpha)
    if not a or a >= 1 then return 1 end
    return math.max(MIN_ALPHA, a)
end

local function hoverOn()
    local t = appearance()
    return not (t and t.trackerAlphaHover == false)
end

local function focusOn()
    local t = appearance()
    return not (t and t.trackerAlphaFocus == false)
end

-- Hide tracker in combat wins, so the box acts only while that rule is off.
local function combatOn()
    local t, g = appearance(), cfg()
    return t ~= nil and t.trackerAlphaCombat == true and not (g and g.hideInCombat)
end

local function seconds(key, default, max)
    local t = appearance()
    local v = t and tonumber(t[key])
    if not v or v ~= v then return default end
    return math.max(0, math.min(max, v))
end

local function fadeTime() return seconds("fadeDuration", FADE_TIME, MAX_FADE) end
local function holdTime() return seconds("fadeHoldTime", HOLD_TIME, MAX_HOLD) end

local function bgHoverLevel()
    local t = appearance()
    local a = t and tonumber(t.backgroundHoverAlpha)
    if a and a > 0 then return a end
    return nil
end

local function itemsOnHover()
    local t = appearance()
    return t ~= nil and t.itemButtonsOnMouseover == true
end

-- For the fade, for Background on Mouseover, which also works at full opacity, or for the item buttons, and
-- while the gamepad's cursor is in the tracker.
local function wantsHover()
    if fade.pad then return true end
    return (fadeLevel() < 1 and hoverOn()) or bgHoverLevel() ~= nil or itemsOnHover()
end

local function over(r)
    return r ~= nil and r:IsVisible() and r:IsMouseOver() and true or false
end

local function overBar(sf)
    return sf ~= nil and over(sf.ScrollBar or sf.scrollBar)
end

-- Only what is drawn counts, so the empty part of the frame below the last quest does not bring
-- the tracker up. The drag strip counts wherever it sits, the bottom edge included, since it holds
-- the buttons. The quest list is the scroll viewport clipped to the content laid out in it.
local function mouseOverDrawn(f)
    if f._eqotMinimized then return over(f.drag) end
    if over(f.drag) or over(f.scenarioContainer) or over(f.eventsRegion) then return true end
    if over(f.tabStrip) then return true end
    if over(f.scroll) and over(f.content) then return true end
    local heads = f.stickyBand and f.stickyBand.heads
    if heads and (over(heads[1]) or over(heads[2])) then return true end
    local zoneHeads = f.stickyBand and f.stickyBand.zoneHeads
    if zoneHeads and (over(zoneHeads[1]) or over(zoneHeads[2]) or over(zoneHeads[3])) then return true end
    if overBar(f.scroll) or overBar(f.eventsScroll) then return true end
    -- A grip at alpha 0, locked or on a fitted Grow box, still reads as visible.
    return over(f.grip) and f.grip:GetAlpha() > 0
end

-- The gamepad's cursor in the list counts as the mouse over it.
local function held()
    if fade.pad then return true end
    return fade.over or (fade.leftAt ~= nil and GetTime() - fade.leftAt < holdTime())
end

local function woken()
    return fade.wakeUntil ~= nil and GetTime() < fade.wakeUntil
end

local function afterFight()
    return combatOn() and fade.fightUntil ~= nil and GetTime() < fade.fightUntil
end

local function combatFull()
    return combatOn() and (inCombat() or afterFight())
end

local function fadeTarget()
    local level = fadeLevel()
    if level >= 1 then return 1 end
    if fade.pad then return 1 end
    if (hoverOn() and held()) or woken() or combatFull() then
        return 1
    end
    return level
end

local function bgTarget()
    return (bgHoverLevel() ~= nil and held()) and 1 or 0
end

local function itemsTarget()
    if not itemsOnHover() then return 1 end
    return held() and 1 or 0
end

local function setItems(v)
    if fade.items == v then return end
    fade.items = v
    local IB = ns:GetModule("ItemButtons")
    if IB and IB.SetReveal then IB:SetReveal(v) end
end

-- Repaints the backdrop alone, and only on a change. A render between two steps reads fade.bg too.
local function setBackground(v)
    if fade.bg == v then return end
    fade.bg = v
    local Tracker = ns:GetModule("Tracker")
    if Tracker and Tracker.PaintBackground then Tracker:PaintBackground() end
end

-- Takes the level at once rather than animating from wherever the last fade left off, unless keep
-- leaves it for the driver to step. Every Apply that leaves the tracker shown lands here, so combat
-- or a map toggle also ends a mouseover hold early.
local function settle(f, keep)
    fade.over = wantsHover() and mouseOverDrawn(f)
    fade.leftAt = nil
    if not keep then fade.current = fadeTarget() end
    setBackground(bgTarget())
    setItems(itemsTarget())
    return fade.current
end

local function stepFade(_, elapsed)
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if not f then return end
    fade.poll = fade.poll - elapsed
    if fade.poll <= 0 then
        fade.poll = HOVER_POLL
        local now = mouseOverDrawn(f)
        if fade.over and not now then fade.leftAt = GetTime() end
        fade.over = now
    end
    -- A Fade Duration of 0 takes each target at once.
    local span = fadeTime()
    local step = span > 0 and elapsed / span or 1
    local bg, bgTo = fade.bg, bgTarget()
    if bg ~= bgTo then
        if bg < bgTo then setBackground(math.min(bgTo, bg + step)) else setBackground(math.max(bgTo, bg - step)) end
    end
    local items, itemsTo = fade.items, itemsTarget()
    if items ~= itemsTo then
        if items < itemsTo then setItems(math.min(itemsTo, items + step)) else setItems(math.max(itemsTo, items - step)) end
    end
    local cur, target = fade.current, fadeTarget()
    if cur ~= target then
        if cur < target then cur = math.min(target, cur + step) else cur = math.max(target, cur - step) end
        fade.current = cur
        f:SetAlpha(cur)
    end
    -- With no mouseover rule to poll for, only a pulse or the hold after a fight keeps the driver, so it stops once
    -- the tracker is back at its level. The fight itself needs none: its end runs Apply.
    if driver and not wantsHover() and not woken() and not afterFight() and cur == target then driver:Hide() end
end

-- Runs only while a shown tracker polls the mouse, a pulse, a fight or the hold after one keeps it up, or it has not
-- reached its level, so the default costs nothing.
local function syncDriver(visible)
    if visible and (wantsHover() or woken() or (fadeLevel() < 1 and combatFull()) or fade.current ~= fadeTarget()) then
        if not driver then
            driver = CreateFrame("Frame")
            driver:SetScript("OnUpdate", stepFade)
        end
        driver:Show()
    elseif driver then
        driver:Hide()
    end
end

local function canExempt(r)
    return r ~= nil and r.SetIgnoreParentAlpha ~= nil
end

-- The focused quest's row ignores the tracker's alpha, so it stays solid while the rest fades.
-- Its item button is secure and nobody has measured this call on one in combat, so it is exempt
-- out of combat only. PLAYER_REGEN_DISABLED runs Apply before the lockdown to drop it, and no
-- call reaches the button while the lockdown is up.
local function syncExempt(visible)
    local row = (visible and fadeLevel() < 1 and focusOn()) and focusRow or nil
    if minimized() then row = nil end
    local button
    if row and not inCombat() then
        local IB = ns:GetModule("ItemButtons")
        button = IB and IB.buttons and IB.buttons[focusQuestID]
    end
    if exemptRow ~= row then
        if canExempt(exemptRow) then exemptRow:SetIgnoreParentAlpha(false) end
        if canExempt(row) then row:SetIgnoreParentAlpha(true) end
        exemptRow = row
    end
    if exemptButton ~= button and not InCombatLockdown() then
        if canExempt(exemptButton) then exemptButton:SetIgnoreParentAlpha(false) end
        if canExempt(button) then button:SetIgnoreParentAlpha(true) end
        exemptButton = button
    end
end

-- Every mouse and wheel a hidden tracker let go of, so a show hands back exactly those.
local tookMouse, tookWheel = {}, {}

-- An alpha-0 frame still takes the mouse (GitHub issue 7). Secure buttons answer to ItemButtons,
-- so their branch is skipped. The client refused EnableMouse on a secure button in a fight
-- (2026-11-14) and the API docs mark EnableMouseWheel protected too, so a protected frame waits
-- for PLAYER_REGEN_ENABLED's Apply while the walk goes on into its children.
local function release(...)
    local locked = InCombatLockdown()
    for i = 1, select("#", ...) do
        local r = select(i, ...)
        local protected, explicit = r:IsProtected()
        if not explicit then
            if not (locked and protected) then
                if r:IsMouseEnabled() then
                    r:EnableMouse(false)
                    tookMouse[r] = true
                end
                if r:IsMouseWheelEnabled() then
                    r:EnableMouseWheel(false)
                    tookWheel[r] = true
                end
            end
            release(r:GetChildren())
        end
    end
end

local function giveBack(took, enable)
    local locked = InCombatLockdown()
    for r in pairs(took) do
        if not (locked and r:IsProtected()) then
            r[enable](r, true)
            took[r] = nil
        end
    end
end

local function restore()
    giveBack(tookMouse, "EnableMouse")
    giveBack(tookWheel, "EnableMouseWheel")
end

local BODY = { "scenarioContainer", "tabStrip", "eventsRegion", "stickyBand", "scroll" }

-- A login while minimized sweeps from the header icons, before the list is built.
local function releaseBody(f)
    for _, key in ipairs(BODY) do
        if f[key] then release(f[key]) end
    end
end

-- A real Hide until a secure button has been built or the tracker was handed to the Gamepad UI, and
-- alpha from then on for the rest of the session - both latch, so this is not scoped to combat. The
-- alpha-0 tracker lets go of every mouse and wheel, a fight holding the protected ones to its end, and
-- Tracker:IsClickThrough gates every handler.
local function setVisible(f, visible)
    local IB = ns:GetModule("ItemButtons")
    -- The alpha-only path fires no OnHide, so the frame's own hook cannot catch this one
    if not visible then
        ns.Util.Tooltip():Hide()
        fade.wakeUntil = nil
        fade.fightUntil = nil
    end
    f:SetAlpha(visible and settle(f, turning and not f._eqotHidden and combatOn()) or 0)
    f._eqotHidden = (not visible) or nil
    -- Hiding for real once a secure button has been built strands the frame: Show is
    -- protected in combat too, so a toggle mid-fight set alpha on a frame that was never
    -- coming back, and printed nothing. Alpha carries every hide from then on and the frame
    -- stays shown, which is the one state combat can always undo.
    if visible then
        if not (IB and IB.Locked and IB:Locked()) then f:Show() end
    elseif not (IB and IB.HasSecureButtons and IB:HasSecureButtons()) and not padHanded() then
        f:Hide()
    end
    local folded = minimized()
    if IB and IB.SetMouseSuspended then IB:SetMouseSuspended(not visible or folded) end
    local Tracker = ns:GetModule("Tracker")
    if Tracker and Tracker.SetScrollInputSuspended then
        Tracker:SetScrollInputSuspended(not visible or folded)
    end
    if visible then restore() else release(f) end
    if visible and folded then releaseBody(f) end
    -- After the sweep or the give back, so a lock changed while hidden wins over what was recorded.
    if Tracker and Tracker.ApplyGripInput then Tracker:ApplyGripInput() end
    syncDriver(visible)
    syncExempt(visible)
end

-- A render or another addon's header icon can build a part while the tracker is hidden.
function Visibility:ReleaseInput()
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if f and f._eqotHidden then release(f) end
    if f and not f._eqotHidden and minimized() then releaseBody(f) end
end

function Visibility:Apply()
    -- Still reachable from the General tab's hide rules, and the map hook it installs would
    -- serve a tracker window that does not exist.
    if ns:IsStandingDown("Visibility") then return end
    ensureMapHook()
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if not f then return end

    local wasHidden   = f._eqotHidden
    local M = ns:GetModule("Minimize")
    if M then M:Update(minimizeRule(cfg())) end
    local hidden, why = shouldHide(f)
    -- Before setVisible, whose hover read asks whether the list is folded.
    if Tracker.ApplyMinimized then Tracker:ApplyMinimized() end
    setVisible(f, not hidden)
    ns:GetModule("API"):NotifyLayout()
    -- A hide or a fold lets go of the gamepad.
    local GamepadNav = ns:GetModule("GamepadNav")
    if GamepadNav then GamepadNav:Refresh() end

    -- Two states need the tracker to keep rendering while it is off screen, and both belong to
    -- the empty rule. The hide itself, because the render IS what counts the quests and a
    -- tracker that stopped counting could never notice the quest meant to bring it back. And a
    -- Show the secure lock REFUSED: setVisible drops it silently while combat is up once a
    -- scenario spell button has armed the latch, which leaves the frame off screen with no
    -- reason recorded against it and would otherwise stop the count until the fight ended.
    local ruleOn = (cfg() or {}).hideWhenNoQuests
    f._eqotRenderWhileHidden = ((hidden and why == "noquests")
        or (ruleOn and not hidden and not f:IsShown())) or nil

    -- A render that ran while hidden laid the rows out against a frame with no resolvable top,
    -- so its item buttons hid rather than guessing at an anchor. Coming back on screen has to
    -- ask for one more pass or that row keeps its empty gutter until an unrelated quest event.
    if not hidden and (wasHidden or f._eqotPendingRender) then
        f._eqotPendingRender = nil
        Tracker:Refresh()
    elseif f._eqotRenderWhileHidden and f._eqotPendingRender then
        f._eqotPendingRender = nil
        Tracker:Refresh()
    end
end

-- The first count of a session may not HIDE, only record. Tracker:OnEnable renders at
-- PLAYER_LOGIN and a quest log that has not streamed in yet answers a real zero that reads
-- exactly like an empty one, so a full log would blink out and back at every login. The zero is
-- DROPPED rather than stored, leaving the count at nil, so a genuinely empty log still hides on
-- the next render rather than never.
local firstCount = true

-- Called at the end of every render. Only the zero boundary can change what the rule answers,
-- so a log going from four quests to three does not re-apply anything.
function Visibility:SetQuestRows(n)
    -- Render-driven, so IsModuleDisabled's OnEnable gate never reaches it and this asks for
    -- itself, the way UI/WidgetBlock.lua and UI/ScenarioSpells.lua do. Without it /eqot disable
    -- all hides the tracker on the first empty feed and then NEVER re-applies, because OnEnable
    -- was skipped and no event is left to call Apply - safe mode would blank the one thing a
    -- taint bisection needs to look at.
    if ns:IsModuleDisabled("Visibility") then return end

    -- nil means "never counted", and it restores that state in BOTH halves: the count and the
    -- guard below, so anything returning to the login state gets a login's protection.
    if n == nil then
        questRows, firstCount = nil, true
        return
    end

    if firstCount then
        firstCount = false
        if n == 0 then return end
    end

    local was = questRows
    questRows = n
    if was == n then return end
    local g = cfg()
    if not (g and g.hideWhenNoQuests) then return end
    if was ~= nil and (was == 0) == (n == 0) then return end
    self:Apply()
end

-- The options call this rather than Apply, which would rerun every hide rule on each tick of a
-- slider drag.
function Visibility:ApplyFade()
    if not self._started then return end
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if not f then return end
    local visible = not f._eqotHidden
    if visible then f:SetAlpha(settle(f)) end
    syncDriver(visible)
    syncExempt(visible)
end

-- Called by Tracker:Render after ItemButtons:Commit, so the button looked up here is the one this
-- pass settled rather than one Commit is about to pool.
function Visibility:SetFocus(row, questID)
    if not self._started then return end
    focusRow, focusQuestID = row, questID
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    syncExempt(f ~= nil and not f._eqotHidden)
end

-- A pulse brings a faded tracker up to full for secs, then it fades back over Fade Duration.
function Visibility:Wake(secs)
    if not self._started then return end
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if not f or f._eqotHidden or fadeLevel() >= 1 then return end
    fade.wakeUntil = GetTime() + secs
    syncDriver(true)
end

-- The driver, still running for the wake, fades the tracker back.
function Visibility:EndWake()
    fade.wakeUntil = nil
end

-- While the gamepad's cursor is in the tracker. Letting go starts the Mouseover Hold, as the mouse leaving does.
function Visibility:SetPadHold(v)
    v = v and true or false
    if fade.pad == v then return end
    fade.pad = v
    if not v then fade.leftAt = GetTime() end
    if not self._started then return end
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if f and not f._eqotHidden then syncDriver(true) end
end

-- The tracker's skin pass reads this on every render, so a render under the mouse keeps the fill.
function Visibility:BackgroundHover()
    return fade.bg
end

function Visibility:FadeLine()
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    local bgLevel = bgHoverLevel()
    local t = appearance()
    local Row = ns:GetModule("Row")
    return ("fade: opacity %.2f, mouseover %s, in combat %s, focused quest %s, background on mouseover %s, hold %.1fs, fade %.1fs | now %.2f, background %.2f, item buttons %s %.2f, over %s, woken %s, after fight %s, driver %s | fade other quests %s, lit %s | exempt quest %s, item button %s | ignore parent alpha %s")
        :format(fadeLevel(), hoverOn() and "on" or "off", combatOn() and "on" or "off", focusOn() and "on" or "off",
                bgLevel and ("%.2f"):format(bgLevel) or "off", holdTime(), fadeTime(),
                fade.current, fade.bg, itemsOnHover() and "on mouseover" or "shown", fade.items,
                tostring(fade.over), tostring(woken()), tostring(afterFight()),
                (driver and driver:IsShown()) and "running" or "idle",
                (t and t.fadeOtherQuests == true) and "on" or "off", (Row and Row.Lit and Row:Lit()) and "yes" or "no",
                exemptRow and tostring(focusQuestID) or "none",
                exemptButton and "yes" or "no",
                canExempt(f) and "supported" or "unsupported")
end

function Visibility:IsRuleHiding()
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    if not f then return false end
    local was = f._eqotUserHidden
    f._eqotUserHidden = nil
    local hidden = shouldHide(f)
    f._eqotUserHidden = was
    return hidden
end

-- The rule's own input, so a "my tracker vanished" report names the count rather than arguing
-- about it. "never counted" is the login state and reads differently from a real zero.
function Visibility:QuestRowsLine()
    return ("empty rule: %s | quest rows %s"):format(
        tostring((cfg() or {}).hideWhenNoQuests),
        questRows == nil and "never counted" or tostring(questRows))
end

local function count(set)
    local n = 0
    for _ in pairs(set) do n = n + 1 end
    return n
end

function Visibility:DebugLine()
    local g = cfg() or {}
    local Tracker = ns:GetModule("Tracker")
    local f = Tracker and Tracker.frame
    local kind
    if IsInInstance then kind = select(2, IsInInstance()) end
    return ("visibility: ruleHide=%s | cfg combat=%s inst=%s (dungeons=%s raids=%s scenarios=%s pvp=%s) m+=%s map=%s pet=%s rest=%s | now combat=%s inst=%s (%s) m+=%s pet=%s rest=%s map=%s | frame %s alpha=%.2f pending=%s | released %d mouse, %d wheel | %s")
        :format(tostring(self:IsRuleHiding()),
                tostring(g.hideInCombat), tostring(g.hideInInstances),
                tostring(g.hideInstanceDungeons ~= false), tostring(g.hideInstanceRaids ~= false),
                tostring(g.hideInstanceScenarios ~= false), tostring(g.hideInstancePvP ~= false),
                tostring(g.hideInMythicPlus), tostring(g.hideOnMapOpen),
                tostring(g.hideInPetBattles), tostring(g.hideWhileResting),
                tostring(inCombat()),
                tostring(IsInInstance and (IsInInstance()) or false), tostring(kind),
                tostring(inMythicPlus()), tostring(inPetBattle()),
                tostring(IsResting and IsResting() and true or false),
                tostring(WorldMapFrame and WorldMapFrame:IsShown() or false),
                f and (f:IsShown() and "shown" or "hidden") or "none",
                f and f:GetAlpha() or -1,
                tostring((f and f._eqotPendingRender) and true or false),
                count(tookMouse), count(tookWheel),
                self:QuestRowsLine())
end

function Visibility:OnEnable()
    -- ApplyFade and SetFocus ask this rather than IsModuleDisabled, so /eqot enable and disable wait
    -- for the reload they ask for. Enabled live, the item button would be exempted with no combat
    -- listener to drop it before the lockdown.
    self._started = true
    local Events = ns:GetModule("Events")
    local function apply() self:Apply() end
    -- turning must not outlive the event, even when Apply raises.
    local function turn()
        turning = true
        local ok, err = pcall(self.Apply, self)
        turning = false
        if not ok then error(err, 0) end
    end

    Events:On("PLAYER_REGEN_DISABLED", function()
        Visibility._inCombat = true
        fade.fightUntil = nil
        turn()
    end)
    Events:On("PLAYER_REGEN_ENABLED", function()
        Visibility._inCombat = false
        fade.fightUntil = combatOn() and GetTime() + holdTime() or nil
        turn()
    end)
    Events:On("CHALLENGE_MODE_START",     apply)
    Events:On("CHALLENGE_MODE_COMPLETED", apply)
    Events:On("PLAYER_UPDATE_RESTING",    apply)
    if ns.Has.PetBattles then
        Events:On("PET_BATTLE_OPENING_START", apply)
        Events:On("PET_BATTLE_CLOSE",         apply)
    end

    -- The map frame is load-on-demand, so ensureMapHook retries here rather than at load.
    Events:On("PLAYER_ENTERING_WORLD", apply)

    self:Apply()
end
