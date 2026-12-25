local _, ns = ...

local Options = ns:GetModule("Options")
local L       = ns.L

-- Values go straight to SetFont, which takes a comma-joined combo and ignores unknown
-- tokens, so "" means no outline.
-- The space after each comma is EQ's, and it is copied rather than tidied: fontOutline is
-- one of the keys Core/Migrate.lua lifts from EQ by name, so an imported value has to be
-- one this list can represent or the dropdown reads blank.
local OUTLINES = {
    { value = "",                         label = L["None"] },
    { value = "OUTLINE",                  label = L["Outline"] },
    { value = "THICKOUTLINE",             label = L["Thick"] },
    { value = "MONOCHROME",               label = L["Mono"] },
    { value = "MONOCHROME, OUTLINE",      label = L["Mono Outline"] },
    { value = "MONOCHROME, THICKOUTLINE", label = L["Mono Thick"] },
}

local LAYOUTS = {
    { value = "classic", label = L["Plain"] },
    { value = "card",    label = L["Card"] },
}

local BAR_STYLES = {
    { value = 1, label = L["Header Bar 1"] },
    { value = 2, label = L["Header Bar 2"] },
}

local TITLE_MODES = {
    { value = "difficulty", label = L["By difficulty"],
      tip = L["Each quest title takes the color of how hard it is for your level, the way the quest log does. Entries with no level are gold."] },
    -- Not L["Gold"]: the shared store translates that one as money.
    { value = "gold",       label = L["Gold color"],
      tip = L["Every title in the same gold."] },
    { value = "class",      label = L["Class color"],
      tip = L["Every title in the class color of the character you are logged in on."] },
    -- Not L["Custom"]: its translations were written for another addon, and in Korean it reads "User".
    { value = "custom",     label = L["Custom color"],
      tip = L["Every title in the color you pick under this."] },
    { value = "original",   label = L["Original Style"],
      tip = L["Titles colored the way Blizzard's own tracker colors them on this version of the game."] },
}

local ZONE_ORDERS = {
    { value = "current", label = L["Current zone first"],
      tip = L["Zones with a quest on the map you are in come first, then the rest in the order your quest log lists them."] },
    { value = "currentLast", label = L["Current zone last"],
      tip = L["Zones with a quest on the map you are in come last, below the Dungeons header too unless Keep Dungeons at the bottom is ticked. The rest keep the order your quest log lists them in."] },
    { value = "alpha",   label = L["Alphabetical"],
      tip = L["Every zone in alphabetical order."] },
    { value = "alphaReverse", label = L["Reverse alphabetical"],
      tip = L["Every zone in reverse alphabetical order."] },
}

local SCENARIO_ALIGN = {
    { value = "LEFT",   label = L["Left"] },
    { value = "CENTER", label = L["Center"] },
    { value = "RIGHT",  label = L["Right"] },
}

-- Anything unrecognized normalizes to CENTER. A profile written before the align value was
-- separated from its display label can hold a translated word like "GAUCHE".
local function alignValue(v)
    return (v == "LEFT" or v == "RIGHT") and v or "CENTER"
end

