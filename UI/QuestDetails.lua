local _, ns = ...

local QD   = ns:RegisterModule("QuestDetails", {})
local L    = ns.L
local Util = ns.Util

-- On WoW Forever, Blizzard's own details panel opened from addon code was measured tainting the map's details quest
-- id, the likeliest cause of taint bug C, so the quests provider asks for this window there instead. Built from quest
-- log reads alone, so it opens in a fight.
local WIDTH, HEIGHT = 360, 480
local PAD      = 14
local GAP      = 8
local LINE_GAP = 4
local FOOTER_H = 44
local CHECK_SIZE = 12
local CHECK_GAP  = 4
local VOICE_SIZE = 14
-- The scroll area's left and right insets plus the library scroll bar's room (6 wide, 2 each side).
local CONTENT_INSET = PAD + 4 + 10
local FONT_WAIT = 2
local RECHECK   = 1
local RELAYS    = 3
-- Drawn rather than hidden, in case the client loads a font only for text it draws.
local FAINT     = 0.01

local started = false
local ui, win, area, content, footer
local buttons = {}
local voice
local shown = {}
local stats = { opens = 0, gone = 0, relaid = 0, gaveUp = 0 }
local armed, rechecking = false, false
local gaveUp, blank = false, false
local waitUntil
local relays = 0
local menuEntry = {}
local offered = {}
local metaParts = {}
local FOOTER_ORDER = {}

-- The game's own word, so a heading needs no translation of ours.
local function gameWord(name, fallback)
    local s = _G[name]
    return (type(s) == "string" and s ~= "") and s or fallback
end

local function coinText(amount)
    local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
    return (f and f(amount)) or tostring(amount)
end

local function qualityColor(quality)
    local f = (C_Item and C_Item.GetItemQualityColor) or GetItemQualityColor
    if not (quality and f) then return 1, 1, 1 end
    local r, g, b = f(quality)
    return r or 1, g or 1, b or 1
end

-- Copied at each open and refresh, since an entry is valid only until the next pass.
local function snapshot()
    local e = ns:GetModule("Feed"):Find(shown.providerID, shown.id)
    if not e then return end
    shown.title, shown.level, shown.typeTag, shown.difficulty = e.title, e.level, e.typeTag, e.difficulty
    shown.canGroup, shown.elite, shown.repeatTag = e.canGroup, e.elite, e.repeatTag
end

local pools = { text = {}, check = {}, item = {} }
local used = { text = 0, check = 0, item = 0 }

-- From the window's own width, which the footer may have just widened, rather than a measure the client
-- settles only later.
local function contentWidth()
    return math.max(1, win:GetWidth() - CONTENT_INSET)
end

local function times()
    local RT = ns:GetModule("RewardTooltip")
    return (RT and RT.TIMES) or "x"
end

-- Its height, and whether it holds text that reads 0 high.
local function measure(fs)
    local h = math.ceil(fs:GetStringHeight() or 0)
    return h, h <= 0 and (fs:GetText() or "") ~= ""
end

local function placeText(style, s, r, g, b, x, y, w)
    used.text = used.text + 1
    local fs = pools.text[used.text]
    if not fs then
        fs = content:CreateFontString(nil, "OVERLAY")
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        pools.text[used.text] = fs
    end
    -- Text the window's font cannot draw takes the client's font object, which carries a face for every alphabet,
    -- as the library's own lines do.
    if ui:NeedsClientFont(s) then
        fs:SetFontObject(GameFontHighlight)
    else
        fs:SetFont(ui:Font(style))
    end
    fs:SetTextColor(r, g, b)
    fs:SetWidth(w)
    fs:SetText(s)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", content, "TOPLEFT", x, -y)
    fs:Show()
    local h, unread = measure(fs)
    fs._laidH = h
    if unread then blank = true end
    return h, fs
end

