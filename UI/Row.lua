local _, ns = ...

local Row   = ns:RegisterModule("Row", {})
local Entry = ns:GetModule("Entry")
local Util  = ns.Util
local L     = ns.L

local STATE, LINE, ICON = Entry.STATE, Entry.LINE, Entry.ICON

local PAD_X, PAD_Y     = 6, 2
local ICON_SIZE        = 26
local ICON_GAP         = 4

-- Native atlas size, kept separate from the 26px holder it deliberately overhangs, as EQ
-- does. Drawing these at ICON_SIZE shrinks them to 81% inside the same 50x50 glow.
local POI_ICON_SIZE    = 32

-- The ring deliberately overhangs the 26px icon column, matching the default tracker
local WQ_RING_SIZE     = 33
local WQ_STAR_SIZE     = 18
local WQ_RING_TEXTURE  = "Interface/WorldMap/UI-QuestPoi-NumberIcons"
local WQ_RING_TRACKED  = { 0.500, 0.625, 0.375, 0.5 }
local WQ_RING_NORMAL   = { 0.875, 1.000, 0.375, 0.5 }
local WQ_FALLBACK      = "Worldquest-icon"

-- Used only where the retail POI atlas art is absent. SafeSetAtlas blanks the texture on a
-- miss, so without these the icon column is empty while the row still pays for its width.
-- Both files were measured present on 1.15.9 and 2.5.6. If one were missing too, the result
-- is the same blank it would have been.
local POI_FALLBACK_ACTIVE    = "Interface/GossipFrame/ActiveQuestIcon"
local POI_FALLBACK_AVAILABLE = "Interface/GossipFrame/AvailableQuestIcon"
local GROUP_EYE_SIZE   = 16
local VOICE_SIZE       = 14
local VOICE_ATLAS      = "voicechat-icon-speaker"
local VOICE_TEXTURE    = "Interface\\Common\\VoiceChat-Speaker"
local SIGN_GAP         = 4
-- How far past the +/- glyph a click still hits the sign, since the glyph is a few pixels wide.
local SIGN_SLOP        = 3
local TITLE_TO_SUB     = 1
local SUB_TO_LINES     = 2
local SUBTITLE_COLOR   = { 0.42, 0.69, 1.00 }
local SPENT_COLOR      = { 0.5, 0.5, 0.5 }
local DEFAULT_DONE_HEX = "44ff44"
local COMPLETE_SUFFIX  = " " .. (PARENS_TEMPLATE or "(%s)"):format(L["Complete"])

-- Each of Compact Mode's parts answers only while the switch itself is on.
local function compactOn(cfg, key)
    return cfg ~= nil and cfg.compactMode == true and cfg[key] ~= false
end

-- Objective lines are drawn as an ordered run of blocks rather than one string, so a bar can
-- sit between two text lines instead of being pushed under them. A finished line is a block of
-- its own with a check icon beside it. Unfinished lines share a block between bars.
-- A bar's height, texture and colors all come from Media's shared progress bar block, which the
-- scenario criteria bars read too, so there is no local constant for any of them.
local BLOCK_BAR   = "bar"
local BLOCK_CHECK = "check"
local BAR_GAP     = 2
local BAR_PAD     = 4
local CHECK_SIZE  = 12
local CHECK_GAP   = 4
local COUNT_GAP   = 6

-- A client with super-track marks its focused row with the -SuperTracked atlas, and that art
-- does not exist anywhere else, so a client without the API gets a title tint instead. Nil is
-- the off switch: every read below is a plain truth test, so retail takes none of these
-- branches and is unchanged. Capability, never a flavor or build number.
local FOCUS_TINT = (not ns.Has.SuperTrack) and { 0.35, 0.90, 1.00 } or nil

-- The width one secure quest-item button needs. Only a row that actually owns an item pays
-- for it - EQ computes this per block rather than reserving it on every row, so one item
-- quest narrows one row.
function Row:Gutter()
    local IB = ns:GetModule("ItemButtons")
    return (IB and IB.Gutter) and IB:Gutter() or 0
end

-- ItemButtons reads this rather than keeping its own copy - a stale copy puts the button
-- on the card border instead of inside it.
function Row:Padding(cfg)
    local cardOn, cardPad = ns:GetModule("Card"):State(cfg)
    if cardOn then return cardPad, cardPad end
    return PAD_X, PAD_Y
end

-- Shared by the quest POI rows and the auto-quest popup boxes, so these live here once
-- rather than being copied into each consumer. World quest rows use none of them.
local OUTER_GLOW, CENTER_FACE, CENTER_TURNIN = {}, {}, {}
do
    local QC = (Enum and Enum.QuestClassification) or {}
    local NORMAL = QC.Normal or -1

    OUTER_GLOW[NORMAL]              = "UI-QuestPoi-OuterGlow"
    OUTER_GLOW[QC.Questline or -2]  = "UI-QuestPoi-OuterGlow"
    OUTER_GLOW[QC.Campaign  or -3]  = "UI-QuestPoiCampaign-OuterGlow"
    OUTER_GLOW[QC.Calling   or -4]  = "UI-QuestPoiCampaign-OuterGlow"
    OUTER_GLOW[QC.Important or -5]  = "UI-QuestPoiImportant-OuterGlow"
    OUTER_GLOW[QC.Legendary or -6]  = "UI-QuestPoiLegendary-OuterGlow"
    OUTER_GLOW[QC.Recurring or -7]  = "UI-QuestPoiRecurring-OuterGlow"
    OUTER_GLOW[QC.Meta      or -8]  = "UI-QuestPoiWrapper-OuterGlow"

    CENTER_FACE[NORMAL]             = "UI-QuestPoi-QuestNumber"
    CENTER_FACE[QC.Questline or -2] = "UI-QuestPoi-QuestNumber"
    CENTER_FACE[QC.Campaign  or -3] = "UI-QuestPoiCampaign-QuestNumber"
    CENTER_FACE[QC.Calling   or -4] = "UI-QuestPoiCampaign-QuestNumber"
    CENTER_FACE[QC.Important or -5] = "UI-QuestPoiImportant-QuestNumber"
    CENTER_FACE[QC.Legendary or -6] = "UI-QuestPoiLegendary-QuestNumber"
    CENTER_FACE[QC.Recurring or -7] = "UI-QuestPoiRecurring-QuestNumber"
    CENTER_FACE[QC.Meta      or -8] = "UI-QuestPoiWrapper-QuestNumber"

    CENTER_TURNIN[NORMAL]             = "UI-QuestIcon-TurnIn-Normal"
    CENTER_TURNIN[QC.Questline or -2] = "UI-QuestIcon-TurnIn-Normal"
    CENTER_TURNIN[QC.Campaign  or -3] = "UI-QuestPoiCampaign-QuestBangTurnIn"
    CENTER_TURNIN[QC.Calling   or -4] = "UI-DailyQuestPoiCampaign-QuestBangTurnIn"
    CENTER_TURNIN[QC.Important or -5] = "UI-QuestPoiImportant-QuestBangTurnIn"
    CENTER_TURNIN[QC.Legendary or -6] = "UI-QuestPoiLegendary-QuestBangTurnIn"
    CENTER_TURNIN[QC.Recurring or -7] = "UI-QuestPoiRecurring-QuestBangTurnIn"
    CENTER_TURNIN[QC.Meta      or -8] = "UI-QuestPoiWrapper-QuestBangTurnIn"
end

-- The plain quest POI art, no classification and no bang, for the auto-quest popup boxes.
-- Kept here so the atlas tables above stay the single source.
function Row:ApplyGenericQuestIcon(glow, icon)
    Util.SafeSetAtlas(glow, OUTER_GLOW[(Enum and Enum.QuestClassification
                                       and Enum.QuestClassification.Normal) or -1])
    Util.SafeSetAtlas(icon, CENTER_FACE[(Enum and Enum.QuestClassification
                                        and Enum.QuestClassification.Normal) or -1])
end

local function lookup(tbl, classification)
    local QC = (Enum and Enum.QuestClassification) or {}
    return tbl[classification] or tbl[QC.Normal or -1]
end

-- Written from the fallback branch as well as the success one. It used to sit after the
-- fallback's return, so the single path a broken icon takes was the one path the instrument
-- could not see, and /eqot status showed whatever the previous render had left behind.
local function recordFocusProbe(row, entry, icon, face, faceOK, glow, glowOK)
    if not entry.isFocused then return end
    local ulx, uly = row.icon:GetTexCoord()
    Row._focusIcon = ("id=%s class=%s | face=%s ok=%s tex=%s coord %.3f,%.3f"
                      .. " size %.0fx%.0f a=%.2f | glow=%s ok=%s tex=%s size %.0fx%.0f"
                      .. " a=%.2f | holder a=%.2f row a=%.2f"):format(
        tostring(entry.id), tostring(icon.classification),
        tostring(face), tostring(faceOK), tostring(row.icon:GetTexture()),
        ulx or -1, uly or -1,
        row.icon:GetWidth() or 0, row.icon:GetHeight() or 0, row.icon:GetAlpha() or -1,
        tostring(glow), tostring(glowOK), tostring(row.iconGlow:GetTexture()),
        row.iconGlow:GetWidth() or 0, row.iconGlow:GetHeight() or 0,
        row.iconGlow:GetAlpha() or -1,
        row.iconHolder:GetAlpha() or -1, row:GetAlpha() or -1)
    Row._focusIconAt = GetTime and GetTime() or nil