-- Media names are a migration contract - a profile stores the font or bar by name - so
-- value and label are deliberately the same string.
local function mediaOptions(names, first)
    local out = {}
    if first then out[1] = first end
    for _, n in ipairs(names) do out[#out + 1] = { value = n, label = n } end
    return out
end

local function DB() return ns:GetModule("DB"):Tracker() end

-- Empty is the "Same as tracker font" row, which has no file of its own and so
-- correctly falls back to the interface font in the list.
local function fontPreview(name)
    if not name or name == "" then return nil end
    return ns:GetModule("Media"):GetFontFile(name)
end

-- The sample tracker in the preview panel draws from the same settings, so every setter that
-- reaches the tracker redraws it too.
local function refreshPreview()
    ns:GetModule("TrackerPreview"):Refresh()
end

-- Font, size, outline and shadow all feed the SetFont pass that pooled rows only redo
-- when the generation bumps, so every one of these setters must invalidate.
local function restyle(key, v)
    DB()[key] = v
    ns:GetModule("Row"):Invalidate()
    ns:GetModule("Tracker"):Render()
    refreshPreview()
end

local function relayout(key, v)
    DB()[key] = v
    ns:GetModule("Tracker"):Render()
    refreshPreview()
end

local function bannerRestyle(key, v)
    DB()[key] = v
    ns:GetModule("Scenario"):ApplyBannerShadow()
    ns:GetModule("Tracker"):Render()
    refreshPreview()
end

local SAME_FONT = L["Same as tracker font"]

local function partFont(ui, content, label, key, apply, tip)
    return ui:CreateDropdown(content, label,
        function()
            return mediaOptions(ns:GetModule("Media"):GetFontList(), { value = "", label = SAME_FONT })
        end,
        function() return DB()[key] or "" end,
        function(v) apply(key, v ~= "" and v or nil) end,
        tip, nil, nil, fontPreview)
end

local function zbState()
    local t = DB()
    if not t then return nil end
    t.zoneProgressBar = t.zoneProgressBar or {}
    return t.zoneProgressBar
end

-- Only the fill texture and color reach the docked bar, so only those repaint the tracker.
-- The rest land on the floating frame alone, and a full Render there would re-run every
-- provider once per slider step for a frame the tracker does not contain.
local function zbSet(key, v, shared)
    local st = zbState()
    if st then st[key] = v end
    ns:GetModule("ZoneProgressBar"):RefreshAppearance()
    if shared then ns:GetModule("Tracker"):Render() end
    refreshPreview()
end

local function pbState()
    local t = DB()
    if not t then return nil end
    t.progressBar = t.progressBar or {}
    return t.progressBar
end

-- Every bar this styles is drawn inside the tracker, so every key here needs a full repaint.
-- Row memoizes on a set of stored fields and returns before it would touch a bar at all, so a
-- bare Render would leave every existing row exactly as it was - Invalidate is what makes the
-- new texture, color or height reach a row that is already on screen.
local function pbSet(key, v)
    local st = pbState()
    if st then st[key] = v end
    ns:GetModule("Row"):Invalidate()
    ns:GetModule("Tracker"):Render()
    refreshPreview()
end

local function sbState()
    local t = DB()
    if not t then return nil end
    t.scenarioBonusHUD = t.scenarioBonusHUD or {}
    return t.scenarioBonusHUD
end

-- The HUD is parented to UIParent rather than to the tracker, so none of this needs a
-- tracker repaint. ApplySettings is the whole apply path.
local function sbSet(key, v)
    local st = sbState()
    if st then st[key] = v end
    ns:GetModule("ScenarioBonusHUD"):ApplySettings()
end

local function barTextureSwatch(frame, name)
    if not frame.swatch then return end
    frame.swatch:SetTexture(ns:GetModule("Media"):GetStatusBarFile(name))
    frame.swatch:SetVertexColor(0.26, 0.42, 1.0)
end

-- None is the flat track the scroll bar has always had, so its row shows a flat swatch.
local NO_TRACK_TEXTURE = { value = "", label = L["None"] }
local function trackTextureSwatch(frame, name)
    if name ~= "" then return barTextureSwatch(frame, name) end
    if not frame.swatch then return end
    frame.swatch:SetColorTexture(1, 1, 1, 1)
    frame.swatch:SetVertexColor(0.26, 0.42, 1.0)
end

-- A row the card indents under the switch above it. The card only reads it, so one is shared.
local DEPENDENT = { dependent = true }

-- A checkbox's own color sits at the right end of the checkbox's row.
local function satellite(ui, row, picker)
    picker:SetPoint("RIGHT", row, "RIGHT", -ui:Spacing("rowPadding"), 0)
end

local headerSize

-- The To-Do card's button lands here. Selecting the tab builds it first, which is what sets headerSize.
function Options:ShowHeaderSize()
    self:SelectTab("appearance")
    self.ui:ScrollIntoView(headerSize)
end

Options:RegisterTab({
    id    = "appearance",
    title = L["Appearance"],
    order = 30,
    footer = function(self, bar)
        local reset = self:CreateButton(bar, L["Reset to Defaults"], nil, function()
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            Dialog:Show({
                title    = "EQ Objective Tracker",
                text     = L["Reset every setting on this tab to its defaults? The interface will reload."],
                button1  = L["Reset"],
                button2  = L["Cancel"],
                onAccept = function()
                    ns:GetModule("DB"):ResetTrackerAppearance()
                    ReloadUI()
                end,
            })
        end, L["Restores every control on this tab to its default, except the switches for zone headers, the Dungeons header, section tabs, the zone progress bar and the bonus objectives HUD, Zone Order, Keep Dungeons at the bottom and Float as a movable bar. Where the zone bar and the HUD were dragged to is kept too. Other tabs are left alone. Since 2.27.0 the defaults look like WoW Forever's own quest tracker. The Old Default preset on the Profiles card brings back the look from before 2.27.0."])
        reset:SetPoint("RIGHT")
    end,
    preview = function(_, panel) ns:GetModule("TrackerPreview"):Build(panel) end,
    previewRefresh = refreshPreview,
    build = function(self, content)
        -- Forward-declared because roughly half the controls below are dimmed by a master
        -- switch and every one of those masters has to be able to re-run the sweep.
        local syncDependents
        -- Every control syncDependents dims lives in this one table. As separate upvalues they
        -- reached 55 against Lua 5.1's limit of 60, past which this FILE stops compiling and
        -- the Appearance tab disappears, with luacheck still reporting it clean.
        local w = {}

        local gap = self:Spacing("groupGap")
        local above
        local function stack(card)
            if above then
                card:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -gap)
                card:SetPoint("TOPRIGHT", above, "BOTTOMRIGHT", 0, -gap)
            else
                card:SetPoint("TOPLEFT")
                card:SetPoint("TOPRIGHT")
            end
            above = card
            return card
        end

        -- The card order is the author's (2026-10-03): the most used settings first, the
        -- self-contained features last.
        local look = stack(self:CreateGroup(content, L["Text"]))

        look:Add(self:CreateDropdown(content, L["Font"],
            function() return mediaOptions(ns:GetModule("Media"):GetFontList()) end,
            function() return DB().font end,
            function(v) restyle("font", v) end,
            L["Fonts registered through LibSharedMedia, so anything from ElvUI or SharedMedia appears here too."],
            nil, nil, fontPreview))

        local sizeSlider = self:CreateSlider(content, L["Font Size"], 8, 24, 0.5,
            function() return DB().fontSize or 15 end,
            function(v) restyle("fontSize", v) end,
            L["Base size for objective text. Titles and headers offset from this."])
        look:Add(sizeSlider)

        local titleSizeSlider = self:CreateSlider(content, L["Title Size Offset"], -6, 12, 0.5,
            function() return DB().titleSizeDelta or 0 end,
            function(v) restyle("titleSizeDelta", v) end,
            L["Sizes quest and achievement titles separately from the objective text. This value is added to the Font Size above: 0 keeps titles the same size as the base font, positive makes them larger, negative smaller."])
        look:Add(titleSizeSlider)

        look:Add(partFont(self, content, L["Title Font"], "titleFont", restyle,
            L["Font for the titles of quests, achievements and the other rows in the list. The objectives under them keep the Font above."]))

        local headerSizeSlider = self:CreateSlider(content, L["Header Size Offset"], -8, 12, 0.5,
            function() return DB().headerSizeDelta or 5 end,
            function(v) relayout("headerSizeDelta", v) end,
            L["Sizes the section headers (Quests, Campaign, and so on) independently of the quest text. Added on top of the Font Size above: the default is 5, lower shrinks them (handy on a low UI scale), higher enlarges them."])
        headerSize = look:Add(headerSizeSlider)

        look:Add(partFont(self, content, L["Header Font"], "headerFont", relayout,
            L["Font for the section headers (Quests, Campaign, and so on) and their counts, the To-Do counts included. Zone headers have their own on the Zone Headers card."]))

        look:Add(self:CreateDropdown(content, L["Font Outline"],
            OUTLINES,
            function() return DB().fontOutline or "" end,
            function(v) restyle("fontOutline", v) end,
            L["Outlines keep small text legible over bright terrain."]))

        local shadowRow = look:Add(self:CreateCheckbox(content, L["Text Shadow"],
            function() return DB().textShadow end,
            function(v) restyle("textShadow", v); syncDependents() end,
            L["Draws a soft drop-shadow behind all tracker text so it stays readable over bright or busy backgrounds. Use Shadow Color to tint it and Shadow Size to set how far it's cast."]))

        w.shadowPicker = self:CreateColorPicker(content, L["Shadow Color"],
            function() return DB().textShadowColor end,
            function(v) restyle("textShadowColor", v) end,
            L["Shadow color and opacity."], true, nil, true)
        satellite(self, shadowRow, w.shadowPicker)

        w.shadowSizeSlider = self:CreateSlider(content, L["Shadow Size"], 1, 6, 0.5,
            function() return DB().textShadowStrength or 2 end,
            function(v) restyle("textShadowStrength", v) end,
            L["How far the text drop-shadow is cast behind the letters. Higher values give a larger, more pronounced shadow. Lower values keep it tight. Only applies while Text Shadow is on."])
        look:Add(w.shadowSizeSlider, DEPENDENT)

        local questColors = stack(self:CreateGroup(content, L["Quest Colors"]))

        -- Five choices, so the library draws a dropdown with each choice's tip on its row. The
        -- getter reads the mode the old switches imply until one is saved.
        questColors:Add(self:CreateRadioGroup(content, L["Quest Title Color"],
            TITLE_MODES,
            function() return ns.Util.TitleColorMode(DB()) end,
            function(v)
                restyle("titleColorMode", v)
                syncDependents()
                -- The completed box reads another key under By difficulty.
                w.recolorCheck:Refresh()
            end,
            nil, nil,
            L["Quest Title Color"],
            L["How quest, achievement and endeavor titles are colored. Failed quests are always red, and finished ones green unless Use title color for completed quests keeps their color or a Finished Quest Color is picked."]))

        -- Until a known mode is saved the override is one of the switches the mode is read off, so
        -- the mode shown is saved first or the picker and its Clear would switch every title.
        local function setTitleOverride(v)
            local db = DB()
            db.titleColorMode = ns.Util.TitleColorMode(db)
            restyle("titleColorOverride", v)
        end

        -- onClear rather than a button of our own: the helper hides it while the color is
        -- unset, so a live Clear no longer sits beside a swatch it cannot change.
        w.titlePicker = self:CreateColorPicker(content, L["Custom Title Color"],
            function() return DB().titleColorOverride end,
            function(v)
                local had = (DB().titleColorOverride or {}).r ~= nil
                setTitleOverride(v)
                -- Only when the nil state actually changes, in either direction. The wheel
                -- fires this setter every frame of a drag, and the sweep is ~40 SetAlpha
                -- calls. Cancel comes back through here with the previous value, so testing
                -- only for the arriving transition left the control undimmed and inert.
                if had ~= (v ~= nil) then syncDependents() end
            end,
            L["The color every title takes while Quest Title Color is set to Custom color. Until one is picked they are gold."],
            false,
            function()
                setTitleOverride(nil)
                syncDependents()
            end)
        questColors:Add(w.titlePicker, DEPENDENT)

        -- A picked type color gives Use title color for completed quests work in every mode, so a change of
        -- its nil state re-runs the sweep.
        local function setTypeColor(key, v)
            local had = (DB()[key] or {}).r ~= nil
            restyle(key, v)
            if had ~= ((v or {}).r ~= nil) then syncDependents() end
        end

        -- Its own key under By difficulty, so switching modes later never finds this mode's choice in the other's.
        local function recolorKey()
            return ns.Util.TitleColorMode(DB()) == "difficulty" and "difficultyFinishedColor" or "overrideCompleteGreen"
        end
        w.recolorCheck = self:CreateCheckbox(content, L["Use title color for completed quests"],
            function() return DB()[recolorKey()] ~= false end,
            function(v) restyle(recolorKey(), v) end,
            L["A finished quest's title keeps the title color instead of turning green. Under By difficulty it keeps its difficulty color. A picked Finished Quest Color wins over it. Under Class color, Custom color and Original Style its finished objectives take the title color too, unless a Finished Objective Color is picked. Gold color gives no title color to keep, but a picked Daily, Weekly or PvP Quest Color is kept in every mode."])
        questColors:Add(w.recolorCheck)

        -- Unset by default, so until one is picked a finished title keeps the rules above.
        questColors:Add(self:CreateColorPicker(content, L["Finished Quest Color"],
            function() return DB().finishedQuestColor end,
            function(v) restyle("finishedQuestColor", v) end,
            L["Color of a quest's title once all of its objectives are done, in every Quest Title Color mode. While unset, finished quests are green, or keep their title or difficulty color when Use title color for completed quests is on."],
            false,
            function() restyle("finishedQuestColor", nil) end, true))

        questColors:Add(self:CreateColorPicker(content, L["Daily Quest Color"],
            function() return DB().dailyQuestColor end,
            function(v) setTypeColor("dailyQuestColor", v) end,
            L["Color of a daily quest's title, in every Quest Title Color mode. While unset it takes the title color as any other quest does. Once finished it follows Finished Quest Color and Use title color for completed quests."],
            false,
            function() setTypeColor("dailyQuestColor", nil) end, true))

        questColors:Add(self:CreateColorPicker(content, L["Weekly Quest Color"],
            function() return DB().weeklyQuestColor end,
            function(v) setTypeColor("weeklyQuestColor", v) end,
            L["Color of the title of a weekly quest, or of one that resets on the game's own schedule, in every Quest Title Color mode. While unset it takes the title color as any other quest does. Once finished it follows Finished Quest Color and Use title color for completed quests."],
            false,
            function() setTypeColor("weeklyQuestColor", nil) end, true))

        questColors:Add(self:CreateColorPicker(content, L["PvP Quest Color"],
            function() return DB().pvpQuestColor end,
            function(v) setTypeColor("pvpQuestColor", v) end,
            L["Color of a player versus player quest's title, in every Quest Title Color mode, ahead of Daily Quest Color and Weekly Quest Color. While unset it takes the title color as any other quest does. Once finished it follows Finished Quest Color and Use title color for completed quests."],
            false,
            function() setTypeColor("pvpQuestColor", nil) end, true))

        questColors:Add(self:CreateColorPicker(content, L["NEW Tag Color"],
            function() return DB().newTagColor end,
            function(v) restyle("newTagColor", v) end,
            L["Color of the NEW tag on quests accepted in the last hour. The tag is switched on and off on the Tracker tab."], nil, nil, true))

        questColors:Add(self:CreateColorPicker(content, L["Objective Text Color"],
            function() return DB().objectiveColor end,
            function(v) restyle("objectiveColor", v) end,
            L["Color of the objective lines under each title. The count on each line has its own colors below."], nil, nil, true))

        questColors:Add(self:CreateColorPicker(content, L["Count Color: None Done"],
            function() return DB().countColorNone end,
            function(v) restyle("countColorNone", v) end,
            L["Color of a count like 0/5, while none of it is done."], nil, nil, true))

        questColors:Add(self:CreateColorPicker(content, L["Count Color: In Progress"],
            function() return DB().countColorPartial end,
            function(v) restyle("countColorPartial", v) end,
            L["Color of a count like 2/5, while some of it is done."], nil, nil, true))

        -- Unset by default, so until one is picked each takes the step below it and no count changes.
        questColors:Add(self:CreateColorPicker(content, L["Count Color: Half Done"],
            function() return DB().countColorHalf end,
            function(v) restyle("countColorHalf", v) end,
            L["Color of a count like 5/10, from half done. While unset it takes Count Color: In Progress."],
            false,
            function() restyle("countColorHalf", nil) end, true))

        questColors:Add(self:CreateColorPicker(content, L["Count Color: Mostly Done"],
            function() return DB().countColorMost end,
            function(v) restyle("countColorMost", v) end,
            L["Color of a count like 7/10, from seven tenths done. While unset it takes Count Color: Half Done."],
            false,
            function() restyle("countColorMost", nil) end, true))

        questColors:Add(self:CreateColorPicker(content, L["Count Color: Done"],
            function() return DB().countColorDone end,
            function(v) restyle("countColorDone", v) end,
            L["Color of a count like 5/5 once all of it is done. Finished objectives take it too, unless a Finished Objective Color is picked, or Use title color for completed quests is on with Quest Title Color set to Class color, Custom color or Original Style."], nil, nil, true))

        -- Unset by default, so until one is picked a finished line takes the title color the box
        -- gives, else the done count's.
        questColors:Add(self:CreateColorPicker(content, L["Finished Objective Color"],
            function() return DB().finishedObjectiveColor end,
            function(v) restyle("finishedObjectiveColor", v) end,
            L["Color of an objective you have finished. While unset it follows Count Color: Done, or the title color when Use title color for completed quests gives one."],
            false,
            function() restyle("finishedObjectiveColor", nil) end, true))

        local tracker = stack(self:CreateGroup(content, L["Tracker"]))

        local scaleSlider = self:CreateSlider(content, L["Tracker Scale"], 0.7, 1.5, 0.05,
            function() return DB().scale or 1 end,
            function(v)
                DB().scale = v
                ns:GetModule("Tracker"):ApplyScale()
            end,
            L["Scales the whole tracker. Takes effect immediately out of combat."])
        tracker:Add(scaleSlider)

        tracker:Add(self:CreateDropdown(content, L["Tracker Growth"],
            { { value = "fixed", label = L["Fixed size"] }, { value = "down", label = L["Grow downward"] },
              { value = "up", label = L["Grow upward"] } },
            function() return ns:GetModule("Growth"):Mode(DB()) end,
            function(v)
                DB().trackerGrowth = v
                ns:GetModule("Tracker"):ApplyGrowth()
                refreshPreview()
            end,
            L["How the tracker's box changes size. Fixed size keeps the size you set with the corner grip. Grow downward and Grow upward fit the box to its quests, growing down from its top edge or up from its bottom edge, and never past the size you set or the edge of the screen. Grow upward suits a tracker at the bottom of the screen, and waits for the mouse to leave the tracker before it changes size. While this window is open and the tracker is unlocked, the box shows its full size and its corner grip, so you can set the room you are giving it."]))

        local syncFade
        -- Stored as a fraction and shown as a whole number, so no key carries a bare percent sign.
        local fadeSlider = self:CreateSlider(content, L["Tracker Opacity"], 10, 100, 5,
            function() return math.floor((DB().trackerAlpha or 1) * 100 + 0.5) end,
            function(v)
                DB().trackerAlpha = v / 100
                ns:GetModule("Visibility"):ApplyFade()
                syncFade()
                refreshPreview()
            end,
            L["How solid the tracker is. At 100 it is fully solid, and lower values let the game show through it."])
        tracker:Add(fadeSlider)

        local fadeHover = self:CreateCheckbox(content, L["Full opacity on mouseover"],
            function() return DB().trackerAlphaHover ~= false end,
            function(v)
                DB().trackerAlphaHover = v
                ns:GetModule("Visibility"):ApplyFade()
                syncFade()
            end,
            L["Brings the tracker back to full while the mouse is over its quests or headers. Only used while Tracker Opacity is below 100."])
        tracker:Add(fadeHover, DEPENDENT)

        local fadeCombat = self:CreateCheckbox(content, L["Full opacity in combat"],
            function() return DB().trackerAlphaCombat == true end,
            function(v)
                DB().trackerAlphaCombat = v
                ns:GetModule("Visibility"):ApplyFade()
                syncFade()
            end,
            L["Brings the tracker up to full while you are in combat, and lets it fade back once the fight is over and Mouseover Hold has passed. Dimmed while Tracker Opacity is 100, since the tracker never fades then. Hide tracker in combat on the General tab wins, so this box is also dimmed while that one is ticked."])
        tracker:Add(fadeCombat, DEPENDENT)

        local fadeFocus = self:CreateCheckbox(content, L["Keep the focused quest at full opacity"],
            function() return DB().trackerAlphaFocus ~= false end,
            function(v)
                DB().trackerAlphaFocus = v
                ns:GetModule("Visibility"):ApplyFade()
            end,
            L["The quest you are following stays fully solid while the rest of the tracker is faded. Only used while Tracker Opacity is below 100."])
        tracker:Add(fadeFocus, DEPENDENT)

        -- Seconds, read by Visibility as it steps, so a change needs no apply. A hold after a fight keeps its length.
        local function seconds(v) return ("%.1f"):format(v) end
        local function tenths(v) return math.floor(v * 10 + 0.5) / 10 end
        local holdSlider = self:CreateSlider(content, L["Mouseover Hold"], 0, 5, 0.1,
            function() return DB().fadeHoldTime or 0.5 end,
            function(v) DB().fadeHoldTime = tenths(v) end,
            L["How many seconds the tracker stays at full opacity after the mouse leaves it, or after a fight, before it fades back. Used by Full opacity on mouseover, Full opacity in combat, Background on Mouseover and Show quest item buttons only on mouseover. 0.5 by default."],
            seconds)
        tracker:Add(holdSlider, DEPENDENT)

        local fadeTimeSlider = self:CreateSlider(content, L["Fade Duration"], 0, 2, 0.1,
            function() return DB().fadeDuration or 0.2 end,
            function(v) DB().fadeDuration = tenths(v) end,
            L["How many seconds a full fade takes, from fully clear to fully solid. A smaller change takes less. At 0 it changes at once. 0.2 by default."],
            seconds)
        tracker:Add(fadeTimeSlider, DEPENDENT)

        tracker:Add(self:CreateCheckbox(content, L["Pulse the tracker when a quest or objective finishes"],
            function() return DB().pulseOnFinish == true end,
            function(v)
                DB().pulseOnFinish = v
                if not v then ns:GetModule("Pulse"):StopPulse() end
                syncFade()
            end,
            L["The tracker's edge glows twice when a quest it shows, or one of that quest's objectives, is finished. While Tracker Opacity is below 100, the tracker also comes up to full opacity for as long as Pulse Hold sets. Off by default."]))

        local pulseHold = self:CreateSlider(content, L["Pulse Hold"], 1, 30, 1,
            function() return DB().pulseHoldTime or 4 end,
            function(v) DB().pulseHoldTime = math.floor(v + 0.5) end,
            L["How many seconds the tracker stays at full opacity after a pulse, counted from the pulse's start, before it fades back. Dimmed while Tracker Opacity is 100, since the tracker never fades then. 4 by default."])
        tracker:Add(pulseHold, DEPENDENT)

        tracker:Add(self:CreateCheckbox(content, L["Highlight a quest when it makes progress"],
            function() return DB().highlightOnProgress == true end,
            function(v)
                DB().highlightOnProgress = v
                if not v then ns:GetModule("Pulse"):StopHighlights() end
            end,
            L["A soft band lights up behind a quest when it makes progress, and fades out over about 10 seconds. Off by default."]))

        -- Swept on its own rather than through syncDependents: the slider calls it on every
        -- step of a drag, and these controls are all that step can change. Mouseover Hold acts
        -- only through a mouseover or a fight's end, and Fade Duration through any fade.
        syncFade = function()
            local t = DB()
            local faded = (t.trackerAlpha or 1) < 1
            local bgHover = (tonumber(t.backgroundHoverAlpha) or 0) > 0
            local combat = faded and not ns:GetModule("DB"):General().hideInCombat
            self:SetDependent(fadeHover, faded)
            self:SetDependent(fadeCombat, combat)
            self:SetDependent(fadeFocus, faded)
            local items = t.itemButtonsOnMouseover == true and t.showItemButtons ~= false
            self:SetDependent(holdSlider, (faded and t.trackerAlphaHover ~= false) or (combat and t.trackerAlphaCombat == true)
                or bgHover or items)
            self:SetDependent(pulseHold, faded and t.pulseOnFinish == true)
            self:SetDependent(fadeTimeSlider, faded or bgHover or items)
        end
        syncFade()
        content._syncFade = syncFade

        local bgRow = tracker:Add(self:CreateCheckbox(content, L["Background"],
            function() return DB().showBackground end,
            function(v) relayout("showBackground", v); syncDependents() end,
            L["Fills the tracker behind the text. Useful over bright terrain."]))

        w.bgPicker = self:CreateColorPicker(content, L["Background Color"],
            function() return DB().backgroundColor end,
            function(v) relayout("backgroundColor", v) end,
            L["Background color and opacity."], true, nil, true)
        satellite(self, bgRow, w.bgPicker)

        -- Never dimmed, since it works with Background off, and left out of the preview, which
        -- nothing hovers. It paints in Background Color, so it lights that picker too.
        tracker:Add(self:CreateSlider(content, L["Background on Mouseover"], 0, 100, 5,
            function() return math.floor((DB().backgroundHoverAlpha or 0) * 100 + 0.5) end,
            function(v)
                DB().backgroundHoverAlpha = v / 100
                ns:GetModule("Visibility"):ApplyFade()
                ns:GetModule("Tracker"):PaintBackground()
                syncDependents()
                syncFade()
            end,
            L["Fills the tracker behind the text while the mouse is over its quests or headers, at this opacity and in the Background Color. It works with Background off too, so the fill shows only then. Off by default."],
            function(v) return v > 0 and ("%d"):format(v) or L["Off"] end))

        local borderRow = tracker:Add(self:CreateCheckbox(content, L["Border"],
            function() return DB().showBorder end,
            function(v) relayout("showBorder", v); syncDependents() end,
            L["Draws a border around the tracker."]))

        w.borderPicker = self:CreateColorPicker(content, L["Border Color"],
            function() return DB().borderColor end,
            function(v) relayout("borderColor", v) end,
            L["Border color and opacity."], true, nil, true)
        satellite(self, borderRow, w.borderPicker)

        w.borderThickSlider = self:CreateSlider(content, L["Border Thickness"], 1, 5, 0.5,
            function() return DB().borderSize or 1 end,
            function(v) relayout("borderSize", v) end,
            L["Border thickness in pixels."])
        tracker:Add(w.borderThickSlider, DEPENDENT)

        local headers = stack(self:CreateGroup(content, L["Section Headers"]))

        headers:Add(self:CreateCheckbox(content, L["Use class color for headers"],
            function() return DB().headerColorUseClass end,
            function(v) relayout("headerColorUseClass", v); syncDependents() end,
            L["Colors the section headers (Quests, Campaign, and so on) with the class color of the character you are currently logged in on. Overrides the color below while it is on. Off by default."]))

        w.headerPicker = self:CreateColorPicker(content, L["Section Header Color"],
            function() return DB().headerColor end,
            function(v) relayout("headerColor", v) end,
            L["Color of the Quests, Campaign and World Quests headings."])
        headers:Add(w.headerPicker, DEPENDENT)

        headers:Add(self:CreateColorPicker(content, L["Divider Line Color"],
            function() return DB().headerDividerColor end,
            function(v) relayout("headerDividerColor", v) end,
            L["Sets the color of the thin line under each section header."], true, nil, true))

        local hbRow = headers:Add(self:CreateCheckbox(content, L["Show header bars"],
            function() return DB().headerBar end,
            function(v) relayout("headerBar", v); syncDependents() end,
            L["Draws a colored gradient bar behind each section header (Quests, Campaign, World Quests, and so on), for a look closer to the default Blizzard tracker. On by default."]))

        w.hbPicker = self:CreateColorPicker(content, L["Bar Color"],
            function() return DB().headerBarColor end,
            function(v) relayout("headerBarColor", v) end,
            L["Brightest end of the bar gradient. The other end is the same color darkened."], true, nil, true)
        satellite(self, hbRow, w.hbPicker)

        w.hbStyle = self:CreateRadioGroup(content, L["Bar Style"],
            BAR_STYLES,
            function() return (DB().headerBarStyle or 1) == 2 and 2 or 1 end,
            function(v) relayout("headerBarStyle", v) end,
            nil, nil,
            L["Bar Style"],
            L["Header Bar 1 is a horizontal gradient (bright on the left, dark on the right). Header Bar 2 is a vertical gradient (bright at the top, dark at the bottom). Bar Color, Bar Height, and Soft edges all apply to whichever style you pick, and the zone header bars take the same style."])
        headers:Add(w.hbStyle)

        w.hbHeightSlider = self:CreateSlider(content, L["Bar Height"], 6, 26, 0.5,
            function() return DB().headerBarHeight or 22 end,
            function(v) relayout("headerBarHeight", v) end,
            L["How tall the section-header bar is. The bar is centered on the header row, so larger values fill more of it."])
        headers:Add(w.hbHeightSlider)

        w.hbSoftCheck = self:CreateCheckbox(content, L["Soft edges"],
            function() return DB().headerBarSoftEdges end,
            function(v) relayout("headerBarSoftEdges", v); syncDependents() end,
            L["Feathers the top, left, and right edges of the section and zone header bars so they blend into the UI instead of sitting in a hard box. The gradient color is unchanged. On by default."])
        headers:Add(w.hbSoftCheck)

        w.hbSoftSlider = self:CreateSlider(content, L["Edge Softness"], 1, 10, 0.5,
            function() return DB().headerBarSoftEdgeStrength or 10 end,
            function(v) relayout("headerBarSoftEdgeStrength", v) end,
            L["How soft the header bar's feathered edges are when Soft edges is on. Higher is softer, lower tightens toward a hard edge."])
        headers:Add(w.hbSoftSlider, DEPENDENT)

        local zoneHeads = stack(self:CreateGroup(content, L["Zone Headers"]))

        zoneHeads:Add(self:CreateCheckbox(content, L["Show zone headers"],
            function() return DB().zoneHeaders end,
            function(v) restyle("zoneHeaders", v); syncDependents() end,
            L["Groups the quests in the Quests and Campaign sections under the quest log heading each one sits under, which is its zone for most quests. Each zone collapses on its own. Off by default."]))

        w.zoneOrder = self:CreateRadioGroup(content, L["Zone Order"],
            ZONE_ORDERS,
            function() return ns:GetModule("ZoneGroups"):Order(DB()) end,
            function(v) relayout("zoneHeaderOrder", v) end,
            nil, nil,
            L["Zone Order"],
            L["The order of the zones inside each section. Quests inside a zone still follow Sort Order on the Tracker tab."])
        zoneHeads:Add(w.zoneOrder)

        -- Works with zone headers off too, so it is never dimmed.
        zoneHeads:Add(self:CreateCheckbox(content, L["Group dungeon quests under one header"],
            function() return DB().dungeonHeader == true end,
            function(v) relayout("dungeonHeader", v); syncDependents() end,
            L["Moves every quest the game marks as a dungeon quest into one Dungeons header in the Quests and Campaign sections, drawn like the zone headers below. With Show zone headers off, every other quest stays as it is and Dungeons comes last. With it on, dungeon quests leave their zones for it, and under Current zone first it comes to the top while one of its quests is in your zone. Off by default."]))

        w.dungeonLast = self:CreateCheckbox(content, L["Keep Dungeons at the bottom"],
            function() return DB().dungeonHeaderLast == true end,
            function(v) relayout("dungeonHeaderLast", v) end,
            L["Keeps the Dungeons header last in its section. Without this, Current zone first brings it to the top while the game shows one of its quests on the map you are in, and Current zone last puts your zone below it. Off by default."])
        zoneHeads:Add(w.dungeonLast, DEPENDENT)

        w.zoneSize = self:CreateSlider(content, L["Zone Header Size Offset"], -8, 12, 0.5,
            function() return DB().zoneHeaderSizeDelta or 2 end,
            function(v) relayout("zoneHeaderSizeDelta", v) end,
            L["Sizes the zone headers, added on top of the Font Size on the Text card. The default 2 sits between the quest titles and the section headers."])
        zoneHeads:Add(w.zoneSize)

        w.zoneFont = partFont(self, content, L["Zone Header Font"], "zoneHeaderFont", relayout,
            L["Font for the zone headers, the Dungeons header and their counts."])
        zoneHeads:Add(w.zoneFont)

        w.zoneClass = self:CreateCheckbox(content, L["Use class color for zone headers"],
            function() return DB().zoneHeaderColorUseClass end,
            function(v) relayout("zoneHeaderColorUseClass", v); syncDependents() end,
            L["Colors the zone headers with the class color of the character you are logged in on. Overrides the color below while it is on."])
        zoneHeads:Add(w.zoneClass)

        w.zoneColor = self:CreateColorPicker(content, L["Zone Header Color"],
            function() return DB().zoneHeaderColor end,
            function(v) relayout("zoneHeaderColor", v) end,
            L["Color of the zone names, their counts and their collapse signs. Gold by default."])
        zoneHeads:Add(w.zoneColor, DEPENDENT)

        -- The label shows with zone headers off too, so it is never dimmed.
        zoneHeads:Add(self:CreateColorPicker(content, L["Zone Label Color"],
            function() return DB().zoneLabelColor end,
            function(v) restyle("zoneLabelColor", v) end,
            L["Color of the zone label under quest titles, switched on by Show zone label under quest titles on the Tracker tab. While unset it is light blue."],
            false,
            function() restyle("zoneLabelColor", nil) end, true))

        w.zoneBarCheck = self:CreateCheckbox(content, L["Show zone header bars"],
            function() return DB().zoneHeaderBar end,
            function(v) relayout("zoneHeaderBar", v); syncDependents() end,
            L["Draws a colored gradient bar behind each zone header, in the Bar Style and Soft edges chosen on the Section Headers card. Off by default."])
        local zoneBarRow = zoneHeads:Add(w.zoneBarCheck)

        w.zoneBarPicker = self:CreateColorPicker(content, L["Bar Color"],
            function() return DB().zoneHeaderBarColor end,
            function(v) relayout("zoneHeaderBarColor", v) end,
            L["Brightest end of the bar gradient. The other end is the same color darkened."], true, nil, true)
        satellite(self, zoneBarRow, w.zoneBarPicker)

        w.zoneLineCheck = self:CreateCheckbox(content, L["Show zone header divider"],
            function() return DB().zoneHeaderDivider end,
            function(v) relayout("zoneHeaderDivider", v); syncDependents() end,
            L["Draws a thin line under each zone header. Off by default."])
        local zoneLineRow = zoneHeads:Add(w.zoneLineCheck)

        w.zoneLinePicker = self:CreateColorPicker(content, L["Divider Line Color"],
            function() return DB().zoneHeaderDividerColor end,
            function(v) relayout("zoneHeaderDividerColor", v) end,
            L["Color of the thin line under each zone header."], true, nil, true)
        satellite(self, zoneLineRow, w.zoneLinePicker)

        w.zoneIndent = self:CreateSlider(content, L["Quest Indent"], 0, 30, 1,
            function() return DB().zoneHeaderIndent or 8 end,
            function(v) relayout("zoneHeaderIndent", v) end,
            L["How far the quests under each zone header are moved in from the left edge."])
        zoneHeads:Add(w.zoneIndent)

        -- Only where the Tracker tab offers section tabs at all, which is retail.
        if ns:GetModule("Tracker"):TabsOffered() then
            local tabs = stack(self:CreateGroup(content, L["Section Tabs"]))

            -- The Tracker tab's switch as well, so the rows it lights are not two tabs away from it.
            tabs:Add(self:CreateCheckbox(content, L["Show section tabs"],
                function() return DB().showTabs == true end,
                function(v) relayout("showTabs", v); syncDependents() end,
                L["The same switch as on the Tracker tab, where the number beside each section chooses its tab. The tabs appear once two of them hold a section. Off by default."]))

            local tabLine = self:CreateColorPicker(content, L["Active Tab Line Color"],
                function() return DB().tabLineColor end,
                function(v) relayout("tabLineColor", v) end,
                L["The line under the tab you are on. Gold by default."], true, nil, true)
            tabs:Add(tabLine, DEPENDENT)

            local tabLineSize = self:CreateSlider(content, L["Line Thickness"], 1, 6, 1,
                function() return DB().tabLineSize or 2 end,
                function(v) relayout("tabLineSize", v) end,
                L["How thick the line under each tab is, in pixels."])
            tabs:Add(tabLineSize, DEPENDENT)

            local tabOtherLine = self:CreateColorPicker(content, L["Inactive Tab Line Color"],
                function() return DB().tabInactiveLineColor end,
                function(v) relayout("tabInactiveLineColor", v) end,
                L["The line under the other tabs. Set its opacity to 0 to hide it."], true, nil, true)
            tabs:Add(tabOtherLine, DEPENDENT)

            local tabFill = self:CreateColorPicker(content, L["Active Tab Color"],
                function() return DB().tabActiveColor end,
                function(v) relayout("tabActiveColor", v) end,
                L["Fills the tab you are on."], true, nil, true)
            tabs:Add(tabFill, DEPENDENT)

            local tabOtherFill = self:CreateColorPicker(content, L["Inactive Tab Color"],
                function() return DB().tabInactiveColor end,
                function(v) relayout("tabInactiveColor", v) end,
                L["Fills the other tabs."], true, nil, true)
            tabs:Add(tabOtherFill, DEPENDENT)

            local tabText = self:CreateColorPicker(content, L["Active Text Color"],
                function() return DB().tabActiveTextColor end,
                function(v) relayout("tabActiveTextColor", v) end,
                L["The section names on the tab you are on."], true, nil, true)
            tabs:Add(tabText, DEPENDENT)

            local tabOtherText = self:CreateColorPicker(content, L["Inactive Text Color"],
                function() return DB().tabInactiveTextColor end,
                function(v) relayout("tabInactiveTextColor", v) end,
                L["The section names on the other tabs."], true, nil, true)
            tabs:Add(tabOtherText, DEPENDENT)

            local tabTextSize = self:CreateSlider(content, L["Tab Text Size"], 8, 16, 1,
                function() return DB().tabTextSize or 10 end,
                function(v) relayout("tabTextSize", v) end,
                L["The size of the section names on the tabs, which use the Font and Font Outline from the Text card."])
            tabs:Add(tabTextSize, DEPENDENT)

            local tabHeight = self:CreateSlider(content, L["Tab Height"], 14, 30, 1,
                function() return DB().tabHeight or 18 end,
                function(v) relayout("tabHeight", v) end,
                L["How tall the tabs are. Raise it to fit larger names."])
            tabs:Add(tabHeight, DEPENDENT)

            w.tabRows = { tabLine, tabLineSize, tabOtherLine, tabFill, tabOtherFill, tabText, tabOtherText,
                          tabTextSize, tabHeight }
        end

        local spacing = stack(self:CreateGroup(content, L["Spacing"]))

        local spacingSlider = self:CreateSlider(content, L["Block Spacing"], 0, 12, 0.5,
            function() return DB().blockSpacing or 2 end,
            function(v) relayout("blockSpacing", v) end,
            L["Vertical gap between each entry and between sections."])
        spacing:Add(spacingSlider)

        local lineSpacingSlider = self:CreateSlider(content, L["Line Spacing"], 0, 12, 1,
            function() return DB().lineSpacing or 0 end,
            function(v) restyle("lineSpacing", v) end,
            L["Adds vertical space between a quest's objective lines, across the whole tracker. 0 adds none."])
        spacing:Add(lineSpacingSlider)

        local headerSpacingSlider = self:CreateSlider(content, L["Header Spacing"], -2, 12, 1,
            function() return DB().headerSpacing or 0 end,
            function(v) restyle("headerSpacing", v) end,
            L["Adds or removes space around section headers and beneath each quest's title. At 0 nothing is added or removed."])
        spacing:Add(headerSpacingSlider)

        local questRows = stack(self:CreateGroup(content, L["Quest Rows"]))

        questRows:Add(self:CreateRadioGroup(content, L["Row Layout"],
            LAYOUTS,
            function() return DB().blockLayout or "classic" end,
            function(v) restyle("blockLayout", v); syncDependents() end,
            300, 14,
            L["Row Layout"],
            L["How each quest is drawn in the tracker. |cffffffffPlain|r is the default look - text straight on the tracker background. |cffffffffCard|r gives every quest its own panel with a background and border, which makes long lists easier to read apart."]))

        w.cardColorPicker = self:CreateColorPicker(content, L["Background Color"],
            function() return DB().cardColor end,
            function(v) restyle("cardColor", v) end,
            L["Fill color behind each quest card. Only used while Row Layout is set to Card."], true, nil, true)
        questRows:Add(w.cardColorPicker)

        w.cardBorderPicker = self:CreateColorPicker(content, L["Border Color"],
            function() return DB().cardBorderColor end,
            function(v) restyle("cardBorderColor", v) end,
            L["Outline color around each quest card. Only used while Row Layout is set to Card."], true, nil, true)
        questRows:Add(w.cardBorderPicker)

        w.cardBorderSlider = self:CreateSlider(content, L["Border Thickness"], 0, 4, 1,
            function() return DB().cardBorderSize or 1 end,
            function(v) restyle("cardBorderSize", v) end,
            L["How thick the card outline is, in pixels. 0 hides the outline and leaves just the fill."])
        questRows:Add(w.cardBorderSlider)

        w.cardPaddingSlider = self:CreateSlider(content, L["Card Padding"], 2, 14, 1,
            function() return DB().cardPadding or 6 end,
            function(v) restyle("cardPadding", v) end,
            L["Breathing room between a card's edge and the text inside it. Larger values make taller cards."])
        questRows:Add(w.cardPaddingSlider)

        w.scenarioCardCheck = self:CreateCheckbox(content, L["Card behind the scenario panel"],
            function() return DB().scenarioCard ~= false end,
            function(v) relayout("scenarioCard", v) end,
            L["Draws the delve, dungeon, raid and world event panel at the top of the tracker on a card of its own, matching the quest cards below it. Only used while Row Layout is set to Card."])
        questRows:Add(w.scenarioCardCheck)

        w.tintCheck = self:CreateCheckbox(content, L["Tint cards by quest type"],
            function() return DB().cardTintByType end,
            function(v) restyle("cardTintByType", v); syncDependents() end,
            L["Gives campaign, legendary, dungeon and raid entries their own card color. Anything else uses the plain background color above."])
        questRows:Add(w.tintCheck)

        w.campaignTint = self:CreateColorPicker(content, L["Campaign"],
            function() return DB().cardTintCampaign end,
            function(v) restyle("cardTintCampaign", v) end,
            L["Card color for campaign entries. Needs Tint cards by quest type switched on."], true, nil, true)
        questRows:Add(w.campaignTint, DEPENDENT)

        w.legendaryTint = self:CreateColorPicker(content, L["Legendary"],
            function() return DB().cardTintLegendary end,
            function(v) restyle("cardTintLegendary", v) end,
            L["Card color for legendary entries. Needs Tint cards by quest type switched on."], true, nil, true)
        questRows:Add(w.legendaryTint, DEPENDENT)

        w.dungeonTint = self:CreateColorPicker(content, L["Dungeon"],
            function() return DB().cardTintDungeon end,
            function(v) restyle("cardTintDungeon", v) end,
            L["Card color for dungeon entries. Needs Tint cards by quest type switched on."], true, nil, true)
        questRows:Add(w.dungeonTint, DEPENDENT)

        w.raidTint = self:CreateColorPicker(content, L["Raid"],
            function() return DB().cardTintRaid end,
            function(v) restyle("cardTintRaid", v) end,
            L["Card color for raid entries. Needs Tint cards by quest type switched on."], true, nil, true)
        questRows:Add(w.raidTint, DEPENDENT)

        questRows:Add(self:CreateCheckbox(content, L["Fade the other quests while one is hovered"],
            function() return DB().fadeOtherQuests == true end,
            function(v)
                DB().fadeOtherQuests = v
                ns:GetModule("Row"):SyncDim()
            end,
            L["While you point at a quest, every other quest and its item button drops to half strength, so the one under the mouse stands out. Off by default."]))

        -- The quest row bars, the scenario criteria bars and the event widget bars share one
        -- style block. They all draw identically, so splitting the styling as well as the
        -- switches would mean setting the same seven controls three times over.
        local progress = stack(self:CreateGroup(content, L["Progress Bars"]))

        -- This key came off the Tracker tab and keeps the meaning it shipped with, so a
        -- profile that had already switched bars off is unchanged by the split. The two
        -- halves below are NEW keys, which is why neither can silently revert a stored choice.
        progress:Add(self:CreateCheckbox(content, L["Show progress bars"],
            function() return DB().showProgressBars ~= false end,
            function(v) restyle("showProgressBars", v); syncDependents() end,
            L["Draws a filled bar for objectives that report a percentage or a running total, the way the default tracker does, instead of a plain line of text. The two boxes under this pick which of them get one."]))

        w.pbQuests = self:CreateCheckbox(content, L["Quest Rows"],
            function() return DB().showQuestProgressBars ~= false end,
            function(v) restyle("showQuestProgressBars", v); syncDependents() end,
            L["Bars on quest, World Quest and achievement rows. The objective's own text is drawn above its bar, matching the default tracker."])
        progress:Add(w.pbQuests)

        w.pbScenario = self:CreateCheckbox(content, L["Scenario Criteria"],
            function() return DB().showScenarioProgressBars ~= false end,
            function(v) restyle("showScenarioProgressBars", v); syncDependents() end,
            L["Bars on the objective lines shown under a scenario or delve banner."])
        progress:Add(w.pbScenario)

        w.pbBgCheck = self:CreateCheckbox(content, L["Background"],
            function() local st = pbState(); return not (st and st.showBackground == false) end,
            function(v) pbSet("showBackground", v); syncDependents() end,
            L["Fills the unfinished part of the bar. Unticked, only the filled part is drawn."])
        local pbBgRow = progress:Add(w.pbBgCheck)

        w.pbBgPicker = self:CreateColorPicker(content, L["Background Color"],
            function() local st = pbState(); return st and st.backgroundColor end,
            function(v) pbSet("backgroundColor", v) end,
            L["Color and opacity of the unfilled part of the bar."], true, nil, true)
        satellite(self, pbBgRow, w.pbBgPicker)

        w.pbBorderCheck = self:CreateCheckbox(content, L["Border"],
            function() local st = pbState(); return not (st and st.showBorder == false) end,
            function(v) pbSet("showBorder", v); syncDependents() end,
            L["Draws a one pixel border around the bar."])
        local pbBorderRow = progress:Add(w.pbBorderCheck)

        w.pbBorderPicker = self:CreateColorPicker(content, L["Border Color"],
            function() local st = pbState(); return st and st.borderColor end,
            function(v) pbSet("borderColor", v) end,
            L["Color and opacity of the bar's border."], true, nil, true)
        satellite(self, pbBorderRow, w.pbBorderPicker)

        -- Keep this range and Media:ProgressBarHeight's clamp in step. CreateSlider's own
        -- suppress flag is what stops a stored value outside the range being written back on
        -- every tab view, so the two disagreeing is a silently clamped bar rather than a
        -- corrupted profile - but only while that flag survives.
        w.pbHeightSlider = self:CreateSlider(content, L["Bar Height"], 8, 24, 1,
            function() local st = pbState(); return (st and st.height) or 16 end,
            function(v) pbSet("height", v) end,
            L["How tall each progress bar is drawn."])
        progress:Add(w.pbHeightSlider)

        w.pbTexDD = self:CreateDropdown(content, L["Bar Texture"],
            function() return mediaOptions(ns:GetModule("Media"):GetStatusBarList()) end,
            function() local st = pbState(); return (st and st.barTexture) or "Blizzard" end,
            function(v) pbSet("barTexture", v) end,
            L["Sets the fill texture of the progress bars. Textures added by other media addons (such as SharedMedia, ElvUI, or Details) appear here too."],
            barTextureSwatch)
        progress:Add(w.pbTexDD)

        w.pbBarColorPicker = self:CreateColorPicker(content, L["Bar Color"],
            function() local st = pbState(); return st and st.barColor end,
            function(v) pbSet("barColor", v) end,
            L["Fill color and opacity of the bar itself."], true, nil, true)
        progress:Add(w.pbBarColorPicker)

        local scrollBar = stack(self:CreateGroup(content, L["Scroll Bar"]))

        -- Heads its own group rather than sitting on the Tracker tab, where it switched off
        -- six controls the player could not see from there.
        scrollBar:Add(self:CreateCheckbox(content, L["Hide scroll bar"],
            function() return DB().hideScrollBar end,
            function(v) relayout("hideScrollBar", v); syncDependents() end,
            L["Removes the tracker's scroll bar entirely and scrolls with the mouse wheel instead. Everything else in this group styles that bar, so it all stops applying while this is on."]))

        w.barWidthSlider = self:CreateSlider(content, L["Scroll Bar Width"], 4, 16, 1,
            function() return DB().scrollBarWidth or 16 end,
            function(v) relayout("scrollBarWidth", v); syncDependents() end,
            L["How wide the scroll bar is. At 16 it is the game's own bar. Narrower, it becomes a flat strip in the Thumb Color with no arrows, and the quest text gets the room it frees."])
        scrollBar:Add(w.barWidthSlider)

        w.sbCheck = self:CreateCheckbox(content, L["Scroll Bar Background"],
            function() return DB().scrollBarBg ~= false end,
            function(v) relayout("scrollBarBg", v); syncDependents() end,
            L["Draws a track behind the scroll bar so it stays visible over bright terrain."])
        local sbRow = scrollBar:Add(w.sbCheck)

        w.sbPicker = self:CreateColorPicker(content, L["Scroll Bar Color"],
            function() return DB().scrollBarBgColor end,
            function(v) relayout("scrollBarBgColor", v) end,
            L["Color and opacity of the scroll bar track."], true, nil, true)
        satellite(self, sbRow, w.sbPicker)

        w.sbTexDD = self:CreateDropdown(content, L["Scroll Bar Texture"],
            function() return mediaOptions(ns:GetModule("Media"):GetStatusBarList(), NO_TRACK_TEXTURE) end,
            function() return DB().scrollBarTexture or "" end,
            function(v) relayout("scrollBarTexture", v) end,
            L["Draws the scroll bar track in a texture, tinted by Scroll Bar Color. None keeps the flat color. Textures added by other media addons (such as SharedMedia, ElvUI, or Details) appear here too."],
            trackTextureSwatch)
        scrollBar:Add(w.sbTexDD, DEPENDENT)

        w.thumbSkinCheck = self:CreateCheckbox(content, L["Solid color thumb"],
            function() return DB().skinScrollBar end,
            function(v) relayout("skinScrollBar", v); syncDependents() end,
            L["Replaces the tracker scroll bar's textured thumb (the draggable block) with a flat single-color block. Use the Thumb Color and Thumb Width controls to style it. Off restores the stock Blizzard bar. Below a Scroll Bar Width of 16 the thumb is always solid, so this box is dimmed there."])
        local thumbRow = scrollBar:Add(w.thumbSkinCheck)

        w.thumbColorPicker = self:CreateColorPicker(content, L["Thumb Color"],
            function() return DB().scrollBarThumbColor end,
            function(v) relayout("scrollBarThumbColor", v) end,
            L["Color and opacity of the draggable block. Used while Solid color thumb is on, and always while Scroll Bar Width is below 16."], true, nil, true)
        satellite(self, thumbRow, w.thumbColorPicker)

        w.thumbWidthSlider = self:CreateSlider(content, L["Thumb Width"], 4, 16, 0.5,
            function() return DB().scrollBarThumbWidth or 8 end,
            function(v) relayout("scrollBarThumbWidth", v) end,
            L["How wide the draggable block is. Only used while Solid color thumb is on."])
        scrollBar:Add(w.thumbWidthSlider, DEPENDENT)

        w.hideArrowsCheck = self:CreateCheckbox(content, L["Hide scroll bar arrows"],
            function() return DB().hideScrollArrows end,
            function(v) relayout("hideScrollArrows", v) end,
            L["Hides the up and down arrow buttons at the ends of the tracker scroll bar. The bar still scrolls by dragging the thumb or using the mouse wheel."])
        scrollBar:Add(w.hideArrowsCheck)

        -- The Classic TOCs never load the scenario provider, so the panel these style never draws there.
        if ns:GetModule("Registry"):Get("scenarios") and not ns.ContentLacks("scenarios") then
            local scenario = stack(self:CreateGroup(content, L["Scenario"]))

            scenario:Add(self:CreateCheckbox(content, L["Show the stage banner"],
                function() return DB().scenarioBanner ~= false end,
                function(v) relayout("scenarioBanner", v); syncDependents() end,
                L["Shows the scenario / delve banner, the artwork with the Stage line and its name. While it is off, the stage is one plain line under the event title instead, and the banner's own text options below are dimmed."]))

            w.scShadowCheck = self:CreateCheckbox(content, L["Text Shadow"],
                function() return DB().scenarioTextShadow ~= false end,
                function(v) bannerRestyle("scenarioTextShadow", v); syncDependents() end,
                L["Draws a drop-shadow behind the scenario / delve banner text (the Stage and name lines). This is SEPARATE from the Text Shadow above, which affects only the quest and objective text. The banner is styled on its own."])
            local scShadowRow = scenario:Add(w.scShadowCheck)

            w.scShadowPicker = self:CreateColorPicker(content, L["Shadow Color"],
                function() return DB().scenarioTextShadowColor end,
                function(v) bannerRestyle("scenarioTextShadowColor", v) end,
                L["Color and opacity of the banner's drop shadow."], true, nil, true)
            satellite(self, scShadowRow, w.scShadowPicker)

            w.scShadowSizeSlider = self:CreateSlider(content, L["Shadow Size"], 1, 6, 0.5,
                function() return DB().scenarioTextShadowStrength or 1 end,
                function(v) bannerRestyle("scenarioTextShadowStrength", v) end,
                L["How far the scenario banner's drop-shadow is cast. Higher values give a larger, more pronounced shadow. Lower values keep it tight. Only applies while the Scenario Text Shadow above is on."])
            scenario:Add(w.scShadowSizeSlider, DEPENDENT)

            scenario:Add(self:CreateRadioGroup(content, L["Banner Alignment"],
                SCENARIO_ALIGN,
                function() return alignValue(DB().scenarioTextAlign) end,
                function(v) relayout("scenarioTextAlign", v) end,
                nil, nil,
                L["Banner Alignment"],
                L["Positions the scenario / delve banner within the tracker. Left lines it up with the quest text, Center keeps it centered (the default), and Right pushes it to the tracker's right edge."]))

            w.scSizeSlider = self:CreateSlider(content, L["Banner Text Size"], -4, 6, 0.5,
                function() return DB().scenarioTextSizeDelta or 0 end,
                function(v) relayout("scenarioTextSizeDelta", v) end,
                L["Grows or shrinks the scenario / delve banner's Stage and name text. 0 is the default size. The banner artwork is a fixed size, so large values may overflow it."])
            scenario:Add(w.scSizeSlider)

            local scCritSizeSlider = self:CreateSlider(content, L["Criteria Text Size"], 8, 24, 0.5,
                function() return DB().scenarioFontSize or 13 end,
                function(v) relayout("scenarioFontSize", v) end,
                L["Sizes the scenario / delve objective (criteria) lines shown under the banner, separately from the Banner Text Size above. Raise it if the criteria text looks small next to your quest and World Quest text."])
            scenario:Add(scCritSizeSlider)

            -- Out of syncDependents: they dim on nothing.
            local scTitleSizeSlider = self:CreateSlider(content, L["Event Title Text Size"], -4, 12, 0.5,
                function() return DB().scenarioTitleSizeDelta or 4 end,
                function(v) relayout("scenarioTitleSizeDelta", v) end,
                L["Grows or shrinks the event title above the scenario / delve banner, the line naming the scenario itself. This value is added to the Font Size above, and 4 is the default. A long title wraps rather than trailing off, so large values make the panel taller."])
            scenario:Add(scTitleSizeSlider)

            scenario:Add(self:CreateColorPicker(content, L["Event Title Color"],
                function() return DB().scenarioTitleColor end,
                function(v) relayout("scenarioTitleColor", v) end,
                L["Color of the event title above the scenario / delve banner. It is set apart from the Section Header Color, because the scenario panel is not one of the tracker's sections."], nil, nil, true))
        end

        -- Whether the provider registered, which the TOC already decides per flavor. ns.Has
        -- is a CAPABILITY probe and reads true on Classic, where the client keeps the
        -- functions and ships no scenarios behind them.
        if ns.Has.ScenarioBonus and ns:GetModule("Registry"):Get("scenarios") and not ns.ContentLacks("scenarios") then
            local bonus = stack(self:CreateGroup(content, L["Scenario Bonus Objectives"]))

            bonus:Add(self:CreateCheckbox(content, L["Show bonus objectives HUD"],
                function() local st = sbState(); return st and st.enabled end,
                function(v) ns:GetModule("ScenarioBonusHUD"):SetEnabled(v) end,
                L["Shows a small movable checklist of the extra bonus objectives that appear during some scenarios and delves, so you do not miss their rewards. Drag to move, right-click to lock or reset. Off by default."]))

            -- The HUD only draws inside a scenario or delve, so without this the position,
            -- scale and colors below can only be set somewhere the player cannot see them.
            bonus:Add(self:CreateButton(content, L["Test"], 120, function()
                ns:GetModule("ScenarioBonusHUD"):ToggleTest()
            end, L["Draws the HUD with two made-up bonus objectives so you can position and size it without being in a scenario or delve. Click again to clear it."]))

            -- This group sweeps itself rather than joining syncDependents below. That began as a
            -- hard constraint: the sweep once closed over 55 upvalues against Lua's limit of 60,
            -- past which this FILE stops compiling and the Appearance tab disappears. It now
            -- reads one table, and a dimmed control joins that table rather than becoming an
            -- upvalue of its own.
            local syncHUD

            local sbBgRow = bonus:Add(self:CreateCheckbox(content, L["Background"],
                function() local st = sbState(); return not (st and st.showBackground == false) end,
                function(v) sbSet("showBackground", v); syncHUD() end,
                L["Fills the HUD behind its text."]))

            -- The onClear below is what the border picker does not have: this key is the one
            -- with no DB default, so unset is a state the user can get back to.
            local sbBgPicker = self:CreateColorPicker(content, L["Background Color"],
                function() local st = sbState(); return st and st.backgroundColor end,
                function(v) sbSet("backgroundColor", v) end,
                L["Background color and opacity for the HUD. While this is unset it uses a plain black fill that fades slightly once locked."], true,
                function() sbSet("backgroundColor", nil) end, true)
            satellite(self, sbBgRow, sbBgPicker)

            local sbBorderRow = bonus:Add(self:CreateCheckbox(content, L["Border"],
                function() local st = sbState(); return not (st and st.showBorder == false) end,
                function(v) sbSet("showBorder", v); syncHUD() end,
                L["Draws a border around the HUD."]))

            local sbBorderPicker = self:CreateColorPicker(content, L["Border Color"],
                function() local st = sbState(); return st and st.borderColor end,
                function(v) sbSet("borderColor", v) end,
                L["Border color and opacity for the HUD."], true, nil, true)
            satellite(self, sbBorderRow, sbBorderPicker)

            local sbScale = self:CreateSlider(content, L["HUD Scale"], 0.5, 2.0, 0.05,
                function() local st = sbState(); return (st and st.scale) or 1.0 end,
                function(v) ns:GetModule("ScenarioBonusHUD"):SetScale(v) end,
                L["Sizes the bonus objectives HUD."])
            bonus:Add(sbScale)

            -- Each picker dims on its own box, and nothing dims on the HUD's own switch. Test
            -- draws the HUD with that switch off, which is what the button is for, so the
            -- colors and the scale are reachable settings there rather than inert ones.
            syncHUD = function()
                local st = sbState() or {}
                self:SetDependent(sbBgPicker,     st.showBackground ~= false)
                self:SetDependent(sbBorderPicker, st.showBorder ~= false)
            end
            syncHUD()
            content._syncHUD = syncHUD
        end

        -- The whole feature lives here: its two toggles came off the Tracker tab so the
        -- switch that turns the bar on is not two tabs away from the controls that style it.
        local zone = stack(self:CreateGroup(content, L["Zone Progress Bar"]))

        zone:Add(self:CreateCheckbox(content, L["Show zone progress bar"],
            function() return DB().showZoneProgressBar end,
            function(v) ns:GetModule("ZoneProgressBar"):SetEnabled(v); syncDependents(); refreshPreview() end,
            ns.IsForever() and L["Approximate questline progress. On WoW Forever this needs Everything Quests."]
                or L["Approximate questline progress."]))

        w.zbFloat = self:CreateCheckbox(content, L["Float as a movable bar"],
            function() return (DB().zoneProgressLocation or "floating") == "floating" end,
            function(v)
                ns:GetModule("ZoneProgressBar"):SetLocation(v and "floating" or "tracker")
                syncDependents()
                refreshPreview()
            end,
            L["Drag to move, right-click to lock or reset. Unticked, the bar becomes an ordinary tracker section instead and only Bar Texture and Bar Color still apply to it."])
        zone:Add(w.zbFloat)

        w.zbBgCheck = self:CreateCheckbox(content, L["Background"],
            function() local st = zbState(); return not (st and st.showBackground == false) end,
            function(v) zbSet("showBackground", v); syncDependents() end,
            L["Fills the floating bar behind its text."])
        local zbBgRow = zone:Add(w.zbBgCheck, DEPENDENT)

        -- Left unset by default so the backdrop keeps its locked/unlocked alpha fade. Once
        -- a color is picked that alpha is the user's, and the fade stops.
        w.zbBgPicker = self:CreateColorPicker(content, L["Background Color"],
            function() local st = zbState(); return st and st.backgroundColor end,
            function(v) zbSet("backgroundColor", v) end,
            L["Background color and opacity for the floating bar. While this is unset the bar uses a plain black fill that fades slightly once locked."], true,
            function() zbSet("backgroundColor", nil) end, true)
        satellite(self, zbBgRow, w.zbBgPicker)

        w.zbBorderCheck = self:CreateCheckbox(content, L["Border"],
            function() local st = zbState(); return not (st and st.showBorder == false) end,
            function(v) zbSet("showBorder", v); syncDependents() end,
            L["Draws a border around the floating bar."])
        local zbBorderRow = zone:Add(w.zbBorderCheck, DEPENDENT)

        w.zbBorderPicker = self:CreateColorPicker(content, L["Border Color"],
            function() local st = zbState(); return st and st.borderColor end,
            function(v) zbSet("borderColor", v) end,
            L["Border color and opacity for the floating bar."], true, nil, true)
        satellite(self, zbBorderRow, w.zbBorderPicker)

        w.zbScaleSlider = self:CreateSlider(content, L["Zone Bar Scale"], 0.5, 2.0, 0.05,
            function() local st = zbState(); return (st and st.scale) or 1.0 end,
            function(v) zbSet("scale", v) end,
            L["Size of the floating bar. The docked section follows the tracker's own scale instead."])
        zone:Add(w.zbScaleSlider, DEPENDENT)

        w.zbFontDD = self:CreateDropdown(content, L["Font"],
            function()
                return mediaOptions(ns:GetModule("Media"):GetFontList(),
                                    { value = "", label = SAME_FONT })
            end,
            function() local st = zbState(); return (st and st.font) or "" end,
            function(v) zbSet("font", v ~= "" and v or nil) end,
            L["Font for the floating bar's zone name, count and percentage. The docked section uses the Text card's fonts."],
            nil, nil, fontPreview)
        zone:Add(w.zbFontDD, DEPENDENT)

        w.zbHeaderPicker = self:CreateColorPicker(content, L["Header Color"],
            function() local st = zbState(); return st and st.headerColor end,
            function(v) zbSet("headerColor", v) end,
            L["Color of the zone name on the floating bar. The docked section uses the section header color."], true, nil, true)
        zone:Add(w.zbHeaderPicker, DEPENDENT)

        w.zbCountPicker = self:CreateColorPicker(content, L["Count Color"],
            function() local st = zbState(); return st and st.countColor end,
            function(v) zbSet("countColor", v) end,
            L["Color of the completed-of-total count on the floating bar."], true, nil, true)
        zone:Add(w.zbCountPicker, DEPENDENT)

        w.zbTexDD = self:CreateDropdown(content, L["Bar Texture"],
            function() return mediaOptions(ns:GetModule("Media"):GetStatusBarList()) end,
            function() local st = zbState(); return (st and st.barTexture) or "Blizzard" end,
            function(v) zbSet("barTexture", v, true) end,
            L["Sets the fill texture of the zone progress bar. Textures added by other media addons (such as SharedMedia, ElvUI, or Details) appear here too."],
            barTextureSwatch)
        zone:Add(w.zbTexDD)

        w.zbBarColorPicker = self:CreateColorPicker(content, L["Bar Color"],
            function() local st = zbState(); return st and st.barColor end,
            function(v) zbSet("barColor", v, true) end,
            L["Fill color and opacity of the bar itself."], true, nil, true)
        zone:Add(w.zbBarColorPicker)

        syncDependents = function()
            local cfg = DB() or {}
            local zb  = zbState() or {}
            local function dim(control, on) self:SetDependent(control, on) end

            dim(w.shadowPicker,       cfg.textShadow)
            dim(w.shadowSizeSlider,   cfg.textShadow)
            local banner = cfg.scenarioBanner ~= false
            dim(w.scShadowCheck,      banner)
            dim(w.scShadowPicker,     banner and cfg.scenarioTextShadow ~= false)
            dim(w.scShadowSizeSlider, banner and cfg.scenarioTextShadow ~= false)
            dim(w.scSizeSlider,       banner)

            -- Hide scroll bar kills this whole block, so these are two conditions deep
            -- rather than one. It heads the group itself and so is never dimmed.
            local bar = not cfg.hideScrollBar
            dim(w.sbCheck,          bar)
            dim(w.hideArrowsCheck,  bar)
            dim(w.thumbSkinCheck,   bar)
            dim(w.sbPicker,         bar and cfg.scrollBarBg ~= false)
            dim(w.sbTexDD,          bar and cfg.scrollBarBg ~= false)
            dim(w.thumbColorPicker, bar and cfg.skinScrollBar)
            dim(w.thumbWidthSlider, bar and cfg.skinScrollBar)
            -- Below 16 the bar is always the flat thumb at its own width with no arrows, so the
            -- three controls it overrides go dim and the thumb color always applies.
            dim(w.barWidthSlider, bar)
            if bar and (cfg.scrollBarWidth or 16) < 16 then
                dim(w.thumbSkinCheck,   false)
                dim(w.thumbWidthSlider, false)
                dim(w.hideArrowsCheck,  false)
                dim(w.thumbColorPicker, true)
            end

            dim(w.bgPicker,          cfg.showBackground or (tonumber(cfg.backgroundHoverAlpha) or 0) > 0)
            dim(w.borderPicker,      cfg.showBorder)
            dim(w.borderThickSlider, cfg.showBorder)

            -- Show zone headers heads the card and so is never dimmed. The look below styles the
            -- Dungeons header too, so it stays lit while either header is on.
            local zh = cfg.zoneHeaders
            local headed = zh or cfg.dungeonHeader

            dim(w.zoneOrder,      zh)
            dim(w.dungeonLast,    cfg.dungeonHeader)
            dim(w.zoneSize,       headed)
            dim(w.zoneFont,       headed)
            dim(w.zoneClass,      headed)
            dim(w.zoneColor,      headed and not cfg.zoneHeaderColorUseClass)
            dim(w.zoneBarCheck,   headed)
            dim(w.zoneBarPicker,  headed and cfg.zoneHeaderBar)
            dim(w.zoneLineCheck,  headed)
            dim(w.zoneLinePicker, headed and cfg.zoneHeaderDivider)
            dim(w.zoneIndent,     headed)

            -- Show section tabs heads its card and so is never dimmed. No card off retail.
            if w.tabRows then
                for _, control in ipairs(w.tabRows) do dim(control, cfg.showTabs == true) end
            end

            -- Bar Style and the soft edges shape the zone header bars too, so either kind lights them.
            local anyBar = cfg.headerBar or (headed and cfg.zoneHeaderBar)
            dim(w.hbPicker,       cfg.headerBar)
            dim(w.hbStyle,        anyBar)
            dim(w.hbHeightSlider, cfg.headerBar)
            dim(w.hbSoftCheck,    anyBar)
            dim(w.hbSoftSlider,   anyBar and cfg.headerBarSoftEdges)

            dim(w.titlePicker,  ns.Util.TitleColorMode(cfg) == "custom")
            -- Inert while nothing has a color to keep instead of green: Gold, or Custom color before one is picked,
            -- with no type color picked.
            local function picked(c)
                c = ns.Util.Color(c)
                return c ~= nil and c.r ~= nil
            end
            dim(w.recolorCheck, ns.Util.EffectiveTitleColor(cfg) ~= nil or ns.Util.TitleColorMode(cfg) == "difficulty"
                or picked(cfg.dailyQuestColor) or picked(cfg.weeklyQuestColor) or picked(cfg.pvpQuestColor))
            dim(w.headerPicker, not cfg.headerColorUseClass)

            local card = (cfg.blockLayout or "classic") == "card"
            dim(w.cardColorPicker,   card)
            dim(w.cardBorderPicker,  card)
            dim(w.cardBorderSlider,  card)
            dim(w.cardPaddingSlider, card)
            dim(w.scenarioCardCheck, card)
            dim(w.tintCheck,         card)
            local tint = card and cfg.cardTintByType
            dim(w.campaignTint,  tint)
            dim(w.legendaryTint, tint)
            dim(w.dungeonTint,   tint)
            dim(w.raidTint,      tint)

            -- Docked, the bar is drawn by the tracker, so only the two shared controls
            -- still reach it - everything else styles the floating frame alone.
            local on    = cfg.showZoneProgressBar
            local float = on and (cfg.zoneProgressLocation or "floating") == "floating"
            dim(w.zbFloat,          on)
            dim(w.zbTexDD,          on)
            dim(w.zbBarColorPicker, on)
            dim(w.zbBgCheck,      float)
            dim(w.zbBorderCheck,  float)
            dim(w.zbScaleSlider,  float)
            dim(w.zbFontDD,       float)
            dim(w.zbHeaderPicker, float)
            dim(w.zbCountPicker,  float)
            dim(w.zbBgPicker,     float and zb.showBackground ~= false)
            dim(w.zbBorderPicker, float and zb.showBorder ~= false)

            -- showProgressBars heads this group and so is never dimmed. The two half-switches
            -- are inert while it is off, and the STYLING is inert unless at least one half is
            -- actually drawing a bar - master on with both halves off leaves nothing on screen
            -- for a texture or a height to reach.
            local pb    = pbState() or {}
            local bars  = cfg.showProgressBars ~= false
            local drawn = bars and (cfg.showQuestProgressBars ~= false
                                    or cfg.showScenarioProgressBars ~= false)
            dim(w.pbQuests,          bars)
            dim(w.pbScenario,        bars)
            dim(w.pbBgCheck,         drawn)
            dim(w.pbBorderCheck,     drawn)
            dim(w.pbHeightSlider,    drawn)
            dim(w.pbTexDD,           drawn)
            dim(w.pbBarColorPicker,  drawn)
            dim(w.pbBgPicker,        drawn and pb.showBackground ~= false)
            dim(w.pbBorderPicker,    drawn and pb.showBorder ~= false)
        end
        syncDependents()
        content._syncDependents = syncDependents
    end,

    -- This sweep covers THIS tab's masters only. Options/TabTracker.lua owns a second,
    -- independent pair of its own, so two files hold dependency state and neither one is the
    -- whole picture. Re-running per view costs one pass over ~30 SetAlpha calls.
    refresh = function(_, content)
        if content._syncDependents then content._syncDependents() end
        if content._syncHUD then content._syncHUD() end
        if content._syncFade then content._syncFade() end
    end,
})
