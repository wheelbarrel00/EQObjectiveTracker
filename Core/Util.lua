local _, ns = ...

local Util = ns:RegisterModule("Util", {})

-- None done, some done, all done, then half done and seven tenths done, which have no default and
-- stay nil until picked. Rebuilt only when a picked color moves: every objective line on the
-- tracker passes through here on a repaint, and a hex string per line would be garbage.
local COUNT_DEFAULT = { "|cffff5050", "|cffeeaa00", "|cff44ff44" }
local countEsc = { COUNT_DEFAULT[1], COUNT_DEFAULT[2], COUNT_DEFAULT[3] }
local countRGB = { {}, {}, {}, {}, {} }

local function setCount(i, c)
    local k = countRGB[i]
    if not (c and c.r) then
        countEsc[i], k.r = COUNT_DEFAULT[i], nil
    elseif k.r ~= c.r or k.g ~= c.g or k.b ~= c.b then
        k.r, k.g, k.b = c.r, c.g, c.b
        countEsc[i] = "|cff" .. Util.Hex(c.r, c.g, c.b)
    end
end

local function progressRepl(have, need)
    local h, n = tonumber(have), tonumber(need)
    if not (h and n) then return have .. "/" .. need end
    local color
    if h == 0     then color = countEsc[1]
    elseif h >= n then color = countEsc[3]
    -- An unset step falls to the one below it.
    elseif countEsc[5] and h * 10 >= n * 7 then color = countEsc[5]
    elseif countEsc[4] and h * 2 >= n then color = countEsc[4]
    else               color = countEsc[2]
    end
    return color .. have .. "/" .. need .. "|r"
end

function Util.ColorizeProgress(text, cfg)
    if not text or text == "" then return text end
    setCount(1, Util.Color(cfg and cfg.countColorNone))
    setCount(2, Util.Color(cfg and cfg.countColorPartial))
    setCount(3, Util.Color(cfg and cfg.countColorDone))
    setCount(4, Util.Color(cfg and cfg.countColorHalf))
    setCount(5, Util.Color(cfg and cfg.countColorMost))
    return (text:gsub("(%d+)%s*/%s*(%d+)", progressRepl))
end

function Util.StripLeadingCount(text)
    if not text then return "" end
    return (text:gsub("^%s*%d+%s*/%s*%d+%s*", ""))
end

-- A line that is only its count keeps it where it is.
function Util.MoveLeadingCount(text)
    if not text then return "" end
    local count, rest = text:match("^%s*(%d+%s*/%s*%d+)%s+(.-)%s*$")
    if not (count and rest ~= "") then return text end
    return rest .. " " .. count
end

-- The text and its count apart, for a count drawn at the right edge. A line that is only its count
-- keeps it, and answers no count.
function Util.SplitLeadingCount(text)
    if not text then return "" end
    local count, rest = text:match("^%s*(%d+%s*/%s*%d+)%s+(.-)%s*$")
    if not (count and rest ~= "") then return text end
    return rest, count
end

-- requirementText arrives pre-bulleted and with padded fractions, like "- 1 / 15 Quests
-- completed". Both are presentation the renderer owns, so they are stripped before the string
-- becomes an objective line. The bullet must be followed by whitespace or the pattern eats the
-- minus sign off a requirement that opens with a negative number.
--
-- Shared because the Traveler's Log and the neighborhood initiative hand back the identical
-- shape, measured on both, and two copies of a pattern this fiddly would drift.
function Util.CleanRequirement(text)
    text = (text or ""):gsub("^%s*%-%s+", "")
    return (text:gsub("(%d+)%s*/%s*(%d+)", "%1/%2"))
end

function Util.Hex(r, g, b)
    return ("%02x%02x%02x"):format(
        math.floor((r or 0) * 255 + 0.5),
        math.floor((g or 0) * 255 + 0.5),
        math.floor((b or 0) * 255 + 0.5))
end