end

local function applyIcon(row, entry)
    local icon = entry.icon
    local kind = icon and icon.kind or ICON.NONE

    if kind == ICON.NONE or not icon then
        row.iconGlow:SetTexture(nil)
        row.icon:SetTexture(nil)
        row.iconBang:SetTexture(nil)
        return
    end

    row.iconGlow:SetVertexColor(1, 1, 1)
    row.icon:SetVertexColor(1, 1, 1)
    row.iconBang:SetVertexColor(1, 1, 1)

    if kind == ICON.QUESTPOI then
        row.icon:SetSize(POI_ICON_SIZE, POI_ICON_SIZE)
        row.iconBang:SetSize(POI_ICON_SIZE, POI_ICON_SIZE)
        local glow = lookup(OUTER_GLOW, icon.classification)
        local baseFace = lookup(CENTER_FACE, icon.classification)
        local face = baseFace
        if entry.isFocused and face then face = face .. "-SuperTracked" end
        local glowOK = Util.SafeSetAtlas(row.iconGlow, glow)
        local faceOK = Util.SafeSetAtlas(row.icon, face)
        -- Keyed on the UNSUFFIXED atlas, never on faceOK alone. lookup falls back to the
        -- Normal face, which resolves on retail, so faceOK is false there only when the
        -- -SuperTracked suffix above found nothing.
        if not faceOK and not Util.AtlasExists(baseFace) then
            row.iconGlow:SetTexture(nil)
            -- Back to the 26px holder size, which the POI branch above widened to 32
            row.icon:SetSize(ICON_SIZE, ICON_SIZE)
            row.icon:SetTexture(entry.state == STATE.COMPLETE
                                and POI_FALLBACK_ACTIVE or POI_FALLBACK_AVAILABLE)
            row.iconBang:SetTexture(nil)
            recordFocusProbe(row, entry, icon, face, faceOK, glow, glowOK)
            return
        end
        if entry.state == STATE.COMPLETE then
            Util.SafeSetAtlas(row.iconBang, lookup(CENTER_TURNIN, icon.classification))
        else
            Util.SafeSetAtlas(row.iconBang, "Quest-In-Progress-Icon-yellow")
        end
        recordFocusProbe(row, entry, icon, face, faceOK, glow, glowOK)
        return
    end

    if kind == ICON.WORLDQUEST then
        row.iconGlow:SetTexture(nil)
        row.icon:SetSize(WQ_RING_SIZE, WQ_RING_SIZE)
        row.icon:SetTexture(WQ_RING_TEXTURE)
        local c = entry.isFocused and WQ_RING_TRACKED or WQ_RING_NORMAL
        row.icon:SetTexCoord(c[1], c[2], c[3], c[4])
        row.iconBang:SetSize(WQ_STAR_SIZE, WQ_STAR_SIZE)
        Util.SafeSetAtlas(row.iconBang, icon.atlas or WQ_FALLBACK)
        return
    end

    row.icon:SetSize(ICON_SIZE, ICON_SIZE)
    row.iconBang:SetSize(ICON_SIZE, ICON_SIZE)
    row.iconGlow:SetTexture(nil)
    row.iconBang:SetTexture(nil)
    if icon.atlas then
        Util.SafeSetAtlas(row.icon, icon.atlas)
    elseif icon.texture then
        row.icon:SetTexture(icon.texture)
        local c = icon.texCoord
        if c then row.icon:SetTexCoord(c[1], c[2], c[3], c[4]) else row.icon:SetTexCoord(0, 1, 0, 1) end
    else
        row.icon:SetTexture(nil)
    end
end

-- The age matters as much as the line: this only records when a super-tracked POI row is
-- actually repainted, so a stale reading would otherwise read as current.
function Row:DebugLine()
    if not Row._focusIcon then return "focus icon: no super-tracked row drawn" end
    local age = (GetTime and Row._focusIconAt) and (GetTime() - Row._focusIconAt) or -1
    return ("focus icon: %s | drawn %.1fs ago"):format(Row._focusIcon, age)
end

-- Original Style reads its colors off the client, so this is where a reading of them lives.
function Row:TitleColorLine()
    local cfg = ns:GetModule("DB"):Tracker()
    local function picked(c)
        if c and c.class == true then return "class" end
        if not (c and c.r) then return "unset" end
        return ("%.2f %.2f %.2f"):format(c.r, c.g, c.b)
    end
    local r, g, b = Util.OriginalTitleColor(false)
    local cr, cg, cb = Util.OriginalTitleColor(true)
    local hr, hg, hb = Util.OriginalTitleHighlight()
    return ("title color: %s | original %.2f %.2f %.2f, finished %.2f %.2f %.2f, hover %s"
            .. " | finished keeps difficulty color %s | finished quest color %s, NEW tag color %s, zone label color %s")
        :format(Util.TitleColorMode(cfg), r, g, b, cr, cg, cb,
                hr and ("%.2f %.2f %.2f"):format(hr, hg, hb) or "none",
                (cfg and cfg.difficultyFinishedColor == false) and "off" or "on",
                picked(cfg and cfg.finishedQuestColor), picked(cfg and cfg.newTagColor),
                picked(cfg and cfg.zoneLabelColor))
end

-- With no finished color picked and no title color to take, a finished line follows the done
-- count's color, gray by default since 2.27.0 and green before, so picking one recolors it.
local function doneHex(cfg)
    local f = Util.Color(cfg and cfg.finishedObjectiveColor)
    if f and f.r then return Util.Hex(f.r, f.g, f.b) end
    if cfg and cfg.overrideCompleteGreen ~= false then
        local r, g, b = Util.EffectiveTitleColor(cfg, true)
        if r then return Util.Hex(r, g, b) end
    end
    local d = Util.Color(cfg and cfg.countColorDone)
    if d and d.r then return Util.Hex(d.r, d.g, d.b) end
    return DEFAULT_DONE_HEX
end

-- Blizzard's quest log draws the game's answer, so the level gap is only the fallback.
local function difficultyColor(entry)
    local c = entry.difficulty and GetDifficultyColor and GetDifficultyColor(entry.difficulty)
    if not c and entry.level and GetQuestDifficultyColor then c = GetQuestDifficultyColor(entry.level) end
    return c
end

-- The fourth answer says the title is in Original Style's own color, the only one a hover
-- brightens. Under By difficulty a finished quest keeps its difficulty color behind its own key,
-- difficultyFinishedColor. Gold, or Custom color before one is picked, gives no color to keep.
local function titleColor(entry, cfg)
    if FOCUS_TINT and entry.isFocused then
        -- Ahead of the state colors deliberately: there is exactly one focused row, it is the
        -- one the player just picked, and on this client nothing else marks it.
        return FOCUS_TINT[1], FOCUS_TINT[2], FOCUS_TINT[3], false
    end
    if entry.state == STATE.FAILED then return 0.85, 0.27, 0.27, false end
    local complete = entry.state == STATE.COMPLETE
    local fq = complete and Util.Color(cfg and cfg.finishedQuestColor)
    if fq and fq.r then return fq.r, fq.g, fq.b, false end
    local r, g, b = Util.TypeTitleColor(entry, cfg)
    if r then
        -- A picked type color is this quest's title color, kept when finished by the mode's own box.
        local keep = Util.TitleColorMode(cfg) == "difficulty" and "difficultyFinishedColor" or "overrideCompleteGreen"
        if complete and cfg[keep] == false then return 0.27, 0.85, 0.27, false end
        return r, g, b, false
    end
    r, g, b = Util.EffectiveTitleColor(cfg, complete)
    local byDifficulty = not r and Util.TitleColorMode(cfg) == "difficulty"
    if complete then
        local keep = byDifficulty and (not cfg or cfg.difficultyFinishedColor ~= false) and difficultyColor(entry)
        if keep then return keep.r, keep.g, keep.b, false end
        if not (r and (not cfg or cfg.overrideCompleteGreen ~= false)) then
            return 0.27, 0.85, 0.27, false
        end
    end
    if r then return r, g, b, Util.TitleColorMode(cfg) == "original" end
    if byDifficulty then
        local c = difficultyColor(entry)
        if c then return c.r, c.g, c.b, false end
    end
    return 0.92, 0.72, 0.02, false