local function placeCheck(fs)
    used.check = used.check + 1
    local tex = pools.check[used.check]
    if not tex then
        tex = content:CreateTexture(nil, "OVERLAY")
        tex:SetSize(CHECK_SIZE, CHECK_SIZE)
        Util.SafeSetAtlas(tex, "common-icon-checkmark")
        pools.check[used.check] = tex
    end
    tex:ClearAllPoints()
    tex:SetPoint("TOPRIGHT", fs, "TOPLEFT", -CHECK_GAP, 0)
    tex:Show()
end

local function itemEnter(btn)
    local QR = ns:GetModule("QuestRewards")
    local link = QR and QR:ItemLink(shown.id, btn._line)
    if not link then return end
    local tip = Util.Tooltip()
    tip:SetOwner(btn, "ANCHOR_RIGHT")
    tip:SetHyperlink(link)
    tip:Show()
end

local function placeItem(text, r, g, b, line, y, w)
    used.item = used.item + 1
    local btn = pools.item[used.item]
    if not btn then
        btn = CreateFrame("Button", nil, content)
        btn._line = {}
        btn:SetScript("OnEnter", itemEnter)
        btn:SetScript("OnLeave", function() Util.Tooltip():Hide() end)
        pools.item[used.item] = btn
    end
    local h, fs = placeText("label", text, r, g, b, 0, y, w)
    btn._line.link, btn._line.slot, btn._line.index = line.link, line.slot, line.index
    btn:ClearAllPoints()
    btn:SetPoint("TOPLEFT", fs, "TOPLEFT")
    btn:SetSize(math.max(1, math.min(w, math.ceil(fs:GetStringWidth() or w))), math.max(1, h))
    btn:Show()
    return h
end

local function heading(s, y, w)
    local r, g, b = ui:Color("accent")
    local h = placeText("groupLabel", s, r, g, b, 0, y, w)
    return y + h + LINE_GAP
end

local function paragraph(s, y, w)
    local r, g, b = ui:Color("label")
    local h = placeText("label", s, r, g, b, 0, y, w)
    return y + h + GAP
end

local function titleColor()
    local d = shown.difficulty
    if type(d) == "number" and type(GetDifficultyColor) == "function" then
        local okCall, c = pcall(GetDifficultyColor, d)
        if okCall and type(c) == "table" and c.r then return c.r, c.g, c.b end
    end
    return ui:Color("text")
end