function Util.FmtDuration(secs)
    secs = math.max(0, math.floor(secs or 0))
    local h = math.floor(secs / 3600)
    local m = math.floor((secs % 3600) / 60)
    if h > 0 then return ("%dh %dm"):format(h, m) end
    if m > 0 then return ("%dm"):format(m) end
    return ("%ds"):format(secs)
end

function Util.TimeShort(mins)
    if not mins or mins <= 0 then return "" end
    if mins < 60   then return ("%dm"):format(mins) end
    if mins < 1440 then return ("%dh"):format(math.floor(mins / 60)) end
    return ("%dd"):format(math.floor(mins / 1440))
end

-- A world quest expires in hours, so whole minutes were always enough for it. A Classic quest
-- timer runs out in single figures, and flooring THAT to minutes draws nothing at all through
-- the last 59 seconds - which is the stretch a countdown exists for.
function Util.TimeShortSecs(secs)
    if not secs or secs <= 0 then return "" end
    if secs < 60 then return ("%ds"):format(secs) end
    return Util.TimeShort(math.floor(secs / 60))
end

function Util.TimeColor(mins)
    if not mins or mins <= 0 then return 1.00, 0.10, 0.10 end
    if mins < 30   then return 1.00, 0.25, 0.25 end
    if mins < 120  then return 1.00, 0.65, 0.10 end
    if mins < 720  then return 1.00, 1.00, 0.40 end
    return 0.50, 1.00, 0.50
end

local playerClassColor
function Util.GetPlayerClassColor()
    if playerClassColor == nil then
        local classFile = UnitClass and select(2, UnitClass("player"))
        local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
        playerClassColor = c and { c.r, c.g, c.b } or false
    end
    if playerClassColor then
        return playerClassColor[1], playerClassColor[2], playerClassColor[3]
    end
end

-- Blizzard's own frames ask ChatFrameUtil. On retail and Forever the ChatEdit_ and ChatFrame_ names are
-- aliases loaded only while the loadDeprecationFallbacks CVar is on.
function Util.ChatWindow()
    if ChatFrameUtil and ChatFrameUtil.GetActiveWindow then return ChatFrameUtil.GetActiveWindow() end
    return ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
end

function Util.InsertLink(text)
    local insert = (ChatFrameUtil and ChatFrameUtil.InsertLink) or ChatEdit_InsertLink
    if not insert then return false end
    return insert(text) and true or false
end

function Util.OpenChat(text)
    local open = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat
    if not open then return false end
    open(text)
    return true
end

-- A color whose Class toggle is on (class = true) reads as the class color at its own opacity. One
-- table per stored color, so the card's repaint gate, which compares tables, sees the same one.
local followed = setmetatable({}, { __mode = "k" })
function Util.Color(c)
    if not (type(c) == "table" and c.class == true) then return c end
    local r, g, b = Util.GetPlayerClassColor()
    if not r then return c end
    local f = followed[c]
    if not f then
        f = {}
        followed[c] = f
    end
    f.r, f.g, f.b, f.a = r, g, b, c.a
    return f
end

local TITLE_MODES = { difficulty = true, gold = true, class = true, custom = true, original = true }

-- Absent until the player picks one or uses Custom Title Color, and read off the three switches
-- it replaced until then, so nobody's titles change with the update that added it. Class color
-- beat the override, as before.
function Util.TitleColorMode(cfg)
    local m = cfg and cfg.titleColorMode
    if TITLE_MODES[m] then return m end
    if cfg and cfg.titleColorUseClass then return "class" end
    local ov = cfg and cfg.titleColorOverride
    if ov and ov.r then return "custom" end
    if cfg and cfg.colorByDifficulty == false then return "gold" end
    return "difficulty"
end

local function normalFontColor()
    local c = NORMAL_FONT_COLOR
    if c and c.r then return c.r, c.g, c.b end
    return 1, 0.82, 0
end

-- True on the clients that have Era's and TBC's watch frame. Retail's tracker, which Forever runs
-- too, has no such frame.
local function watchFrameClient()
    return QuestWatchFrame ~= nil and ObjectiveTrackerFrame == nil
end