end

-- Render paints through here too, so a render while the cursor rests on a row keeps it lit.
local function paintTitle(row)
    local hr, hg, hb
    if row._hovered and row._tLit then hr, hg, hb = Util.OriginalTitleHighlight() end
    if not hr and row._tR then hr, hg, hb = row._tR, row._tG, row._tB end
    if hr then
        row.title:SetTextColor(hr, hg, hb)
        row.foldSign:SetTextColor(hr, hg, hb)
    end
end

-- The run is written into these shared arrays rather than returned, because Render rebuilds it
-- on every repaint and a fresh table per row would allocate proportionally to tracker length.
-- Only buildBlocks writes them, and only Render and blocksKey read them.
local _scratch = {}
local _bKind, _bText, _bCur, _bReq, _bPct, _bCount = {}, {}, {}, {}, {}, {}
local _nBlocks, _nText = 0, 0

local function flushText()
    if _nText == 0 then return end
    _nBlocks = _nBlocks + 1
    _bKind[_nBlocks] = nil
    _bPct[_nBlocks]  = nil
    _bCount[_nBlocks] = nil
    _bText[_nBlocks] = table.concat(_scratch, "\n", 1, _nText)
    _nText = 0
end

-- An inline |A icon drew off its line at Line Spacing 12, and on one reused row at 0 until the row
-- was laid out again, so the check is a texture Render anchors to this block's first line.
local function pushCheckLine(text)
    flushText()
    _nText = 1
    _scratch[1] = text
    flushText()
    _bKind[_nBlocks] = BLOCK_CHECK
end

-- A count drawn at the right edge sits beside its own text, so its line is a block of its own.
local function pushCountedLine(text, count, checked)
    if checked then
        pushCheckLine(text)
    else
        flushText()
        _nText = 1
        _scratch[1] = text
        flushText()
    end
    _bCount[_nBlocks] = count
end

-- Objective Numbers: "start", "end" or "edge". Unset, it follows the 2.29.0 box it replaced.
local function countsPlace(cfg)
    local at = cfg and cfg.objectiveCountsAt
    if at == "start" or at == "end" or at == "edge" then return at end
    return (cfg and cfg.objectiveCountsRight == true) and "end" or "start"
end

-- A completed line keeps its checkmark and its text rather than drawing a full bar, matching
-- the default tracker. richText is pre-colored engine output and is never re-formatted.
local function isBarLine(ln, cfg)
    if cfg and cfg.showProgressBars == false then return false end
    if cfg and cfg.showQuestProgressBars == false then return false end
    if ln.richText or ln.completed then return false end
    -- WEIGHTED is already a percentage against a fixed 100, so it has no denominator to test
    if ln.kind == LINE.WEIGHTED then return true end
    if ln.kind ~= LINE.PROGRESSBAR then return false end
    -- A percentage supplied out of band fills a real bar even though the objective's own
    -- denominator is 1. That is the whole shape of a world quest percentage: the meter carries
    -- a yes or no and the fill is somewhere else entirely.
    if ln.percent then return true end
    -- Only a real meter. A 0/1 objective is a yes or no, and a bar for it reads as broken.
    return (ln.required and ln.required > 1) and true or false
end

-- Compact Mode's finished line: the game's short ready word in place of where to hand the quest in or
-- its objectives, minimized or not, whatever Show hand-in text says. A client missing the word keeps
-- today's lines.
local function shortFinished(entry, cfg)
    local ready = QUEST_WATCH_QUEST_READY
    return compactOn(cfg, "compactFinished") and entry.state == STATE.COMPLETE and entry.handIn ~= nil
        and type(ready) == "string" and ready ~= ""
end

-- Every user styling option is applied here, once, so it reaches every content type.
local function buildBlocks(entry, cfg, folded)
    local lines  = entry.lines
    local hex    = doneHex(cfg)
    local hideN  = cfg and cfg.showObjectiveNumbers == false
    local countsAt = countsPlace(cfg)
    local simple = cfg and cfg.simplifyMode

    local groups   = cfg and cfg.simplifyGroups
    local hideDone = simple or (cfg and cfg.hideFinishedObjectives)
                     or (groups and entry.groupID and groups[entry.groupID]) or false
    local cap, drawn = entry.maxLines, 0
    -- A string kept to one line draws only its first line, so each line gets a block of its own.
    local oneLine = compactOn(cfg, "compactOneLine")

    _nBlocks, _nText = 0, 0
    local short = shortFinished(entry, cfg)
    if folded and not short then return end

    -- A finished or failed quest's one line, in place of its objectives and ahead of every filter
    if entry.handIn and (short or not (cfg and cfg.showHandInText == false)) then
        if entry.state == STATE.FAILED then
            _nText = 1
            _scratch[1] = "|cffd94545" .. entry.handIn .. "|r"
            flushText()
        else
            pushCheckLine("|cff" .. hex .. (short and QUEST_WATCH_QUEST_READY or entry.handIn) .. "|r")
        end
        return
    end

    for i = 1, #lines do
        local ln = lines[i]
        if not (hideDone and ln.completed) then
            -- Counted after the filter, so a hidden finished line takes no slot
            if cap and drawn >= cap then break end
            drawn = drawn + 1
            if isBarLine(ln, cfg) then
                -- The label sits ABOVE the bar as an ordinary objective line, matching the
                -- default tracker and matching what UI/Scenario.lua has always done. It joins
                -- the text run rather than being drawn inside the bar, so it picks up every
                -- styling option the text path below applies and needs none of its own. The
                -- leading meter goes because the bar is already showing those numbers. The
                -- trailing "(N%)" Blizzard bakes into some objectives stays, because the stock
                -- tracker prints it in the label beside a bar showing that same percentage.
                local label = Util.StripLeadingCount(ln.text or "")
                if label ~= "" then
                    _nText = _nText + 1
                    _scratch[_nText] = "- " .. Util.ColorizeProgress(label, cfg)
                end
                flushText()
                _nBlocks = _nBlocks + 1
                _bKind[_nBlocks] = BLOCK_BAR
                -- Defensive and currently unread: nothing indexes _bText on a bar block, since
                -- both readers sit in the not-a-bar branch. Kept so a future reader added here
                -- cannot pick up a pooled string, and asserted so that stays true.
                _bText[_nBlocks] = ""
                _bPct[_nBlocks]  = (ln.kind == LINE.WEIGHTED or ln.percent ~= nil) or nil
                if _bPct[_nBlocks] then
                    _bCur[_nBlocks] = math.max(0, math.min(100, ln.percent or ln.current or 0))
                    _bReq[_nBlocks] = 100
                else
                    _bCur[_nBlocks] = ln.current or 0
                    _bReq[_nBlocks] = ln.required
                end
            else
                local text, checked, count = ln.text or "", false, nil
                if not ln.richText then
                    if (ln.kind == LINE.PROGRESSBAR or ln.kind == LINE.WEIGHTED)
                       and ln.required and ln.required > 0 then
                        local meter = tostring(ln.current or 0) .. "/" .. tostring(ln.required)
                        -- A finished bar reads as its label alone, matching the default
                        -- tracker. With no label the meter is all there is, so it stays.
                        if not ln.completed then
                            text = (text ~= "") and (meter .. " " .. text) or meter
                        elseif text == "" then
                            text = meter
                        end
                    end
                    if hideN then
                        -- A finished bar with no label is its count, so the count stays.
                        local stripped = Util.StripLeadingCount(text)
                        if stripped ~= "" or not ln.completed then text = stripped end
                    elseif countsAt == "edge" and ln.kind ~= LINE.NOTE then
                        text, count = Util.SplitLeadingCount(text)
                    elseif countsAt == "end" then
                        text = Util.MoveLeadingCount(text)
                    end
                    if ln.completed then
                        checked = true
                        text = "|cff" .. hex .. text .. "|r"
                        if count then count = "|cff" .. hex .. count .. "|r" end
                    elseif ln.kind == LINE.NOTE then
                        text = "|cff999999- " .. text .. "|r"
                    else
                        text = "- " .. Util.ColorizeProgress(text, cfg)
                        if count then count = Util.ColorizeProgress(count, cfg) end
                    end
                end
                if count then
                    pushCountedLine(text, count, checked)
                elseif checked then
                    pushCheckLine(text)
                else
                    _nText = _nText + 1
                    _scratch[_nText] = text
                    if oneLine then flushText() end
                end
            end
            if simple then break end
        end
    end
    flushText()

    -- Everything finished still needs to show the last line, or the entry renders with a
    -- bare title and reads as though it had no objectives at all
    if _nBlocks == 0 and hideDone and #lines > 0 then
        local last = lines[#lines]
        local text, count = last.text or "", nil
        if text == "" and last.required and last.required > 0 then
            text = tostring(last.current or 0) .. "/" .. tostring(last.required)
        elseif countsAt == "edge" and not hideN and not last.richText and last.kind ~= LINE.NOTE then
            text, count = Util.SplitLeadingCount(text)
        elseif countsAt == "end" and not hideN and not last.richText then
            text = Util.MoveLeadingCount(text)
        end
        pushCheckLine("|cff" .. hex .. text .. "|r")
        if count then _bCount[_nBlocks] = "|cff" .. hex .. count .. "|r" end
    end
end

-- One key for the whole run rather than a gate field per block. A bar whose fill moved has to
-- repaint even when every string on the row is identical, so the values are in here as well.
-- A bar carries no label of its own any more, so only its numbers are keyed - the label it used
-- to hold is a text block now and is keyed as one.
local _keyBuf = {}
local function blocksKey()
    if _nBlocks == 0 then return "" end
    for i = 1, _nBlocks do
        if _bKind[i] == BLOCK_BAR then
            _keyBuf[i] = ("%d bar%s %s/%s"):format(
                i, _bPct[i] and " pct" or "", _bCur[i], _bReq[i])
        else
            _keyBuf[i] = i .. (_bKind[i] == BLOCK_CHECK and " check " or " ") .. _bText[i]
                .. (_bCount[i] and (" count " .. _bCount[i]) or "")
        end
    end
    return table.concat(_keyBuf, "\n", 1, _nBlocks)
end

-- The first block keeps the old gap under the title. A bar's border sits a pixel OUTSIDE it, so
-- it pays BAR_PAD on the side it meets a neighbor on or it reads as touching. Text after text is
-- a run split at a check mark, spaced as the lines inside one block are.
local function blockGap(i, isBar, prevBar, subGap, lineGap)
    if i == 1 then return subGap + (isBar and BAR_PAD or 0) end
    if isBar or prevBar then return BAR_GAP + BAR_PAD end
    return lineGap
end

local function newTextBlock(row)
    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetTextColor(0.85, 0.85, 0.85)
    return fs
end

local function acquireTextBlock(row, i)
    local fs = row._textBlocks[i]
    if not fs then
        fs = newTextBlock(row)
        row._textBlocks[i] = fs
    end
    return fs
end

-- Parented to the row, never to the item-button container: rows sit outside the secure anchor
-- family on purpose, which is what keeps them resizable while the ancestors are frozen.
local function acquireBarBlock(row, i)
    local bar = row._barBlocks[i]
    if bar then return bar end

    -- Texture, colors and height are left to Media:ApplyProgressBar in the layout below, which
    -- runs before this bar is ever shown. The bg and border are built here because that helper
    -- styles them by name and creates neither.
    bar = CreateFrame("StatusBar", nil, row)

    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints()

    bar.border = CreateFrame("Frame", nil, bar, BackdropTemplateMixin and "BackdropTemplate")
    bar.border:SetPoint("TOPLEFT", -1, 1)
    bar.border:SetPoint("BOTTOMRIGHT", 1, -1)
    bar.border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })

    -- The bar carries its own numbers and nothing else. The label is a text block above it,
    -- so there is no second string to bound this one against and it sits centered, the way
    -- the scenario criteria bars and the default tracker both draw it.
    bar.value = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.value:SetJustifyH("CENTER")
    bar.value:SetWordWrap(false)
    bar.value:SetPoint("CENTER", bar, "CENTER", 0, 0)

    row._barBlocks[i] = bar
    return bar
