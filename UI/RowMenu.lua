local _, ns = ...

local RowMenu = ns:RegisterModule("RowMenu", {})
local L       = ns.L

-- Same seam as LABELS, for the other direction: a provider that refuses an action returns a
-- reason token and this is where it becomes something the player can read.
local REFUSALS = {
    combat      = L["You cannot abandon a quest while in combat."],
    shareCombat = L["You cannot share a quest while in combat."],
    unavailable = L["This game version cannot abandon quests from the tracker."],
    stale       = L["That quest is no longer in your quest log."],
    mapCombat   = L["You cannot open the map from the tracker while in combat."],
    mapGamepad  = L["While the Gamepad UI is on, open the map with your controller."],
}

function RowMenu:Refuse(token)
    if token and REFUSALS[token] then ns:Print(REFUSALS[token]) end
end

-- "details" is the quest provider asking for the Quest Details window, opened from here so Data/ never
-- drives a frame. A title click toggles it, as it toggles the map elsewhere.
function RowMenu:Answer(token, providerID, entryID, toggle)
    if token ~= "details" then return self:Refuse(token) end
    local QD = ns:GetModule("QuestDetails")
    if not QD then return end
    if toggle then QD:Toggle(providerID, entryID) else QD:Open(providerID, entryID) end
end

-- Providers return item IDs, never translatable wording, so Data/ stays free of display text
-- and the manifest has one place to harvest. The title row carries the quest name as data, and
-- an API-registered item supplies its own already-translated label.
local LABELS = {
    pin        = L["Pin to tracker"],
    unpin      = L["Unpin from tracker"],
    track      = L["Track Quest"],
    untrack    = L["Untrack Quest"],
    focus      = L["Focus"],
    unfocus    = L["Unfocus"],
    supertrack = L["Super-track (follow arrow)"],
    openlog    = L["Open in Map & Quest Log"],
    popout     = L["Pop Out Quest Details"],
    findgroup  = L["Find Group"],
    -- The game's own words, as Blizzard's tracker menu and Classic's quest log label Share.
    share      = SHARE_QUEST or "Share Quest",
    link       = L["Link Quest"],
    wowhead    = L["Search on Wowhead"],
    youtube    = L["Search on YouTube"],
    abandon    = L["Abandon Quest"],
    minimize   = L["Minimize Quest"],
    maximize   = L["Maximize Quest"],
}

-- After Share Quest's 57, before Wowhead's 60.
local LINK = { id = "link", order = 58 }

-- Folding is a display action, so the menu adds it itself and no provider's menu changes.
local MINIMIZE = { id = "minimize", order = 15 }
local MAXIMIZE = { id = "maximize", order = 15 }

local scratch = {}

function RowMenu:Label(id)
    return LABELS[id]
end

local function byOrder(a, b)
    if a.order == b.order then return (a.id or "") < (b.id or "") end
    return a.order < b.order
end

-- Wowhead serves a separate site per game version, and a Classic quest id is a different quest
-- on the retail site, or a 404. Retail is read as a capability rather than a flavor test, and
-- GetExpansionLevel then names which Classic site - nothing in the 60+ probed values separates
-- Era from TBC. Only the two shipped Classic flavors are listed, so a new TOC adds its row here.
local WOWHEAD_GAME = { [0] = "classic/", [1] = "tbc/" }

-- Wowhead's own locale paths, which are not the client's locale codes. An unlisted client
-- language falls through to the English site rather than to a URL that does not resolve.
local WOWHEAD_LANG = {
    frFR = "fr/", deDE = "de/", esES = "es/", esMX = "es/", itIT = "it/",
    ptBR = "pt/", ptPT = "pt/", ruRU = "ru/", koKR = "ko/", zhCN = "cn/",
}

-- WoW Forever runs the retail quest log, so only its interface range, the packager's 16xxx, tells
-- it apart from retail.
local function isForever()
    local toc = tonumber((select(4, GetBuildInfo())))
    return toc ~= nil and toc >= 16000 and toc < 17000
end

local function expansionLevel()
    return type(GetExpansionLevel) == "function" and GetExpansionLevel() or 0
end

-- Handled here rather than dispatched: opening a link needs the ID and nothing else, so
-- routing it through a provider would be Data/ reaching into UI/ for no gain.
local function wowhead(entryID)
    local game = ""
    if not ns.Has.QuestLog then
        game = WOWHEAD_GAME[expansionLevel()] or "classic/"
    elseif isForever() then
        game = "forever/"
    end
    local lang = WOWHEAD_LANG[GetLocale()] or ""
    ns:ShowURL("https://www.wowhead.com/" .. game .. lang .. "quest=" .. tostring(entryID))
end

-- Added to the YouTube search, so a Classic quest finds Classic guides.
local YOUTUBE_GAME = { [0] = "Classic ", [1] = "TBC Classic " }

local function youtube(title)
    if type(title) ~= "string" or title == "" then return end
    local game = ""
    if not ns.Has.QuestLog then
        game = YOUTUBE_GAME[expansionLevel()] or "Classic "
    elseif isForever() then
        game = "Forever "
    end
    local query = ("WoW %squest \"%s\""):format(game, title)
    query = query:gsub("[^%w%-%._~ ]", function(c) return ("%%%02X"):format(c:byte()) end):gsub(" ", "+")
    ns:ShowURL("https://www.youtube.com/results?search_query=" .. query)