-- The tracker Blizzard ships on this client, as read in its source. The watch frame draws 0.75,
-- 0.61, 0 and brightens to the normal font color once every objective is done (QuestWatch_Update
-- on Era and TBC). Retail's draws every title, finished or not, in
-- OBJECTIVE_TRACKER_BLOCK_HEADER_COLOR, read live because the client defines it.
function Util.OriginalTitleColor(complete)
    if watchFrameClient() then
        if complete then return normalFontColor() end
        return 0.75, 0.61, 0
    end
    local c = OBJECTIVE_TRACKER_BLOCK_HEADER_COLOR
    if c and c.r then return c.r, c.g, c.b end
    return 0.75, 0.61, 0
end

-- Retail brightens a title under the mouse. The watch frame draws no hover.
function Util.OriginalTitleHighlight()
    if watchFrameClient() then return nil end
    return normalFontColor()
end

-- Daily, Weekly and PvP Quest Color, unset until picked. PvP wins for a PvP daily, and Weekly covers a quest that
-- resets on the game's own schedule, as Compact Mode's !! does.
function Util.TypeTitleColor(entry, cfg)
    if not (cfg and entry) then return nil end
    local tags = entry.tags
    local c
    if entry.typeKey == "pvp" then c = Util.Color(cfg.pvpQuestColor) end
    if not (c and c.r) and tags and tags.daily then c = Util.Color(cfg.dailyQuestColor) end
    if not (c and c.r) and tags and (tags.weekly or tags.scheduled) then c = Util.Color(cfg.weeklyQuestColor) end
    if c and c.r then return c.r, c.g, c.b end
end

-- The color a mode gives a title. Nothing for By difficulty, which differs per quest, for Gold,
-- which keeps finished quests green as turning difficulty off always did, or for Custom color
-- before one is picked.
function Util.EffectiveTitleColor(cfg, complete)
    local mode = Util.TitleColorMode(cfg)
    if mode == "class" then
        return Util.GetPlayerClassColor()
    elseif mode == "custom" then
        local ov = cfg and cfg.titleColorOverride
        if ov and ov.r then return ov.r, ov.g, ov.b end
    elseif mode == "original" then
        return Util.OriginalTitleColor(complete)
    end
end

-- Only a TRUE is memoized. GetAtlasInfo answers nil for art that has not streamed in yet, so
-- caching that would answer nil for the rest of the session and leave the atlas blank until
-- the next reload.
local _atlasOK = {}
function Util.AtlasExists(atlas)
    if not atlas or atlas == "" then return false end
    if not ns.Has.Atlas then return false end
    if _atlasOK[atlas] then return true end
    local ok = C_Texture.GetAtlasInfo(atlas) and true or false
    if ok then _atlasOK[atlas] = true end
    return ok
end

-- Texcoords are cleared first: SetAtlas was measured leaving an earlier SetTexCoord in place,
-- so a pooled row that last drew a world quest rendered its POI face through the ring's crop.
function Util.SafeSetAtlas(tex, atlas, useAtlasSize)
    tex:SetTexCoord(0, 1, 0, 1)
    if Util.AtlasExists(atlas) then
        tex:SetAtlas(atlas, useAtlasSize and true or false)
        return true
    end
    tex:SetTexture(nil)
    return false
end

-- Never the shared GameTooltip. Taint left on that singleton was reported killing Blizzard's
-- next AreaPOI hover with a secret-value error.
local _tooltip
function Util.Tooltip()
    if not _tooltip then
        _tooltip = CreateFrame("GameTooltip", "EQOTTooltip", UIParent, "GameTooltipTemplate")
        -- The inherited fill reads through to the panel.
        _tooltip.eqotBG = _tooltip:CreateTexture(nil, "BACKGROUND", nil, -8)
        _tooltip.eqotBG:SetAllPoints()
        _tooltip.eqotBG:SetColorTexture(0, 0, 0, 0.94)
    end
    local dress = Util.DressTooltip
    if dress then dress(_tooltip) end
    return _tooltip
end

ns.Util = Util