end

local function hideBlocks(row, firstText, firstBar)
    local t = row._textBlocks
    for i = firstText, (t and #t or 0) do
        t[i]:SetText("")
        t[i]:Hide()
        if t[i].check then t[i].check:Hide() end
        if t[i].count then t[i].count:Hide() end
    end
    local b = row._barBlocks
    for i = firstBar, (b and #b or 0) do b[i]:Hide() end
end

-- Placed from the block's left at the column's width, so every count on the row ends at one edge.
-- Answers the room it takes, which the block's own width gives up.
local function placeCount(block, count, span, Media)
    local fs = block.count
    if not count then
        if fs then fs:Hide() end
        return 0
    end
    if not fs then
        fs = block:GetParent():CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetJustifyH("RIGHT")
        fs:SetWordWrap(false)
        block.count = fs
    end
    Media:ApplyFont(fs, -2)
    fs:SetTextColor(block:GetTextColor())
    -- Unbounded first: a width kept from the last paint would measure a longer count short.
    fs:SetWidth(0)
    fs:SetText(count)
    -- A pixel of slack, so a width measured a hair short never cuts the count to dots.
    local w = math.ceil(fs:GetStringWidth() or 0) + 1
    fs:SetWidth(w)
    fs:ClearAllPoints()
    fs:SetPoint("TOPRIGHT", block, "TOPLEFT", span, 0)
    fs:Show()
    return w + COUNT_GAP
end

-- Centered on the block's first line, so a wrapped objective keeps it beside its start.
local function placeCheck(fs, on)
    local tex = fs.check
    if not on then
        if tex then tex:Hide() end
        return
    end
    if not tex then
        tex = fs:GetParent():CreateTexture(nil, "OVERLAY")
        tex:SetSize(CHECK_SIZE, CHECK_SIZE)
        fs.check = tex
    end
    -- Asked on every placement until it resolves, so an early miss is not kept for good.
    if not tex.eqotAtlas then tex.eqotAtlas = Util.SafeSetAtlas(tex, "common-icon-checkmark") end
    local _, fontH = fs:GetFont()
    tex:ClearAllPoints()
    tex:SetPoint("TOPRIGHT", fs, "TOPLEFT", -CHECK_GAP, -((fontH or CHECK_SIZE) - CHECK_SIZE) / 2)
    tex:Show()
end

-- Only quest and campaign rows are decorated, as EQ decorated them inside _RenderQuestGroup - the
-- same set that pays for the item-button gutter, for the same reason.
local TITLE_META_PROVIDER = "quests"
local NEW_WINDOW = 3600
local NEW_TAG    = "|cffff2a2dNEW|r "
-- The raid marker star texture, not U+2605, which drew as a box in GothamXNarrow Black and most bundled fonts.
local PIN_TAG    = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:0|t "

-- Rebuilt only when the picked color moves, since a NEW title is decorated again on every repaint.
local newTag, newRGB = NEW_TAG, {}
local function newTagFor(cfg)
    local c = Util.Color(cfg.newTagColor)
    if not (c and c.r) then
        newTag, newRGB.r = NEW_TAG, nil
    elseif newRGB.r ~= c.r or newRGB.g ~= c.g or newRGB.b ~= c.b then
        newRGB.r, newRGB.g, newRGB.b = c.r, c.g, c.b
        newTag = "|cff" .. Util.Hex(c.r, c.g, c.b) .. "NEW|r "
    end
    return newTag
end

local extras = {}
-- The figures a player chose to see after a quest's title, in gray, or "" with none.
local function titleExtras(entry, cfg)
    local n = 0
    local total = entry.chainTotal
    if cfg.showQuestChain == true and type(total) == "number" and total > 1 and type(entry.chainStep) == "number" then
        n = n + 1
        extras[n] = ("%d/%d"):format(entry.chainStep, total)
    end
    if cfg.showQuestXP == true and type(entry.xp) == "number" and entry.xp > 0 then
        n = n + 1
        extras[n] = L["%d XP"]:format(entry.xp)
    end
    if cfg.showQuestDistance == true and type(entry.distance) == "number" then
        n = n + 1
        -- Rounded to 10 yards, for fewer repaints while walking.
        extras[n] = L["%d yd"]:format(math.floor(entry.distance / 10 + 0.5) * 10)
    end
    if n == 0 then return "" end
    for i = #extras, n + 1, -1 do extras[i] = nil end
    return " |cff999999(" .. table.concat(extras, ", ") .. ")|r"
end

-- Retail ships the box off and never stored it, so an unset box reads the provider's own default.
local function typeTagsOn(cfg)
    local v = cfg.showQuestTypeTag
    if v ~= nil then return v ~= false end
    local Registry = ns:GetModule("Registry")
    local p = Registry and Registry.Get and Registry:Get(TITLE_META_PROVIDER)
    return (p and p.TypeTagsDefault and p:TypeTagsDefault()) and true or false
end

-- Compact Mode's letters, the same on every client.
local SHORT_LETTERS = { group = "g", dungeon = "d", heroic = "hc", raid = "r", raid10 = "r10", raid25 = "r25",
                        delve = "de", scenario = "s", pvp = "pvp" }

-- The level and type shortened into one tag in front of the title, such as [90g3!]. The type shows
-- whatever Show quest type tags says and the level only with Show quest level prefix. The elite type
-- is a +, an elite quest's own + rides the level, and any other type with no letter keeps its word.
-- Tag Color paints the letters, the marks and a kept word, never the level or the + riding it.
local function shortTag(entry, cfg, title)
    local level = cfg.showLevelInTracker and entry.level and entry.level > 0 and entry.level
    local key = entry.typeKey
    local letters = SHORT_LETTERS[key] or ""
    if letters ~= "" and key == "group" and entry.groupSize then letters = letters .. entry.groupSize end
    local levelPlus = level and entry.elite
    local mark = ""
    if entry.repeatTag then
        mark = (entry.tags and entry.tags.daily) and "!" or "!!"
    elseif entry.tags and entry.tags.scheduled then
        mark = "!!"
    end
    local tail = ((not levelPlus and key == "elite") and "+" or "") .. letters .. mark
    local c = Util.Color(cfg.compactTagColor)
    local hex = c and c.r and Util.Hex(c.r, c.g, c.b)
    if hex and tail ~= "" then tail = "|cff" .. hex .. tail .. "|r" end
    local inner = (level and ("%d"):format(level) or "") .. (levelPlus and "+" or "") .. tail
    local text = (inner ~= "") and ("[" .. inner .. "] " .. title) or title
    if entry.typeTag and not SHORT_LETTERS[key] and key ~= "elite" then
        local word = (PARENS_TEMPLATE or "(%s)"):format(entry.typeTag)
        text = text .. " " .. (hex and ("|cff" .. hex .. word .. "|r") or word)
    end
    return text
end

local function decorateTitle(entry, cfg)
    local text = entry.title or ""
    if not cfg or entry.providerID ~= TITLE_META_PROVIDER then return text end

    if compactOn(cfg, "compactTags") then
        text = shortTag(entry, cfg, text)
    else
        if cfg.showLevelInTracker and entry.level and entry.level > 0 then
            text = ("[%d%s] %s"):format(entry.level, entry.elite and "+" or "", text)
        end
        local word, rep = entry.typeTag, entry.repeatTag
        if (word or rep) and typeTagsOn(cfg) then
            local inner = (word and rep) and (word .. (LIST_DELIMITER or ", ") .. rep) or word or rep
            text = text .. " " .. (PARENS_TEMPLATE or "(%s)"):format(inner)
        end
    end
    if cfg.showQuestID and entry.id then
        text = text .. (" |cff666666(#%d)|r"):format(entry.id)
    end
    -- Pin before the NEW tag, matching EQ, so a quest that is both reads "NEW * Title".
    -- Decorated here rather than gated separately: row._sTitle stores the finished string,
    -- so the pin repaints for free.
    if ns:GetModule("Filter"):IsPinned(entry) then
        text = PIN_TAG .. text
    end
    if cfg.showRecentlyAddedTag ~= false and entry.addedAt and entry.addedAt > 0
       and (time() - entry.addedAt) < NEW_WINDOW then
        text = newTagFor(cfg) .. text
    end
    return text .. titleExtras(entry, cfg)
end

local function clickThrough()
    local Tracker = ns:GetModule("Tracker")
    return (Tracker and Tracker.IsClickThrough and Tracker:IsClickThrough()) and true or false
end

local function dispatch(row, fnName, ...)
    if clickThrough() then return end
    local Registry = ns:GetModule("Registry")
    local provider = row._providerID and Registry:Get(row._providerID)
    if not (provider and provider[fnName] and row._entry) then return end
    return provider[fnName](provider, row._entry, ...)
end

local function splitClickWanted(row)
    local DB  = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    if not (cfg and cfg.splitQuestClick) then return false end
    local Registry = ns:GetModule("Registry")
    local provider = row._providerID and Registry:Get(row._providerID)
    return (provider and provider.OnEntryOpenLog) and true or false
end

-- Hit-tested by cursor X rather than by parenting the click to the icon: a mouse-enabled
-- icon child would swallow drags that start on it. GetCursorPosition returns raw pixels, so
-- it needs dividing by the effective scale before comparing against GetRight.
local function overIcon(row)
    local ih = row.iconHolder
    if not (ih and ih:IsShown()) then return false end
    local iconRight = ih:GetRight()
    if not iconRight then return false end
    local mx = GetCursorPosition() / (row:GetEffectiveScale() or 1)
    return mx <= iconRight
end

local function overFold(row)
    local s = row.foldSign
    if not s:IsShown() then return false end
    local l, r, t, b = s:GetLeft(), s:GetRight(), s:GetTop(), s:GetBottom()
    if not (l and r and t and b) then return false end
    local scale = row:GetEffectiveScale() or 1
    local mx, my = GetCursorPosition()
    mx, my = mx / scale, my / scale
    return mx >= l - SIGN_SLOP and mx <= r + SIGN_SLOP and my >= b - SIGN_SLOP and my <= t + SIGN_SLOP
end

-- The chat-link modifier, shift by default, drops the quest into an open chat box, gated on
-- the modifier AND a focused edit box the way Blizzard's frames and Everything Quests both are.
-- Any button, because the hide gesture this replaced took any button too. With no edit box
-- focused it answers false and the row's ordinary click runs, rather than swallowing a click
-- from a player who was not linking anything.
--
-- The same idSpace test the reward tooltip uses, so it covers quests, campaign and world quests
-- without naming a provider. GetQuestLink is a quest API and so belongs in Data/, which is why
-- the string is resolved there and only the insert happens here.
local function chatLinkClick(row)
    if not (IsModifiedClick and IsModifiedClick("CHATLINK")) then return false end
    if not Util.ChatWindow() then return false end

    local provider = row._providerID and ns:GetModule("Registry"):Get(row._providerID)
    if not (provider and provider.idSpace == "quest") then return false end

    local entry = row._entry
    local text  = ns:GetModule("QuestLink"):For(entry.id, entry.title, entry.level)
    if not text then return false end

    return Util.InsertLink(text)
end

local SHORTCUT_BUTTONS = { LeftButton = "left", RightButton = "right", MiddleButton = "middle" }

-- Two modifiers held name no shortcut, so the click stays an ordinary one.
local function clickShortcut(button)
    local name = SHORTCUT_BUTTONS[button]
    if not name then return nil end
    local mod
    if IsShiftKeyDown and IsShiftKeyDown() then mod = "shift" end
    if IsControlKeyDown and IsControlKeyDown() then
        if mod then return nil end
        mod = "ctrl"
    end
    if IsAltKeyDown and IsAltKeyDown() then
        if mod then return nil end
        mod = "alt"
    end
    return (mod or "") .. name
end

-- The chat-link modifier with a chat box open only ever links, so a link the quest cannot make
-- falls to the ordinary click rather than running a shortcut while the player types.
local function shortcutClick(row, button)
    if IsModifiedClick and IsModifiedClick("CHATLINK") and Util.ChatWindow() then return false end
    local shortcut = clickShortcut(button)
    if not shortcut then return false end
    return ns:GetModule("RowMenu"):RunShortcut(row, shortcut)
end

local function onMouseUp(row, button, upInside)
    local wasDragging = row._wasDragging
    row._wasDragging = nil
    if wasDragging then return end
    -- A press released off the row is a cancel, as Blizzard treats it. Compared to false so a
    -- client that does not pass it still clicks.
    if upInside == false then return end
    if not row._entry or clickThrough() then return end

    if button == "LeftButton" and overFold(row) then
        local DB = ns:GetModule("DB")
        ns:GetModule("Fold"):Toggle(row._entry, DB and DB:Tracker())
        local Tracker = ns:GetModule("Tracker")
        if Tracker then Tracker:Render() end
        return
    end

    if chatLinkClick(row) then return end
    if shortcutClick(row, button) then return end

    local splitIcon = button == "LeftButton" and splitClickWanted(row) and overIcon(row)
    if button == "LeftButton" and splitClickWanted(row) and not overIcon(row) then
        local providerID, entryID = row._providerID, row._entry.id
        local answer = dispatch(row, "OnEntryOpenLog")
        if answer then ns:GetModule("RowMenu"):Answer(answer, providerID, entryID, true) end
        return
    end

    -- A provider that offers no menu keeps its existing right-click, so nothing changes for
    -- achievements or professions.
    if button == "RightButton" then
        local RowMenu = ns:GetModule("RowMenu")
        if RowMenu and RowMenu:Show(row) then return end
    end

    -- The icon half is Blizzard's POI button, which never hands a quest in, so the provider is
    -- told which half it was.
    dispatch(row, "OnEntryClick", button, splitIcon)
end

-- Offered only where both halves are really wired: the focus gesture needs a client with no
-- super-track, and the title half only opens the quest log while Split quest click is on.
local function splitHintWanted(row)
    return (FOCUS_TINT and splitClickWanted(row) and overIcon(row)) and true or false
end

local function paintTooltip(row)
    local Registry = ns:GetModule("Registry")
    local provider = row._providerID and Registry:Get(row._providerID)
    if not provider then return end
    local DB = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    if cfg and cfg.showQuestTooltips == false then
        -- A button hidden under the cursor may never get its OnLeave, and no row tooltip replaces its own here.
        ns.Util.Tooltip():Hide()
        return
    end
    -- A provider whose ids ARE quest ids gets EQ's rich tooltip. It is drawn here rather
    -- than by the provider because it needs coin textures, item quality colors and the
    -- ilvl comparison, none of which Data/ may build.
    if provider.idSpace == "quest" then
        local RT = ns:GetModule("RewardTooltip")
        if RT then RT:ShowForEntry(row, row._entry, row._hintShown) end
        return
    end
    if not provider.OnEntryTooltip then
        -- One line per text can cut a title, and these rows have no tooltip of their own to show it whole.
        local title = row._entry and row._entry.title
        if compactOn(cfg, "compactOneLine") and type(title) == "string" and title ~= "" then
            local tip = ns.Util.Tooltip()
            if not ns:GetModule("TooltipStyle"):Place(tip, row, "ANCHOR_RIGHT") then return end
            tip:AddLine(title, 1, 0.82, 0, true)
            tip:Show()
        end
        return
    end
    local tip = ns.Util.Tooltip()
    if not ns:GetModule("TooltipStyle"):Place(tip, row, "ANCHOR_RIGHT") then return end
    provider:OnEntryTooltip(row._entry, tip)
    tip:Show()
end

-- The cursor crosses between the icon and the title without ever leaving the row, and OnEnter
-- does not fire again for that, so the half is re-tested while the row is hovered. Installed
-- only on a row that can actually show the hint, and only one row is hovered at a time.
local HINT_POLL = 0.1
local onLeave
local function onUpdateHalf(row, elapsed)
    row._hintClock = (row._hintClock or 0) + elapsed
    if row._hintClock < HINT_POLL then return end
    row._hintClock = 0
    -- IsMouseOver adds the vertical constraint the icon hit-test does not have, and catches a
    -- row that stopped being hovered without an OnLeave - a visibility rule can take the
    -- tracker away underneath the cursor.
    if clickThrough() or not row:IsMouseOver() then
        onLeave(row)
        return
    end
    local want = splitHintWanted(row)
    if want ~= row._hintShown then
        row._hintShown = want
        paintTooltip(row)
    end
end

local function onEnter(row)
    if row._wasDragging then return end
    if not row._entry or clickThrough() then return end
    row._hintShown = splitHintWanted(row)
    row._hovered = true
    paintTitle(row)
    paintTooltip(row)
    Row:SetLit(row)
    if FOCUS_TINT and splitClickWanted(row) then
        row._hintClock = 0
        row:SetScript("OnUpdate", onUpdateHalf)
    end
end

-- Shared with the group-finder button, which has no icon holder and never polls.
function onLeave(frame)
    ns.Util.Tooltip():Hide()
    Row:SetLit(nil)
    if frame and frame.iconHolder then
        frame:SetScript("OnUpdate", nil)
        frame._hintShown, frame._hintClock = nil, nil
        if frame._hovered then
            frame._hovered = nil
            paintTitle(frame)
        end
    end
end

-- The gamepad's cursor moves no mouse, so it gets the hover look and the tooltip without the icon half's
-- hint, which reads the mouse.
function Row:PadEnter(row)
    if not row._entry or clickThrough() then return end
    row._hintShown = false
    row._hovered = true
    paintTitle(row)
    paintTooltip(row)
    Row:SetLit(row)
end

function Row:PadLeave(row)
    onLeave(row)
end

-- Fade the other quests while one is hovered. Nothing else sets a row's own alpha, and the item buttons take
-- theirs from ItemButtons.
local DIM_ALPHA = 0.5
local litRow
local drawn = {}

local function dimOn()
    local DB = ns:GetModule("DB")
    local cfg = DB and DB:Tracker()
    return cfg ~= nil and cfg.fadeOtherQuests == true
end

-- A lit row a render retired, or one from the Appearance preview, lights nothing.
function Row:SyncDim()
    local RowPool = ns:GetModule("RowPool")
    local lit = litRow
    if lit and not (dimOn() and lit._entry and lit:IsVisible() and not clickThrough()
                    and RowPool:Find(lit._providerID, lit._entry.id) == lit) then
        lit, litRow = nil, nil
    end
    for i = #drawn, 1, -1 do drawn[i] = nil end
    RowPool:Drawn(drawn)
    for i = 1, #drawn do
        local r = drawn[i]
        local a = (lit and r ~= lit) and DIM_ALPHA or 1
        if (r._dimA or 1) ~= a then
            r:SetAlpha(a)
            r._dimA = a
        end
    end
    -- An item button belongs to a quest id, so a lit achievement or recipe fades every one.
    local litQuest
    if lit then
        local provider = ns:GetModule("Registry"):Get(lit._providerID)
        litQuest = (provider and provider.idSpace == "quest") and lit._entry.id or false
    end
    local IB = ns:GetModule("ItemButtons")
    if IB and IB.SetDim then IB:SetDim(litQuest) end
end

function Row:SetLit(row)
    if row == litRow then return end
    if row and not litRow and not dimOn() then return end
    litRow = row
    self:SyncDim()
end

function Row:Lit()
    return litRow
end

-- The Objective Numbers dropdown reads the same answer Row draws.
function Row:CountsPlace(cfg)
    return countsPlace(cfg)
end

local function voiceGlyph(btn)
    local id = btn._questID
    local playing = id ~= nil and ns:GetModule("Voice"):IsPlaying(id)
    btn._playing = playing
    if playing then
        btn.icon:SetVertexColor(1, 0.82, 0)
        btn.icon:SetAlpha(1)
    else
        btn.icon:SetVertexColor(1, 1, 1)
        btn.icon:SetAlpha(btn._over and 1 or 0.75)
    end
end

local function voiceTip(btn)
    local tip = Util.Tooltip()
    tip:SetOwner(btn, "ANCHOR_LEFT")
    tip:SetText(btn._playing and L["Stop the voice-over"] or L["Play this quest's voice-over"], 1, 1, 1)
    tip:AddLine("Spoken", 0.7, 0.7, 0.7)
    tip:Show()
end

-- Spoken's Play button, on a row's title line and in the Quest Details window. forRow follows the row's
-- click-through and hover light.
function Row:VoiceButton(parent, forRow)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(VOICE_SIZE, VOICE_SIZE)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    if not Util.SafeSetAtlas(b.icon, VOICE_ATLAS) then b.icon:SetTexture(VOICE_TEXTURE) end
    b:Hide()
    b:SetScript("OnClick", function(btn)
        if forRow and clickThrough() then return end
        if btn._questID then ns:GetModule("Voice"):Toggle(btn._questID) end
        voiceGlyph(btn)
        if btn._over then voiceTip(btn) end
    end)
    b:SetScript("OnEnter", function(btn)
        if forRow then
            if clickThrough() then return end
            Row:SetLit(btn:GetParent())
        end
        btn._over = true
        voiceGlyph(btn)
        voiceTip(btn)
    end)
    b:SetScript("OnLeave", function(btn)
        btn._over = nil
        voiceGlyph(btn)
        if forRow then onLeave(btn) else Util.Tooltip():Hide() end
    end)
    b.Paint = voiceGlyph
    return b
end

-- Spoken's queue moved, or what it shows may have. A quest row whose voiced answer no longer matches
-- the drawn one asks for a pass, which stamps it again.
local voiceRows = {}
local function onVoice(what)
    local Tracker = ns:GetModule("Tracker")
    if what ~= "audio" then
        if Tracker then Tracker:Refresh() end
        return
    end
    local Voice, Registry = ns:GetModule("Voice"), ns:GetModule("Registry")
    local shown = Voice:Shown()
    local stale = false
    for i = #voiceRows, 1, -1 do voiceRows[i] = nil end
    ns:GetModule("RowPool"):Drawn(voiceRows)
    for i = 1, #voiceRows do
        local r = voiceRows[i]
        if r.voice:IsShown() then voiceGlyph(r.voice) end
        local provider = r._entry and Registry:Get(r._providerID)
        if provider and provider.idSpace == "quest" then
            local want = shown and Voice:Has(r._entry.id) or false
            if want ~= (r._sVoice == true) then stale = true end
        end
    end
    if stale and Tracker then Tracker:Refresh() end
end
do
    local Voice = ns:GetModule("Voice")
    if Voice then Voice:Listen(onVoice) end
end

function Row:Build()
    local r = CreateFrame("Frame")

    r.iconHolder = CreateFrame("Frame", nil, r)
    r.iconHolder:SetSize(ICON_SIZE, ICON_SIZE)

    r.iconGlow = r.iconHolder:CreateTexture(nil, "BACKGROUND")
    r.iconGlow:SetSize(50, 50)
    r.iconGlow:SetPoint("CENTER")
    r.iconGlow:SetBlendMode("ADD")
    r.iconGlow:SetAlpha(0.5)

    r.icon = r.iconHolder:CreateTexture(nil, "ARTWORK", nil, 0)
    r.icon:SetSize(POI_ICON_SIZE, POI_ICON_SIZE)
    r.icon:SetPoint("CENTER")

    r.iconBang = r.iconHolder:CreateTexture(nil, "ARTWORK", nil, 1)
    r.iconBang:SetSize(POI_ICON_SIZE, POI_ICON_SIZE)
    r.iconBang:SetPoint("CENTER")

    r.title = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.title:SetJustifyH("LEFT")
    r.title:SetWordWrap(true)

    r.subtitle = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.subtitle:SetJustifyH("LEFT")
    r.subtitle:SetWordWrap(false)
    r.subtitle:SetTextColor(SUBTITLE_COLOR[1], SUBTITLE_COLOR[2], SUBTITLE_COLOR[3])

    -- Block one of the objective run, built with the row rather than on demand: almost every
    -- row needs exactly this one, and a row with no bar then lays out as it always did.
    r._textBlocks, r._barBlocks = {}, {}
    r.lines = newTextBlock(r)
    r._textBlocks[1] = r.lines

    r.foldSign = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.foldSign:SetWordWrap(false)
    r.foldSign:Hide()

    r.timer = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.timer:SetJustifyH("RIGHT")
    r.timer:SetWordWrap(false)
    r.timer:Hide()

    r.groupFinder = CreateFrame("Button", nil, r)
    r.groupFinder:SetSize(GROUP_EYE_SIZE, GROUP_EYE_SIZE)
    r.groupFinder.icon = r.groupFinder:CreateTexture(nil, "ARTWORK")
    r.groupFinder.icon:SetAllPoints()
    r.groupFinder.icon:SetAtlas("groupfinder-eye-single")
    r.groupFinder:Hide()
    r.groupFinder:SetScript("OnClick", function(btn)
        dispatch(btn:GetParent(), "OnEntryGroupFinder")
    end)
    r.groupFinder:SetScript("OnEnter", function(btn)
        if clickThrough() then return end
        Row:SetLit(btn:GetParent())
        local tip = ns.Util.Tooltip()
        tip:SetOwner(btn, "ANCHOR_LEFT")
        tip:SetText(L["Find Group"], 1, 1, 1)
        tip:AddLine(L["Open the Premade Group Finder for this quest."], 0.7, 0.7, 0.7, true)
        tip:Show()
    end)
    r.groupFinder:SetScript("OnLeave", onLeave)

    r.voice = Row:VoiceButton(r, true)

    r:EnableMouse(true)
    r:SetScript("OnMouseUp", onMouseUp)
    r:SetScript("OnEnter", onEnter)
    r:SetScript("OnLeave", onLeave)

    local DragDrop = ns:GetModule("DragDrop")
    if DragDrop then DragDrop:Wire(r) end

    return r
end

function Row:Reset(row)
    row._entry, row._providerID = nil, nil
    row._wasDragging = nil
    -- Owner-scoped, so retiring some other row cannot close the tooltip of the one the
    -- cursor is actually on. A retired row would otherwise strand its own on screen.
    local tip = ns.Util.Tooltip()
    if tip:GetOwner() == row then tip:Hide() end
    row:SetScript("OnUpdate", nil)
    row._hintShown, row._hintClock, row._hovered = nil, nil, nil
    if litRow == row then litRow = nil end
    row._dimA = nil
    row:SetAlpha(1)
    row._tR, row._tG, row._tB, row._tLit = nil, nil, nil, nil
    row._sTitle, row._sSub, row._sState  = nil, nil, nil
    row._sFocus, row._sWidth, row._sText = nil, nil, nil
    row._sTime, row._sGen, row._sCardBg  = nil, nil, nil
    row._sGroup, row._sIcon, row._sItem, row._sFold, row._sDiff = nil, nil, nil, nil, nil
    row._sVoice = nil
    row._mStr, row._mText, row._mTries = nil, nil, nil
    hideBlocks(row, 1, 1)
    ns:GetModule("Card"):Clear(row)
end

Row.generation = 0

function Row:Invalidate()
    self.generation = self.generation + 1
end

-- How far the row's strings now read from what Render stored. Seen on WoW Forever: a wrapped
-- description drew a line taller than its row, and the repaint gate kept the short height.
function Row:Drift(row)
    if not row._mStr then return 0 end
    local h = row.title:GetStringHeight()
    if row.subtitle:IsShown() then h = h + TITLE_TO_SUB + row.subtitle:GetStringHeight() end
    for i = 1, row._mText or 0 do h = h + row._textBlocks[i]:GetStringHeight() end
    return h - row._mStr
end

function Row:Rebase(row)
    if row._mStr then row._mStr = row._mStr + self:Drift(row) end
end

-- sample: the Appearance preview's made-up quest, which no saved fold or auto minimize may fold.
function Row:Render(row, entry, width, cfg, sample)
    row._entry      = entry
    row._providerID = entry.providerID

    -- Fold is nil only where a harness loads Row without it.
    local Fold   = ns:GetModule("Fold")
    local folded = Fold ~= nil and not sample and Fold:IsFolded(entry, cfg)
    local sign
    if folded then
        sign = "+"
    elseif Fold and cfg and cfg.showFoldButtons == true and Fold:Foldable(entry) then
        sign = "-"
    end

    local titleText = decorateTitle(entry, cfg)
    if folded and entry.state == STATE.COMPLETE and not shortFinished(entry, cfg) then
        titleText = titleText .. COMPLETE_SUFFIX
    end
    -- Zone headers name the heading already, so the label would say it twice. A quest in the
    -- Dungeons header is no longer under its zone's header, so it keeps the label.
    local headed = cfg and cfg.zoneHeaders and not (cfg.dungeonHeader == true and entry.tags and entry.tags.dungeon)
    local subtitle = (not folded and cfg and cfg.showZoneTag ~= false and not headed) and entry.subtitle or nil
    -- A world quest's faction takes that line, gray once it no longer rewards. The key carries the gray,
    -- so _sSub repaints a faction that stops rewarding.
    local subSpent = false
    if not folded and entry.faction then subtitle, subSpent = entry.faction, entry.factionSpent == true end
    local subKey = subSpent and (subtitle .. "#spent") or subtitle
    -- Fills the shared block arrays. Nothing between here and the layout loop below may call
    -- buildBlocks again, which is the only thing that rewrites them.
    buildBlocks(entry, cfg, folded)
    local lineText = blocksKey()
    local showEye  = entry.canGroup and true or false
    -- The effective answer, not the raw field, so turning the option off drops the gutter
    -- as well as the button and both land through the one repaint gate below.
    local hasItem  = (entry.hasItem and (not cfg or cfg.showItemButtons ~= false)) and true or false
    local showVoice = entry.voiced == true
    -- Outside the gate, so a reused row never plays the quest it showed before.
    row.voice._questID = showVoice and entry.id or nil

    -- Providers resolve icons late on purpose - a world quest falls back to the generic
    -- marker until its tag info streams in - so the icon has to sit in the repaint gate
    -- or that second answer never reaches the screen.
    local icon    = entry.icon
    -- kind is part of the key, not just the art: hasIcon below decides whether the row pays
    -- for the icon COLUMN, and it reads kind. Safe without it only while kind is a store
    -- default nothing mutates per entry, which is a property of today's providers rather
    -- than of the shape.
    local iconKey = icon and ((icon.kind or "?") .. "|"
                    .. tostring(icon.atlas or icon.texture or icon.classification)) or nil

    local timeText, timeMins
    if entry.expiresAt then
        local secs = entry.expiresAt - time()
        timeMins = math.floor(secs / 60)
        if secs > 0 then
            timeText = Util.TimeShortSecs(secs)
            -- TimeColor's zero branch is the color for no time LEFT, so a live countdown
            -- under a minute would otherwise draw as an expired one.
            if timeMins < 1 then timeMins = 1 end
        end
    end

    local Card = ns:GetModule("Card")
    local cardOn, _, cardBorderSize = Card:State(cfg)
    local cardBg, cardBorder
    if cardOn then
        cardBg, cardBorder = Card:Colors(cfg)
        if cfg and cfg.cardTintByType then cardBg = Card:TintFor(cfg, entry) or cardBg end
    end

    -- The resolved color is compared by table identity, which is stable per option and
    -- changes whenever a setter assigns a new one, so tint swaps repaint without a bump.
    local unchanged =
           row._sTitle == titleText
       and row._sSub   == subKey
       and row._sState == entry.state
       and row._sFocus == entry.isFocused
       and row._sWidth == width
       and row._sText  == lineText
       and row._sTime  == timeText
       and row._sCardBg == cardBg
       and row._sGroup == showEye
       and row._sIcon  == iconKey
       and row._sItem  == hasItem
       and row._sGen   == self.generation
       and row._sFold  == sign
       and row._sDiff  == entry.difficulty
       and row._sVoice == showVoice
    if unchanged then return row:GetHeight() end

    applyIcon(row, entry)

    local padX, padY = self:Padding(cfg)

    -- Zero inset: the row frame already carries the card's padding, so the card tracks it
    if cardOn then
        Card:Draw(row, nil, 0, cardBorderSize, cardBg, cardBorder)
    else
        Card:Clear(row)
    end

    local Media = ns:GetModule("Media")
    Media:ApplyTitleFont(row.title)
    Media:ApplyFont(row.subtitle, -3)
    Media:ApplyFont(row.timer, -2)

    -- A provider that emits no icon should not pay for the icon column, or its titles
    -- hang in empty space where the art would have been.
    local hasIcon = ((entry.icon and entry.icon.kind) or ICON.NONE) ~= ICON.NONE
    local iconW   = hasIcon and ICON_SIZE or 0
    local iconGap = hasIcon and ICON_GAP or 0

    -- The item button sits at the row's right edge, as the game's own tracker has it, so the gutter is on the right.
    local gutter = hasItem and self:Gutter() or 0
    local rightX = padX + gutter
    row.iconHolder:SetSize(math.max(1, iconW), ICON_SIZE)
    row.iconHolder:ClearAllPoints()
    row.iconHolder:SetPoint("TOPLEFT", row, "TOPLEFT", padX, -padY)

    local signW = 0
    if sign then
        Media:ApplyTitleFont(row.foldSign)
        row.foldSign:SetText(sign)
        row.foldSign:ClearAllPoints()
        row.foldSign:SetPoint("TOPRIGHT", row, "TOPRIGHT", -rightX, -padY + 1)
        row.foldSign:Show()
        signW = row.foldSign:GetStringWidth() + SIGN_GAP
    else
        row.foldSign:SetText("")
        row.foldSign:Hide()
    end

    -- The eye sits left of the fold sign and the countdown left of the eye, so a world quest
    -- that can form a group still shows how long is left on it.
    row.groupFinder:ClearAllPoints()
    row.groupFinder:SetPoint("TOPRIGHT", row, "TOPRIGHT", -(rightX + signW), -padY)
    row.groupFinder:SetShown(showEye)
    local eyeW = showEye and (GROUP_EYE_SIZE + 4) or 0

    row.timer:ClearAllPoints()
    row.timer:SetPoint("TOPRIGHT", row, "TOPRIGHT", -(rightX + signW + eyeW), -padY)
    local timerW = 0
    if timeText then
        row.timer:SetText(timeText)
        row.timer:SetTextColor(Util.TimeColor(timeMins))
        row.timer:Show()
        timerW = row.timer:GetStringWidth() + 6
    else
        row.timer:SetText("")
        row.timer:Hide()
    end

    row.voice:ClearAllPoints()
    row.voice:SetPoint("TOPRIGHT", row, "TOPRIGHT", -(rightX + signW + eyeW + timerW), -padY)
    row.voice:SetShown(showVoice)
    if showVoice then voiceGlyph(row.voice) end
    local voiceW = showVoice and (VOICE_SIZE + 4) or 0

    -- Widths are explicit rather than left to a TOPRIGHT anchor, so the timer only ever
    -- narrows the title. Objectives keep the full column.
    row.title:ClearAllPoints()
    row.title:SetPoint("TOPLEFT", row.iconHolder, "TOPRIGHT", iconGap, 1)

    -- Anchor the subtitle even when hidden - the lines below hang off it, so leaving it
    -- unpositioned drops the objectives off the frame the moment it is shown
    row.subtitle:ClearAllPoints()
    row.subtitle:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -TITLE_TO_SUB)

    -- Wrapping is in no gate field: the options call Row:Invalidate when it changes.
    local oneLine = compactOn(cfg, "compactOneLine")
    row.title:SetWordWrap(not oneLine)
    row.title:SetText(titleText)
    local tr, tg, tb, lit = titleColor(entry, cfg)
    row._tR, row._tG, row._tB, row._tLit = tr, tg, tb, lit
    paintTitle(row)

    local subGap = math.max(0, SUB_TO_LINES + Media:HeaderSpacing())
    local anchor
    if subtitle and subtitle ~= "" then
        row.subtitle:SetText(subtitle)
        local r, g, b = SUBTITLE_COLOR[1], SUBTITLE_COLOR[2], SUBTITLE_COLOR[3]
        local picked = Util.Color(cfg and cfg.zoneLabelColor)
        if subSpent then
            r, g, b = SPENT_COLOR[1], SPENT_COLOR[2], SPENT_COLOR[3]
        elseif picked and picked.r then
            r, g, b = picked.r, picked.g, picked.b
        end
        row.subtitle:SetTextColor(r, g, b)
        row.subtitle:Show()
        anchor = row.subtitle
    else
        row.subtitle:SetText("")
        row.subtitle:Hide()
        anchor = row.title
    end

    -- Without an explicit SetWidth, GetStringHeight returns stale values after a
    -- width change and rows overlap
    local textW = width - (iconW + iconGap + padX * 2 + gutter)
    if textW > 0 then
        row.title:SetWidth(math.max(1, textW - timerW - eyeW - signW - voiceW))
        if row.subtitle:IsShown() then row.subtitle:SetWidth(textW) end
    end
    local blockW = math.max(1, textW)

    local nText, nBar, linesH, prevBar = 0, 0, 0, false
    local textH = 0
    local oc = Util.Color(cfg and cfg.objectiveColor)
    local oR, oG, oB = 0.85, 0.85, 0.85
    if oc and oc.r then oR, oG, oB = oc.r, oc.g, oc.b end
    local lineGap = Media:LineSpacing()
    local shift = 0
    for i = 1, _nBlocks do
        local isBar = _bKind[i] == BLOCK_BAR
        local indent = (_bKind[i] == BLOCK_CHECK) and (CHECK_SIZE + CHECK_GAP) or 0
        local gap = blockGap(i, isBar, prevBar, subGap, lineGap)
        prevBar = isBar
        local block, blockH
        if isBar then
            nBar  = nBar + 1
            block = acquireBarBlock(row, nBar)
            local cur, req = _bCur[i], _bReq[i]
            block:SetWidth(blockW)
            block:SetMinMaxValues(0, req)
            block:SetValue(math.max(0, math.min(req, cur)))
            Media:ApplyProgressBar(block)
            Media:ApplyFont(block.value, -2)
            block.value:SetText(_bPct[i] and ("%d%%"):format(cur) or (cur .. "/" .. req))
            -- The height is the user's now rather than measured off a label the bar no longer
            -- holds. Shared with the scenario criteria bars, which is the point of the block.
            blockH = Media:ProgressBarHeight()
            block:SetHeight(blockH)
            block:Show()
        else
            nText = nText + 1
            block = acquireTextBlock(row, nText)
            Media:ApplyFont(block, -2)
            block:SetTextColor(oR, oG, oB)
            block:SetSpacing(lineGap)
            block:SetWordWrap(not oneLine)
            local countW = placeCount(block, _bCount[i], blockW - indent, Media)
            if textW > 0 then block:SetWidth(math.max(1, blockW - indent - countW)) end
            block:SetText(_bText[i])
            block:Show()
            blockH = block:GetStringHeight()
            textH = textH + blockH
        end
        block:ClearAllPoints()
        -- Each block anchors to the one above, so an indent is undone by the block after it
        block:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", indent - shift, -gap)
        if not isBar then placeCheck(block, indent > 0) end
        linesH = linesH + gap + blockH
        anchor, shift = block, indent
    end
    hideBlocks(row, nText + 1, nBar + 1)

    local titleH = row.title:GetStringHeight()
    local subH   = row.subtitle:IsShown() and (TITLE_TO_SUB + row.subtitle:GetStringHeight()) or 0
    local h      = math.max(titleH + subH + linesH, iconW) + padY * 2

    row:SetHeight(math.max(1, h))
    row._mStr, row._mText = titleH + subH + textH, nText

    row._sTitle, row._sSub, row._sState = titleText, subKey, entry.state
    row._sFocus, row._sWidth, row._sText = entry.isFocused, width, lineText
    row._sTime = timeText
    row._sCardBg = cardBg
    row._sGroup = showEye
    row._sIcon = iconKey
    row._sItem = hasItem
    row._sGen = self.generation
    row._sFold = sign
    row._sDiff = entry.difficulty
    row._sVoice = showVoice

    return row:GetHeight()
end
