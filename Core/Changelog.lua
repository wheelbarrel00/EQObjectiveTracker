local _, ns = ...

-- The About tab renders this verbatim. Deliberately NOT wrapped in L[...]: the body is
-- long-form English prose no translator is going to be offered, and a translated heading
-- over an English paragraph reads worse than leaving the whole block alone. EQ does the
-- same in its own Core/Changelog.lua.
--
-- GENERATED FILE: produced by docs/_gen_changelog.py from CHANGELOG.md. Do not hand-edit -
-- edit CHANGELOG.md and re-run the generator.
ns.Changelog = {
    {
        version = "2.35.0", date = "2026-12-10",
        sections = {
            { head = "New Features", items = {
                "Full opacity in combat, a new box on the Appearance tab under Full opacity on mouseover, off by default. While you are in combat, a tracker faded by Tracker Opacity fades up to full, and once the fight is over it stays up for Mouseover Hold before it fades back, both following Fade Duration. Hide tracker in combat on the General tab wins, so the box is dimmed while that one is ticked. Suggested by Tjuv.",
                "Pulse Hold, a new slider on the Appearance tab under Pulse the tracker when a quest or objective finishes. It sets how many seconds, from 1 to 30, a tracker faded by Tracker Opacity stays at full opacity after a pulse, counted from the start of the pulse, so you have time to see what changed. It starts at 4, about as long as the tracker stayed up before. Suggested by Tjuv.",
            } },
            { head = "Known Issues", items = {
                "On WoW Forever with EllesmereUI's quest tracker turned on, a second quest tracker can flash over this one for a moment when you target or loot a mob. It is not new in this update, and a fix is coming in the next one. Until then, turning off EllesmereUI Quest Tracker in the AddOns list, under EllesmereUI, stops it.",
            } },
        },
    },
    {
        version = "2.34.0", date = "2026-12-07",
        sections = {
            { head = "New Features", items = {
                "The tracker can be minimized to its button bar. A new Show the minimize button on the tracker box, on the Tracker tab's Headers and Buttons card, puts a minus button at the right end of the bar. Clicking it folds away the quests, World Quests, the scenario, delve and Mythic+ panel and everything else but the bar, and the button turns into a plus that brings them back. Right-clicking the bar, a new key binding and /eqot minimize do the same, so the button is not needed for any of it. The tracker stays minimized on that character, through reloads and logouts, until you expand it. While minimized, the plus stays drawn even with Show the buttons only on mouseover on. The floating zone bar and the bonus objectives HUD stay up, as they do when the tracker fades. /eqot status has a new line for it.",
                "Two new boxes on the General tab, Minimize tracker in combat and Minimize tracker in instances, minimize the tracker for you and expand it again when the fight ends or you leave the instance. If you expand it yourself in the meantime, it stays open until the next fight or instance. A hide rule that also applies wins, so Hide tracker in combat still hides the whole tracker. With a quest item button out, a fold made during a fight hides the quests at once, but the box itself only shrinks when the fight ends, since the game does not let addons resize it until then. For the same reason a tracker already minimized when a fight starts with a quest item button out stays minimized until it ends, and says so in chat if you try to expand it. The two boxes and the minimize button are all off by default.",
            } },
            { head = "Improvements", items = {
                "Retail TOC update for the upcoming 12.2.0 patch. The retail .toc now lists 12.1.7 and the upcoming 12.2.0, so EQ Objective Tracker does not show as out of date when that patch arrives.",
            } },
        },
    },
    {
        version = "2.33.0", date = "2026-12-06",
        sections = {
            { head = "New Features", items = {
                "Daily Quest Color, Weekly Quest Color and PvP Quest Color on the Appearance tab's Quest Colors card. Each starts unset, so no title changes until you pick one, and Clear turns it off again. A picked color colors that kind of quest's title in every Quest Title Color mode, PvP first for a PvP daily, and Weekly also covers quests that reset on the game's own schedule. A finished quest still follows Finished Quest Color and Use title color for completed quests. Each has a Class button, as most colors do.",
                "Fade the other quests while one is hovered, a new box on the Appearance tab's Quest Rows card, off by default. While you point at a quest, every other quest and its item button drops to half strength, so the one under the mouse stands out.",
                "Show quest item buttons only on mouseover, a new box on the Tracker tab under Show usable quest item buttons, off by default. The quest item buttons stay hidden until you point at the tracker, then fade in, following Mouseover Hold and Fade Duration. A key bound to the quest item still works while they are hidden.",
                "Zone Label Color on the Appearance tab's Zone Headers card, for the small zone label under quest titles, such as the one a quest in the Dungeons header keeps. It starts unset, so the label stays light blue until you pick one, and it has Clear and Class buttons like most colors. On retail a world quest's faction line under its title takes it too, and still turns gray once that reputation no longer rewards you.",
                "Link Quest in a quest's right-click menu, on every version of the game. With a chat box open it puts the quest's link there, and with none open it opens chat with the link in it.",
                "In a group on retail and WoW Forever, a quest the game will not let you share says \"This quest cannot be shared.\" in its tooltip, which is why Share Quest is missing from its menu.",
            } },
            { head = "Improvements", items = {
                "Shift-clicking a quest into chat, and the new Link Quest, ask the game's current chat calls first, so they keep working on a client that does not load the game's older chat functions.",
                "/eqot status names the two new boxes on its fade line, how far the item buttons are shown and which quest is lit on its item buttons line, and the Zone Label Color on its title color line.",
            } },
        },
    },
    {
        version = "2.32.1", date = "2026-12-05",
        sections = {
            { head = "Bug Fixes", items = {
                "On WoW Forever, Open in Map & Quest Log no longer leaves the world map in the state that is the likeliest cause of a blocked-action error naming EQ Objective Tracker ('Button:SetPassThroughButtons()' in BugSack), seen when a kill finished an objective in combat. The item, and the quest title when Split quest click is on, now open the map on the quest's zone, and you click the quest in the map's list to read it. A second title click no longer closes the map. In a fight, or while the Gamepad UI is on, the map is not opened from the tracker, and a line in chat says so. Retail, Classic Era and TBC Anniversary are unchanged.",
            } },
        },
    },
    {
        version = "2.32.0", date = "2026-12-05",
        sections = {
            { head = "New Features", items = {
                "Objective counts at the right edge. Show objective numbers at the end on the Tracker tab is now a dropdown named Objective Numbers, with Before the text, After the text and At the right edge. At the right edge every objective's count lines up in one column at the right of the quest's text, left of any item button, and the objective's text wraps to its left. Nothing moves on update, since a profile with the old box ticked reads After the text. Retail and WoW Forever only, as the box was. Suggested by Tjuv.",
                "Mouseover Hold and Fade Duration, two new sliders under Tracker Opacity on the Appearance tab. Mouseover Hold sets how many seconds the tracker stays at full opacity after the mouse leaves it, from 0 to 5, and Fade Duration how many seconds a full fade takes, from 0 to 2, where 0 changes at once and a smaller change is quicker. They start at the half second and 0.2 seconds the tracker has always used, and Background on Mouseover follows them too. Suggested by Tjuv.",
                "Pulse the tracker when a quest or objective finishes, a new box on the Appearance tab, off by default. The tracker's edge glows twice when a quest it shows, or one of that quest's objectives, is finished, and a tracker faded by Tracker Opacity comes up to full opacity for a few seconds. Suggested by Tjuv.",
                "Highlight a quest when it makes progress, a new box beside it, off by default. A soft band lights up behind a quest when one of its counts goes up, and fades out over about 10 seconds. Suggested by Tjuv.",
            } },
            { head = "Improvements", items = {
                "/eqot status names the hold and fade times on its fade line, and a new pulse line says whether the two new boxes are on and how many pulses and highlights it has drawn.",
            } },
        },
    },
    {
        version = "2.31.0", date = "2026-12-04",
        sections = {
            { head = "New Features", items = {
                "Hide tracker in instances now has four boxes under it on the General tab: Dungeons, Raids, Delves and scenarios (retail only), and Battlegrounds and arenas. Every box starts ticked, so the tracker still hides in every instance until you untick one, and then it stays up in that kind of instance. The boxes are dimmed while Hide tracker in instances is off.",
                "Hide tracker in pet battles (retail only) and Hide tracker in cities and inns, two new boxes on the General tab, both off by default. The second hides the tracker while you are resting, in a city or an inn, and brings it back when you leave.",
                "Follow the closest quest, a new key binding under the EQ Objective Tracker heading in Key Bindings, and the command /eqot closest. Both follow the nearest quest the tracker shows, world quests included on retail, or the nearest of your tracked quests while the game's tracker is in use or this one is hidden. If no quest has a distance that can be measured, the quest you follow stays as it is. On Classic Era and TBC Anniversary it needs Everything Quests for the distances, as the Distance sort does.",
                "Masque support. With Masque installed, the quest item buttons and the delve and scenario spell buttons take your Masque skin. Each kind gets its own group under EQ Objective Tracker in Masque's own options once the tracker has shown a button of that kind, and either group can be switched off there.",
                "Track achievements as you make progress, a new box on the Tracker tab's On-Screen Tracker card, on retail only, off by default. When you earn a step of an achievement you have not finished, the achievement is added to the tracker. Statistics and guild achievements are left out, and nothing is added once the game's tracking limit is full.",
            } },
        },
    },
    {
        version = "2.30.1", date = "2026-12-03",
        sections = {
            { head = "Improvements", items = {
                "The options and the tracker's filter menu no longer show settings that can never do anything on your version of the game. On WoW Forever that is the World Quests, Bonus Objectives, Campaign quests and Scheduled quests filters, Always show campaign quests, the World Quests settings and World Quests Position, the Campaign, World Quests, Endeavors, Achievements and Profession section boxes, the Campaign, Bonus Objectives, Profession, Endeavors and Achievements rows of Section Order, Simplify tracked achievements, Show the Mythic+ timer, Hide tracker in Mythic+, and the Scenario and Scenario Bonus Objectives cards on the Appearance tab, whose preview no longer shows a sample Campaign section there either. On Classic Era and TBC Anniversary it is Simplify tracked achievements, Keep focused quest after relog, Hide tracker in Mythic+ and the Scenario card on the Appearance tab. Nothing you saved is changed.",
            } },
        },
    },
    {
        version = "2.30.0", date = "2026-12-02",
        sections = {
            { head = "New Features", items = {
                "Finished quests last and Meta quests first, two new boxes under Sort Order on the Tracker tab's On-Screen Tracker card, both off by default. Finished quests last puts the quests ready to turn in below the rest of their section, or of their zone heading with zone headers on, whatever the Sort Order, and they stay last when you reverse it. Meta quests first, on retail, lifts the quests the game's own tracker lists first, such as meta quests, above the rest of their section or zone heading. With both on, a finished quest still goes last. Neither moves anything while the Sort Order is Manual.",
                "Search on YouTube, a new item in the right-click menu of quests, world quests and bonus objectives, right after Search on Wowhead. It opens a link box with a YouTube search for the quest's name, with WoW Forever, Classic or TBC Classic in front of it on those versions of the game, so the videos found are for the game you play.",
                "Show the faction on world quests, a new box on the Tracker tab's Tracker Visibility card, on retail only, off by default. A world quest that raises a reputation shows the faction's name under its title, in gray once that reputation no longer rewards you, such as at the top renown of a faction with no Paragon rewards.",
            } },
            { head = "Improvements", items = {
                "The quest log count on the tracker's button bar now counts the quests the log's limit counts, and on retail the Warband quests and callings, which the limit leaves out, follow it as +N, such as 19/35 +6. It turns red only when the first number reaches the limit. Before, the count was the game's own, and on retail it also took in Warband quests and some hidden ones, so it could read 36/35 on a log that still had room.",
                "The boxes that hand you a link to copy, from Search on Wowhead, Search on YouTube, the Discord button and the About tab's links, now close a moment after you press Ctrl+C (Cmd+C on a Mac). Export's box stays open.",
            } },
            { head = "Bug Fixes", items = {
                "Hovering a world quest on retail shows its faction in the tooltip again. The game no longer answers the calls the tooltip read it through, so the line was missing.",
            } },
        },
    },
    {
        version = "2.29.0", date = "2026-12-01",
        sections = {
            { head = "New Features", items = {
                "Show objective numbers at the end, a new box on the Tracker tab's Quest Row Details card, off by default. It moves each objective's count, such as 0/8, from the start of its line to the end, so the line reads Kobold Vermin slain 0/8 and the counts are easier to read at a glance. It is on retail and WoW Forever only, since Classic Era and TBC Anniversary already write the count at the end. It is dimmed while Show objective progress numbers is off. Requested by Tjuv.",
                "Counts at the left edge, a new box on the Tracker tab's To-Do Mode card, on by default. While Show section names is unticked, the counts on the Quests and Campaign headers now start at the header's left edge, where the name was, instead of leaving an empty space in front of them. If you already had Show section names unticked, your counts move to the left with this update. Untick the new box to keep them beside the collapse sign. Requested by Tjuv.",
                "Tag Color, a new color on the Compact Mode card beside Short quest tags. It colors the letters and marks in a quest's short tag, such as g3 and !!, and the type word kept after the title when its type has no letter, so they stand apart from the level, which keeps the title's color. Until you pick one, the tag looks as it always has, and Clear puts it back that way. Requested by Tyrial.",
            } },
            { head = "Improvements", items = {
                "In Compact Mode, a quest the game resets on its own schedule, such as Trailing Xal'atath, now shows the !! mark in its short tag, as a weekly quest does. Requested by Tyrial.",
            } },
        },
    },
    {
        version = "2.28.1", date = "2026-11-30",
        sections = {
            { head = "Bug Fixes", items = {
                "World quests appearing on the tracker or leaving it during a fight, with World Quests Position set to Top and once a quest item button had shown up, no longer cause a blocked-action error naming EQ Objective Tracker ('Frame:Show()' or 'Frame:Hide()' in BugSack). Once a quest item, delve or scenario spell button has shown up, the World Quests panel now waits for a fight to end before it appears, at the top or the bottom, and one that empties stays as an empty space until then. Reported by AphelionZero78.",
            } },
        },
    },
    {
        version = "2.28.0", date = "2026-11-29",
        sections = {
            { head = "New Features", items = {
                "Keep world quests you have started, a new box on the Tracker tab's Tracker Visibility card, off by default. With it on, the first time a world quest's progress goes up while you are in its area, it is tracked for you, so it stays on the tracker after you leave the area, with its progress showing, until it is done, it expires or you untrack it. A world quest you untrack is not tracked again until you reload or log in, and one that gains progress during a fight is tracked once the fight ends. Requested by RubioTwitch.",
            } },
            { head = "Improvements", items = {
                "The World Quests filter and the World Quests section box on the Tracker tab are now one switch. Before, turning either one off hid world quests and the other could not bring them back. Now both always show the same state, ticking either one brings world quests back, Reset filters to defaults shows the section again, and the filter button on the tracker turns gold while world quests are hidden from either place. Reported by RubioTwitch.",
            } },
        },
    },
    {
        version = "2.27.0", date = "2026-11-29",
        sections = {
            { head = "New Features", items = {
                "Presets give the tracker a finished look in one click. Pick one from the new Presets list on the General tab's Profiles card and press Apply. Forever looks like WoW Forever's own quest tracker, with level prefixes, difficulty colors and (Elite). Modern looks like the retail quest tracker. Class Color puts your class color on headers, titles and counts, with zone headers. Minimum shows the least on screen, the next objective of each quest with short tags. Loaded turns every option on, To-Do Mode included, showing all your quests. Old Default is the look the tracker had before this update. Each one makes a new profile named after it and keeps your position, size, sort, filters, clicks and sounds, while the rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included. Applying one reloads the interface, and a name that is already taken asks before that profile is replaced. Applying Loaded also opens the quests you folded by hand on that character. Requested by Rhinoplasty.",
                "The tracker has a new default look, the Forever preset's, so a new install looks almost exactly like WoW Forever's own quest tracker, in the game's own font.",
            } },
            { head = "Improvements", items = {
                "Quest item buttons now sit at the right end of their quest's row, as in the game's own tracker, so every quest's icon and title line up down the tracker.",
                "Use title color for completed quests now works with Quest Title Color set to By difficulty, so a finished quest keeps its difficulty color, as WoW Forever's own tracker draws it. Untick the box to keep finished quests green.",
                "For addon authors: a new BlizzardTrackerReason call on the public API says why the game's own quest tracker is in use this session, Use Blizzard's quest tracker or the Gamepad UI box, so a companion addon can show which.",
            } },
            { head = "Notes", items = {
                "If you changed how your tracker looks, its look does not change with this update. If you never did, it now has the new default look. Either way, the Old Default preset on the Profiles card brings back the look from before this update, and an export string made before this update imports with the look it had. Everything Quests uses this tracker, so its players see the new look too.",
            } },
        },
    },
    {
        version = "2.26.2", date = "2026-11-28",
        sections = {
            { head = "Bug Fixes", items = {
                "Turning off Show a +/- on each quest now opens every quest you folded, at once and after a reload too. Before, each folded quest kept its + until you clicked it, so the box seemed to do nothing. Your folds are kept, so ticking the box again folds those quests again. With the box off, Shift-clicking a zone or section header collapses it as a plain click does, and the right-click menu offers Minimize Quest only on a finished quest that Auto minimize finished quests would fold. Auto minimize finished quests works as before, with or without the box.",
            } },
        },
    },
    {
        version = "2.26.1", date = "2026-11-28",
        sections = {
            { head = "Bug Fixes", items = {
                "Quest titles colored By difficulty now match the game's own quest log on retail and WoW Forever. The tracker worked each color out from the gap between the quest's level and yours, so on WoW Forever a quest a few levels below you could show yellow where the quest log shows it green, and on retail a few quests showed yellow where the quest log shows them gray. It now asks the game how hard each quest is for you, as Blizzard's quest log does. Classic Era and TBC Anniversary are unchanged. Reported by saltbite.",
            } },
        },
    },
    {
        version = "2.26.0", date = "2026-11-27",
        sections = {
            { head = "New Features", items = {
                "Controller players on WoW Forever can now use the game's own quest tracker whenever Blizzard's Gamepad UI is on, and EQ Objective Tracker the rest of the time. Tick the new Use Blizzard's tracker while the Gamepad UI is on box on the General tab, or answer Yes when the tracker asks the first time it sees the Gamepad UI on. The game's own tracker works with a controller, so its Quest Tracker shortcut (LB+RB and D-pad Up), D-pad navigation and quest items all work, and Everything Quests' arrow keeps following the quest you follow. If the question is closed some other way it asks again at your next login, at most three times in all, until you click Yes or No. With the box ticked, turning the Gamepad UI on or off while you play asks to reload, since the tracker is picked when you log in. The box shows only on game versions that have the Gamepad UI. This was built from Blizzard's own code and has not been tested with a controller yet, so please tell us on CurseForge, GitHub or Discord if anything goes wrong.",
                "A macro with /click EQOTQuestItem uses the item of the quest you follow, in combat too, on every game version. On WoW Forever, put it on a button of the Gamepad UI's action bars with Blizzard's own action bar editor to use quest items from your controller. If you follow another quest during a fight, the macro keeps the old item until the fight ends.",
                "/eqot next and /eqot prev follow the next or previous quest in the order the tracker shows them, going round to the start after the last one, and skip quests in collapsed sections. While Blizzard's tracker is in use, or this one is hidden, they go through your tracked quests instead. Everything Quests' arrow moves with them on WoW Forever, Classic Era and TBC Anniversary.",
                "New key bindings in Key Bindings, under the EQ Objective Tracker heading: Follow next quest, Follow previous quest, Use the followed quest's item, and Show or hide the tracker. While the Gamepad UI is on, addon key bindings may not reach controller buttons, so use the macros above there.",
            } },
        },
    },
    {
        version = "2.25.0", date = "2026-11-27",
        sections = {
            { head = "New Features", items = {
                "Compact Mode makes the tracker take less room. Turn it on with the new Compact Mode card on the Tracker tab, right under To-Do Mode, and pick which of its three parts you want. Short quest tags puts a quest's level and type in one short tag in front of its title, such as [60g3!] for a level 60 group quest for three that resets daily, in place of the words after the title. The letters are g for group, d dungeon, hc heroic, r raid, r10 and r25 for the raid's size, de delve, s scenario and pvp, with + for elite, ! for daily and !! for weekly. The type shows even with Show quest type tags off, and the level only while Show quest level prefix is on. Short finished line shows Ready for turn-in under a finished quest in place of where to hand it in or its objectives, even with Show hand-in text on finished quests off, and a minimized finished quest shows that line too instead of (Complete) in its title. One line per text keeps long titles and objectives on one line, ending in \"...\", and hovering a row shows its whole title. Compact Mode is off by default, and nothing changes until you turn it on. Requested by Tyrial.",
            } },
            { head = "Bug Fixes", items = {
                "The boxes that hand you a link to copy, from Search on Wowhead, the Discord button, the About tab's links and Export, now hold the keyboard as they open, so Ctrl+C copies the link straight away. Before, the link looked selected but nothing was copied until you clicked in the box. The boxes you type or paste into, New Profile, Import's paste box and the imported profile's name, take your keys straight away too, where before they went to your key bindings. Reported by AnotherDamnDave.",
            } },
            { head = "Improvements", items = {
                "The About tab opens faster, since its text is no longer measured again for every line it adds.",
                "For addon authors: on retail the tracker now announces the quest you follow to addons listening through its focus calls, as it already did on WoW Forever, so companion addons such as Everything Quests can follow it. A world quest or bonus objective is announced under the world quests provider, a move from one provider to the other first tells the old one its quest lost focus, and clicking the world quest you already follow announces it again.",
            } },
        },
    },
    {
        version = "2.24.0", date = "2026-11-24",
        sections = {
            { head = "New Features", items = {
                "Profiles can now move to another account, another game version or a friend. The General tab's Profiles card has two new buttons. Export shows the profile you are on as one string, already selected, so you can copy it with Ctrl+C. Import takes a string made with Export, asks what to call the new profile (the name it had when it was exported is filled in for you), then creates it, switches to it and reloads the interface. A name that is already taken asks before that profile is overwritten. The string carries every setting in the profile, the tracker's position and size included, but only the ones you changed, so anything you left alone keeps the default of the game version you import it on. It leaves behind each character's pins, folded quests, hidden zones and collapsed sections, the Manual sort order, the options window's size and spot, the After an update choice, and which quest trackers run (Use Blizzard's quest tracker and Hide Questie's quest tracker). Everything Quests' own settings are not part of it. A string another addon made, or one cut short when it was copied, is refused with a message saying why, and nothing changes. Settings this version does not know yet are skipped. If the tracker lands somewhere odd on a different screen, Reset position and size on the General tab puts it back. Requested by AphelionZero78.",
            } },
        },
    },
    {
        version = "2.23.0", date = "2026-11-23",
        sections = {
            { head = "New Features", items = {
                "The tracker's filter button has new rows, and the Tracker tab's Filters card the same new boxes. Select all and Deselect all tick or untick every quest type at once, and the list stays open where it is. A new Instance quests and Quests outside instances pair shows or hides dungeon, raid and delve quests whatever their type, so unticking Quests outside instances leaves only your instance quests on the tracker. A new Unfinished quests and Finished quests pair shows only the quests you are still working on, or only the ones ready to turn in. A quest shows while its type box and both of its new boxes are ticked, a pinned quest always shows, and Reset filters to defaults ticks them all again. While To-Do Mode is on its counts decide what is finished, so the Unfinished and Finished pair is left out of the list and dimmed on the card, and the counts leave out what the instance pair hides. The filters line of /eqot status names the new boxes and counts what each pair hid. Requested by Tyrial.",
                "Show quest type tags now works on retail too, adding the game's own word for a quest's type after its title, such as (Dungeon), (Delve), (Raid), (Heroic), (Scenario), (PvP), or (Group 3) for a group quest with its suggested size. On retail it is off by default, so nothing changes until you tick it on the Tracker tab's Quest Row Details card. On every client the box now also adds Daily or Weekly in the game's own words, so a daily dungeon quest reads (Dungeon, Daily). On WoW Forever, Classic Era and TBC Anniversary the box stays on as before, so a daily quest there now shows (Daily) too. Requested by Tyrial.",
                "Addons that add lines to quest tooltips can now add them to the tracker's quest tooltips too, at the bottom, on retail and WoW Forever. It is on by default, and a new Let other addons add to quest tooltips box, at the end of the Quest Row Details card, turns it off if another addon's lines cause trouble. Some addons only add lines to tooltips they know by name, and those need an update on their side. /eqot status has a new tooltip hooks line. Requested by Tyrial.",
            } },
            { head = "Bug Fixes", items = {
                "World quests that are the only thing on the tracker, or on a section tab of their own, now use the tracker's whole height instead of stopping at the Maximum Height share or the custom World Quests height. Both sliders' tooltips now say so. Reported by Tyrial.",
                "A list that fits the tracker is no longer left scrolled part way down, with its first quest cut off at the top and a scroll bar showing. After the tracker changed size the game kept reporting the list as able to scroll, so the tracker now works out how far each list can scroll from its own heights, sends a list that fits back to its top, and asks the game to measure again a moment later. The mouse wheel no longer moves a list that fits. The scroll line of /eqot status now shows each list's scroll position and the game's own scroll range, and the Appearance tab's preview of the tracker scrolls by its own heights too. Reported by Tyrial.",
                "A pinned quest's star now shows as the game's yellow raid marker star. With most fonts, the tracker's default font included, it showed as a small box.",
            } },
        },
    },
    {
        version = "2.22.0", date = "2026-11-22",
        sections = {
            { head = "New Features", items = {
                "A new Tracker Growth choice, on the Appearance tab's Tracker card right under Tracker Scale, lets the tracker's box fit its quests. Fixed size, the default, keeps the box at the size you set with the corner grip, as it has always been. Grow downward fits the box to its quests and grows it down from its top edge as quests are added, and Grow upward does the same from its bottom edge, which stays put, so a tracker at the bottom of the screen keeps its bottom where you put it. The box never grows past the size you set with the corner grip or past the edge of the screen, and Background and Border hug the quests. On Grow upward the corner grip moves to the top right corner, and the box waits until the mouse leaves the tracker before it changes size, so a header you click stays under the cursor. While the tracker is unlocked and the options window is open, or from the moment you unlock it until you lock it again, the box shows its full size and its corner grip, so you can set the room you are giving it. Outside those times the grip is hidden on a fitted box, and on an unlocked tracker the tooltip of the bar you drag it by says to open the options to resize it. The new growth line of /eqot status shows the choice, the box's height and the room it may take.",
            } },
            { head = "Notes", items = {
                "This was a big feature to add to the tracker, so there may be issues with something I missed. If you run into any, please let me know on CurseForge or on Discord.",
            } },
        },
    },
    {
        version = "2.21.0", date = "2026-11-21",
        sections = {
            { head = "New Features", items = {
                "A new Show XP after quest titles box, on the Tracker tab's Quest Row Details card, adds the XP each quest gives after its title in gray, such as (450 XP). Nothing shows for a quest that gives no XP, as every quest does at the level cap. On Classic Era and TBC Anniversary a quest's XP shows once the tracker has read it, a moment after the quest joins your log. Off by default. Requested by Goreforged.",
                "A new Show distance after quest titles box, right under it, adds how far away each quest is after its title in gray, such as (120 yd), updated as you move. A quest ready to turn in measures to its turn-in point, and a quest with no known place shows nothing. It does not change the order of your quests, which only the Distance sort order does. Like the XP, it shows on the quests in your quest log, not on world quests or bonus objectives. On Classic Era and TBC Anniversary distances need Everything Quests 2.14.0 or later, as the Distance sort order does. Off by default. The distance line of /eqot status says when the box is on. Requested by Goreforged.",
                "You can now hide the quests of any zone you choose. The tracker's filter button lists every zone in your quest log with its number of quests, and a new Hide zones button on the Tracker tab's Filters card opens the same list. Untick a zone to hide its quests, and tick it again to bring them back. A pinned quest always shows, the filter button turns gold while a zone is hidden, and Reset filters to defaults shows every zone again. Hidden zones are kept for each character, and a zone is forgotten once its last quest leaves your log, so a quest you pick up there later shows as normal. The filters line of /eqot status counts the hidden zones. Requested by Vrgasek.",
                "A new Button Size slider, on the Tracker tab's Headers and Buttons card, sets the size of the cogwheel, the sort and filter buttons and any buttons other addons add to the tracker, from 10 to 24. The bar they sit on is sized to fit them, and the quest log count's text grows with larger buttons. 13 is the size they have always been. The button bar line of /eqot status names the size. Requested by Vrgasek.",
                "A new Show the quest text in its tooltip box, at the end of the Quest Row Details card, adds the quest log's own text to a quest's tooltip: the short paragraph saying what to do and who to go back to, right under the title, and the quest's story in gray after the rewards, so you can read a quest without opening the quest log. Off by default. /eqot status has a new quest text line. Requested by Vrgasek.",
            } },
            { head = "Improvements", items = {
                "The options window can now hang partly off the left, right or bottom edge of your screen, so it no longer has to cover the tracker while you set it up. Drag it by its title bar, and part of the title bar always stays on screen so you can drag it back. It opens where you left it, even after a /reload, on every character on your account, and Reset all settings puts it back in the middle.",
            } },
        },
    },
    {
        version = "2.20.0", date = "2026-11-21",
        sections = {
            { head = "New Features", items = {
                "A quest that is ready to turn in now shows one line in place of its finished objectives, saying where to hand it in, as Blizzard's own tracker does. On retail and WoW Forever it is the game's own line, such as \"Speak with Magatha in Thunder Bluff.\", and a quest the game gives no such line shows \"Ready for turn-in\". Classic Era and TBC Anniversary have no such line, so a finished quest there shows \"Ready for turn-in\". A failed quest now shows \"Failed\" in red in place of its objectives. It is on by default, and the new Show hand-in text on finished quests box, on the Tracker tab's On-Screen Tracker card, turns it off. Simplify Mode and Hide finished objectives keep the line, Auto minimize finished quests still folds a finished quest down to its title, and a quest you hand in by clicking it keeps its click to complete line as before.",
                "Two new sounds on the Tracker tab's Sounds card, both off by default: Play a sound when an objective is finished, and Play a sound when you make progress on an objective, each with its own sound picker. They work for every quest the tracker can show, world quests and bonus objectives included, and a progress bar filling counts as progress. Only one sound plays at a time, the biggest one you have turned on, so the kill that finishes a quest plays only the quest's sound while Quest Sound is on. A new quiet Tick sound joins the sound lists as the progress sound's starting pick, and /eqot status has a new line counting what the two sounds heard and played.",
                "A new Sound Channel choice at the top of the Sounds card picks which of the game's volume sliders every EQ Objective Tracker sound follows: Master Volume, which they have always used, Effects, Music, Ambience or Dialog. Picking one plays your quest sound on it. Every sound list now also offers the sounds other addons share through LibSharedMedia, after EQ Objective Tracker's own.",
                "A new Show the quest log count on the tracker box, on the Tracker tab's Headers and Buttons card, shows how many quests are in your quest log and how many it can hold, such as 14/25, at the left end of the tracker's button bar. It turns red when your log is full and hides with the buttons while Show the buttons only on mouseover is on. On retail and WoW Forever it is the game's own count of your quests. It is off by default, and /eqot status has a new line for it.",
                "A ninth sort order, Progress, puts the quests furthest along first, by how much of each objective is done, with finished quests at the top and failed ones at the bottom. It is in the Sort Order list and on the sort button, and picking it again on the sort button reverses it, as with the other orders. Achievements and the other sections sort by their own progress too.",
            } },
        },
    },
    {
        version = "2.19.0", date = "2026-11-20",
        sections = {
            { head = "New Features", items = {
                "You can now fold a quest down to its title. Right-click a quest and pick Minimize Quest to hide its objectives, and Maximize Quest to bring them back. A folded quest shows a + at the end of its title line, and clicking the + opens it again. Tick Show a +/- on each quest, on the Tracker tab's Quest Row Details card, to put a - on every quest you can fold. Shift-click a zone or section header to fold every quest under it, and Shift-click it again to open them all. A new Auto minimize finished quests box, on the On-Screen Tracker card, folds every finished quest to its title and (Complete): a quest you open stays open, and one you can hand in by clicking it stays open so its line saying so still shows. Both boxes are off by default. Folds are saved for each character and forgotten once a quest is handed in or abandoned, so a daily you folded comes back open.",
            } },
            { head = "Bug Fixes", items = {
                "With Show zone headers on and Zone Order set to Current zone first, the heading for the zone you are standing in now comes first. A quest from a neighboring zone whose map marker sits in your zone also counts as being here, and when that happened the two headings kept quest log order, so on WoW Forever Hillsbrad Foothills could sit above Silverpine Forest while you stood in Silverpine. The Dungeons header still goes to the top while one of its quests is in your zone, unless Keep Dungeons at the bottom is ticked.",
            } },
        },
    },
    {
        version = "2.18.0", date = "2026-11-19",
        sections = {
            { head = "New Features", items = {
                "On Classic Era and TBC Anniversary, the Distance sort order now works with Everything Quests 2.14.0 or later installed. The nearest quest comes first and the list re-sorts as you move, a quest ready to turn in is measured to where you hand it in, and quests on another continent, inside a dungeon or raid, or with no known location go to the bottom. Picking Distance again on the sort button reverses it, as on retail. These versions of the game cannot measure how far away a quest is, so without Everything Quests the order still does nothing there, and its tooltip now says so.",
                "Other addons can now supply quest distances on versions of the game that have none of their own, through new calls on the public API: AddDistanceSource, which registers a function asked how many yards away a quest is, and DistanceChanged, which asks for a re-sort when those answers move (RemoveDistanceSource takes the function back). /eqot status counts them, and its distance line says where the distances come from.",
            } },
        },
    },
    {
        version = "2.17.0", date = "2026-11-19",
        sections = {
            { head = "New Features", items = {
                "Share Quest is now in the right-click menu. While you are in a group, right-click a quest the game lets you share and pick Share Quest to offer it to your party, as the Share button in the quest log does. It works on every version of the game, Classic Era and TBC Anniversary included. It cannot be used during a fight, and says so in chat.",
                "Abandon Quest is now in the right-click menu on Classic Era and TBC Anniversary too, as it already was on retail and WoW Forever. It asks first with the game's own confirmation, which warns you about any quest items you would lose, and it cannot be used during a fight.",
                "On retail and WoW Forever, hovering a quest while you are in a group now also lists your party members' progress on it, under the game's own heading, whenever one of them has the quest, as Blizzard's quest log does. Classic Era and TBC Anniversary do not give addons this information, so nothing changes there.",
                "A new Hide finished objectives box on the Tracker tab, under Simplify Mode, hides the objectives you have already finished and keeps every one still left to do. It is off by default. Simplify Mode, which shows only the first objective left, works as before, and the new box is dimmed while it is on.",
            } },
        },
    },
    {
        version = "2.16.0", date = "2026-11-17",
        sections = {
            { head = "New Features", items = {
                "Elite quests and quest types can now show in the tracker on WoW Forever, Classic Era and TBC Anniversary, the way Blizzard's own tracker shows them on WoW Forever. With Show quest level prefix ticked, on the Tracker tab's Quest Row Details card, an elite quest's level reads [21+], and a new box under it, Show quest type tags, adds the quest's type after its title, such as (Elite), (Dungeon), (Raid) or (PvP), in your game's own words. On TBC Anniversary the game calls elite quests group quests, so there they read (Group). Show quest type tags is on by default, because Blizzard's own quest log shows these, so untick it on the Tracker tab if you would rather not see them. Retail's own tracker shows neither for ordinary quests, so the box is not on the Tracker tab there. Requested by jaerb.",
            } },
        },
    },
    {
        version = "2.15.2", date = "2026-11-14",
        sections = {
            { head = "Bug Fixes", items = {
                "A hidden tracker no longer blocks the mouse. Once a quest item button or a delve or scenario spell button had shown up, hiding the tracker, with /eqot toggle or any of the hide options on the General tab, only made it invisible, and its quest rows, headers, buttons and the bar you drag it by were still there catching clicks and the mouse wheel, so you could not click or target anything behind them. Every part of a hidden tracker now lets the mouse through to whatever is behind it, and takes it back when the tracker shows again. One exception, which the game sets: during a fight an addon cannot change whether the quest item and spell buttons take the mouse, so a tracker hidden mid-fight lets go of them, and of the quest list's mouse wheel, when the fight ends, and one shown mid-fight gets them back then. Reported by ccff00cf0.",
                "Hiding or showing the tracker in the middle of a fight, once a quest item or a delve or scenario spell button had shown up, or a delve or scenario spell button coming or going in a fight, no longer causes a blocked-action error naming EQ Objective Tracker ('Button:EnableMouse()' in BugSack).",
            } },
            { head = "Improvements", items = {
                "/eqot status's visibility line now says how many parts of a hidden tracker let go of the mouse and the mouse wheel.",
            } },
        },
    },
    {
        version = "2.15.1", date = "2026-11-13",
        sections = {
            { head = "Bug Fixes", items = {
                "The Quest Sound could play a minute or more after a quest became ready to turn in. This is the late Quest Sound on WoW Forever that 1.26.0's /eqot status lines were added to track down, though every version of the game could be affected. The tracker waits a fifth of a second before checking the quest log, and now and then a rounding error made that wait read a hair short of done when it ended, so the check waited for a later quest log update, which could be minutes away. The tracker now waits out that last moment instead, so the sound plays when the quest is ready. A change to the event and scenario widgets in the tracker could wait the same way, until something else redrew the tracker.",
            } },
            { head = "Improvements", items = {
                "/eqot status's debounce line now ends with a waited out count: the waits that came up a moment short and were finished rather than dropped, so the fix above can be seen working.",
            } },
        },
    },
    {
        version = "2.15.0", date = "2026-11-10",
        sections = {
            { head = "New Features", items = {
                "What's New. After an update that brings new features, a What's New window opens a few seconds after you log in, listing every update since the last one you read, newest first, with the same notes as the About tab's changelog. From this update on, if you skip a few updates it catches you up on all of them at once. Updates without new features stay quiet and are listed in the next window. It is on by default. The first window starts with a short note and a Go to this setting button that opens the option to change it, and Don't show these again, at the bottom of every window, turns it off. A fresh install opens nothing.",
                "A new Updates card on the General tab sets what happens after an update: Popup window, Chat link (one clickable line in chat instead of the window) or Off, shared by every character on your account. Its Show What's New button, the About tab's What's New button and /eqot whatsnew open the window any time. Reset all settings puts it back to Popup window. If Everything Quests has its own What's New to show when you log in, its window opens too, set slightly apart from this one.",
            } },
            { head = "Improvements", items = {
                "/eqot status now has a what's new line saying how you are told after an update, the last update you read and the last one announced in chat, and how many are still to tell.",
                "Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and Traditional Chinese cover the new window and its settings, mostly in the words Cooldown Master and Everything Quests already use for their own What's New.",
            } },
        },
    },
    {
        version = "2.14.0", date = "2026-11-09",
        sections = {
            { head = "New Features", items = {
                "Show the button bar at the bottom of the tracker, a new box on the Tracker tab's Headers and Buttons card, moves the bar along the top of the tracker, the one you drag it by and where the cogwheel, the sort and filter buttons and other addons' buttons sit, to the bottom edge beside the corner grip. The quests then start right at the top of the tracker, so it can sit flush against the top of the screen, and section tabs, if you use them, move up to the very top. The bar sits at the bottom of the tracker's box, where the corner grip is, so with Background off and a short quest list it can sit some way below the last quest. Off by default. Requested by Azazel.",
                "Show the buttons only on mouseover, on the same card, hides the cogwheel, the sort and filter buttons and other addons' buttons on the tracker until you point at the bar they sit on, at the top or the bottom, and keeps them up for half a second after you move away. Off by default.",
            } },
            { head = "Improvements", items = {
                "The cogwheel, sort button and filter button tooltips on the Tracker tab now say where each sits on the button bar, wherever the bar is.",
                "/eqot status now has a button bar line saying whether the bar sits at the top or the bottom, and whether its buttons are always shown or wait for the mouse.",
                "Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and Traditional Chinese cover both new options and the reworded tooltips.",
            } },
        },
    },
    {
        version = "2.13.0", date = "2026-11-07",
        sections = {
            { head = "New Features", items = {
                "On WoW Forever, the zone progress bar now works when Everything Quests 2.10.0 or later is installed. It shows how many of the zone's quests you have turned in, counted by Everything Quests from its own quest data: the quests its Chain Guide lists for the zone and any other quest that starts there, only those your character can take, with dungeon and raid, repeatable, profession and holiday quests left out, as are the quests of the Ahn'Qiraj war effort, which WoW Forever may never run. Most quests the game will no longer offer you, such as the other half of an either-or pair, leave the total, so in most zones the bar can reach 100%. A cave or building counts toward the zone around it, and each capital city is a zone of its own. Without Everything Quests the bar still shows nothing on WoW Forever, and the option's tooltip there now says so. Turn the bar on with Show zone progress bar on the Appearance tab.",
                "Other addons can now supply the zone progress bar's count, which is asked for before the tracker's own, through new calls on the public API: AddZoneCounter, which registers a function asked for the zone's done and total, and ZoneCountChanged, which asks for a recount when those numbers move (RemoveZoneCounter takes the function back). ZoneBarShown says whether Show zone progress bar is turned on.",
            } },
        },
    },
}
