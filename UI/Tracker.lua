local _, ns = ...

local Tracker = ns:RegisterModule("Tracker", {})
local L       = ns.L

local CONTENT_PAD      = 4
local SCROLLBAR_GUTTER = 26
local TAB_STRIP_H      = 18
local MAX_TABS         = 3
local GRIP_SIZE        = 14
local GOLD_R, GOLD_G, GOLD_B = 0.92, 0.72, 0.02
local HEADER_ICON_SZ   = 13
local MINIMIZE_TEX     = "Interface\\AddOns\\EQObjectiveTracker\\Media\\Textures\\minimize.tga"
local EXPAND_TEX       = "Interface\\AddOns\\EQObjectiveTracker\\Media\\Textures\\expand.tga"
local REFRESH_THROTTLE = 0.25
Tracker.MAX_TABS = MAX_TABS

local WQ_PIN_FRACTION  = 0.40
local PINNED_GROUP     = "worldquests"
local CONTAINER_GROUP  = "scenarios"
-- Registered by Quests on retail and QuestsClassic on Classic, so its own groups list is what
-- names the sections the empty rule counts - campaign and quests on one flavor, quests on the
-- other. Never a hardcoded pair here.
local QUEST_PROVIDER   = "quests"

-- The template's bar is 16 px wide. Scroll Bar Width below that draws a slim bar of its own size.
local STOCK_BAR_W = 16
local SLIM_GAP    = 2

local function slimBarWidth(cfg)
    local w = tonumber(cfg and cfg.scrollBarWidth)
    if not w or w >= STOCK_BAR_W then return nil end
    return math.max(2, math.floor(w + 0.5))
end

-- Hiding the bar reclaims its gutter for text, so the inset is a function of the
-- setting rather than a constant.
local function scrollGutter(cfg)
    if cfg and cfg.hideScrollBar == true then return CONTENT_PAD * 2 end
    local slim = slimBarWidth(cfg)
    if slim then return SLIM_GAP + slim + CONTENT_PAD end
    return SCROLLBAR_GUTTER
end

-- The pinned region reserves its header plus a 2px gap before its own scroll area.
-- Derived rather than a constant so it tracks the section header height.
local function headerBand()
    return ns:GetModule("Sections"):Height() + 2
end
local MIN_W, MIN_H     = 200, 100
local MAX_W, MAX_H     = 600, 2000

local function frameScale(f)
    local s = f and f:GetScale()
    if not s or s <= 0 then return 1 end
    return s
end

-- Offsets are stored in UIParent units but SetPoint reads them in the frame's own scaled
-- space, so they are divided back out. Without this the tracker slides across the screen
-- as the scale slider moves instead of growing in place.
function Tracker:_ApplyPosition(anchor, relativePoint, x, y)
    local f = self.frame
    if not f then return end
    -- Every caller passes the saved anchor, which describes the full box.
    if f._foldLaid and (f._growthMode or "fixed") == "fixed" then
        local Growth = ns:GetModule("Growth")
        anchor, relativePoint, x, y = Growth:AnchorFor(f._foldLaid, anchor,
            Growth:SavedRect(ns:GetModule("DB"):Tracker(), f))
    end
    local scale = frameScale(f)
    f:ClearAllPoints()
    f:SetPoint(anchor or "CENTER", UIParent, relativePoint or anchor or "CENTER",
               (x or 0) / scale, (y or 0) / scale)
    ns:GetModule("API"):NotifyLayout()
end

local function applyScaleWhenSafe() Tracker:ApplyScale() end

-- A secure quest-item button makes every size and anchor call on the frames ABOVE it
-- protected, not just the button. Once one has ever been built the whole chain stays that
-- way for the session, so each such call asks this first and defers instead of erroring.
local function secureLocked()
    local IB = ns:GetModule("ItemButtons")
    return (IB and IB.Locked and IB:Locked()) and true or false
end

-- The sort button sits 4 px in from the left edge and the filter button after it, each with a 3 px
-- gap. The x for the filter button, or with pastFilter the x just past both, where the quest log
-- count goes, with the move bar's check after it.
local function leftButtonX(cfg, pastFilter)
    local x = 4
    local step = Tracker:ButtonSize(cfg) + 3
    if cfg and cfg.showSortButton == true then x = x + step end
    if pastFilter and cfg and cfg.showFilterButton == true then x = x + step end
    return x
end

local function barAtBottom(cfg)
    return cfg ~= nil and cfg.buttonBarBottom == true
end

-- Grow upward keeps the bottom edge still, so the grip sizes from the top corner there.
local function gripAtTop(cfg)
    local Growth = ns:GetModule("Growth")
    return Growth ~= nil and Growth:GripCorner(cfg) == "TOPRIGHT"
end

-- Button Size, held to its slider's 10 to 24. Anything that is not a number reads as the default.
function Tracker:ButtonSize(cfg)
    local s = tonumber(cfg and cfg.buttonSize)
    if not s or s ~= s then return HEADER_ICON_SZ end
    return math.max(10, math.min(24, math.floor(s + 0.5)))
end

local function stripHeight(cfg)
    return Tracker:ButtonSize(cfg) + 1
end

-- How far the content starts below the frame's top: the drag strip's height while it sits there, or
-- the corner grip's room while the grip sits there, whichever is taller.
local function stripInset(cfg)
    if gripAtTop(cfg) then
        if barAtBottom(cfg) then return GRIP_SIZE + 2 end
        return math.max(stripHeight(cfg), GRIP_SIZE + 2)
    end
    if barAtBottom(cfg) then return 0 end
    return stripHeight(cfg)
end

-- The list's room above the box's bottom: the corner grip's, or a taller bar's while it sits there.
-- With the grip at the top (Grow upward), only the bar's or a 2 px pad.
local function bottomInset(cfg)
    if gripAtTop(cfg) then return barAtBottom(cfg) and stripHeight(cfg) + 2 or 2 end
    if barAtBottom(cfg) then return math.max(GRIP_SIZE, stripHeight(cfg)) + 2 end
    return GRIP_SIZE + 2
end

-- A minimized box keeps the edge a Grow box grows from, or under Fixed size the edge its bar sits on.
local function foldEdge(cfg, f)
    local mode = f._growthMode or "fixed"
    if mode ~= "fixed" then return mode end
    return barAtBottom(cfg) and "up" or "down"
end

local function foldedHeight(cfg)
    return stripHeight(cfg) + 2
end

-- The tracker's own mouseover holds this long too (UI/Visibility.lua).
local BAR_HOLD = 0.5

local function concealBar(f)
    f.drag:SetScript("OnUpdate", nil)
    f._barShown, f._barLeft = nil, nil
    Tracker:PaintBarButtons()
end

local function watchBar(drag)
    local f = Tracker.frame
    if drag:IsMouseOver() then
        f._barLeft = nil
        return
    end
    local now = GetTime()
    f._barLeft = f._barLeft or now
    if now - f._barLeft < BAR_HOLD then return end
    concealBar(f)
end

-- Every button sits inside the strip, so one watch on the strip's rect covers moving between them.
local function revealBar(f)
    local cfg = ns:GetModule("DB"):Tracker()
    if not (cfg and cfg.buttonsOnMouseover == true) then return end
    f._barShown, f._barLeft = true, nil
    Tracker:PaintBarButtons()
    f.drag:SetScript("OnUpdate", watchBar)
end

-- Above the drag handle's frame level so the handle does not eat the click. A tooltip given as a
-- function is read on each hover, for text that names a setting's current value, and a second
-- value it returns is drawn under it as a wrapped gray hint.
local function makeHeaderIcon(f, texture, tooltip, onClick, anchor)
    local b = CreateFrame("Button", nil, f)
    b:SetSize(HEADER_ICON_SZ, HEADER_ICON_SZ)
    b:SetFrameLevel(f:GetFrameLevel() + 10)
    local tex = b:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    tex:SetTexture(texture)
    tex:SetAlpha(0.85)
    b.icon = tex
    b:SetScript("OnEnter", function(btn)
        if Tracker:IsClickThrough() then return end
        revealBar(f)
        tex:SetAlpha(1)
        local text, hint = tooltip, nil
        if type(text) == "function" then text, hint = text() end
        if not text then return end
        local tip = ns.Util.Tooltip()
        tip:SetOwner(btn, anchor or "ANCHOR_BOTTOMLEFT")
        tip:AddLine(text)
        if hint then tip:AddLine(hint, 0.7, 0.7, 0.7, true) end
        tip:Show()
    end)
    b:SetScript("OnLeave", function()
        tex:SetAlpha(0.85)
        ns.Util.Tooltip():Hide()
    end)
    b:SetScript("OnClick", function(btn)
        if Tracker:IsClickThrough() then return end
        onClick(btn)
    end)
    return b
end

-- The Tracker tab's own list, so the button's menu and the Sort Order dropdown offer the same
-- orders in the same words.
local function sortOptions()
    local Options = ns:GetModule("Options")
    return Options and Options.SORT_OPTIONS
end

function Tracker:SortLine()
    local cfg  = ns:GetModule("DB"):Tracker()
    local mode = cfg and cfg.sortMode or "zone"
    local name = mode
    for _, o in ipairs(sortOptions() or {}) do
        if o.value == mode then name = o.label end
    end
    if cfg and cfg.sortReverse and ns:GetModule("Sort"):Reversible(mode) then
        name = L["%s (reversed)"]:format(name)
    end
    return L["Sort Order: %s"]:format(name)
end

-- The sort button's second tooltip line, while the order in use has a reverse
function Tracker:SortHint()
    local cfg = ns:GetModule("DB"):Tracker()
    if ns:GetModule("Sort"):Reversible(cfg and cfg.sortMode or "zone") then
        return L["Click the current order again to reverse it."]
    end
    return nil
end

function Tracker:OpenSortMenu(owner)
    local Options = ns:GetModule("Options")
    local options = sortOptions()
    if not (options and Options.ui) then return end
    local items = { { kind = "title", text = self:SortLine() } }
    for _, o in ipairs(options) do
        local value = o.value
        items[#items + 1] = { text = o.label, onClick = function()
            local cfg = ns:GetModule("DB"):Tracker()
            if not cfg then return end
            if (cfg.sortMode or "zone") == value and ns:GetModule("Sort"):Reversible(value) then
                cfg.sortReverse = not cfg.sortReverse
            else
                cfg.sortMode = value
                cfg.sortReverse = false
            end
            Tracker:Render()
            Options:RefreshIfShown("tracker")
        end }
    end
    Options.ui:ShowMenu(items, owner)
end

-- Counts only the categories the menu offers, so the funnel never lights for a box the player
-- cannot see. Walked without building a table, since every render asks.
function Tracker:FilterActive()
    local cfg = ns:GetModule("DB"):Tracker()
    local f = cfg and cfg.filters
    if not f then return false end
    -- While To-Do Mode is on it decides the zone, so the box alone lights nothing.
    local TodoMode = ns:GetModule("TodoMode")
    if f.onlyCurrentZone == true and not (TodoMode and TodoMode:IsOn(cfg)) then return true end
    local Filter, Registry = ns:GetModule("Filter"), ns:GetModule("Registry")
    if Filter and (Filter:HiddenZoneCount() > 0 or Filter:PickCount() > 0) then return true end
    if not (Filter and Registry) then return false end
    for _, c in ipairs(Filter.CATEGORIES) do
        if not Filter:Shows(cfg, c.key) and ((not c.tag) or Registry:HasTag(c.tag)) then return true end
    end
    if Filter.PLACE and Filter:OffersPlace(Registry) then
        for _, c in ipairs(Filter.PLACE) do
            if f[c.key] == false then return true end
        end
    end
    if Filter.PROGRESS and not (TodoMode and TodoMode:IsOn(cfg)) then
        for _, c in ipairs(Filter.PROGRESS) do
            if f[c.key] == false then return true end
        end
    end
    return false
end

function Tracker:PaintFilterButton()
    local b = self.frame and self.frame.filterButton
    if not (b and b.icon) then return end
    local active = self:FilterActive()
    if b._active == active then return end
    b._active = active
    if active then b.icon:SetVertexColor(GOLD_R, GOLD_G, GOLD_B) else b.icon:SetVertexColor(1, 1, 1) end
end

-- The funnel's zones: a click shows that zone alone, a Shift-click adds it to the picks or takes it off.
local function pickItems(items, pick)
    local Filter = ns:GetModule("Filter")
    local names, counts = Filter:ZoneList()
    if #names == 0 then return 0 end
    items[#items + 1] = { kind = "check", text = L["All zones"], checked = Filter:PickCount() == 0,
                          onClick = function() pick(nil) end }
    for i = 1, #names do
        local name = names[i]
        items[#items + 1] = { kind = "check", text = ("%s (%d)"):format(name, counts[i]),
                              checked = Filter:IsPicked(name),
                              onClick = function() pick(name) end }
    end
    return #names
end

-- The zones in the quest log, each ticked while not hidden. The Filters card's Hide zones button.
local function zoneItems(items, changed)
    local Filter = ns:GetModule("Filter")
    local names, counts = Filter:ZoneList()
    for i = 1, #names do
        local name = names[i]
        items[#items + 1] = { kind = "check", text = ("%s (%d)"):format(name, counts[i]),
                              checked = not Filter:HidesZone(name),
                              onClick = function(on) Filter:SetZoneHidden(name, not on); changed() end }
    end
    return #names
end