end

local function linkQuest(entryID, title, level)
    local text = ns:GetModule("QuestLink"):For(entryID, title, level)
    if not text then return end
    if ns.Util.ChatWindow() then
        ns.Util.InsertLink(text)
    else
        ns.Util.OpenChat(text)
    end
end

-- Dispatched against the entry ID rather than the entry table: the menu outlives the render
-- that opened it, and entries are rebuilt on every quest event.
local function run(providerID, entryID, item, snap, title, level)
    if item.external then
        item.external.onClick(providerID, entryID)
    elseif item.id == "wowhead" then
        wowhead(entryID)
    elseif item.id == "youtube" then
        youtube(title)
    elseif item == LINK then
        linkQuest(entryID, title, level)
    elseif item == MINIMIZE or item == MAXIMIZE then
        local DB = ns:GetModule("DB")
        ns:GetModule("Fold"):Set(snap, item == MINIMIZE, DB and DB:Tracker())
    else
        local provider = ns:GetModule("Registry"):Get(providerID)
        if provider and provider.OnEntryMenuSelect then
            RowMenu:Answer(provider:OnEntryMenuSelect(entryID, item.id), providerID, entryID)
        end
    end
    local Tracker = ns:GetModule("Tracker")
    if Tracker then Tracker:Refresh() end
end

-- The sorted items land in the reused scratch list: copy them before anything else collects.
local function collect(row)
    -- No OnEnable, so ns:IsModuleDisabled never covers this. Honored directly, as DragDrop and
    -- ItemButtons do, or /eqot disable all leaves the menu live - and StaticPopup and the quest
    -- log popout behind it are the newest taint vectors a bisection would be trying to rule out.
    if ns:SafeMode() then return nil end

    local entry, providerID = row._entry, row._providerID
    if not (entry and providerID) then return nil end

    local provider = ns:GetModule("Registry"):Get(providerID)
    if not (provider and provider.GetEntryMenu and provider.OnEntryMenuSelect) then return nil end

    local items = provider:GetEntryMenu(entry)
    if not items then return nil end

    local entryID = entry.id

    for i = #scratch, 1, -1 do scratch[i] = nil end
    for i = 1, #items do
        scratch[#scratch + 1] = items[i]
        -- Beside Wowhead wherever a provider offers it. The same order, so the id breaks the tie.
        if items[i].id == "wowhead" then scratch[#scratch + 1] = { id = "youtube", order = items[i].order } end
    end
    if provider.idSpace == "quest" and #items > 0 then scratch[#scratch + 1] = LINK end
    ns:GetModule("API"):MenuItemsFor(providerID, entryID, scratch)
    -- What the fold rule reads, kept as the menu opened: the row may show another quest by the click.
    local Fold, snap = ns:GetModule("Fold"), nil
    if Fold:Foldable(entry) then
        snap = { id = entryID, providerID = providerID, state = entry.state, clickToComplete = entry.clickToComplete }
        local DB  = ns:GetModule("DB")
        local cfg = DB and DB:Tracker()
        if Fold:IsFolded(snap, cfg) then
            scratch[#scratch + 1] = MAXIMIZE
        elseif Fold:CanFold(snap, cfg) then
            scratch[#scratch + 1] = MINIMIZE
        end
    end
    table.sort(scratch, byOrder)
    return scratch, snap, entry, providerID
end

-- Pin and fold run whichever of their pair the menu offers.
local SHORTCUT_ITEMS = {
    clickOpenLog = { openlog = true },
    clickUntrack = { untrack = true },
    clickShare   = { share = true },
    clickLink    = { link = true },
    clickPin     = { pin = true, unpin = true },
    clickFold    = { minimize = true, maximize = true },
}

function RowMenu:RunShortcut(row, shortcut)
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    if not (cfg and shortcut) then return false end
    local wanted
    for _, key in ipairs(ns.CLICK_ACTIONS) do
        if cfg[key] == shortcut then
            wanted = SHORTCUT_ITEMS[key]
            break
        end
    end
    if not wanted then return false end

    local items, snap, entry, providerID = collect(row)
    if not items then return false end
    for i = 1, #items do
        local it = items[i]
        if it.id and not it.external and wanted[it.id] then
            run(providerID, entry.id, it, snap, entry.title, entry.level)
            return true
        end
    end
    return false
end

function RowMenu:Show(row)
    local items, snap, entry, providerID = collect(row)
    if not (items and #items > 0) then return false end
    local entryID, title, level = entry.id, entry.title, entry.level

    -- Drawn by the EverythingUI library's menu, an addon frame, in place of Blizzard's MenuUtil.
    local menu = {}
    for i = 1, #items do
        local it = items[i]
        if it.kind == "title" then
            menu[#menu + 1] = { kind = "title", text = it.text or "" }
        elseif it.kind == "divider" then
            menu[#menu + 1] = { kind = "divider" }
        else
            local label = it.label or LABELS[it.id]
            if label then
                menu[#menu + 1] = { text = label, danger = it.danger and true or nil,
                                    onClick = function() run(providerID, entryID, it, snap, title, level) end }
            end
        end
    end
    menu[#menu + 1] = { kind = "divider" }
    menu[#menu + 1] = { text = L["Cancel"] }
    ns:GetModule("Options").ui:ShowMenu(menu)
    return true
end
