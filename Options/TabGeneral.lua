local _, ns = ...

local Options = ns:GetModule("Options")
local L       = ns.L

local afterUpdate

-- What's New's Go to this setting button lands here. Selecting the tab builds it first, which is what sets afterUpdate.
function Options:ShowWhatsNewSetting()
    self:SelectTab("general")
    self.ui:ScrollIntoView(afterUpdate)
end

Options:RegisterTab({
    id    = "general",
    title = L["General"],
    order = 10,
    -- Both resets are actions rather than settings, so they sit in the footer, together as they
    -- always have. Reset position and size is EQOT-only and approved: EQ has no equivalent
    -- anywhere in its Options.
    footer = function(self, bar)
        local DB = ns:GetModule("DB")

        local resetAll = self:CreateButton(bar, L["Reset all settings"], nil, function()
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            Dialog:Show({
                title    = "EQ Objective Tracker",
                text     = L["Reset every EQ Objective Tracker setting to defaults? The interface will reload."],
                button1  = L["Reset"],
                button2  = L["Cancel"],
                onAccept = function()
                    -- Covers all three AceDB scopes. schemaVersion and lookSplit are deliberately
                    -- left alone - they are migration state, not settings, and clearing them would
                    -- re-run every conversion.
                    DB:ResetAll()
                    -- Resetting the stored geometry does not resize the frame already on
                    -- screen, and the reload rebuilds from config rather than from the
                    -- frame - so put the live one back too rather than leaving the two
                    -- disagreeing across the reload.
                    ns:GetModule("Tracker"):ResetPosition()
                    ReloadUI()
                end,
            })
        end, L["Restores every setting on every tab to its default and reloads the interface. This also resets the Options Window Scale, where the options window sits and After an update, which every character shares, and clears this character's collapsed sections, folded quests, hidden and picked zones and pinned entries. Since 2.27.0 the defaults look like WoW Forever's own quest tracker. The Old Default preset on the Profiles card brings back the look from before 2.27.0."])
        resetAll:SetPoint("RIGHT")

        local resetPos = self:CreateButton(bar, L["Reset position and size"], nil, function()
            ns:GetModule("Tracker"):ResetPosition()
        end, L["Returns the tracker to its default position and size."])
        resetPos:SetPoint("RIGHT", resetAll, "LEFT", -self:Spacing("buttonGap"), 0)
    end,
    build = function(self, content)
        local DB = ns:GetModule("DB")

        local general = self:CreateGroup(content, L["General"])
        general:SetPoint("TOPLEFT")
        general:SetPoint("TOPRIGHT")

        local Gamepad = ns:GetModule("Gamepad")
        local function reload()
            ReloadUI()
            -- Expected to fire only if the client refused the reload. The choice is saved either way.
            C_Timer.After(1, function()
                ns:Print(L["The interface did not reload. Type /reload to finish."])
            end)
        end

        -- Saved on Yes, right before the reload. A tick that changes no tracker, such as one the Gamepad
        -- UI box already runs, saves quietly. Everything Quests offers the same box through Core/API.lua.
        local blizz
        blizz = self:CreateCheckbox(content, L["Use Blizzard's quest tracker"],
            function() return ns:GetModule("API"):GetBlizzardTrackerSetting() end,
            function(v)
                local wanted = v or (DB:General().blizzardTrackerOnGamepad == true and Gamepad ~= nil and Gamepad:LiveOn())
                if wanted == ns:UsesBlizzardTracker() then
                    if not ns:GetModule("API"):SetBlizzardTrackerSetting(v) then blizz:SetChecked(not v) end
                    return
                end
                local Dialog = ns:GetModule("Dialog")
                if not Dialog then blizz:SetChecked(not v); return end
                Dialog:Show({
                    title    = "EQ Objective Tracker",
                    text     = v and L["Switch to Blizzard's quest tracker? The interface will reload."]
                        or L["Switch back to the EQ Objective Tracker window? The interface will reload."],
                    button1  = L["Yes"],
                    button2  = L["Cancel"],
                    onAccept = function()
                        if ns:GetModule("API"):SetBlizzardTrackerSetting(v) then
                            reload()
                        else
                            blizz:SetChecked(not v)
                        end
                    end,
                    onCancel = function() blizz:SetChecked(not v) end,
                })
            end,
            L["Turns off the EQ Objective Tracker window and brings back the game's own quest tracker. EQ Objective Tracker's other features, such as quest sounds, keep working. The interface reloads to switch."])
        general:Add(blizz)

        if Gamepad and Gamepad:Supported() then
            local pad
            pad = self:CreateCheckbox(content, L["Use Blizzard's tracker while the Gamepad UI is on"],
                function() return DB:General().blizzardTrackerOnGamepad == true end,
                function(v)
                    local gen = DB:General()
                    local wanted = gen.useBlizzardTracker == true or (v and Gamepad:LiveOn())
                    -- Only a change of tracker needs the reload, so a box ticked with the Gamepad UI off waits quietly.
                    -- Either way the box answers the one-time question, so it is not asked again.
                    if wanted == ns:UsesBlizzardTracker() then
                        gen.blizzardTrackerOnGamepad = v
                        ns.db.global.gamepadPromptAnswered = v and "yes" or "no"
                        return
                    end
                    local Dialog = ns:GetModule("Dialog")
                    if not Dialog then pad:SetChecked(not v); return end
                    Dialog:Show({
                        title    = "EQ Objective Tracker",
                        text     = wanted and L["Switch to Blizzard's quest tracker? The interface will reload."]
                            or L["Switch back to the EQ Objective Tracker window? The interface will reload."],
                        button1  = L["Yes"],
                        button2  = L["Cancel"],
                        onAccept = function()
                            gen.blizzardTrackerOnGamepad = v
                            ns.db.global.gamepadPromptAnswered = v and "yes" or "no"
                            reload()
                        end,
                        onCancel = function() pad:SetChecked(not v) end,
                    })
                end,
                L["Uses the game's own quest tracker, which works with a controller, whenever the Gamepad UI is on, and this window the rest of the time. The interface reloads to switch. Built from Blizzard's code and not yet tested with a controller, so please report anything that goes wrong."])
            general:Add(pad)
        end

        local lock = self:CreateCheckbox(content, L["Lock tracker"],
            function() return DB:General().lockTracker end,
            function(v)
                DB:General().lockTracker = v
                ns:GetModule("Tracker"):ApplyLockState()
            end,
            L["Disable drag-to-move and resize."])
        general:Add(lock)

        local syncInstanceKinds
        local function hideRule(key, label, tooltip, opts)
            local box = self:CreateCheckbox(content, label,
                function()
                    local v = DB:General()[key]
                    if opts then return v ~= false end
                    return v
                end,
                function(v)
                    DB:General()[key] = v
                    if syncInstanceKinds then syncInstanceKinds() end
                    ns:GetModule("Visibility"):Apply()
                end,
                tooltip)
            general:Add(box, opts)
            return box
        end

        hideRule("hideInCombat", L["Hide tracker in combat"],
            L["Hides the tracker while you are in combat and brings it back when you leave."])
        hideRule("hideInInstances", L["Hide tracker in instances"],
            L["Hides the tracker inside an instance and brings it back when you leave. The boxes below pick which kinds of instance count."])
        local kindTip = L["Untick to keep the tracker up in this kind of instance while Hide tracker in instances is on."]
        local KIND = { dependent = true }
        local kinds = {
            hideRule("hideInstanceDungeons", L["Dungeons"], kindTip, KIND),
            hideRule("hideInstanceRaids", L["Raids"], kindTip, KIND),
        }
        -- Era, TBC and Forever have no delves or scenarios.
        if ns:GetModule("Registry"):Get("scenarios") and not ns.ContentLacks("scenarios") then
            kinds[#kinds + 1] = hideRule("hideInstanceScenarios", L["Delves and scenarios"], kindTip, KIND)
        end
        kinds[#kinds + 1] = hideRule("hideInstancePvP", L["Battlegrounds and arenas"], kindTip, KIND)
        syncInstanceKinds = function()
            for _, box in ipairs(kinds) do self:SetDependent(box, DB:General().hideInInstances == true) end
        end
        syncInstanceKinds()
        hideRule("hideOnMapOpen", L["Hide tracker when world map is open"],
            L["Hides the tracker while the world map is up, so it does not sit over the map."])
        -- Era and TBC keep the Mythic+ calls with no keys behind them, so this also asks for the
        -- scenario provider their TOCs never load, as the timer's box does.
        if ns.Has.MythicPlus and ns:GetModule("Registry"):Get("scenarios") and not ns.ContentLacks("mythicplus") then
            hideRule("hideInMythicPlus", L["Hide tracker in Mythic+"],
                L["Hides the tracker during an active Mythic+ run, then brings it back when the run ends."])
        end
        -- Asks for the scenario provider too, as Hide tracker in Mythic+ does, so Era and TBC never build it.
        if ns.Has.PetBattles and ns:GetModule("Registry"):Get("scenarios") and not ns.ContentLacks("petbattles") then
            hideRule("hideInPetBattles", L["Hide tracker in pet battles"],
                L["Hides the tracker during a pet battle and brings it back when the battle ends."])
        end
        hideRule("hideWhileResting", L["Hide tracker in cities and inns"],
            L["Hides the tracker while you are resting, in a city or an inn, and brings it back when you leave."])
        -- The tooltip has to name what does NOT count, because a player with world quests or a
        -- zone bar on screen and the tracker gone would otherwise read this as a bug.
        hideRule("hideWhenNoQuests", L["Hide tracker when no quests are showing"],
            L["Hides the whole tracker while you have no quest or campaign rows, and brings it back the moment you accept one. Nothing else keeps it on screen by itself, including world quests, achievements, the zone progress bar, and the delve or scenario panel."])
        hideRule("minimizeInCombat", L["Minimize tracker in combat"],
            L["Minimizes the tracker to its button bar while you are in combat and expands it again when you leave. Expanding it yourself during the fight keeps it open. Hide tracker in combat wins over this."])
        hideRule("minimizeInInstances", L["Minimize tracker in instances"],
            L["Minimizes the tracker to its button bar inside any instance and expands it again when you leave. Expanding it yourself inside keeps it open."])

        general:Add(self:CreateCheckbox(content, L["Auto-track accepted quests"],
            function() return DB:General().autoTrackAccepted ~= false end,
            function(v) DB:General().autoTrackAccepted = v end,
            L["Matches Blizzard's default."]))

        if ns.Has.SuperTrack then
            general:Add(self:CreateCheckbox(content, L["Keep focused quest after relog"],
                function() return DB:General().restoreSuperTrackOnLogin ~= false end,
                function(v) DB:General().restoreSuperTrackOnLogin = v end,
                L["Restores the waypoint arrow."]))
        end

        -- Offered only where the other tracker is loaded: a toggle that could never do
        -- anything is worse than no toggle. The condition comes from the module so this row
        -- and the login prompt cannot disagree.
        local Coexist = ns:GetModule("QuestieCoexist")
        if Coexist and Coexist:QuestiePresent() then
            general:Add(self:CreateCheckbox(content, L["Hide Questie's quest tracker"],
                function() return DB:General().hideQuestieTracker end,
                function(v)
                    DB:General().hideQuestieTracker = v
                    local Q = ns:GetModule("QuestieCoexist")
                    if not Q then return end
                    if v then Q:Apply() else Q:Release() end
                end,
                L["Hides Questie's tracker frame while EQ Objective Tracker is running. It only hides the frame, and Questie's own disable path is never called."]))
        end

        local owScale = self:CreateSlider(content, L["Options Window Scale"], 0.7, 1.4, 0.05,
            function() return (DB:Global() and DB:Global().optionsWindowScale) or 1.0 end,
            function(v)
                local g = DB:Global()
                if g and type(v) == "number" and v > 0 then g.optionsWindowScale = v end
            end,
            L["Resizes this EQ Objective Tracker options window only. It does not change the quest tracker or anything shown in the game world. The new size applies when you let go of the slider."])
        general:Add(owScale)
        -- The slider sits inside the window it scales, so applying mid-drag fights the drag
        -- and snaps to the ends.
        if owScale.slider then
            owScale.slider:HookScript("OnMouseUp", function() Options:ApplyWindowScale() end)
        end

        local updates = self:CreateGroup(content, L["Updates"])
        updates:SetPoint("TOPLEFT", general, "BOTTOMLEFT", 0, -self:Spacing("groupGap"))
        updates:SetPoint("TOPRIGHT", general, "BOTTOMRIGHT", 0, -self:Spacing("groupGap"))
        afterUpdate = self:CreateRadioGroup(content, L["After an update"], {
                { value = "popup", label = L["Popup window"] },
                { value = "chat",  label = L["Chat link"] },
                { value = "none",  label = L["Off"] },
            },
            function() return (DB:Global() and DB:Global().whatsNewMode) or "popup" end,
            function(v)
                local g = DB:Global()
                if not g then return end
                g.whatsNewMode = v
                -- The mode the What's New window's own checkbox puts back
                if v ~= "none" then g.whatsNewModeBeforeOff = v end
                local WN = ns:GetModule("WhatsNew")
                if WN then WN:Refresh() end
            end,
            nil, nil, L["After an update"],
            L["How EQ Objective Tracker tells you about a version that brings new features: a Popup window, a quiet clickable Chat link in your chat, or Off. Releases with only fixes stay quiet, and the next feature release shows them too. Reopen the notes any time with /eqot whatsnew."])
        updates:Add(afterUpdate)
        updates:Add(self:CreateButton(content, L["Show What's New"], nil, function()
            local WN = ns:GetModule("WhatsNew")
            if WN then WN:Show() end
        end))

        local profiles = self:CreateGroup(content, L["Profiles"])
        profiles:SetPoint("TOPLEFT", updates, "BOTTOMLEFT", 0, -self:Spacing("groupGap"))
        profiles:SetPoint("TOPRIGHT", updates, "BOTTOMRIGHT", 0, -self:Spacing("groupGap"))
        self:AttachTooltip(profiles.label, L["Profiles"],
            L["Switching profiles reloads the UI. Profiles are shared across characters. Use them to keep different setups such as raid and solo. |cffEBB706New Profile|r prompts for a name and creates it on the spot. |cffEBB706Presets|r make a new profile with a finished look and keep your position, size, sort and filters. The rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included. |cffEBB706Export|r and |cffEBB706Import|r move a profile to another account or game version as a string you copy and paste."])

        local function profileList()
            local names = {}
            if not (DB.db and DB.db.GetProfiles) then return names end
            for _, name in ipairs(DB.db:GetProfiles()) do
                names[#names + 1] = name
            end
            -- AceDB builds that list with pairs(), so its order is arbitrary and can differ
            -- between sessions with nothing having changed.
            table.sort(names)
            local out = {}
            for _, name in ipairs(names) do out[#out + 1] = { value = name, label = name } end
            return out
        end

        local function currentProfile()
            return (DB.db and DB.db.GetCurrentProfile and DB.db:GetCurrentProfile()) or "Default"
        end

        local function profileExists(name)
            if not (DB.db and DB.db.GetProfiles) then return false end
            for _, p in ipairs(DB.db:GetProfiles()) do
                if p == name then return true end
            end
            return false
        end

        -- Every one of these reloads, exactly as EQ does. Migrate:Run only fires from
        -- DB:OnInitialize, so swapping a profile in place would leave it unconverted.
        local function setProfile(name)
            if not (DB.db and DB.db.SetProfile) then return end
            DB.db:SetProfile(name)
            ReloadUI()
        end

        local function createProfileCopiedFromCurrent(name)
            if not DB.db then return end
            local source = DB.db:GetCurrentProfile()
            DB.db:SetProfile(name)
            if source and source ~= name and DB.db.CopyProfile then
                DB.db:CopyProfile(source, true)
            end
            ReloadUI()
        end

        local profDD = self:CreateDropdown(content, L["Active profile"],
            profileList, currentProfile, setProfile,
            L["Switches to another saved settings profile. The interface reloads immediately when you pick one."])
        local profRow = profiles:Add(profDD)

        -- Re-entrant on purpose. The library's dialog clears its own opts before calling onAccept,
        -- so re-showing from inside the handler is safe.
        local promptForName
        promptForName = function(seed)
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            Dialog:Show({
                title       = L["New Profile"],
                text        = L["Profile name:"],
                hasEditBox  = true,
                editBoxText = seed or "",
                maxLetters  = 32,
                button1     = L["Create"],
                button2     = L["Cancel"],
                onAccept = function(text)
                    local name = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    -- Asking again rather than closing on an empty name: the dialog simply
                    -- vanishing with no profile created reads as success.
                    if name == "" then return promptForName(text) end
                    if name ~= currentProfile() and profileExists(name) then
                        Dialog:Show({
                            title    = L["Overwrite profile?"],
                            text     = L["A profile named \"%s\" already exists. Overwrite it with a copy of your current settings?"]:format(name),
                            button1  = L["Overwrite"],
                            button2  = L["Cancel"],
                            onAccept = function() createProfileCopiedFromCurrent(name) end,
                        })
                    else
                        createProfileCopiedFromCurrent(name)
                    end
                end,
            })
        end

        -- A satellite at the end of the profile row, with the field stopping short of it.
        local newProfile = self:CreateButton(content, L["New Profile"], nil,
            function() promptForName() end,
            L["Prompts for a name, then creates a profile holding a copy of your current settings and switches to it. The interface reloads."])
        newProfile:SetPoint("RIGHT", profRow, "RIGHT", -self:Spacing("rowPadding"), 0)
        profDD:SetPoint("RIGHT", newProfile, "LEFT", -self:Spacing("buttonGap"), 0)

        local Presets = ns:GetModule("Presets")
        local presetPick = "forever"
        local function presetList()
            local out = {}
            for _, id in ipairs(Presets.ORDER) do
                out[#out + 1] = { value = id, label = Presets.NAMES[id], tip = Presets.TIPS[id] }
            end
            return out
        end
        local presetDD = self:CreateDropdown(content, L["Presets"], presetList,
            function() return presetPick end,
            function(v) presetPick = v end,
            L["Pick a finished look, then press Apply. Each one makes a new profile named after it."])
        local presetRow = profiles:Add(presetDD)

        local applyPreset = self:CreateButton(content, L["Apply"], nil, function()
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            local id = presetPick
            local name = Presets.NAMES[id]
            Dialog:Show({
                title    = L["Apply preset?"],
                text     = L["Apply the %s preset? This makes a new profile with that name and that look, keeps your position, size, sort and filters, and reloads the interface. The rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included."]:format(name),
                button1  = L["Apply"],
                button2  = L["Cancel"],
                onAccept = function()
                    if profileExists(name) then
                        Dialog:Show({
                            title    = L["Overwrite profile?"],
                            text     = L["A profile with that name already exists. Replace it with this preset?"],
                            button1  = L["Overwrite"],
                            button2  = L["Cancel"],
                            onAccept = function() Presets:Apply(id, name) end,
                        })
                    else
                        Presets:Apply(id, name)
                    end
                end,
            })
        end, L["Makes a new profile with the picked preset's look, keeping your position, size, sort and filters, and switches to it. The rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included. The interface reloads."])
        applyPreset:SetPoint("RIGHT", presetRow, "RIGHT", -self:Spacing("rowPadding"), 0)
        presetDD:SetPoint("RIGHT", applyPreset, "LEFT", -self:Spacing("buttonGap"), 0)

        local REASONS = {
            empty   = L["empty string"],
            invalid = L["not a valid import string"],
            newer   = L["it was made by a newer version of EQ Objective Tracker"],
        }

        -- Each next dialog opens from inside the last one's onAccept, as promptForName does.
        local promptImportName
        promptImportName = function(payload, seed)
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            Dialog:Show({
                title       = L["New Profile"],
                text        = L["Profile name:"],
                hasEditBox  = true,
                editBoxText = seed or "",
                -- Selected, so a name typed over the exported one replaces it
                highlightEditBox = true,
                maxLetters  = 32,
                button1     = L["Create"],
                button2     = L["Cancel"],
                onAccept = function(text)
                    local name = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    if name == "" then return promptImportName(payload, text) end
                    local Transfer = ns:GetModule("Transfer")
                    if profileExists(name) then
                        Dialog:Show({
                            title    = L["Overwrite profile?"],
                            text     = L["A profile with that name already exists. Overwrite it with the imported settings?"],
                            button1  = L["Overwrite"],
                            button2  = L["Cancel"],
                            onAccept = function() Transfer:Apply(payload.profile, name) end,
                        })
                    else
                        Transfer:Apply(payload.profile, name)
                    end
                end,
            })
        end

        local exportButton = self:CreateButton(content, L["Export"], nil, function()
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            local str = ns:GetModule("Transfer"):Export()
            if not str then
                Dialog:Show({ title = L["Export Profile"], text = L["Export failed."] })
                return
            end
            Dialog:Show({
                title            = L["Export Profile"],
                text             = L["Press Ctrl+C to copy this string, then use Import on the other account or game version."],
                hasEditBox       = true,
                readOnly         = true,
                highlightEditBox = true,
                editBoxText      = str,
                button1          = L["Close"],
            })
        end, L["Shows this profile's settings as a string to copy, so you can import them on another account, another game version or for a friend. Your characters' pins, folded quests and hidden zones stay behind, and so does your choice of which quest trackers run."])
        profiles:Add(exportButton)

        local importButton = self:CreateButton(content, L["Import"], nil, function()
            local Dialog = ns:GetModule("Dialog")
            if not Dialog then return end
            Dialog:Show({
                title      = L["Import Profile"],
                text       = L["Paste a string made with Export."],
                hasEditBox = true,
                button1    = L["Import"],
                button2    = L["Cancel"],
                onAccept   = function(text)
                    local payload, reason = ns:GetModule("Transfer"):Decode(text)
                    if not payload then
                        Dialog:Show({
                            title = L["Import Profile"],
                            text  = L["Import failed: %s"]:format(REASONS[reason] or REASONS.invalid),
                        })
                        return
                    end
                    promptImportName(payload, payload.name)
                end,
            })
        end, L["Paste a string made with Export to make a new profile from it. The interface reloads."])
        importButton:SetPoint("LEFT", exportButton, "RIGHT", self:Spacing("buttonGap"), 0)
    end,
})