-- The same words the row's title draws: the elite +, the quest's type and its Daily or Weekly word.
local function metaLine()
    for i = #metaParts, 1, -1 do metaParts[i] = nil end
    if type(shown.level) == "number" and shown.level > 0 then
        metaParts[1] = gameWord("UNIT_LEVEL_TEMPLATE", "Level %d"):format(shown.level) .. (shown.elite and "+" or "")
    end
    local tag, again = shown.typeTag, shown.repeatTag
    if type(tag) == "string" and tag ~= "" then metaParts[#metaParts + 1] = tag end
    if type(again) == "string" and again ~= "" then metaParts[#metaParts + 1] = again end
    return table.concat(metaParts, "  ")
end

local function rewardLines(lines, y, w)
    local seen = false
    for i = 1, #lines do
        local e = lines[i]
        if e.kind ~= "objective" then
            if not seen then
                y = heading(gameWord("REWARDS", "Rewards"), y + GAP, w)
                seen = true
            end
            local h = 0
            if e.kind == "money" then
                local r, g, b = ui:Color("text")
                h = placeText("label", coinText(e.amount), r, g, b, 0, y, w)
            elseif e.kind == "xp" then
                local r, g, b = ui:Color("text")
                h = placeText("label", L["%d XP"]:format(e.amount), r, g, b, 0, y, w)
            elseif e.kind == "item" then
                local label = e.name or ""
                if e.count and e.count > 1 then label = label .. " " .. times() .. e.count end
                local r, g, b = qualityColor(e.quality)
                h = placeItem(label, r, g, b, e, y, w)
            elseif e.kind == "choices" then
                h = placeText("label", L["Choose one:"], 0.9, 0.8, 0.3, 0, y, w)
            elseif e.kind == "currency" then
                local label = e.name or ""
                if e.count and e.count > 1 then label = label .. " " .. times() .. e.count end
                h = placeText("label", label, 0.85, 0.85, 1.0, 0, y, w)
            end
            y = y + h + LINE_GAP
        end
    end
    return y
end

local function hideUnused()
    for i = used.text + 1, #pools.text do pools.text[i]:Hide() end
    for i = used.check + 1, #pools.check do pools.check[i]:Hide() end
    for i = used.item + 1, #pools.item do pools.item[i]:Hide() end
end

-- The footer follows the quest's own menu, so Share shows only where the menu offers it. Answers the width the
-- shown buttons need, since their labels run longer in German and French than the window's own width.
local function layoutFooter()
    local Registry = ns:GetModule("Registry")
    local provider = Registry:Get(shown.providerID)
    for k in pairs(offered) do offered[k] = nil end
    if provider and provider.GetEntryMenu then
        menuEntry.id, menuEntry.providerID = shown.id, shown.providerID
        menuEntry.title, menuEntry.canGroup = shown.title, shown.canGroup
        local items = provider:GetEntryMenu(menuEntry) or {}
        for i = 1, #items do
            if items[i].id then offered[items[i].id] = true end
        end
    end
    local RowMenu = ns:GetModule("RowMenu")
    buttons.share:SetShown(offered.share == true)
    buttons.share:SetText(RowMenu:Label("share"))
    local track = offered.untrack and "untrack" or "track"
    buttons.track._item = track
    buttons.track:SetText(RowMenu:Label(track))
    buttons.track:SetShown(offered.track == true or offered.untrack == true)
    local prev
    local need = PAD * 2
    local gap = ui:Spacing("buttonGap")
    for _, b in ipairs(FOOTER_ORDER) do
        if b.Fit then b:Fit() end
        b:ClearAllPoints()
        if b:IsShown() then
            if prev then
                b:SetPoint("RIGHT", prev, "LEFT", -gap, 0)
                need = need + gap
            else
                b:SetPoint("RIGHT", footer, "RIGHT", -PAD, 0)
            end
            need = need + b:GetWidth()
            prev = b
        end
    end
    return need
end

local function resetSettle()
    waitUntil, gaveUp, relays = nil, false, 0
end

local arm

local function recheck()
    rechecking = false
    QD:Refresh()
end

-- Seen on WoW Forever: on the first open of a session every line in one font was laid out as if 0 high. The
-- heights are read again each frame until they hold, and once a second after giving up.
local function settle()
    armed = false
    if not (win:IsShown() and shown.id) then return end
    local unread, moved = false, false
    for i = 1, used.text do
        local h, none = measure(pools.text[i])
        if none then unread = true end
        if h ~= pools.text[i]._laidH then moved = true end
    end
    if unread and gaveUp then
        if rechecking then return end
        rechecking = true
        C_Timer.After(RECHECK, recheck)
    elseif unread then
        waitUntil = waitUntil or GetTime() + FONT_WAIT
        if GetTime() < waitUntil then return arm() end
        gaveUp = true
        stats.gaveUp = stats.gaveUp + 1
        QD:Refresh()
    elseif moved then
        if relays >= RELAYS then
            content:SetAlpha(1)
            return
        end
        relays = relays + 1
        blank = true
        QD:Refresh()
    else
        resetSettle()
    end
end

function arm()
    if armed then return end
    armed = true
    C_Timer.After(0, settle)
end

function QD:Refresh()
    if not (win and win:IsShown() and shown.id) then return end
    local QR = ns:GetModule("QuestRewards")
    if not QR:InLog(shown.id) then
        stats.gone = stats.gone + 1
        win:Hide()
        return
    end
    snapshot()
    win:SetWidth(math.max(WIDTH, layoutFooter()))
    used.text, used.check, used.item = 0, 0, 0
    local waited = blank
    blank = false
    local w = contentWidth()
    local Voice = ns:GetModule("Voice")
    local voiced = Voice ~= nil and Voice:Shown("quest-log") and Voice:Has(shown.id)
    local titleW = voiced and (w - VOICE_SIZE - GAP) or w

    local r, g, b = titleColor()
    local h = placeText("title", shown.title or QR:Title(shown.id) or "", r, g, b, 0, 0, titleW)
    local y = h + LINE_GAP
    voice._questID = voiced and shown.id or nil
    voice:ClearAllPoints()
    voice:SetPoint("TOPRIGHT", content, "TOPLEFT", w, 0)
    voice:SetShown(voiced)
    if voiced then voice:Paint() end

    local meta = metaLine()
    if meta ~= "" then
        local mr, mg, mb = ui:Color("muted")
        y = y + placeText("hint", meta, mr, mg, mb, 0, y, w) + GAP
    else
        y = y + GAP
    end

    local summary, story = QR:DetailsText(shown.id)
    local lines = QR:Lines(shown.id)
    y = heading(gameWord("QUEST_OBJECTIVES", "Quest Objectives"), y, w)
    if summary then y = paragraph(summary, y, w) end
    local indent = CHECK_SIZE + CHECK_GAP
    for i = 1, #lines do
        local e = lines[i]
        if e.kind == "objective" then
            local cr, cg, cb
            if e.done then cr, cg, cb = 0.40, 0.85, 0.40 else cr, cg, cb = ui:Color("text") end
            local oh, fs = placeText("label", e.text, cr, cg, cb, indent, y, w - indent)
            if e.done then placeCheck(fs) end
            y = y + oh + LINE_GAP
        end
    end
    if story then
        y = heading(gameWord("QUEST_DESCRIPTION", "Description"), y + GAP, w)
        y = paragraph(story, y, w)
    end
    y = rewardLines(lines, y, w)
    hideUnused()
    area:SetContentSize(w, y + PAD)
    if waited and not blank then stats.relaid = stats.relaid + 1 end
    content:SetAlpha((blank and not gaveUp) and FAINT or 1)
    arm()
end

local function act(item)
    local id, providerID = shown.id, shown.providerID
    local provider = ns:GetModule("Registry"):Get(providerID)
    if not (id and provider and provider.OnEntryMenuSelect) then return end
    ns:GetModule("RowMenu"):Answer(provider:OnEntryMenuSelect(id, item), providerID, id)
    local Tracker = ns:GetModule("Tracker")
    if Tracker then Tracker:Refresh() end
    QD:Refresh()
end

-- Beside the tracker, on the side with more room. Clamped to the screen by the window itself.
local function place()
    win:ClearAllPoints()
    local Tracker = ns:GetModule("Tracker")
    local t = Tracker and Tracker.frame
    local left, right, top = t and t:GetLeft(), t and t:GetRight(), t and t:GetTop()
    if not (left and right and top) then
        win:SetPoint("CENTER")
        return
    end
    local k = t:GetEffectiveScale() / win:GetEffectiveScale()
    left, right, top = left * k, right * k, top * k
    local screen = UIParent:GetWidth() * UIParent:GetEffectiveScale() / win:GetEffectiveScale()
    if (left + right) / 2 > screen / 2 then
        win:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", left - GAP, top)
    else
        win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", right + GAP, top)
    end
end

local function build()
    if win then return true end
    local Options = ns:GetModule("Options")
    ui = Options and Options.ui
    if not ui then return false end
    win = ui:CreateWindow({ name = "EQOTQuestDetailsFrame", title = gameWord("QUEST_DETAILS", "Quest Details"),
                            width = WIDTH, height = HEIGHT })
    area = ui:CreateScrollArea(win.body, {})
    area:SetPoint("TOPLEFT", win.body, "TOPLEFT", PAD, -PAD)
    area:SetPoint("BOTTOMRIGHT", win.body, "BOTTOMRIGHT", -4, FOOTER_H + 4)
    content = area.content

    voice = ns:GetModule("Row"):VoiceButton(content, false)

    footer = CreateFrame("Frame", nil, win.body)
    footer:SetPoint("BOTTOMLEFT")
    footer:SetPoint("BOTTOMRIGHT")
    footer:SetHeight(FOOTER_H)
    footer._controls = {}
    ui:Paint(footer, "chrome", "divider", "T")
    buttons.close = ui:CreateButton(footer, L["Close"], nil, function() win:Hide() end)
    buttons.track = ui:CreateButton(footer, L["Track Quest"], nil, function(b) act(b._item or "track") end)
    buttons.share = ui:CreateButton(footer, "", nil, function() act("share") end)
    buttons.map = ui:CreateButton(footer, L["Show on Map"], nil, function() act("showmap") end, nil, "primary")
    FOOTER_ORDER[1], FOOTER_ORDER[2], FOOTER_ORDER[3], FOOTER_ORDER[4] = buttons.close, buttons.track, buttons.share, buttons.map

    win:HookScript("OnHide", function(f)
        -- An ancestor hide (Alt-Z) is not a close.
        if f:IsShown() then return end
        shown.id, shown.providerID = nil, nil
        voice._questID = nil
        resetSettle()
    end)
    win:HookScript("OnShow", function() QD:Refresh() end)
    return true
end

function QD:Open(providerID, id)
    if not (started and providerID and type(id) == "number") then return false end
    if not build() then return false end
    local fresh = shown.id ~= id or shown.providerID ~= providerID
    if fresh then relays, blank = 0, false end
    shown.providerID, shown.id = providerID, id
    shown.title, shown.level, shown.typeTag, shown.difficulty, shown.canGroup = nil, nil, nil, nil, nil
    shown.elite, shown.repeatTag = nil, nil
    stats.opens = stats.opens + 1
    if not win:IsShown() then
        place()
        win:Show()
    else
        self:Refresh()
    end
    if fresh then area:ScrollTo(0, 0) end
    return true
end

function QD:Toggle(providerID, id)
    if win and win:IsShown() and shown.id == id and shown.providerID == providerID then
        win:Hide()
        return
    end
    self:Open(providerID, id)
end

function QD:IsShowing(providerID, id)
    return win ~= nil and win:IsShown() and shown.id == id and shown.providerID == providerID
end

function QD:OnEnable()
    started = true
    local Events = ns:GetModule("Events")
    local function maybe()
        if win and win:IsShown() then Events:Debounce("questDetails", 0.2, function() QD:Refresh() end) end
    end
    Events:On("QUEST_LOG_UPDATE", maybe)
    Events:On("QUEST_REMOVED", maybe)
    Events:On("QUEST_TURNED_IN", maybe)
    Events:On("GROUP_ROSTER_UPDATE", maybe)
    -- A reward item the client has not cached yet has no name, so Lines leaves it out until it arrives.
    Events:On("GET_ITEM_INFO_RECEIVED", maybe)
    local Voice = ns:GetModule("Voice")
    if Voice then
        Voice:Listen(function(what)
            if not (win and win:IsShown()) then return end
            if what == "audio" and voice:IsShown() then voice:Paint() else QD:Refresh() end
        end)
    end
end

function QD:DebugLine()
    if not started then return "quest details: off" end
    local DB = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    local state = "not used on this client"
    if ns.IsForever() then
        state = (cfg and cfg.questDetailsWindow == false) and "box unticked, map only" or "on (Forever)"
    end
    return ("quest details: %s | showing %s | %d opens, %d closed by the quest leaving | laid out again %d, gave up %d")
        :format(state,
            (win and win:IsShown() and shown.id) and tostring(shown.id) or "none", stats.opens, stats.gone,
            stats.relaid, stats.gaveUp)
end