-- Built whole on every open and again after Select all, Deselect all or a zone pick, which repaint the open menu.
local function filterMenuItems(owner)
    local Options = ns:GetModule("Options")
    local cfg = ns:GetModule("DB"):Tracker()
    local Filter, Registry = ns:GetModule("Filter"), ns:GetModule("Registry")
    local f = cfg.filters
    local function changed()
        Tracker:PaintFilterButton()
        Tracker:Render()
        Options:RefreshIfShown("tracker")
    end
    local function check(c)
        return { kind = "check", text = c.label, checked = Filter:Shows(cfg, c.key),
                 onClick = function(on) Filter:SetShows(cfg, c.key, on); changed() end }
    end
    local items = { { kind = "title", text = L["Filters"] } }
    -- Left out while To-Do Mode decides the zone and progress, since the menu has no dimmed row.
    local TodoMode = ns:GetModule("TodoMode")
    local todoOn = TodoMode and TodoMode:IsOn(cfg)
    if not todoOn then
        items[#items + 1] = { kind = "check", text = L["Show only quests in current zone"],
                              checked = f.onlyCurrentZone == true,
                              onClick = function(on) f.onlyCurrentZone = on; changed() end }
    end
    items[#items + 1] = { kind = "divider" }
    local byKey, offered = {}, {}
    for _, c in ipairs(Filter.CATEGORIES) do byKey[c.key] = c end
    for _, key in ipairs(Options.FILTER_ORDER) do
        local c = byKey[key]
        if c and ((not c.tag) or Registry:HasTag(c.tag)) then
            offered[#offered + 1] = key
            items[#items + 1] = check(c)
        end
    end
    local function reshow()
        local again = filterMenuItems(owner)
        if Options.ui.RefreshMenu then Options.ui:RefreshMenu(again) else Options.ui:ShowMenu(again, owner) end
    end
    -- A category the client never offers is left unwritten, as its box was never shown.
    local function setAll(on)
        for _, key in ipairs(offered) do Filter:SetShows(cfg, key, on) end
        changed()
        reshow()
    end
    items[#items + 1] = { text = L["Select all"], onClick = function() setAll(true) end }
    items[#items + 1] = { text = L["Deselect all"], onClick = function() setAll(false) end }
    items[#items + 1] = { kind = "divider" }
    if Filter:OffersPlace(Registry) then
        for _, c in ipairs(Filter.PLACE) do items[#items + 1] = check(c) end
        items[#items + 1] = { kind = "divider" }
    end
    if not todoOn then
        for _, c in ipairs(Filter.PROGRESS) do items[#items + 1] = check(c) end
        items[#items + 1] = { kind = "divider" }
    end
    local zoneBlock = #items
    items[#items + 1] = { kind = "title", text = L["Zones"] }
    local function pick(name)
        if name and IsShiftKeyDown() then Filter:TogglePick(name) else Filter:PickZone(name) end
        changed()
        reshow()
    end
    if pickItems(items, pick) > 0 then
        items[#items + 1] = { kind = "divider" }
    else
        items[zoneBlock + 1] = nil
    end
    items[#items + 1] = { text = L["Reset filters to defaults"], onClick = function()
        Options:ResetFilters()
        changed()
    end }
    return items
end

function Tracker:OpenFilterMenu(owner)
    local Options = ns:GetModule("Options")
    local cfg = ns:GetModule("DB"):Tracker()
    local Filter, Registry = ns:GetModule("Filter"), ns:GetModule("Registry")
    if not (Options and Options.ui and Options.FILTER_ORDER and cfg and cfg.filters and Filter and Registry) then
        return
    end
    Options.ui:ShowMenu(filterMenuItems(owner), owner)
end

function Tracker:OpenZoneMenu(owner)
    local Options = ns:GetModule("Options")
    if not (Options and Options.ui) then return end
    local items = { { kind = "title", text = L["Zones"] } }
    zoneItems(items, function()
        self:PaintFilterButton()
        self:Render()
        Options:RefreshIfShown("tracker")
    end)
    Options.ui:ShowMenu(items, owner)
end

-- Every section sits on tab 1 until moved, and the strip shows only once two tabs hold a section
-- that draws, so switching tabs on with nothing moved changes nothing on screen. The scenario
-- panel is on every tab.
function Tracker:SectionTab(groupID)
    local cfg = ns:GetModule("DB"):Tracker()
    local t = cfg and cfg.sectionTab and tonumber(cfg.sectionTab[groupID])
    if t and t >= 1 and t <= MAX_TABS then return math.floor(t) end
    return 1
end

-- A hidden section, or the zone bar unless docked, never draws, so it neither earns a tab nor
-- names one.
local function drawsOnTab(Sections, id)
    if Sections:IsContainer(id) or Sections:IsHidden(id) then return false end
    if Sections:IsVirtual(id) then
        local ZoneBar = ns:GetModule("ZoneProgressBar")
        return (ZoneBar and ZoneBar:IsDocked()) and true or false
    end
    return true
end

-- The Tracker tab dims a section's tab button by this.
function Tracker:DrawsOnTab(groupID)
    return drawsOnTab(ns:GetModule("Sections"), groupID)
end

-- Era and TBC have one quest section, so a second tab could hold only the zone bar. The Tracker
-- tab offers its box by this too, so a profile with tabs on cannot show a strip nothing turns off.
-- Forever loads every retail section, but only its quests and, with Everything Quests, the zone
-- bar ever fill.
function Tracker:TabsOffered()
    if ns.IsForever() then return false end
    local Sections = ns:GetModule("Sections")
    local n = 0
    for _, id in ipairs(Sections:Known()) do
        if not (Sections:IsVirtual(id) or Sections:IsContainer(id)) then n = n + 1 end
    end
    return n >= 2
end

-- Filled in place rather than returned new, since every render asks.
local usedTabs = {}
function Tracker:TabsInUse()
    local cfg = ns:GetModule("DB"):Tracker()
    if not (cfg and cfg.showTabs == true) or not self:TabsOffered() then return nil end
    local Sections = ns:GetModule("Sections")
    for i = 1, MAX_TABS do usedTabs[i] = false end
    local n = 0
    for _, id in ipairs(Sections:Known()) do
        if drawsOnTab(Sections, id) then
            local t = self:SectionTab(id)
            if not usedTabs[t] then
                usedTabs[t] = true
                n = n + 1
            end
        end
    end
    if n < 2 then return nil end
    return usedTabs
end

-- Kept per character. A tab that no longer holds anything falls back to the first that does.
function Tracker:ActiveTab()
    local used = self:TabsInUse()
    if not used then return nil end
    local char = ns:GetModule("DB"):Char()
    local t = char and tonumber(char.activeTab)
    if t and used[t] then return t end
    for i = 1, MAX_TABS do
        if used[i] then return i end
    end
end

local function applyPendingTab()
    local t = Tracker._pendingTab
    Tracker._pendingTab = nil
    if t then Tracker:SetActiveTab(t) end
end

-- Held until the fight ends once a secure item button exists: the buttons cannot follow their
-- rows in combat. A new tab opens at its top.
function Tracker:SetActiveTab(t)
    if secureLocked() then
        self._pendingTab = t
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.activeTab", applyPendingTab)
        return
    end
    local char = ns:GetModule("DB"):Char()
    if not char then return end
    local before = self:ActiveTab()
    char.activeTab = t
    -- Read again rather than compared with t: a tab no longer in use falls back to the first in use.
    if self:ActiveTab() ~= before and self.frame and self.frame.scroll then self.frame.scroll:SetVerticalScroll(0) end
    self:Render()
end

-- The strip's look before the Section Tabs card, which Core/DB.lua's defaults repeat.
local TAB_COLORS = {
    tabLineColor         = { r = 0.92, g = 0.72, b = 0.02, a = 1 },
    tabInactiveLineColor = { r = 1,    g = 1,    b = 1,    a = 0.15 },
    tabActiveColor       = { r = 0,    g = 0,    b = 0,    a = 0.35 },
    tabInactiveColor     = { r = 0,    g = 0,    b = 0,    a = 0.15 },
    tabActiveTextColor   = { r = 1,    g = 1,    b = 1,    a = 1 },
    tabInactiveTextColor = { r = 0.6,  g = 0.6,  b = 0.6,  a = 1 },
}
-- { lowest, highest, default }, the Section Tabs card's slider ranges.
local TAB_SIZES = {
    tabHeight   = { 14, 30, TAB_STRIP_H },
    tabLineSize = { 1, 6, 2 },
    tabTextSize = { 8, 16, 10 },
}

local function tabColor(cfg, key)
    local d = TAB_COLORS[key]
    local c = ns.Util.Color(cfg[key]) or d
    return c.r or d.r, c.g or d.g, c.b or d.b, c.a or d.a
end

local function tabSize(cfg, key)
    local range = TAB_SIZES[key]
    local v = tonumber(cfg and cfg[key])
    if not v then return range[3] end
    return math.max(range[1], math.min(range[2], math.floor(v + 0.5)))
end

function Tracker:TabStripHeight()
    return tabSize(ns:GetModule("DB"):Tracker(), "tabHeight")
end

-- The strip's tabs and the Appearance preview's sample both look this way. The names follow the
-- Text card's Font and Font Outline at their own size.
function Tracker:PaintTab(b, active, cfg)
    b:SetHeight(self:TabStripHeight() - 2)
    b.line:SetHeight(tabSize(cfg, "tabLineSize"))
    b.bg:SetColorTexture(tabColor(cfg, active and "tabActiveColor" or "tabInactiveColor"))
    b.line:SetColorTexture(tabColor(cfg, active and "tabLineColor" or "tabInactiveLineColor"))
    b.text:SetTextColor(tabColor(cfg, active and "tabActiveTextColor" or "tabInactiveTextColor"))
    local Media = ns:GetModule("Media")
    local file = Media and Media:GetFontFile(cfg.font)
    local size, outline = tabSize(cfg, "tabTextSize"), cfg.fontOutline or ""
    if file and (b._font ~= file or b._fontSize ~= size or b._outline ~= outline) then
        b._font, b._fontSize, b._outline = file, size, outline
        Media:SetFont(b.text, file, size, outline)
    end
end

-- Tabs share the strip's width evenly, two pixels apart.
function Tracker:PlaceTab(strip, b, i, n, width)
    local w = (width - (n - 1) * 2) / n
    b:SetWidth(w)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", strip, "TOPLEFT", (i - 1) * (w + 2), 0)
end

function Tracker:NewTabButton(strip)
    local b = CreateFrame("Button", nil, strip)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.line = b:CreateTexture(nil, "ARTWORK")
    b.line:SetPoint("BOTTOMLEFT")
    b.line:SetPoint("BOTTOMRIGHT")
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.text:SetPoint("LEFT", 4, 1)
    b.text:SetPoint("RIGHT", -4, 1)
    b.text:SetWordWrap(false)
    b:SetScript("OnClick", function(btn)
        if Tracker:IsClickThrough() then return end
        Tracker:SetActiveTab(btn.tab)
    end)
    -- The label is cut short on a narrow tracker, so the tooltip names every section in full.
    b:SetScript("OnEnter", function(btn)
        if Tracker:IsClickThrough() or not btn._label then return end
        local tip = ns.Util.Tooltip()
        tip:SetOwner(btn, "ANCHOR_BOTTOM")
        tip:SetText(btn._label, 1, 1, 1)
        tip:Show()
    end)
    b:SetScript("OnLeave", function() ns.Util.Tooltip():Hide() end)
    return b
end

local tabNames, tabSlots = {}, {}
function Tracker:LayoutTabs(active)
    local f = self.frame
    local strip = f and f.tabStrip
    if not strip then return end
    local used = active and self:TabsInUse()
    if not used then
        strip:Hide()
        return
    end
    local Sections = ns:GetModule("Sections")
    local n = 0
    for t = 1, MAX_TABS do
        if used[t] then
            n = n + 1
            tabSlots[n] = t
        end
    end
    local cfg = ns:GetModule("DB"):Tracker() or {}
    strip:SetHeight(self:TabStripHeight())
    local width = math.max(1, (f:GetWidth() or 0) - CONTENT_PAD * 2)
    for i = 1, MAX_TABS do
        local b = strip.tabs[i]
        if i > n then
            if b then b:Hide() end
        else
            if not b then
                b = self:NewTabButton(strip)
                strip.tabs[i] = b
            end
            local t = tabSlots[i]
            wipe(tabNames)
            for _, id in ipairs(Sections:Known()) do
                if drawsOnTab(Sections, id) and self:SectionTab(id) == t then
                    tabNames[#tabNames + 1] = Sections:Title(id)
                end
            end
            local label = table.concat(tabNames, ", ")
            if b._label ~= label then
                b._label = label
                b.text:SetText(label)
            end
            b.tab = t
            self:PlaceTab(strip, b, i, n, width)
            self:PaintTab(b, t == active, cfg)
            b:Show()
        end
    end
    strip:Show()
end

-- A section on another tab joins in, in its order place, while it has popup boxes: a box is that
-- quest's only prompt, Blizzard's own being suppressed.
local onTab = {}
function Tracker:_OrderOnTab(order, active)
    if not active then return order end
    local Popups = ns:GetModule("AutoQuestPopups")
    wipe(onTab)
    for _, id in ipairs(order) do
        if self:SectionTab(id) == active or (Popups and Popups:CountFor(id) > 0) then
            onTab[#onTab + 1] = id
        end
    end
    return onTab
end

-- Icons registered through ns:GetModule("API") are built lazily here, so an addon that registers
-- before or after the frame exists lands the same way. The list is empty in the standalone
-- case. The whole run is rebuilt rather than appended to, because a de-registered icon has to
-- disappear and a re-registered one has to pick up its new texture and handler - a button
-- built once captures the spec it was made from.
function Tracker:RebuildHeaderIcons()
    local f = self.frame
    if not (f and f.headerIcons) then return end

    local specs = ns:GetModule("API"):HeaderIcons()
    f._apiIcons = f._apiIcons or {}

    local live = {}
    for i = 1, #specs do live[specs[i].id] = true end
    -- A frame cannot be destroyed, so a dropped icon is hidden and unanchored instead.
    for id, b in pairs(f._apiIcons) do
        if not live[id] then
            b:Hide()
            b:ClearAllPoints()
            f._apiIcons[id] = nil
        end
    end

    -- The cogwheel is EQOT's own and always index 1, so the API run is rebuilt after it.
    for i = #f.headerIcons, 2, -1 do f.headerIcons[i] = nil end

    for i = 1, #specs do
        local spec = specs[i]
        local b = f._apiIcons[spec.id]
        -- AddHeaderIcon stores a fresh table per call, so an id re-registered with a new
        -- texture or handler arrives as a different spec and has to be rebuilt - the button
        -- captured the spec it was made from.
        if b and b._apiSpec ~= spec then
            b:Hide()
            b:ClearAllPoints()
            f._apiIcons[spec.id] = nil
            b = nil
        end
        if not b then
            b = makeHeaderIcon(f, spec.texture, spec.tooltip, function() spec.onClick() end)
            b._apiSpec = spec
            f._apiIcons[spec.id] = b
        end
        b._dbKey = spec.dbKey
        f.headerIcons[#f.headerIcons + 1] = b
    end

    self:ApplyHeaderIcons()
    local Visibility = ns:GetModule("Visibility")
    if Visibility then Visibility:ReleaseInput() end
end

-- A strip along the grip's edge stops short of it.
local function anchorStrip(strip, edge, gripRoom)
    strip:ClearAllPoints()
    strip:SetPoint(edge .. "LEFT")
    strip:SetPoint(edge .. "RIGHT", gripRoom, 0)
end

-- The lines step away from the grip's corner, so on Grow upward the drawing turns over.
function Tracker:ApplyGrip()
    local f = self.frame
    local Growth = ns:GetModule("Growth")
    if not (f and f.grip and Growth) then return end
    local cfg = ns:GetModule("DB"):Tracker()
    local corner = Growth:GripCorner(cfg)
    local dir = corner == "TOPRIGHT" and -1 or 1
    f.grip:ClearAllPoints()
    f.grip:SetPoint(corner, -2, 2 * dir)
    for i, g in ipairs(f.gripLines or {}) do
        g:ClearAllPoints()
        g:SetPoint(corner, -2, (2 + (i - 1) * 3) * dir)
    end
    local sbBG = f.scrollBarBG
    if sbBG and sbBG._fallback then
        sbBG:SetPoint("BOTTOMRIGHT", f.bgFrame, "BOTTOMRIGHT", -2, dir > 0 and GRIP_SIZE + 2 or bottomInset(cfg))
    end
end

-- Visibility and anchoring together, because a hidden icon has to drop out of the run rather
-- than leave a gap in it - so toggling the cogwheel off slides the rest right.
function Tracker:ApplyHeaderIcons()
    local f = self.frame
    if not (f and f.headerIcons) then return end
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()

    local size = self:ButtonSize(cfg)
    local drag, edge, y, gripRoom = f.drag, "TOP", -1, 0
    if barAtBottom(cfg) then edge, y = "BOTTOM", 1 end
    if barAtBottom(cfg) ~= gripAtTop(cfg) then gripRoom = -(GRIP_SIZE + 2) end
    drag:SetHeight(stripHeight(cfg))
    f.moveBar:SetHeight(stripHeight(cfg))
    if f.moveDone then f.moveDone:SetSize(size, size) end
    anchorStrip(drag, edge, gripRoom)
    anchorStrip(f.moveBar, edge, gripRoom)

    local sort = f.sortButton
    if sort then
        sort:SetSize(size, size)
        sort:SetShown(cfg ~= nil and cfg.showSortButton == true)
        sort:ClearAllPoints()
        sort:SetPoint(edge .. "LEFT", drag, edge .. "LEFT", 4, y)
    end
    local filter = f.filterButton
    if filter then
        filter:SetSize(size, size)
        filter:SetShown(cfg ~= nil and cfg.showFilterButton == true)
        filter:ClearAllPoints()
        filter:SetPoint(edge .. "LEFT", drag, edge .. "LEFT", leftButtonX(cfg, false), y)
        self:PaintFilterButton()
    end
    local logCount = f.logCount
    if logCount then
        logCount:ClearAllPoints()
        logCount:SetPoint("LEFT", drag, "LEFT", leftButtonX(cfg, true), 0)
        -- The template itself until the buttons outgrow it, so a UI pack restyling the template still reaches it.
        if not logCount._fontSize then logCount._font, logCount._fontSize, logCount._fontFlags = logCount:GetFont() end
        local want = math.max(logCount._fontSize or 0, size - 3)
        if want == logCount._fontSize then
            if logCount._shownSize then
                logCount:SetFontObject(GameFontHighlightSmall)
                logCount._shownSize = nil
            end
        elseif logCount._font and logCount._shownSize ~= want then
            logCount:SetFont(logCount._font, want, logCount._fontFlags)
            logCount._shownSize = want
        end
    end

    local prev
    local minButton = f.minimizeButton
    if minButton then
        minButton:SetSize(size, size)
        if cfg and cfg.showMinimizeButton == true and ns:GetModule("Minimize"):Available() then
            minButton:Show()
            minButton:ClearAllPoints()
            minButton:SetPoint(edge .. "RIGHT", drag, edge .. "RIGHT", -4, y)
            prev = minButton
        else
            minButton:Hide()
        end
    end
    for i = 1, #f.headerIcons do
        local b = f.headerIcons[i]
        b:SetSize(size, size)
        if cfg and b._dbKey and cfg[b._dbKey] == false then
            b:Hide()
        else
            b:Show()
            b:ClearAllPoints()
            if prev then
                b:SetPoint("RIGHT", prev, "LEFT", -3, 0)
            else
                b:SetPoint(edge .. "RIGHT", drag, edge .. "RIGHT", -4, y)
            end
            prev = b
        end
    end
    f._lastIcon = prev
    self:ApplyGrip()
    self:LayoutMoveBar()
    self:PaintBarButtons()
    self:PaintLogCount()
end

-- Hidden buttons keep the mouse: each sits inside the strip, so entering one reveals them all. The
-- move bar's check stays drawn, the author's call.
function Tracker:PaintBarButtons()
    local f = self.frame
    if not (f and f.headerIcons) then return end
    local cfg = ns:GetModule("DB"):Tracker()
    local a = (cfg and cfg.buttonsOnMouseover == true and not f._barShown) and 0 or 1
    if f.sortButton then f.sortButton:SetAlpha(a) end
    if f.filterButton then f.filterButton:SetAlpha(a) end
    if f.logCount then f.logCount:SetAlpha(a) end
    for i = 1, #f.headerIcons do f.headerIcons[i]:SetAlpha(a) end
    local minButton = f.minimizeButton
    if minButton then
        minButton:SetAlpha(f._eqotMinimized and 1 or a)
        minButton.icon:SetTexture(f._eqotMinimized and EXPAND_TEX or MINIMIZE_TEX)
    end
end

-- Shown in move mode too, since the options window starts it, so the move bar's check moves along.
function Tracker:PaintLogCount()
    local f = self.frame
    local fs = f and f.logCount
    if not fs then return end
    local cfg = ns:GetModule("DB"):Tracker()
    local LogCount = ns:GetModule("LogCount")
    local count, cap, outside
    if cfg and cfg.showLogCount == true and LogCount then
        count, cap, outside = LogCount:Get()
    end
    if count and cap then
        -- Quests outside the limit, Warband and calling quests, follow it as +N.
        if outside and outside > 0 then
            fs:SetText(("%d/%d +%d"):format(count, cap, outside))
        else
            fs:SetText(("%d/%d"):format(count, cap))
        end
        if count >= cap then
            fs:SetTextColor(0.85, 0.27, 0.27)
        else
            fs:SetTextColor(1, 1, 1)
        end
        fs:Show()
    else
        fs:Hide()
    end
    self:LayoutMoveBar()
end

-- The list moves with the strip, so it is laid out again and its bounds change.
function Tracker:ApplyButtonBar()
    self:ApplyMinimized()
    self:ApplyHeaderIcons()
    self:Refresh()
    ns:GetModule("API"):NotifyLayout()
end

-- Blizzard's scroll bar keeps its own handlers, so a click in the invisible gutter scrolled
-- a tracker nobody could see. The bar's children are walked rather than named: the template
-- differs between flavors.
local function suspendBarInput(sf, suspended)
    local bar = sf and (sf.ScrollBar or sf.scrollBar)
    if not bar then return end
    bar:EnableMouse(not suspended)
    local kids = { bar:GetChildren() }
    for i = 1, #kids do
        if kids[i].EnableMouse then kids[i]:EnableMouse(not suspended) end
    end
end

-- The game's own range was measured stale after a resize (lists that fit read 16 and 10), so every
-- range acted on here is read off the heights instead.
local function scrollRange(sf)
    local child = sf.GetScrollChild and sf:GetScrollChild()
    if not child then return 0 end
    return math.max(0, (child:GetHeight() or 0) - (sf:GetHeight() or 0))
end

-- A list that shrinks leaves the offset past its new end, so the frame draws blank where the
-- content used to be and the section reads as empty until the player scrolls back up. Handed the
-- caller's own heights, a list that fits goes back to its top.
local function clampScroll(sf, contentH, viewH)
    if not sf then return end
    if contentH and viewH and contentH <= viewH + 0.5 then
        if (sf:GetVerticalScroll() or 0) ~= 0 then sf:SetVerticalScroll(0) end
        return
    end
    local range = scrollRange(sf)
    if (sf:GetVerticalScroll() or 0) > range then sf:SetVerticalScroll(range) end
end

local function settle(sf)
    if not sf then return end
    if sf.UpdateScrollChildRect then sf:UpdateScrollChildRect() end
    clampScroll(sf)
end

-- One frame after each pass the game is asked to measure again (its own bar reads that), and each list
-- is held to its heights. The quest list holds the secure buttons.
local function settleScrolls(f)
    if not f then return end
    settle(f.eventsScroll)
    if not secureLocked() then settle(f.scroll) end
end

function Tracker:SetScrollInputSuspended(suspended)
    local f = self.frame
    if not f then return end
    suspendBarInput(f.scroll, suspended)
    suspendBarInput(f.eventsScroll, suspended)
end

-- Expanding a section or zone near the bottom of a long list puts its rows below the viewport, so the
-- header flips to "-" and nothing else appears to happen. Scrolls only when the header is above
-- the view or its body is short of room, and never past the end.
local function scrollIntoView(f, top)
    local sf = f and f.scroll
    if not (top and sf) or secureLocked() then return end

    local viewH = sf:GetHeight() or 0
    local cur   = sf:GetVerticalScroll() or 0
    local want  = math.min(top, scrollRange(sf))
    -- One header plus a little body is the bar for "you can see that it opened".
    local need  = ns:GetModule("Sections"):Height() + 40
    if top < cur or (top + need) > (cur + viewH) then
        if want ~= cur then sf:SetVerticalScroll(want) end
    end
end

function Tracker:ScrollSectionIntoView(groupID)
    local f = self.frame
    scrollIntoView(f, f and f._sectionTop and f._sectionTop[groupID])
end

function Tracker:ScrollZoneIntoView(zoneKey)
    local f = self.frame
    scrollIntoView(f, f and f._zoneTop and f._zoneTop[zoneKey])
end

-- The gamepad's cursor can land on a row outside the view, so the list follows it, the row's whole height
-- in view where it fits.
function Tracker:ScrollRowIntoView(row)
    local f = self.frame
    if not (f and row) then return end
    local parent = row:GetParent()
    local sf
    if parent == f.content then
        if secureLocked() then return end
        sf = f.scroll
    elseif parent == f.eventsContent then
        sf = f.eventsScroll
    end
    if not sf then return end
    local top, rowTop = parent:GetTop(), row:GetTop()
    if not (top and rowTop) then return end
    local y = top - rowTop
    local rowH = row:GetHeight() or 0
    local viewH = sf:GetHeight() or 0
    local cur = sf:GetVerticalScroll() or 0
    local want = cur
    if y < cur then
        want = y
    elseif y + rowH > cur + viewH then
        want = math.min(y, y + rowH - viewH)
    end
    want = math.max(0, math.min(want, scrollRange(sf)))
    if want ~= cur then sf:SetVerticalScroll(want) end
end

-- True whenever the tracker is alpha-hidden but still on screen. Every mouse handler in the
-- tracker checks this, so a part that still has its mouse acts on nothing. It does not stop the
-- part taking the click from the world behind it: Visibility's release does that. The secure
-- buttons have no handler to gate, and a fight leaves them their mouse until it ends.
function Tracker:IsClickThrough()
    local f = self.frame
    return (f and f._eqotHidden and f:IsShown()) and true or false
end

-- Quests draw from the box's top and can stop short of its bottom (always under Fixed size), so the
-- bottom counts only while Background, Border or the move outline is on, or the drag strip sits
-- along it. Every rect here is in the frame's own units, so one factor serves.
function Tracker:ListBounds()
    local f = self.frame
    if not f or f._eqotHidden or not f:IsShown() then return nil end
    local cfg = ns:GetModule("DB"):Tracker()
    local bottom
    if cfg.showBackground or cfg.showBorder or f.moveOutline:IsShown() or barAtBottom(cfg) then
        bottom = f:GetBottom()
    else
        bottom = f.scroll:GetBottom()
        local region = f.eventsRegion
        local below = region:IsShown() and region:GetBottom()
        if bottom and below and below < bottom then bottom = below end
    end
    local left, right, top = f:GetLeft(), f:GetRight(), f:GetTop()
    -- Read off the bar, since a fight can hold the box at full size after the fold.
    if f._eqotMinimized then top, bottom = f.drag:GetTop(), f.drag:GetBottom() end
    if not (left and right and top and bottom) then return nil end
    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return left * k, right * k, top * k, bottom * k
end

-- ListBounds' height back in the frame's own units. UI/Pulse.lua sizes its edge by it.
function Tracker:DrawnHeight()
    local _, _, top, bottom = self:ListBounds()
    if not (top and bottom) then return nil end
    return (top - bottom) * UIParent:GetEffectiveScale() / self.frame:GetEffectiveScale()
end

local function renderWhenSafe() Tracker:Render() end
local function applyWQPosWhenSafe() Tracker:ApplyWorldQuestsPosition() end
local function resetPositionWhenSafe() Tracker:ResetPosition() end
local function applyContentInsetWhenSafe() Tracker:ApplyContentInset() end
local function applyGrowthWhenSafe() Tracker:ApplyGrowth() end
local function applyMinimizedWhenSafe() Tracker:ApplyMinimized() end

-- One key for the whole render, so a combat full of quest events collapses into a single
-- relayout when it ends rather than one per event.
local function deferRender()
    ns:GetModule("Events"):RunWhenOutOfCombat("eqot.deferredRender", renderWhenSafe)
end

-- Deferred on BOTH positions, and at Top the region is protected (see collapseRegion). Render skips
-- scroll:SetSize under the same lock, so growing the region in combat moved half the layout
-- and left the quest area at its old size, drawing rows past the tracker's bottom edge until
-- the fight ended. Bottom is the default, so that was the common case.
local function setRegionHeight(region, h)
    if secureLocked() then
        deferRender()
        return
    end
    region:SetHeight(h)
end

-- Re-anchors as well as scaling, or the frame keeps offsets meant for the old scale
function Tracker:ApplyScale()
    local f = self.frame
    if not f then return end
    -- Deferred rather than dropped: SetScale is protected once secure children land here,
    -- and the key collapses a whole slider drag into one call when combat ends
    if InCombatLockdown() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.applyScale", applyScaleWhenSafe)
        return
    end
    local cfg = ns:GetModule("DB"):Tracker()
    if not cfg then return end
    f:SetScale(cfg.scale or 1)
    self:_ApplyPosition(cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset)
    -- Fitted at once, before the clamp draws a box taller than its new room.
    local Growth = ns:GetModule("Growth")
    if Growth and Growth:Mode(cfg) ~= "fixed" then self:Render() end
end

-- A fitted box is not the cap, so only a resize, or Fixed size where the box is always full, writes
-- the size. Under a Grow choice the anchor is rebuilt from the edge the box grows from, since the
-- point the client re-anchors a dragged frame to is unmeasured.
function Tracker:PersistPositionAndSize(sized)
    local f = self.frame
    if not f then return end
    local cfg = ns:GetModule("DB"):Tracker()
    if not cfg then return end
    local Growth = ns:GetModule("Growth")
    -- As laid out, not as picked: a drag ended in a fight saves before a choice made in it applies.
    local mode = f._growthMode or "fixed"
    -- A minimized Fixed size box saves the full box from the edge it kept, as a Grow box does.
    if mode == "fixed" and f._foldLaid then mode, sized = f._foldLaid, false end

    if sized or mode == "fixed" then
        cfg.width = math.floor(f:GetWidth())
        -- The screen can hold a Grow box under its cap, so a width-only resize keeps the cap.
        local h = f:GetHeight()
        if mode == "fixed" or math.abs(h - (f._grabH or -1)) > 0.5 then cfg.maxHeight = math.floor(h) end
    end

    if mode ~= "fixed" then
        cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset =
            Growth:AnchorFor(mode, cfg.anchor, Growth:FullRect(f, mode, cfg.maxHeight))
    else
        local point, _, relativePoint, x, y = f:GetPoint()
        if not point then return end

        local scale = frameScale(f)
        cfg.anchor        = point
        cfg.relativePoint = relativePoint or point
        cfg.xOffset       = math.floor((x or 0) * scale + 0.5)
        cfg.yOffset       = math.floor((y or 0) * scale + 0.5)
    end

    self:_ApplyPosition(cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset)
    -- The room moves with the box, and a move fires no OnSizeChanged.
    if mode ~= "fixed" then self:Refresh() end
end

-- Leaving Fixed size converts from the box where the client draws it, so the tracker does not move,
-- and so does a load whose anchor was never converted. Between the Grow choices only a mismatched
-- anchor is rewritten, so an edge placed there never drifts.
function Tracker:ApplyGrowth(atLoad)
    local f = self.frame
    if not f then return end
    if secureLocked() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.applyGrowth", applyGrowthWhenSafe)
        return
    end
    local cfg = ns:GetModule("DB"):Tracker()
    local Growth = ns:GetModule("Growth")
    if not (cfg and Growth) then return end
    local mode = Growth:Mode(cfg)
    local laid = f._growthMode or "fixed"
    if mode == "fixed" then
        if laid ~= "fixed" then f:SetHeight(cfg.maxHeight) end
    else
        local fromFixed = laid == "fixed" and not atLoad
        if fromFixed or not (cfg.anchor or ""):find(mode == "up" and "^BOTTOM" or "^TOP") then
            cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset =
                Growth:AnchorFor(mode, cfg.anchor, Growth:SavedRect(cfg, f, fromFixed or atLoad))
            self:_ApplyPosition(cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset)
        end
    end
    f._growthMode = mode
    if atLoad then return end
    self:ApplyMinimized()
    self:ApplyHeaderIcons()
    self:ApplyContentInset()
    self:ApplyGripInput()
    self:Render()
end

-- Alpha folds the parts under the bar at once, in a fight too, and Visibility takes their mouse. The box
-- itself is sized and anchored only out of a fight's lock, so a fight can hold it full until it ends.
function Tracker:ApplyMinimized()
    local f = self.frame
    if not f then return end
    local M = ns:GetModule("Minimize")
    local want = (M and M:IsMinimized()) and true or nil
    local changed = false
    if f._eqotMinimized ~= want then
        changed = true
        f._eqotMinimized = want
        local a = want and 0 or 1
        for _, part in ipairs({ f.scenarioContainer, f.tabStrip, f.eventsRegion, f.stickyBand, f.scroll,
                                f.scrollBarBG, f.eventsScrollBarBG }) do
            part:SetAlpha(a)
        end
        self:PaintBarButtons()
        self:ApplyGripInput()
    end
    local cfg = ns:GetModule("DB"):Tracker()
    local laid = want and foldEdge(cfg, f) or nil
    if f._foldLaid ~= laid then
        if secureLocked() then
            ns:GetModule("Events"):RunWhenOutOfCombat("eqot.applyMinimized", applyMinimizedWhenSafe)
        -- A drag's drop saves first and lays the fold out after.
        elseif not (f._dragging or f._savePending) then
            changed = true
            f._foldLaid = laid
            self:_ApplyPosition(cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset)
            if laid then
                f:SetHeight(foldedHeight(cfg))
            elseif (f._growthMode or "fixed") == "fixed" then
                f:SetHeight(cfg.maxHeight)
            else
                f._growFit = true
            end
            self:Refresh()
        end
    end
    if changed then ns:GetModule("API"):NotifyLayout() end
end

function Tracker:IsLocked()
    local gen = ns:GetModule("DB"):General()
    return (gen and gen.lockTracker) and true or false
end

-- On a fitted box the grip's corner is not the cap's, so a Grow box offers it only while full.
function Tracker:ApplyGripInput()
    local f = self.frame
    if not (f and f.grip) then return end
    local Growth = ns:GetModule("Growth")
    local fixed = not Growth or Growth:Mode(ns:GetModule("DB"):Tracker()) == "fixed"
    local live = (fixed or f._sizing or self:InMoveMode()) and not self:IsLocked()
    -- A grip let go of mid-resize would never hear its release.
    if f._eqotMinimized and not f._sizing then live = false end
    f.grip:SetAlpha(live and 1 or 0)
    f.grip:EnableMouse(live and not f._eqotHidden)
end

function Tracker:ApplyLockState(startMove)
    local f = self.frame
    if not (f and f.grip) then return end
    local locked = self:IsLocked()
    if locked and f._dragging then
        pcall(f.StopMovingOrSizing, f)
        f._dragging, f._sizing = nil, nil
        self:ApplyMinimized()
    end
    self:ApplyGripInput()
    -- An unlock after load keeps move mode up until the next lock, options window or not.
    if not locked and (startMove or f._wasLocked) then f._moveSession = true end
    f._wasLocked = locked
    self:ApplyMoveMode()
end

function Tracker:InMoveMode()
    local f = self.frame
    if not f or self:IsLocked() then return false end
    if f._moveSession then return true end
    local Options = ns:GetModule("Options")
    return (Options and Options.frame and Options.frame:IsShown()) and true or false
end

local function paintDragHint(f)
    local hint = f.dragHint
    if not hint then return end
    if Tracker:InMoveMode() then
        hint:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, f._dragHover and 0.55 or 0.35)
    elseif f._dragHover and not Tracker:IsLocked() then
        hint:SetColorTexture(1, 1, 1, 0.15)
    else
        hint:SetColorTexture(1, 1, 1, 0)
    end
end

function Tracker:ApplyMoveMode()
    local f = self.frame
    if not (f and f.moveBar) then return end
    local on = self:InMoveMode()
    f.moveBar:SetShown(on)
    f.moveOutline:SetShown(on)
    paintDragHint(f)
    self:ApplyGripInput()
    -- A Grow box is full in move mode and fitted out of it.
    local Growth = ns:GetModule("Growth")
    if Growth and Growth:Mode(ns:GetModule("DB"):Tracker()) ~= "fixed" then self:Refresh() end
    ns:GetModule("API"):NotifyLayout()
end

-- The done button and label sit between the left-end buttons and the cogwheel's run, so neither
-- covers an icon. A narrow tracker truncates the label rather than wrapping it.
function Tracker:LayoutMoveBar()
    local f = self.frame
    if not (f and f.moveBar) then return end
    local done, label = f.moveDone, f.moveLabel
    local left = leftButtonX(ns:GetModule("DB"):Tracker(), true)
    if f.logCount and f.logCount:IsShown() then left = left + f.logCount:GetStringWidth() + 4 end
    done:ClearAllPoints()
    done:SetPoint("LEFT", f.moveBar, "LEFT", left, 0)
    label:ClearAllPoints()
    label:SetPoint("LEFT", done, "RIGHT", 4, 0)
    if f._lastIcon then
        label:SetPoint("RIGHT", f._lastIcon, "LEFT", -4, 0)
    else
        label:SetPoint("RIGHT", f.moveBar, "RIGHT", -4, 0)
    end
end

function Tracker:SetLocked(locked)
    local gen = ns:GetModule("DB"):General()
    if not gen then return end
    gen.lockTracker = locked and true or false
    self:ApplyLockState(not locked)
    ns:Print(locked and L["tracker locked."] or L["tracker unlocked."])
    local Options = ns:GetModule("Options")
    if Options and Options.RefreshIfShown then Options:RefreshIfShown("general") end
end

function Tracker:OpenFrameMenu(owner)
    local Options = ns:GetModule("Options")
    if not (Options and Options.ui) then return end
    local locked = self:IsLocked()
    local M = ns:GetModule("Minimize")
    local items = {
        { kind = "title", text = "EQ Objective Tracker" },
        { text = locked and L["Unlock (allow moving)"] or L["Lock position"], onClick = function()
            Tracker:SetLocked(not locked)
        end },
        { text = L["Reset position and size"], onClick = function()
            Tracker:ResetPosition()
            ns:Print(L["position and size reset."])
        end },
        -- The menu shows over an open window too, where Toggle would close it. Not raised there
        -- either: the window stays under Blizzard's color picker, which shares its strata.
        { text = L["Open the options panel"], onClick = function()
            if not (Options.frame and Options.frame:IsShown()) then Options:Toggle() end
        end },
        { kind = "divider" },
        { text = L["Cancel"] },
    }
    if M:Available() then
        table.insert(items, 2, { text = M:IsMinimized() and L["Expand the tracker"] or L["Minimize the tracker"],
            onClick = function() M:Toggle() end })
    end
    Options.ui:ShowMenu(items, owner)
end

-- Released over the frame it was pressed on, so a press dragged off and let go elsewhere does not
-- open the menu.
local function openFrameMenuOnRightUp(self, button)
    if button ~= "RightButton" or Tracker:IsClickThrough() or not self:IsMouseOver() then return end
    Tracker:OpenFrameMenu(self)
end

function Tracker:BuildFrame()
    local cfg = ns:GetModule("DB"):Tracker()

    local f = CreateFrame("Frame", "EQOTTrackerFrame", UIParent)
    self.frame = f
    f:SetSize(cfg.width, cfg.maxHeight)
    f:SetScale(cfg.scale or 1)
    self:_ApplyPosition(cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset)
    f:SetMovable(true)
    f:SetResizable(true)
    if ns.Has.ResizeBounds then f:SetResizeBounds(MIN_W, MIN_H, MAX_W, MAX_H) end
    f:SetClampedToScreen(true)
    -- The tooltip hangs off UIParent, so hiding the tracker under the cursor delivers no
    -- OnLeave. The shared tooltip used to be cleared by the next hover anywhere.
    f:HookScript("OnHide", function() ns.Util.Tooltip():Hide() end)

    -- Stored now, and anchored by the header pass with the buttons on it.
    local drag = CreateFrame("Frame", nil, f)
    f.drag = drag
    -- The strip's watch cannot run on a hidden frame, so a reveal would come back with the tracker.
    f:HookScript("OnHide", function() concealBar(f) end)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    -- A FontString on the strip takes no mouse, so a drag that starts on it still moves the tracker.
    f.logCount = drag:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.logCount:Hide()

    local hint = drag:CreateTexture(nil, "OVERLAY")
    hint:SetAllPoints()
    hint:SetColorTexture(1, 1, 1, 0)
    f.dragHint = hint

    drag:SetScript("OnEnter", function()
        if Tracker:IsClickThrough() then return end
        revealBar(f)
        f._dragHover = true
        paintDragHint(f)
        local tip = ns.Util.Tooltip()
        tip:SetOwner(drag, "ANCHOR_BOTTOM")
        tip:SetText("EQ Objective Tracker", 0.92, 0.72, 0.02)
        if Tracker:IsLocked() then
            tip:AddLine(L["Tracker locked"], 1, 0.3, 0.3)
            tip:AddLine(L["Use /eqot unlock to move it."], 0.8, 0.8, 0.8)
        else
            -- A fitted Grow box shows its grip only in move mode.
            local gripHidden = f.grip and f.grip:GetAlpha() == 0
            tip:AddLine(gripHidden and L["Drag to move. Open the options to resize."]
                or L["Drag to move, corner grip to resize."], 1, 1, 1)
            tip:AddLine(L["/eqot for options"], 0.8, 0.8, 0.8)
        end
        tip:Show()
    end)
    drag:SetScript("OnLeave", function()
        f._dragHover = nil
        paintDragHint(f)
        ns.Util.Tooltip():Hide()
    end)
    drag:SetScript("OnMouseUp", openFrameMenuOnRightUp)

    -- Not mouse-enabled itself, so a drag on the label still reaches the strip below it.
    local moveBar = CreateFrame("Frame", nil, f)
    moveBar:SetFrameLevel(f:GetFrameLevel() + 11)
    moveBar:Hide()
    local done = CreateFrame("Button", nil, moveBar)
    done:SetSize(HEADER_ICON_SZ, HEADER_ICON_SZ)
    local doneTex = done:CreateTexture(nil, "ARTWORK")
    doneTex:SetAllPoints()
    local Options = ns:GetModule("Options")
    if Options and Options.ui then doneTex:SetTexture(Options.ui:Texture("check")) end
    doneTex:SetVertexColor(0.45, 0.85, 0.35)
    doneTex:SetAlpha(0.85)
    done:SetScript("OnEnter", function(btn)
        if Tracker:IsClickThrough() then return end
        revealBar(f)
        doneTex:SetAlpha(1)
        local tip = ns.Util.Tooltip()
        tip:SetOwner(btn, "ANCHOR_BOTTOMRIGHT")
        tip:AddLine(L["Lock tracker"])
        tip:Show()
    end)
    done:SetScript("OnLeave", function()
        doneTex:SetAlpha(0.85)
        ns.Util.Tooltip():Hide()
    end)
    done:SetScript("OnClick", function()
        if Tracker:IsClickThrough() then return end
        Tracker:SetLocked(true)
    end)
    local label = moveBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetText(L["Drag to move, corner grip to resize."])
    label:SetWordWrap(false)
    label:SetJustifyH("CENTER")
    f.moveBar, f.moveDone, f.moveLabel = moveBar, done, label

    local outline = CreateFrame("Frame", nil, f)
    outline:SetAllPoints(f)
    outline:SetFrameLevel(f:GetFrameLevel() + 20)
    outline:Hide()
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT", false }, { "BOTTOMLEFT", "BOTTOMRIGHT", false },
                            { "TOPLEFT", "BOTTOMLEFT", true }, { "TOPRIGHT", "BOTTOMRIGHT", true } }) do
        local edge = outline:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.9)
        edge:SetPoint(side[1])
        edge:SetPoint(side[2])
        if side[3] then edge:SetWidth(1) else edge:SetHeight(1) end
    end
    f.moveOutline = outline

    f.minimizeButton = makeHeaderIcon(f, MINIMIZE_TEX,
        function()
            return ns:GetModule("Minimize"):IsMinimized() and L["Expand the tracker"] or L["Minimize the tracker"]
        end,
        function(b)
            ns:GetModule("Minimize"):Toggle()
            if ns.Util.Tooltip():GetOwner() == b then b:GetScript("OnEnter")(b) end
        end)

    -- Kept out of the cogwheel's run like the sort button, and placed after it by the header pass.
    -- Menu rows take no tooltip, so the Shift-click hint for the zones rides on the funnel's own.
    local filter = makeHeaderIcon(f, "Interface\\AddOns\\EQObjectiveTracker\\Media\\Textures\\filter.tga",
        function() return L["Filters"], L["Click a zone to see its quests alone, and Shift-click to add more zones or take one off."] end,
        function(b) Tracker:OpenFilterMenu(b) end, "ANCHOR_BOTTOMRIGHT")
    f.filterButton = filter

    local cog = makeHeaderIcon(f, "Interface\\AddOns\\EQObjectiveTracker\\Media\\Textures\\cogwheel.tga",
        L["Open the options panel"], function() ns:GetModule("Options"):Toggle() end)
    cog._dbKey = "showOptionsIcon"
    cog:SetScript("OnMouseUp", openFrameMenuOnRightUp)
    f.headerIcons = { cog }
    -- Kept out of the cogwheel's right-to-left run, at the left end.
    local sort = makeHeaderIcon(f, "Interface\\AddOns\\EQObjectiveTracker\\Media\\Textures\\sort.tga",
        function() return Tracker:SortLine(), Tracker:SortHint() end, function(b) Tracker:OpenSortMenu(b) end,
        "ANCHOR_BOTTOMRIGHT")
    f.sortButton = sort
    self:RebuildHeaderIcons()

    -- Only PersistPositionAndSize makes the protected SetPoint, so only it has to wait for
    -- combat to end. Deferring the whole body left the frame following the cursor for the
    -- rest of the fight and then saved wherever the cursor had wandered to.
    local function finishDrag()
        pcall(f.StopMovingOrSizing, f)
        local sized = f._pendingSized
        f._pendingSized = nil
        f._savePending = nil
        Tracker:PersistPositionAndSize(sized)
        Tracker:ApplyMinimized()
    end

    -- Whether StopMovingOrSizing is protected once secure buttons are armed has never been
    -- established, so it is attempted here and repeated by finishDrag if it was refused.
    local function stopDrag()
        if not f._dragging then return end
        local sized = f._sizing
        f._dragging, f._sizing = nil, nil
        pcall(f.StopMovingOrSizing, f)
        Tracker:ApplyGripInput()
        if secureLocked() then
            f._pendingSized = sized
            -- A render queued earlier in the fight runs first at its end, so the box holds until this saves.
            f._savePending = true
            ns:GetModule("API"):NotifyLayout()
            ns:GetModule("Events"):RunWhenOutOfCombat("eqot.stopDrag", finishDrag)
            return
        end
        Tracker:PersistPositionAndSize(sized)
        Tracker:ApplyMinimized()
    end

    drag:SetScript("OnDragStart", function()
        if Tracker:IsClickThrough() or InCombatLockdown() or Tracker:IsLocked() then return end
        f:StartMoving()
        f._dragging = true
    end)
    drag:SetScript("OnDragStop", stopDrag)

    local grip = CreateFrame("Button", nil, f)
    f.grip, f.gripLines = grip, {}
    grip:SetSize(GRIP_SIZE, GRIP_SIZE)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    for i, len in ipairs({ 12, 8, 4 }) do
        local g = grip:CreateTexture(nil, "OVERLAY")
        g:SetColorTexture(1, 1, 1, 0.5)
        g:SetSize(len, 1)
        g:SetPoint("BOTTOMRIGHT", -2, 2 + (i - 1) * 3)
        f.gripLines[i] = g
    end
    grip:SetScript("OnMouseDown", function()
        if Tracker:IsClickThrough() or InCombatLockdown() or Tracker:IsLocked() then return end
        f:StartSizing(ns:GetModule("Growth"):GripCorner(ns:GetModule("DB"):Tracker()))
        f._dragging, f._sizing = true, true
        f._grabH = f:GetHeight()
    end)
    grip:SetScript("OnMouseUp", stopDrag)

    -- Its own frame one level below so the backdrop never draws over rows
    local bg = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate")
    bg:SetAllPoints(f)
    bg:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
    f.bgFrame = bg
    f.background = bg:CreateTexture(nil, "BACKGROUND")
    f.background:SetAllPoints()
    f.background:Hide()

    local top = stripInset(cfg)
    local scenarioContainer = CreateFrame("Frame", nil, f)
    scenarioContainer:SetPoint("TOPLEFT", CONTENT_PAD, -top)
    -- Reserve the quest list's scroll bar gutter so the banner lines up with scrolled text
    scenarioContainer:SetPoint("TOPRIGHT", -(scrollGutter(cfg) - CONTENT_PAD), -top)
    scenarioContainer:SetHeight(1)
    f.scenarioContainer = scenarioContainer
    scenarioContainer:SetScript("OnSizeChanged", function() Tracker:Refresh() end)

    -- Shown only while two tabs hold a section, when ApplyContentInset moves the content below it.
    local tabStrip = CreateFrame("Frame", nil, f)
    tabStrip:SetPoint("TOPLEFT", CONTENT_PAD, -top)
    tabStrip:SetPoint("TOPRIGHT", -CONTENT_PAD, -top)
    tabStrip:SetHeight(TAB_STRIP_H)
    tabStrip:Hide()
    tabStrip.tabs = {}
    f.tabStrip = tabStrip

    local eventsRegion = CreateFrame("Frame", nil, f)
    eventsRegion:SetHeight(1)
    eventsRegion:Hide()
    f.eventsRegion = eventsRegion

    local eventsScroll = CreateFrame("ScrollFrame", nil, eventsRegion, "UIPanelScrollFrameTemplate")
    eventsScroll:SetPoint("TOPLEFT",     eventsRegion, "TOPLEFT",     0, -headerBand())
    eventsScroll:SetPoint("BOTTOMRIGHT", eventsRegion, "BOTTOMRIGHT", 0, 0)
    local eventsContent = CreateFrame("Frame", nil, eventsScroll)
    eventsContent:SetSize(math.max(1, cfg.width - scrollGutter(cfg)), 1)
    eventsScroll:SetScrollChild(eventsContent)
    f.eventsScroll, f.eventsContent = eventsScroll, eventsContent

    local eBg = f:CreateTexture(nil, "BORDER")
    local eBar = eventsScroll.ScrollBar or eventsScroll.scrollBar
    if eBar then
        eBg:SetPoint("TOPLEFT",     eBar, "TOPLEFT",    -1, 0)
        eBg:SetPoint("BOTTOMRIGHT", eBar, "BOTTOMRIGHT", 1, 0)
    else
        eBg:SetPoint("TOPLEFT",     eventsScroll, "TOPRIGHT",     0, 1)
        eBg:SetPoint("BOTTOMRIGHT", eventsRegion, "BOTTOMRIGHT", -2, 0)
    end
    eBg:Hide()
    f.eventsScrollBarBG = eBg

    -- Holds the header of the section the list is scrolled into. It sits above the scroll frame
    -- rather than over it, so rows leaving the top are cut off at its edge instead of showing
    -- through a header that has no fill of its own.
    local stickyBand = CreateFrame("Frame", nil, f)
    stickyBand:SetHeight(1)
    if stickyBand.SetClipsChildren then stickyBand:SetClipsChildren(true) end
    stickyBand.heads = {}
    stickyBand.zoneHeads = {}
    f.stickyBand = stickyBand

    -- scroll and eventsRegion are anchored by ApplyWorldQuestsPosition per the Top/Bottom
    -- setting, so they are deliberately not hard-anchored here.
    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(math.max(1, cfg.width - scrollGutter(cfg)), 1)
    scroll:SetScrollChild(content)

    local function wheelScroll(sf, delta)
        if Tracker:IsClickThrough() then return end
        -- The one protected site that must REFUSE rather than defer: running a wheel turn
        -- minutes later when combat drops is worse than not scrolling. Only this scroll frame
        -- is affected - its content child parents the secure item buttons, while eventsScroll
        -- is a disjoint subtree that hosts nothing secure.
        if sf == scroll and secureLocked() then return end
        local range = scrollRange(sf)
        if range <= 0 then return end
        local new = (sf:GetVerticalScroll() or 0) - delta * 24
        sf:SetVerticalScroll(math.max(0, math.min(new, range)))
    end
    for _, sf in ipairs({ scroll, eventsScroll }) do
        sf:EnableMouseWheel(true)
        sf:SetScript("OnMouseWheel", wheelScroll)
    end
    scroll:HookScript("OnVerticalScroll", function() Tracker:_UpdateSticky() end)

    -- Anchored to the bar itself when the template exposes one, so it tracks the bar's
    -- real width rather than assuming the gutter constant matches it.
    local sbBG = f:CreateTexture(nil, "BORDER")
    local sBar = scroll.ScrollBar or scroll.scrollBar
    if sBar then
        sbBG:SetPoint("TOPLEFT",     sBar, "TOPLEFT",    -1, 0)
        sbBG:SetPoint("BOTTOMRIGHT", sBar, "BOTTOMRIGHT", 1, 0)
    else
        sbBG:SetPoint("TOPLEFT",     scroll, "TOPRIGHT",     0, 1)
        sbBG:SetPoint("BOTTOMRIGHT", bg,     "BOTTOMRIGHT", -2, GRIP_SIZE + 2)
        sbBG._fallback = true
    end
    sbBG:Hide()
    f.scrollBarBG = sbBG

    f:SetScript("OnSizeChanged", function() Tracker:Refresh() end)

    f.scroll, f.content = scroll, content
    self:ApplyWorldQuestsPosition()
    self:ApplyLockState()
    self:ApplyGrowth(true)
end

-- Blizzard re-shows the bar whenever the scroll range changes, so this needs a
-- persistent hook rather than a one-shot Hide.
local function setScrollBarHidden(sf, hidden)
    if not sf then return end
    local bar = sf.ScrollBar or sf.scrollBar
    if not bar then return end
    bar._eqotHidden = hidden
    if not bar._eqotShowHook then
        bar._eqotShowHook = true
        bar:HookScript("OnShow", function(b) if b._eqotHidden then b:Hide() end end)
    end
    if hidden then
        if bar:IsShown() then bar:Hide() end
    else
        bar:SetShown(scrollRange(sf) > 0.5)
    end
end

local function scrollArrowButtons(bar)
    local name = bar.GetName and bar:GetName()
    local up = bar.ScrollUpButton or bar.Back
        or (name and _G[name .. "ScrollUpButton"])
    local down = bar.ScrollDownButton or bar.Forward
        or (name and _G[name .. "ScrollDownButton"])
    return up, down
end

-- Blizzard re-shows the arrows whenever the scroll range changes, so hiding needs a
-- persistent hook rather than a one-shot Hide.
local function setArrowHidden(btn, hidden)
    if not btn then return end
    btn._eqotArrowHidden = hidden
    if not btn._eqotArrowHook then
        btn._eqotArrowHook = true
        btn:HookScript("OnShow", function(b) if b._eqotArrowHidden then b:Hide() end end)
    end
    if hidden then
        if btn:IsShown() then btn:Hide() end
    elseif not btn:IsShown() then
        btn:Show()
    end
end

-- The template hangs its bar 6 px off the list's right edge with room for an arrow at each end.
-- A slim bar runs the list's full height just past its edge instead, and the template's own
-- anchors and width are captured first so 16 puts them back exactly.
local function sizeScrollBar(sf, bar, slim)
    if bar._eqotSlimW == slim or secureLocked() then return end
    if not bar._eqotStockPoints then
        local points = {}
        for i = 1, bar:GetNumPoints() do points[i] = { bar:GetPoint(i) } end
        bar._eqotStockPoints, bar._eqotStockW = points, bar:GetWidth()
    end
    bar:ClearAllPoints()
    if slim then
        bar:SetPoint("TOPLEFT", sf, "TOPRIGHT", SLIM_GAP, 0)
        bar:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", SLIM_GAP, 0)
        bar:SetWidth(slim)
    else
        for _, p in ipairs(bar._eqotStockPoints) do bar:SetPoint(unpack(p)) end
        if bar._eqotStockW and bar._eqotStockW > 0 then bar:SetWidth(bar._eqotStockW) end
    end
    bar._eqotSlimW = slim
end

-- The thumb is a texture on the old slider-based bar and a frame on the newer one, so
-- both shapes are handled. The stock look is captured before the first skin so turning
-- it back off restores rather than guesses.
local function applyScrollBarSkin(sf, cfg)
    if not (sf and cfg) then return end
    local bar = sf.ScrollBar or sf.scrollBar
    if not bar then return end
    local slim = slimBarWidth(cfg)
    sizeScrollBar(sf, bar, slim)
    -- A slim bar is always the flat thumb at the bar's own width, with no arrows.
    local on = cfg.skinScrollBar == true or slim ~= nil
    local c  = ns.Util.Color(cfg.scrollBarThumbColor) or {}
    local r, g, b, a = c.r or 0.60, c.g or 0.60, c.b or 0.65, c.a or 0.90
    local w  = slim or cfg.scrollBarThumbWidth

    local thumbTex = bar.GetThumbTexture and bar:GetThumbTexture()
    if thumbTex then
        -- Capture the plain texture as well as the atlas. A stock thumb that is not
        -- atlas-based leaves the atlas nil, and restoring on that alone strands the
        -- solid color permanently, since the skinned flag is cleared either way.
        if not bar._eqotThumbCaptured then
            bar._eqotThumbCaptured = true
            bar._eqotThumbAtlas   = thumbTex.GetAtlas and thumbTex:GetAtlas() or nil
            bar._eqotThumbTexture = thumbTex.GetTexture and thumbTex:GetTexture() or nil
            bar._eqotThumbW       = thumbTex:GetWidth()
        end
        if on then
            thumbTex:SetTexture(nil)
            thumbTex:SetColorTexture(r, g, b, a)
            if w and w > 0 then thumbTex:SetWidth(w) end
        elseif bar._eqotThumbSkinned then
            if bar._eqotThumbAtlas then
                thumbTex:SetAtlas(bar._eqotThumbAtlas, true)
            elseif bar._eqotThumbTexture then
                thumbTex:SetTexture(bar._eqotThumbTexture)
            end
            if bar._eqotThumbW and bar._eqotThumbW > 0 then thumbTex:SetWidth(bar._eqotThumbW) end
        end
        bar._eqotThumbSkinned = on
    else
        local tf = bar.Thumb or (bar.Track and bar.Track.Thumb)
        if tf then
            local skin = tf._eqotSkinTex
            -- 0 is truthy in Lua, so a width captured before the thumb was sized would
            -- latch forever and the restore below could never run.
            if not tf._eqotW or tf._eqotW <= 0 then tf._eqotW = tf:GetWidth() end
            if on then
                if not skin then
                    skin = tf:CreateTexture(nil, "OVERLAY")
                    skin:SetAllPoints(tf)
                    tf._eqotSkinTex = skin
                end
                skin:SetColorTexture(r, g, b, a)
                skin:Show()
                if w and w > 0 then tf:SetWidth(w) end
            elseif skin then
                skin:Hide()
                if tf._eqotW > 0 then tf:SetWidth(tf._eqotW) end
            end
        end
    end

    local up, down = scrollArrowButtons(bar)
    setArrowHidden(up,   cfg.hideScrollArrows == true or slim ~= nil)
    setArrowHidden(down, cfg.hideScrollArrows == true or slim ~= nil)
end

-- The background and border, on any frame built like the tracker's: a backdrop frame and a
-- background texture. The Appearance preview draws its own tracker with this. hover runs from 0
-- to 1 as Background on Mouseover takes the fill from its resting opacity to its own.
function Tracker:SkinBackdrop(bgFrame, background, cfg, hover)
    local fill = ns.Util.Color(cfg.backgroundColor) or {}
    local a = cfg.showBackground and (fill.a or 0.6) or nil
    local over = tonumber(cfg.backgroundHoverAlpha)
    if hover and hover > 0 and over and over > 0 then
        local rest = a or 0
        a = rest + (math.min(1, over) - rest) * hover
    end
    if a then
        background:SetColorTexture(fill.r or 0, fill.g or 0, fill.b or 0, a)
        background:Show()
    else
        background:Hide()
    end

    -- SetBackdrop rebuilds the edge textures, so only call it when the size changes
    local size = math.max(1, cfg.borderSize or 1)
    if bgFrame._borderSize ~= size then
        bgFrame._borderSize = size
        bgFrame:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = size })
        bgFrame:SetBackdropColor(0, 0, 0, 0)
    end

    if cfg.showBorder then
        local c = ns.Util.Color(cfg.borderColor) or {}
        bgFrame:SetBackdropBorderColor(c.r or 0, c.g or 0, c.b or 0, c.a or 1)
    else
        bgFrame:SetBackdropBorderColor(0, 0, 0, 0)
    end
end

-- The track in Scroll Bar Color, flat or in a status bar texture tinted by it. A status bar texture
-- shades across its height, so on the upright track it is turned on its side.
local function paintTrack(tex, cfg)
    local s = ns.Util.Color(cfg.scrollBarBgColor) or {}
    local r, g, b, a = s.r or 0.60, s.g or 0.60, s.b or 0.65, s.a or 0.25
    local name = cfg.scrollBarTexture
    if type(name) == "string" and name ~= "" then
        tex:SetTexture(ns:GetModule("Media"):GetStatusBarFile(name))
        tex:SetTexCoord(0, 0, 1, 0, 0, 1, 1, 1)
        tex:SetVertexColor(r, g, b, a)
    else
        tex:SetTexCoord(0, 1, 0, 1)
        tex:SetVertexColor(1, 1, 1, 1)
        tex:SetColorTexture(r, g, b, a)
    end
end

-- A scroll frame's bar and the track texture behind it, the preview's as well as the tracker's.
function Tracker:SkinScroll(sf, barBG, cfg)
    local hideBar = cfg.hideScrollBar == true
    if barBG then
        if cfg.scrollBarBg ~= false and not hideBar then
            paintTrack(barBG, cfg)
            barBG:Show()
        else
            barBG:Hide()
        end
    end
    setScrollBarHidden(sf, hideBar)
    applyScrollBarSkin(sf, cfg)
end

-- What the scroll bar takes off the content's width, and the content's insets from the frame's
-- left, top and bottom, so the preview lays its rows out where the tracker would.
function Tracker:ScrollGutter(cfg)
    return scrollGutter(cfg)
end

function Tracker:Insets()
    local cfg = ns:GetModule("DB"):Tracker()
    return CONTENT_PAD, stripInset(cfg), bottomInset(cfg)
end

local function backgroundHover()
    local V = ns:GetModule("Visibility")
    return V and V.BackgroundHover and V:BackgroundHover()
end

-- Called between renders: by Visibility as the fill steps, and by the slider when it moves.
function Tracker:PaintBackground()
    local f = self.frame
    local cfg = ns:GetModule("DB"):Tracker()
    if not (f and f.bgFrame and cfg) then return end
    self:SkinBackdrop(f.bgFrame, f.background, cfg, backgroundHover())
end

function Tracker:ApplyFrameSkin(cfg)
    local f = self.frame
    if not (f and f.bgFrame and cfg) then return end

    self:SkinBackdrop(f.bgFrame, f.background, cfg, backgroundHover())

    -- The scroll frame is sized explicitly per render, so the gutter feeds the anchoring
    -- pass rather than a BOTTOMRIGHT point that would fight SetSize.
    self:ApplyContentInset()

    self:SkinScroll(f.scroll, f.scrollBarBG, cfg)
    setScrollBarHidden(f.eventsScroll, cfg.hideScrollBar == true)
    applyScrollBarSkin(f.eventsScroll, cfg)
end

-- Guarded on the last gutter: SetPoint fires scenarioContainer's OnSizeChanged, which
-- calls Refresh, so an unguarded re-inset re-enters on every pass.
function Tracker:ApplyContentInset()
    local f = self.frame
    if not (f and f.scenarioContainer) then return end
    local cfg = ns:GetModule("DB"):Tracker()
    local gutter = scrollGutter(cfg)
    -- The tab strip, while it shows, sits at the drag strip's inset with the content under it. The
    -- drag strip's inset is guarded too: at the bottom with a Tab Height of 14 the total is 14, as at
    -- the top with no tabs.
    local strip = stripInset(cfg)
    local top = strip + (self:TabsInUse() and self:TabStripHeight() or 0)
    if f._scrollGutter == gutter and f._contentTop == top and f._stripTop == strip then return end

    -- The quest scroll anchors to this container, so re-anchoring it is a protected move once
    -- a secure button exists anywhere in the chain - a quest item button, or one of the
    -- scenario spell buttons this container parents directly. The gutter is recorded only
    -- after the move lands, or the guard above would swallow the deferred retry.
    if secureLocked() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.contentInset", applyContentInsetWhenSafe)
        return
    end

    f._scrollGutter, f._contentTop, f._stripTop = gutter, top, strip
    f.tabStrip:SetPoint("TOPLEFT", CONTENT_PAD, -strip)
    f.tabStrip:SetPoint("TOPRIGHT", -CONTENT_PAD, -strip)
    f.scenarioContainer:SetPoint("TOPLEFT",  CONTENT_PAD, -top)
    f.scenarioContainer:SetPoint("TOPRIGHT", -(gutter - CONTENT_PAD), -top)
end

-- Everything hangs off the scenario container's bottom rather than off the frame top, so
-- the whole stack moves down together when a scenario appears.
function Tracker:ApplyWorldQuestsPosition()
    local f = self.frame
    if not f then return end
    local scroll, region, scen = f.scroll, f.eventsRegion, f.scenarioContainer
    if not (scroll and region and scen) then return end

    -- scroll is in the quest item buttons' ancestor chain, so re-anchoring it is a protected
    -- move once one exists. It is only ANCHORED to the scenario container, never parented by
    -- it, so the spell buttons are not what protects this one
    if secureLocked() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.applyWQPos", applyWQPosWhenSafe)
        return
    end

    local cfg = ns:GetModule("DB"):Tracker()
    local pos = (cfg and cfg.worldQuestsPosition) or "bottom"
    local band = f.stickyBand
    local sticky = (band and cfg and cfg.stickySectionHeaders ~= false) and true or false

    scroll:ClearAllPoints()
    region:ClearAllPoints()
    local above = scen
    if pos == "top" then
        region:SetPoint("TOPLEFT",  scen,   "BOTTOMLEFT",  0, -2)
        region:SetPoint("TOPRIGHT", scen,   "BOTTOMRIGHT", 0, -2)
        above = region
    end
    -- Off, the list hangs where it always has and the band is left out of the chain.
    if sticky then
        band:ClearAllPoints()
        band:SetPoint("TOPLEFT",  above, "BOTTOMLEFT",  0, -2)
        band:SetPoint("TOPRIGHT", above, "BOTTOMRIGHT", 0, -2)
        scroll:SetPoint("TOPLEFT", band, "BOTTOMLEFT", 0, 0)
    else
        scroll:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -2)
    end
    if pos ~= "top" then
        region:SetPoint("TOPLEFT",  scroll, "BOTTOMLEFT",  0, -2)
        region:SetPoint("TOPRIGHT", scroll, "BOTTOMRIGHT", 0, -2)
    end
    f._wqTop = pos == "top"

    -- Render lays the list out for the chain that is actually anchored, never for the live
    -- setting, which a deferred call here can leave disagreeing with the frames.
    if (f._stickyAnchored or false) ~= sticky then
        f._stickyAnchored = sticky
        self:Refresh()
    end
end

function Tracker:SetWorldQuestsPosition(pos)
    local cfg = ns:GetModule("DB"):Tracker()
    if cfg then cfg.worldQuestsPosition = pos end
    self:ApplyWorldQuestsPosition()
    self:Render()
end

-- Scroll widgets differ between flavors and between the old slider bar and the newer
-- one, so report what is actually on screen rather than what the template should give.
function Tracker:DebugScroll()
    local f = self.frame
    if not (f and f.scroll) then return "no frame" end
    local cfg = ns:GetModule("DB"):Tracker() or {}
    local sf  = f.scroll
    local bar = sf.ScrollBar or sf.scrollBar
    local out = {}

    local function shown(o) return o and (o:IsShown() and "shown" or "hidden") or "none" end

    out[#out + 1] = ("gutter %s range %.0f bgTex %s"):format(
        tostring(f._scrollGutter), sf:GetVerticalScrollRange() or 0, shown(f.scrollBarBG))

    -- Live frame-space offsets beside the stored UIParent ones: this fix's only symptom is
    -- geometric, and a cfg scale that disagrees with the frame means combat deferred it.
    local point, _, relPoint, px, py = f:GetPoint()
    out[#out + 1] = ("scale %.2f cfg %.2f anchor %s>%s live %.0f,%.0f stored %.0f,%.0f"):format(
        f:GetScale() or 1, cfg.scale or 1, tostring(point), tostring(relPoint),
        px or 0, py or 0, cfg.xOffset or 0, cfg.yOffset or 0)

    -- The live size beside the stored one. Under Fixed size a reset that leaves the frame large reads
    -- here as the two disagreeing, which says whether the config or the frame kept the old value. A
    -- Grow box differs from its cap by design (the growth line).
    out[#out + 1] = ("size live %.0fx%.0f cfg %.0fx%.0f"):format(
        f:GetWidth() or 0, f:GetHeight() or 0, cfg.width or 0, cfg.maxHeight or 0)

    if not bar then
        out[#out + 1] = "bar none"
    else
        out[#out + 1] = ("bar %s %.0fx%.0f"):format(shown(bar), bar:GetWidth() or 0, bar:GetHeight() or 0)
        local t = bar.GetThumbTexture and bar:GetThumbTexture()
        if t then
            -- Assign before tostring: a getter that returns NO values, rather than nil,
            -- leaves tostring() with zero arguments and that is an error, not a "nil"
            local tex   = t:GetTexture()
            local atlas = t.GetAtlas and t:GetAtlas()
            out[#out + 1] = ("thumbTex %s tex=%s atlas=%s w=%.0f"):format(shown(t),
                tostring(tex), tostring(atlas), t:GetWidth() or 0)
        else
            local tf = bar.Thumb or (bar.Track and bar.Track.Thumb)
            out[#out + 1] = tf and ("thumbFrame %s w=%.0f"):format(shown(tf), tf:GetWidth() or 0)
                or "thumb none"
        end
        local up, down = scrollArrowButtons(bar)
        out[#out + 1] = ("arrows %s/%s"):format(shown(up), shown(down))
    end

    out[#out + 1] = ("cfg hide=%s bg=%s texture=%s skin=%s noArrows=%s"):format(
        tostring(cfg.hideScrollBar), tostring(cfg.scrollBarBg), tostring(cfg.scrollBarTexture),
        tostring(cfg.skinScrollBar), tostring(cfg.hideScrollArrows))
    out[#out + 1] = ("barWidth cfg=%s applied=%s"):format(
        tostring(cfg.scrollBarWidth), tostring(bar and bar._eqotSlimW or "stock"))

    -- The game's own ranges beside the offsets, so a stale one reads at a glance.
    local es = f.eventsScroll
    out[#out + 1] = ("wq %s pos=%s scrollH=%.0f regionH=%.0f contentH=%.0f offsets %.0f/%.0f ranges %.0f/%.0f"):format(
        shown(f.eventsRegion), tostring(cfg.worldQuestsPosition),
        sf:GetHeight() or 0,
        f.eventsRegion and f.eventsRegion:GetHeight() or 0,
        f.eventsContent and f.eventsContent:GetHeight() or 0,
        sf:GetVerticalScroll() or 0, es and es:GetVerticalScroll() or 0,
        sf:GetVerticalScrollRange() or 0, es and es:GetVerticalScrollRange() or 0)

    out[#out + 1] = ("scenario container %s h=%.0f"):format(
        shown(f.scenarioContainer),
        f.scenarioContainer and f.scenarioContainer:GetHeight() or 0)

    -- A hidden tracker skips Render, so the provider counters above are the last painted
    -- ones rather than the current state. Say so instead of letting them read as live.
    out[#out + 1] = ("frame %s%s%s"):format(shown(f),
        f._eqotUserHidden and " [toggled off]" or "",
        f._eqotPendingRender and " [render pending]" or "")

    return table.concat(out, " | ")
end

function Tracker:Refresh()
    if not self.frame then return end
    local Events = ns:GetModule("Events")
    if not (Events and Events.Debounce) then return end
    self._renderThunk = self._renderThunk or function() self:Render() end
    Events:Debounce("eqot.render", REFRESH_THROTTLE, self._renderThunk)
end

-- Hoisted: Render runs on every quest event, so a per-row closure here would
-- allocate garbage proportional to the tracker's length on every repaint.
local _buildRow, _resetRow

-- Rendered draggable rows in visual order, rebuilt every pass. RowPool is a two-level map
-- with no ordering of its own, and manual sort needs to know which row a cursor is over.
local _dragRows, _dragCount = {}, 0

function Tracker:DragRows()
    return _dragRows
end

-- The drawn quests in screen order, for /eqot next and /eqot prev and the gamepad's walk, copied as
-- drawn since entries are pooled. Reset by Render beside _dragCount. Render skips a hidden window, so
-- the lists go stale there and FollowOrder hands back nil.
local followMain = { ids = {}, provs = {}, rows = {}, n = 0 }
local followWQ   = { ids = {}, provs = {}, rows = {}, n = 0 }
local function noteFollow(list, entry, row)
    local p = ns:GetModule("Registry"):Get(entry.providerID)
    if not (p and p.idSpace == "quest") then return end
    list.n = list.n + 1
    list.ids[list.n], list.provs[list.n], list.rows[list.n] = entry.id, entry.providerID, row
end

function Tracker:FollowOrder(ids, provs, rows)
    local f = self.frame
    if not f or f._eqotHidden or f._eqotPendingRender or not f:IsShown() then return nil end
    local cfg = ns:GetModule("DB"):Tracker()
    local first, second = followMain, followWQ
    if cfg and cfg.worldQuestsPosition == "top" then first, second = followWQ, followMain end
    local n = 0
    for _, list in ipairs({ first, second }) do
        for i = 1, list.n do
            n = n + 1
            ids[n], provs[n] = list.ids[i], list.provs[i]
            if rows then rows[n] = list.rows[i] end
        end
    end
    for i = n + 1, #ids do ids[i], provs[i] = nil, nil end
    if rows then for i = n + 1, #rows do rows[i] = nil end end
    return n
end

-- The soonest deadline on screen, not merely whether one exists, because the tick rate is
-- chosen from it below. Reset by Render before either loop that feeds it.
local soonestExpiry
local function noteExpiry(entry)
    local at = entry.expiresAt
    if not at then return false end
    if not soonestExpiry or at < soonestExpiry then soonestExpiry = at end
    return true
end

-- The row the focused entry was drawn into, which the opacity option keeps solid. Reset by
-- Render beside soonestExpiry, since both row loops feed it.
local focusRow, focusQuestID
local function noteFocus(entry, row)
    if entry.isFocused and not focusRow then focusRow, focusQuestID = row, entry.id end
end

-- World quests live outside the main scroll area in a region of their own, capped by Render, so a long
-- world quest list can never push the quest sections off screen.
function Tracker:_RenderPinnedWorldQuests(group, cap, width, cfg)
    local f = self.frame
    local region, escroll, econtent = f.eventsRegion, f.eventsScroll, f.eventsContent
    if not (region and escroll and econtent) then return 0, false end

    local Sections = ns:GetModule("Sections")
    local band     = headerBand()

    -- escroll is anchored once at build from this same band, so it only goes stale after a
    -- Header Size Offset change. Re-applied on change rather than every render.
    if f._eqotBand ~= band and not secureLocked() then
        f._eqotBand = band
        escroll:SetPoint("TOPLEFT", region, "TOPLEFT", 0, -band)
    end

    -- At Top the quest list hangs from this region, so once a quest item button exists the game protects it
    -- (measured on retail). Both positions wait out a fight, and setRegionHeight queues the render.
    local function collapseRegion()
        escroll:Hide()
        if f.eventsScrollBarBG then f.eventsScrollBarBG:Hide() end
        setRegionHeight(region, 1)
        if not secureLocked() then region:Hide() end
    end

    if not group or group.visibleCount == 0 or Sections:IsHidden(PINNED_GROUP)
       or (self._activeTab and self:SectionTab(PINNED_GROUP) ~= self._activeTab) then
        collapseRegion()
        return 0, false
    end

    if not region:IsShown() then
        if secureLocked() then
            deferRender()
            return 0, false
        end
        region:Show()
    end

    local collapsed = Sections:IsCollapsed(PINNED_GROUP)
    local header    = Sections:Acquire(region, PINNED_GROUP)
    Sections:Place(header, region, 0, group, collapsed, cfg and cfg.showQuestTotal ~= false)

    if collapsed then
        escroll:Hide()
        if f.eventsScrollBarBG then f.eventsScrollBarBG:Hide() end
        setRegionHeight(region, band)
        return band, false
    end

    escroll:Show()
    econtent:SetWidth(math.max(1, width))

    local Row     = ns:GetModule("Row")
    local RowPool = ns:GetModule("RowPool")
    local Card    = ns:GetModule("Card")
    local gap     = Card:Gap(math.max(0, (cfg and cfg.blockSpacing) or 2), (Card:State(cfg)))

    local y, hasTimed = 0, false
    for i = 1, group.visibleCount do
        local entry = group.entries[i]
        if noteExpiry(entry) then hasTimed = true end
        local row = RowPool:Acquire(econtent, entry.providerID, entry.id, _buildRow)
        row:SetWidth(width)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", econtent, "TOPLEFT", 0, -y)
        y = y + Row:Render(row, entry, width, cfg) + gap
        noteFocus(entry, row)
        noteFollow(followWQ, entry, row)
    end
    econtent:SetHeight(math.max(1, y))

    -- A cap of zero means the tracker has no room for this region at all, and the 30px floor
    -- would take band + 30 anyway - so the floor is skipped there and the region collapses.
    -- Any non-zero cap keeps the floor, which is what stops a tight tracker losing the region.
    if (cap or 0) <= 0 then
        collapseRegion()
        return 0, false
    end
    local capViewport = math.max(30, cap - band)
    local viewport    = math.max(1, math.min(y, capViewport))
    setRegionHeight(region, band + viewport)

    if escroll.UpdateScrollChildRect then escroll:UpdateScrollChildRect() end
    -- In a fight setRegionHeight waits, so the wanted viewport is not the one on screen.
    if secureLocked() then clampScroll(escroll) else clampScroll(escroll, y, viewport) end

    if f.eventsScrollBarBG then
        local shownH = secureLocked() and (escroll:GetHeight() or 0) or viewport
        local needsBar = y > shownH + 0.5
        if needsBar and cfg and cfg.scrollBarBg ~= false and cfg.hideScrollBar ~= true then
            paintTrack(f.eventsScrollBarBG, cfg)
            f.eventsScrollBarBG:Show()
        else
            f.eventsScrollBarBG:Hide()
        end
    end

    return band + viewport, hasTimed
end

-- Reused: Place reads only the two counts and the zone header overwrites both straight
-- after, so a fresh table per render would be pure garbage.
local _virtualGroup = { visibleCount = 0, totalCount = 0 }

-- Answers what it added to the list and whether it drew at all, which differ once the band
-- holds its header: a collapsed section there adds nothing and is still on screen.
function Tracker:_RenderZoneSection(content, groupID, y, gap, inBand)
    local ZoneBar = ns:GetModule("ZoneProgressBar")
    if not ZoneBar then return 0, false end

    local done, total, zoneName = ZoneBar:DockedState()
    if not done then
        ZoneBar:HideDocked()
        return 0, false
    end

    local Sections  = ns:GetModule("Sections")
    local collapsed = Sections:IsCollapsed(groupID)
    local header    = Sections:Acquire(content, groupID)
    local added     = Sections:Place(header, content, y, _virtualGroup, collapsed, false) + gap

    header.text:SetText(zoneName)
    header.count:SetText(done .. "/" .. total)
    -- Hidden rather than skipped: the band copies its text and count from this header.
    if inBand then
        header:Hide()
        added = 0
    end

    if collapsed then
        ZoneBar:HideDocked()
    else
        added = added + ZoneBar:RenderDocked(content, y + added, done, total) + gap
    end
    return added, true
end

-- Which section the band shows at a scroll offset, and how far the next header has pushed it
-- up. A section takes the band only once its own header has scrolled fully under the band's
-- edge, so the band and the list never both show one header whole.
local function stickyState(tops, n, offset, bandH)
    local cur = 1
    for i = 2, n do
        if tops[i] + bandH <= offset then cur = i else break end
    end
    local push = 0
    if cur < n and offset > tops[cur + 1] then push = offset - tops[cur + 1] end
    return cur, push
end

local function stickyHead(band, slot, groupID)
    local Sections = ns:GetModule("Sections")
    local h = band.heads[slot]
    local made = not h
    if made then
        h = Sections:NewHeader(band, groupID)
        band.heads[slot] = h
    end
    -- The header's own click handler reads this, so a click acts on the section shown.
    h.groupID = groupID
    local src = Sections.frames[groupID]
    if src then
        h.text:SetText(src.text:GetText())
        h.count:SetText(src.count:GetText())
        h.collapse:SetText(src.collapse:GetText())
        local TodoCounts = ns:GetModule("TodoCounts")
        if TodoCounts then TodoCounts:Mirror(h, src) end
    end
    -- One made mid-scroll would otherwise wear the stock font until the next render.
    if made then Sections:ApplyStyle(h) end
    return h
end

local function placeHead(h, band, dy)
    h:ClearAllPoints()
    h:SetPoint("TOPLEFT",  band, "TOPLEFT",  0, dy)
    h:SetPoint("TOPRIGHT", band, "TOPRIGHT", 0, dy)
    h:Show()
end

-- stickyState for one section's zones in the band's second row. first and last bound that
-- section's zones in the band's zone arrays, and nil means the row has nothing to show yet.
local function zoneState(tops, first, last, offset, rowH)
    if not (first and last) or first > last then return nil, 0 end
    local cur
    for i = first, last do
        if tops[i] + rowH <= offset then cur = i else break end
    end
    if not cur then return nil, 0 end
    local push = 0
    if cur < last and offset > tops[cur + 1] then push = offset - tops[cur + 1] end
    return cur, push
end

-- Slots 1 and 2 hang in the zone row, slot 3 in the band itself. nil when that zone drew no header,
-- and the caller hides the slot.
local function stickyZoneHead(band, slot, parent, zoneKey)
    local ZoneHeaders = ns:GetModule("ZoneHeaders")
    local h = band.zoneHeads[slot]
    if not h then
        h = ZoneHeaders:NewHeader(parent)
        band.zoneHeads[slot] = h
    end
    if not ZoneHeaders:Mirror(h, zoneKey) then return nil end
    -- Once per render, after the text is in, since the height is read off it. A copy hidden
    -- through a look change would otherwise come back in the old look.
    if h._gen ~= ZoneHeaders.gen then
        ZoneHeaders:ApplyStyle(h, ns:GetModule("DB"):Tracker())
        h._gen = ZoneHeaders.gen
    end
    return h
end

local function hideZoneHeads(band)
    for _, h in pairs(band.zoneHeads or {}) do h:Hide() end
    if band.zoneRow then band.zoneRow:Hide() end
end

-- The band's second row, under the section header, while any zone header is drawn. The row clips
-- itself, so a zone the next one pushes up never draws over the section header above it.
function Tracker:_UpdateStickyZones(band, cur, push, offset, clip)
    local f = self.frame
    if not f._stickyZoned then
        hideZoneHeads(band)
        self._stickyZone = nil
        return
    end
    local row1, row2, bandH = f._stickyRow1 or 0, f._stickyRow2 or 0, f._stickyH or 0
    local row = band.zoneRow
    if not row then
        row = CreateFrame("Frame", nil, band)
        if row.SetClipsChildren then row:SetClipsChildren(true) end
        band.zoneRow = row
    end
    -- Moves with the section header, so a section's push carries its zone up with it.
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT",  band, "TOPLEFT",  0, push - row1)
    row:SetPoint("TOPRIGHT", band, "TOPRIGHT", 0, push - row1)
    row:SetHeight(row2)
    row:Show()

    local keys, tops = f._stickyZKeys, f._stickyZTops
    local zcur, zpush = zoneState(tops, f._stickyZFirst[cur], f._stickyZLast[cur], offset, row2)
    if not (clip and row.SetClipsChildren) then zpush = 0 end
    self._stickyZone = zcur and keys[zcur] or nil
    local a = zcur and stickyZoneHead(band, 1, row, keys[zcur])
    if a then placeHead(a, row, zpush) elseif band.zoneHeads[1] then band.zoneHeads[1]:Hide() end
    local b = zpush > 0 and stickyZoneHead(band, 2, row, keys[zcur + 1])
    if b then placeHead(b, row, zpush - row2) elseif band.zoneHeads[2] then band.zoneHeads[2]:Hide() end

    -- The next section's first zone comes up under its header, where the list has it.
    local nf = push > 0 and f._stickyZFirst[cur + 1]
    local c = nf and nf <= (f._stickyZLast[cur + 1] or 0) and stickyZoneHead(band, 3, band, keys[nf])
    if c then
        placeHead(c, band, offset - tops[nf] - bandH)
    elseif band.zoneHeads[3] then
        band.zoneHeads[3]:Hide()
    end
end

-- Runs on every scroll step, so it mostly copies strings and moves frames. Render styles the
-- section copies. This styles one made mid-scroll, and each zone copy once per render.
function Tracker:_UpdateSticky()
    local f    = self.frame
    local band = f and f.stickyBand
    if not band then return end
    local heads, n = band.heads, f._stickyN or 0
    if not f._stickyAnchored or n == 0 then
        for i = 1, #heads do heads[i]:Hide() end
        hideZoneHeads(band)
        return
    end

    local bandH = f._stickyH or 0
    local offset = f.scroll:GetVerticalScroll() or 0
    local cur, push = stickyState(f._stickyTops, n, offset, bandH)
    -- Without clipping a pushed header would draw over whatever sits above the band, so it
    -- is handed over in place instead.
    if not band.SetClipsChildren then push = 0 end
    self._stickyShown, self._stickyPush = f._stickyIDs[cur], push

    placeHead(stickyHead(band, 1, f._stickyIDs[cur]), band, push)
    if push > 0 then
        placeHead(stickyHead(band, 2, f._stickyIDs[cur + 1]), band, push - bandH)
    elseif heads[2] then
        heads[2]:Hide()
    end
    self:_UpdateStickyZones(band, cur, push, offset, band.SetClipsChildren ~= nil)
end

function Tracker:StickyLine()
    local f = self.frame
    local band = f and f.stickyBand
    if not (band and f._stickyAnchored) then return "sticky headers: off" end
    return ("sticky headers: on, band %.0fpx, %d section(s), showing %s, pushed %.0f, clip %s, zone %s")
        :format(band:GetHeight() or 0, f._stickyN or 0, tostring(self._stickyShown),
                self._stickyPush or 0, band.SetClipsChildren and "yes" or "no",
                f._stickyZoned and tostring(self._stickyZone) or "row off")
end

-- "showing nil" with tabs in use is the strip waiting for combat to end (the content top, or the
-- button bar line's applied inset, not yet where the setting puts them), or no render since tabs came
-- on while the tracker was hidden.
function Tracker:TabsLine()
    local cfg = ns:GetModule("DB"):Tracker()
    if not (cfg and cfg.showTabs == true) then return "tabs: off" end
    if not self:TabsOffered() then return "tabs: on, not offered on this client" end
    local used = self:TabsInUse()
    if not used then return "tabs: on, one tab in use, strip hidden" end
    local list = {}
    for t = 1, MAX_TABS do
        if used[t] then list[#list + 1] = t end
    end
    local char = ns:GetModule("DB"):Char()
    return ("tabs: on, in use %s, showing %s, saved %s, queued %s, content top %s"):format(
        table.concat(list, ","), tostring(self._activeTab), tostring(char and char.activeTab),
        tostring(self._pendingTab), tostring(self.frame and self.frame._contentTop))
end

-- "applied" is the drag strip's own inset as last applied, without any tab strip, which a fight once a
-- secure button exists, or a hidden tracker, can leave behind the setting.
function Tracker:BarLine()
    local cfg = ns:GetModule("DB"):Tracker()
    local f = self.frame
    local hover = cfg ~= nil and cfg.buttonsOnMouseover == true
    local buttons = "always shown"
    if hover then buttons = (f and f._barShown) and "on mouseover, shown" or "on mouseover, hidden" end
    return ("button bar: %s, applied inset %s | buttons %s, size %d"):format(
        barAtBottom(cfg) and "bottom" or "top", tostring(f and f._stripTop), buttons, self:ButtonSize(cfg))
end

function Tracker:_RenderScenario(group, cfg)
    local f    = self.frame
    local scen = f.scenarioContainer
    if not scen then return 1 end

    -- Zero while the card is off, which is what keeps this path byte-identical to the one that
    -- shipped before it: every offset below collapses back to what it was.
    local Card = ns:GetModule("Card")
    local cardOn, cardPad, cardBorderSize = Card:ScenarioState(cfg)
    local inset = cardOn and cardPad or 0

    -- Blizzard draws its own widget sets inside the tracker it owns, and this addon hides
    -- that frame, so these are drawn here or they are not drawn at all. Resolved defensively
    -- rather than assumed, though every TOC lists it today.
    local WB      = ns:GetModule("WidgetBlock")
    local widgetH = WB and WB:Render(scen, cfg, inset) or 0

    local entry = (group and group.visibleCount > 0) and group.entries[1] or nil
    local info
    if entry then
        local provider = ns:GetModule("Registry"):Get(CONTAINER_GROUP)
        if provider and provider.GetBanner then info = provider:GetBanner() end
    end

    local h = widgetH + math.max(1, ns:GetModule("Scenario"):Render(scen, cfg, info, entry,
                                                                   inset + widgetH))

    -- An idle container is one pixel tall, so the card is asked for CONTENT rather than for the
    -- option - without this it draws a bare padded strip across the top of the tracker all day.
    if cardOn and (info or widgetH > 0) then
        local bg, border = Card:Colors(cfg)
        Card:Draw(scen, nil, 0, cardBorderSize, bg, border)
        h = h + inset * 2
    else
        Card:Clear(scen)
    end

    -- SetHeight fires OnSizeChanged, which calls Refresh, so only touch it on a real move
    -- This container parents the scenario spell buttons and everything below hangs off its
    -- bottom, so resizing it is a protected move on two counts
    if math.abs((scen:GetHeight() or 0) - h) > 0.5 and not secureLocked() then
        scen:SetHeight(h)
    end
    return h
end

-- A group Feed has never created has no byGroup entry, and Feed builds that table lazily
-- from emitted entries - so a section with popups and no quests had nothing to draw into
-- and the player got no affordance at all, Blizzard's own popup being suppressed. Every
-- OFFER popup routes to quests, since a quest not yet in the log cannot test as campaign,
-- which makes a campaign-only log reach this and not just an empty one. Read-only: Place
-- and the row loop only ever read these two counts.
local EMPTY_GROUP = { visibleCount = 0, totalCount = 0, entries = {} }

-- A section drawn on another tab for its popup boxes alone brings no rows, so its header counts
-- only those boxes.
function Tracker:_GroupOnTab(groupID, group, active)
    if active and self:SectionTab(groupID) ~= active then return EMPTY_GROUP end
    return group or EMPTY_GROUP
end

-- Layouts one row is given before its current reading is taken as settled, so a height that
-- never settles cannot keep the tracker rendering. Counted per row, not per check: rows are
-- drawn at different times, so a run shared across all of them can give up on a row that has
-- only just started drifting.
local DRIFT_MAX = 3

-- Pixels a reading has to move before it counts as a move at all. One constant for the settle
-- test and the layout test both: two thresholds could disagree, and a narrowed one would then
-- spend a row's budget on jitter that never reached a layout.
local DRIFT_MIN = 0.5

-- Every row's strings are read again one frame after a pass, once they have been drawn, and a
-- row that now reads differently gets the tracker laid out again. See Row:Drift.
function Tracker:_ArmHeightCheck()
    if self._heightArmed then return end
    self._heightArmed = true
    self._heightCheck = self._heightCheck or function()
        self._heightArmed = nil
        settleScrolls(self.frame)
        self:_CheckHeights()
    end
    C_Timer.After(0, self._heightCheck)
end

function Tracker:_CheckHeights()
    local f = self.frame
    if not f or f._eqotHidden or not f:IsShown() then return end
    local Row, RowPool = ns:GetModule("Row"), ns:GetModule("RowPool")
    -- worst is every drifting row, for the status line. fix is the ones still inside their
    -- budget, which is what a layout would move.
    local worst, fix, gaveUp = 0, 0, false
    for _, byID in pairs(RowPool.byProvider) do
        for _, row in pairs(byID) do
            local d = Row:Drift(row)
            if math.abs(d) < DRIFT_MIN then
                row._mTries = nil
            else
                if math.abs(d) > math.abs(worst) then worst = d end
                row._mTries = (row._mTries or 0) + 1
                if row._mTries > DRIFT_MAX then
                    -- This row's current reading becomes the stored one, or nothing re-measures
                    -- it and no later check on it could come back settled. Its budget goes back
                    -- with it, so a fresh disturbance is laid out rather than refused forever.
                    Row:Rebase(row)
                    row._mTries = nil
                    gaveUp = true
                elseif math.abs(d) > math.abs(fix) then
                    fix = d
                end
            end
        end
    end
    if math.abs(worst) >= DRIFT_MIN then self._driftLast = worst end
    if gaveUp then self._driftGaveUp = (self._driftGaveUp or 0) + 1 end
    if math.abs(fix) < DRIFT_MIN then return end
    self._driftFixes = (self._driftFixes or 0) + 1
    Row:Invalidate()
    -- Refresh rather than Render: it is throttled and coalesces with a render already asked
    -- for, where a direct Render adds a pass of its own. Visibility takes a quest count off
    -- the end of every render and only its first zero is guarded.
    self:Refresh()
end

function Tracker:HeightLine()
    return ("row heights: laid out again %d time(s) after drawing, last off by %+.1fpx, gave up %d")
        :format(self._driftFixes or 0, self._driftLast or 0, self._driftGaveUp or 0)
end

function Tracker:Render()
    local f = self.frame
    if not f then return end
    -- Nothing on screen to lay out, so the work is deferred until Visibility shows it again.
    -- The one exception is the hide-when-no-quests rule, which is fed BY this count: stopping
    -- here would leave the count frozen at zero and the tracker could never come back. It buys
    -- that with a WHOLE render per quest event, feed build and world quest rows included, not
    -- just the count.
    if (f._eqotHidden or not f:IsShown()) and not f._eqotRenderWhileHidden then
        f._eqotPendingRender = true
        return
    end
    f._eqotPendingRender = nil
    self:PaintFilterButton()
    local content = f.content
    if not content then return end

    if not _buildRow then
        local Row = ns:GetModule("Row")
        _buildRow = function() return Row:Build() end
        _resetRow = function(row) Row:Reset(row) end
    end

    local DB       = ns:GetModule("DB")
    local Feed     = ns:GetModule("Feed")
    local Row      = ns:GetModule("Row")
    local RowPool  = ns:GetModule("RowPool")
    local Sections = ns:GetModule("Sections")
    local ZoneHeaders = ns:GetModule("ZoneHeaders")
    local ItemButtons = ns:GetModule("ItemButtons")
    local PopupBoxes  = ns:GetModule("AutoQuestPopup")
    local Popups      = ns:GetModule("AutoQuestPopups")
    local TodoMode = ns:GetModule("TodoMode")
    local Growth   = ns:GetModule("Growth")
    local cfg      = DB:Tracker()

    self:ApplyFrameSkin(cfg)

    local locked = secureLocked()
    if locked then deferRender() end

    local want = math.max(1, math.floor((f:GetWidth() or 0) + 0.5) - scrollGutter(cfg))
    if math.floor((content:GetWidth() or 0) + 0.5) ~= want and not locked then
        content:SetWidth(want)
    end

    -- Rows are sized to what content ACTUALLY is, not to what it wants to be. Rows are not
    -- in the button's anchor family so they stay free in combat, but the set above is
    -- skipped there, and laying them out at the wanted width would overflow frozen content.
    local width = math.floor((content:GetWidth() or 0) + 0.5)
    if width <= 0 then width = want end

    RowPool:Begin()
    ItemButtons:Begin()
    _dragCount = 0
    followMain.n, followWQ.n = 0, 0
    PopupBoxes:ReleaseAll()
    Sections:HideAll()
    ZoneHeaders:Begin()

    -- Before Feed:Build, because Filter reads the popup suppression set to keep a quest
    -- that is drawn as a popup box out of the section run as well.
    Popups:Refresh()

    local byGroup  = Feed:Build()
    self:PaintFilterButton()
    local Card     = ns:GetModule("Card")
    local DragDrop = ns:GetModule("DragDrop")
    local dragProvider = DragDrop and DragDrop.PROVIDER
    local gap      = Card:Gap(math.max(0, (cfg and cfg.blockSpacing) or 2), (Card:State(cfg)))

    local scenarioH = self:_RenderScenario(byGroup[CONTAINER_GROUP], cfg)

    -- Counted off the group rather than off the row loop, because a COLLAPSED section draws no
    -- rows and a collapsed quest list is not an empty one. A hidden section is skipped, since
    -- the rule is about what is on screen. Popups count: a Quest Discovered box is the only
    -- affordance that quest has, Blizzard's own being suppressed.
    local questRows = 0
    do
        local provider = ns:GetModule("Registry"):Get(QUEST_PROVIDER)
        local groups   = provider and provider.groups
        for i = 1, (groups and #groups or 0) do
            local gid = groups[i]
            if not Sections:IsHidden(gid) then
                local g = byGroup[gid]
                questRows = questRows + ((g and g.visibleCount) or 0) + Popups:CountFor(gid)
                    + (TodoMode:Holds(g, cfg) and 1 or 0)
            end
        end
    end

    local y        = 0
    local hasTimed = false
    soonestExpiry  = nil
    focusRow, focusQuestID = nil, nil
    local sectionTops = {}
    local tops = f._sectionTop
    if not tops then tops = {}; f._sectionTop = tops end
    wipe(tops)
    local zoneTops = f._zoneTop
    if not zoneTops then zoneTops = {}; f._zoneTop = zoneTops end
    wipe(zoneTops)
    local indent = ZoneHeaders:Indent(cfg)

    -- The first section's header lives in the band, so the list starts with its body.
    local sticky = f._stickyAnchored and f.stickyBand
    local stickyIDs, stickyTops = f._stickyIDs, f._stickyTops
    if not stickyIDs then
        stickyIDs, stickyTops = {}, {}
        f._stickyIDs, f._stickyTops = stickyIDs, stickyTops
    end
    local stickyN = 0
    -- Each drawn zone's top for the band's second row, and the run of them each section owns.
    local zKeys, zTops, zFirst, zLast = f._stickyZKeys, f._stickyZTops, f._stickyZFirst, f._stickyZLast
    if not zKeys then
        zKeys, zTops, zFirst, zLast = {}, {}, {}, {}
        f._stickyZKeys, f._stickyZTops, f._stickyZFirst, f._stickyZLast = zKeys, zTops, zFirst, zLast
    end
    wipe(zFirst)
    wipe(zLast)
    local stickyZ = 0

    local activeTab = self:ActiveTab()
    -- Combat defers moving the content to the strip's inset, and the tabs wait for both the total
    -- and the drag strip's own inset, which can differ with the same total.
    local stripTop = stripInset(cfg)
    if activeTab and (f._contentTop ~= stripTop + self:TabStripHeight() or f._stripTop ~= stripTop) then activeTab = nil end
    self._activeTab = activeTab
    self:LayoutTabs(activeTab)
    -- Only the zone section's own pass hides its docked bar, and a tab without it skips that pass.
    if activeTab and self:SectionTab("zoneprogress") ~= activeTab then
        local ZoneBar = ns:GetModule("ZoneProgressBar")
        if ZoneBar then ZoneBar:HideDocked() end
    end
    for _, groupID in ipairs(self:_OrderOnTab(Sections:Order(), activeTab)) do
        if Sections:IsVirtual(groupID) then
            local top   = y
            local added, drawn = self:_RenderZoneSection(content, groupID, y, gap,
                                                         sticky and stickyN == 0)
            if drawn then
                sectionTops[#sectionTops + 1] = top
                stickyN = stickyN + 1
                stickyIDs[stickyN], stickyTops[stickyN] = groupID, top
            end
            y = y + added
        else
            local group      = self:_GroupOnTab(groupID, byGroup[groupID], activeTab)
            local popupCount = Popups:CountFor(groupID)
            local anything   = group.visibleCount + popupCount
            -- A shown To-Do count above 0 keeps the header up, so an empty view can still be switched.
            if (anything > 0 or TodoMode:Holds(group, cfg)) and not Sections:IsHidden(groupID) then
                local collapsed = Sections:IsCollapsed(groupID)
                local header    = Sections:Acquire(content, groupID)
                sectionTops[#sectionTops + 1] = y
                tops[groupID] = y
                stickyN = stickyN + 1
                stickyIDs[stickyN], stickyTops[stickyN] = groupID, y
                local headerH = Sections:Place(header, content, y, group, collapsed,
                                               cfg and cfg.showQuestTotal ~= false, popupCount)
                if sticky and stickyN == 1 then
                    header:Hide()
                else
                    y = y + headerH + gap
                end

                if not collapsed then
                    -- Popup boxes sit above the rows in their section, as EQ has them
                    if popupCount > 0 then
                        y = y + PopupBoxes:Render(content, width, y, groupID)
                    end
                    -- The band's zone row follows zone headers only. With the Dungeons header on by
                    -- itself it scrolls with the list, or the row would sit empty over the ungrouped
                    -- quests above it.
                    local zoneSticky = sticky and cfg and cfg.zoneHeaders == true
                    if zoneSticky then zFirst[stickyN] = stickyZ + 1 end
                    -- One pass over the whole section when it has no zone runs.
                    local runs = (group.zoneCount or 0) > 0 and group.zoneRuns or nil
                    for r = 1, (runs and group.zoneCount or 1) do
                        local first, last, left = 1, group.visibleCount, 0
                        local run = runs and runs[r]
                        if run then first, last = run.first, run.last end
                        if run and run.zone ~= "" then
                            local zoneKey = ZoneHeaders:Key(groupID, run.zone)
                            zoneTops[zoneKey] = y
                            local zoneH, zoneCollapsed, zoneHead = ZoneHeaders:Place(content, groupID, run, y, cfg)
                            if zoneSticky then
                                stickyZ = stickyZ + 1
                                zKeys[stickyZ] = zoneKey
                            end
                            -- At the top of the list it joins the first section's header in the
                            -- band. The first zone only, since a collapsed one leaves the next at 0 too.
                            if zoneSticky and y == 0 and stickyZ == zFirst[stickyN] then
                                zoneHead:Hide()
                                zTops[stickyZ] = -(zoneH + gap)
                            else
                                if zoneSticky then zTops[stickyZ] = y end
                                y = y + zoneH + gap
                            end
                            left = indent
                            if zoneCollapsed then last = first - 1 end
                        end
                        for i = first, last do
                            local entry = group.entries[i]
                            if noteExpiry(entry) then hasTimed = true end
                            local row = RowPool:Acquire(content, entry.providerID, entry.id, _buildRow)
                            row:SetWidth(width - left)
                            row:ClearAllPoints()
                            row:SetPoint("TOPLEFT", content, "TOPLEFT", left, -y)
                            if entry.hasItem then ItemButtons:Want(entry.id, row) end
                            y = y + Row:Render(row, entry, width - left, cfg) + gap
                            noteFocus(entry, row)
                            noteFollow(followMain, entry, row)
                            -- After Render, which is what stamps row._entry - DragDrop reads it
                            -- back off the row to scope a drag to its own section and zone.
                            if entry.providerID == dragProvider then
                                _dragCount = _dragCount + 1
                                _dragRows[_dragCount] = row
                            end
                        end
                    end
                    if zoneSticky then zLast[stickyN] = stickyZ end
                end
            end
        end
    end

    -- collectScope walks the whole array, so a row left over from a longer previous pass
    -- would put a retired frame in the drop-index scan.
    for i = _dragCount + 1, #_dragRows do _dragRows[i] = nil end
    ZoneHeaders:Sweep()

    local questContentH = y
    if not locked then content:SetHeight(math.max(1, questContentH)) end

    -- A header and the gap under it, which is what the list gave up for the first one. One
    -- pixel with nothing to show, since the band stays in the chain while the option is on.
    -- A zone row joins it whenever a zone header is drawn, for the whole pass, so the band
    -- never changes height while the list scrolls.
    local bandH = 0
    f._stickyN = sticky and stickyN or 0
    if sticky then
        local row1 = Sections:Height() + gap
        local row2 = (stickyZ > 0) and (ZoneHeaders:Height() + gap) or 0
        bandH = (stickyN > 0) and (row1 + row2) or 1
        f._stickyH, f._stickyRow1, f._stickyRow2, f._stickyZoned = bandH, row1, row2, stickyZ > 0
        if math.abs((sticky:GetHeight() or 0) - bandH) > 0.5 then
            setRegionHeight(sticky, bandH)
        end
    end

    local layoutH   = Growth:LayoutHeight(cfg, f)
    local folded    = f._foldLaid ~= nil
    -- Laid out for the full box, so expanding finds the rows already in place.
    if folded then layoutH = (f._growthMode or "fixed") == "fixed" and cfg.maxHeight or Growth:Room(cfg, f) end
    local available = math.max(1, layoutH - (f._contentTop or stripInset(cfg)) - scenarioH - 2
                                  - bottomInset(cfg))
    local fraction  = (cfg and cfg.worldQuestsPinnedMaxFraction) or WQ_PIN_FRACTION
    local band      = headerBand()

    -- The world quest cap binds and quests take the remainder. Quests scroll, so height
    -- costs them only a drag, where giving them priority instead starved world quests to
    -- questFloor and clipped their first row - the fraction could never apply on a normal
    -- quest log. questFloor is what stops a trailing section becoming a header with no body.
    local eventsCap
    local questFloor = band + 40
    local wqAlone = stickyN == 0
    if wqAlone then
        -- Nothing else drawn, so the whole room less the band's pixel, the list's 1 px and the gap.
        eventsCap = math.max(0, available - bandH - 3)
    elseif cfg and cfg.worldQuestsHeightOverride then
        local wqWant = band + math.max(0, cfg.worldQuestsHeight or 0)
        eventsCap = math.max(0, math.min(wqWant, available - questFloor))
    else
        eventsCap = math.max(0, math.min(math.floor(available * fraction), available - questFloor))
    end

    local wqH, wqTimed = self:_RenderPinnedWorldQuests(byGroup[PINNED_GROUP], eventsCap, width, cfg)
    if wqTimed then hasTimed = true end

    -- Only snap the clip up when the cut lands inside a header's own row. Snapping when a
    -- body merely overflows would collapse the viewport to the sections above it.
    local scrollH = math.min(questContentH, available - (wqH or 0) - bandH)
    if scrollH < questContentH then
        local headerGap = Sections:Height() + gap
        for i = #sectionTops, 1, -1 do
            local top = sectionTops[i]
            if top > 0 and top < scrollH then
                if scrollH - top < headerGap then scrollH = top end
                break
            end
        end
    end
    if scrollH < 1 then scrollH = 1 end

    if not locked then
        f.scroll:SetSize(math.max(1, width), scrollH)
        if f.scroll.UpdateScrollChildRect then f.scroll:UpdateScrollChildRect() end
        clampScroll(f.scroll, questContentH, scrollH)
    end
    -- The world quest region's 2 px gap, which available leaves out. At Top a hidden region still holds
    -- its 1 px and its gap in the chain (f._wqTop is the position as anchored).
    local target
    if folded then
        if not locked and math.abs((f:GetHeight() or 0) - foldedHeight(cfg)) > 0.5 then target = foldedHeight(cfg) end
    else
        target = Growth:Target(cfg, f, locked, layoutH,
            available - (wqH or 0) - bandH - scrollH - ((wqH or 0) > 0 and 2 or (f._wqTop and 3 or 0)))
    end
    f._growFit = nil
    if target then f:SetHeight(target) end

    self:_UpdateSticky()
    -- Styled here rather than per scroll step, and after the update so a header made for
    -- this pass already carries its text when it is measured.
    local heads = f.stickyBand and f.stickyBand.heads
    for i = 1, (heads and #heads or 0) do Sections:ApplyStyle(heads[i]) end

    RowPool:Sweep(_resetRow)
    -- After Sweep, so a retired row's button retires with it, and after the sizing above so
    -- the anchor arithmetic reads settled positions.
    ItemButtons:Commit()
    -- After Commit, so a button this pass built takes the fade too.
    Row:SyncDim()
    self:_EnsureTimerTicker(hasTimed, soonestExpiry)
    self:_ArmHeightCheck()

    -- After the layout, so it is settled before a rule is allowed to paint over it. Apply is only
    -- re-entered when the count crosses zero, so this is a no-op on almost every render.
    local Visibility = ns:GetModule("Visibility")
    if Visibility then
        Visibility:SetFocus(focusRow, focusQuestID)
        Visibility:SetQuestRows(questRows)
        Visibility:ReleaseInput()
    end
    local GamepadNav = ns:GetModule("GamepadNav")
    if GamepadNav then GamepadNav:Refresh() end
    self:PaintLogCount()
    ns:GetModule("API"):NotifyLayout()
end

-- Row's change gate keys on the formatted time string, so a plain Render only repaints
-- the rows whose countdown actually rolled over. No Invalidate needed here.
--
-- Thirty seconds is right for a world quest measured in hours and wrong for the last minute of
-- a quest log timer, where the row counts in seconds and would sit half a minute stale. The
-- faster rate is entered only inside that final stretch and left again the moment the row is
-- gone, so the render rate v1.17.0 exists to cut is untouched everywhere else.
local TICK_SLOW, TICK_FAST, FAST_WINDOW = 30, 5, 90

function Tracker:_EnsureTimerTicker(wanted, soonest)
    local want = 0
    if wanted then
        local left = soonest and (soonest - time()) or nil
        -- Not gated by client: retail's quest log timers count their last minute in seconds too.
        local fast = left and left <= FAST_WINDOW
        want = fast and TICK_FAST or TICK_SLOW
    end

    -- Compared against the rate the live ticker was CREATED with, not against the request, or
    -- crossing into the window would cancel and rebuild the ticker on every render from then on.
    if self._timerRate == want then return end

    if self._timerTicker then
        self._timerTicker:Cancel()
        self._timerTicker = nil
    end
    self._timerRate = want
    if want > 0 then
        self._timerTicker = C_Timer.NewTicker(want, function()
            local f = self.frame
            if f and f:IsShown() then self:Render() end
        end)
    end
end

-- Records intent and lets Visibility do the painting. Branching on IsShown instead would
-- invert the toggle whenever a rule already had the tracker hidden, and the flag is what
-- keeps a manual hide from being undone by the next visibility event.
function Tracker:Toggle()
    local f = self.frame
    if not f then return end
    f._eqotUserHidden = (not f._eqotUserHidden) or nil

    local V = ns:GetModule("Visibility")
    if V then
        V:Apply()
        if not f._eqotUserHidden and V:IsRuleHiding() then
            ns:Print(L["a visibility rule is keeping the tracker hidden - see /eqot, General."])
        end
        return
    end

    if f._eqotUserHidden then f:Hide() else f:Show(); self:Render() end
end

function Tracker:ResetPosition()
    -- Sizing and re-anchoring the tracker itself is protected once it hosts a secure
    -- button, so /eqot reset in combat lands when combat ends rather than erroring
    if secureLocked() then
        ns:GetModule("Events"):RunWhenOutOfCombat("eqot.resetPosition", resetPositionWhenSafe)
        return
    end
    local DB  = ns:GetModule("DB")
    local cfg = DB:Tracker()
    local d   = DB.defaults.profile.tracker
    cfg.anchor, cfg.relativePoint = d.anchor, d.relativePoint
    cfg.xOffset, cfg.yOffset      = d.xOffset, d.yOffset
    cfg.width, cfg.maxHeight      = d.width, d.maxHeight
    if self.frame then self.frame:SetSize(cfg.width, cfg.maxHeight) end
    self:_ApplyPosition(cfg.anchor, cfg.relativePoint, cfg.xOffset, cfg.yOffset)
    local Growth = ns:GetModule("Growth")
    if Growth and Growth:Mode(cfg) ~= "fixed" then
        if self.frame then self.frame._growthMode = "fixed" end
        self:ApplyGrowth()
    else
        self:Render()
    end
end

function Tracker:OnEnable()
    -- No frame at all, rather than a hidden one: every method here already answers a missing
    -- frame, and nothing is left to hold a secure button or run a render.
    if ns:UsesBlizzardTracker() then return end
    self:BuildFrame()

    local Registry = ns:GetModule("Registry")
    Registry:OnDirty(function() self:Refresh() end)

    local Distance = ns:GetModule("Distance")
    if Distance then Distance:OnDirty(function() self:Refresh() end) end
    local Chain = ns:GetModule("Chain")
    if Chain then Chain:OnDirty(function() self:Refresh() end) end

    -- The level-gap title color (Era and TBC, and any quest without the game's answer) is
    -- player-level relative, so on a ding it is the COMPARISON BASE that moved and no memoized
    -- field can see that - the repaint gate has to be cleared before a render will redraw it.
    ns:GetModule("Events"):On("PLAYER_LEVEL_UP", function()
        ns:GetModule("Row"):Invalidate()
        self:Refresh()
    end)

    self:ApplyHeaderIcons()
    self:Render()
end
