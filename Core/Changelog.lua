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
        version = "2.42.0", date = "2026-12-25",
        sections = {
            { head = "Bug Fixes", items = {
                "Picking a font whose file your version of the game does not have no longer stops the tracker from drawing. Other addons can put such a font in the list, AR HeiUHK BD on Classic Era for one, and picking it raised an error on every redraw, left the tracker nearly empty after a reload and could keep the Appearance tab from opening, so the font could not be changed back there. A Font like that now draws as the game's own font, and any other text set to one draws in the tracker's Font.",
            } },
            { head = "New Features", items = {
                "Titles, section headers and zone headers can each have a font of their own. Title Font and Header Font are on the Appearance tab's Text card, and Zone Header Font is on the Zone Headers card. Title Font covers the titles of quests, world quests, achievements and the other rows in the list. Header Font covers the section names and their counts, To-Do Mode's included. Zone Header Font covers the zone headers and the Dungeons header. Each starts on Same as tracker font, so nothing changes until you pick one, and the Font at the top of the Text card still covers the objectives and everything else. Font Outline and the text shadow apply to all of them, and applying a preset sets them back.",
                "Zone Order on the Zone Headers card has two new choices. Current zone last puts the zones with a quest on the map you are in at the bottom, with the zone you are standing in last of all, which suits a tracker that sits low on the screen or grows upward. Reverse alphabetical lists every zone from Z to A. Under Current zone last your zone goes below the Dungeons header too, unless Keep Dungeons at the bottom is ticked.",
            } },
        },
    },
    {
        version = "2.41.0", date = "2026-12-24",
        sections = {
            { head = "New Features", items = {
                "On Classic Era and TBC Anniversary, Show only quests in current zone now knows where a quest is really done. Until now it could only go by the zone your quest log lists a quest under, so a quest from Westfall disappeared in Stormwind even when Stormwind is where you turn it in. With Everything Quests 2.39.0 or later installed, quests with something left to do in the zone you are in show there, and so do finished quests you turn in there. A quest listed under your zone still shows as before, so the filter only ever shows more. A quest Everything Quests cannot place shows only under its own zone. A quest you can work on in several zones shows in each of them, and a dungeon quest shows in the zone its entrance is in. To-Do Mode's zone counts and the Current zone first zone order follow the same rule. Without Everything Quests nothing changes, and retail and WoW Forever already ask the game.",
            } },
            { head = "Improvements", items = {
                "A quest that is ready to turn in no longer keeps its quest item button, on every version of the game. This matches the game's own tracker on retail and WoW Forever, and the button stays for the few quests where the game says the item is still needed. A quest that finishes during a fight keeps its button until the fight ends, and the button comes back if the quest stops being finished. A /click EQOTQuestItem macro and the quest item key follow the same rule.",
                "For addon authors: new AddZoneSource, RemoveZoneSource and ZonesChanged calls on the public API let an addon that knows where quests are done say whether a quest has something to do on the player's map, on Classic Era and TBC Anniversary.",
            } },
        },
    },
    {
        version = "2.40.0", date = "2026-12-20",
        sections = {
            { head = "New Features", items = {
                "A quest's place in its chain can now follow its title. Tick the new Show chain progress after quest titles box on the Tracker tab's Quest Row Details card, and a quest that is part of a chain shows where it sits, in gray, such as (2/8). With XP or distance after titles on, the step comes first in the same brackets, as in (2/8, 450 XP, 120 yd). On retail the count follows the game's own storyline for that quest, and a campaign counts within its chapter. On WoW Forever, Classic Era and TBC Anniversary the game keeps no chains, so the count comes from Everything Quests' Chain Guide once an Everything Quests update adds it. There, quests you can do side by side share a step, and the total is the chain's longest path. A quest that is not part of a chain shows nothing. The box is off by default, and the Loaded preset ticks it. /eqot status has a new line for it. Requested by Vrgasek.",
            } },
            { head = "Improvements", items = {
                "WoW Forever TOC update for the upcoming 1.60.2 patch. The WoW Forever .toc now lists 1.60.1 and the upcoming 1.60.2, so EQ Objective Tracker does not show as out of date when that patch arrives.",
                "For addon authors: new AddChainSource, RemoveChainSource and ChainChanged calls on the public API let an addon that knows quest chains supply each quest's step and the chain's total where the game has none, as Everything Quests will on WoW Forever, Classic Era and TBC Anniversary.",
            } },
        },
    },
    {
        version = "2.39.0", date = "2026-12-17",
        sections = {
            { head = "New Features", items = {
                "On WoW Forever, a quest's details open again from the tracker, now in a Quest Details window of the tracker's own beside it. A quest title with Split quest click on, Open in Map & Quest Log, a click shortcut set to it, and Pop Out Quest Details all open it. It shows the quest's objectives text and objectives, its description and its rewards, and pointing at an item reward shows the item. Its buttons show the quest on the map, share it while you are in a group, track or untrack it, and close the window, and a second click on the title closes it too. Show on Map follows the quest and opens the map on its zone. The window opens in a fight as well, but Show on Map does not open the map during a fight or while the Gamepad UI is on, and chat says so. Since 2.32.1 the title and Open in Map & Quest Log opened only the map, as did its click shortcut once 2.36.0 added it, because opening the game's own quest details from an addon on Forever was the likeliest cause of blocked-action errors from the map. With Kerzo's Classic Quest Log installed the quest still goes to Classic Quest Log first, Pop Out included, and the window opens instead during a fight, while the Gamepad UI is on, or when Classic Quest Log is set to Blizzard Default or a world map choice. To keep the map alone, untick the new Open quest details in the tracker's window box on the Tracker tab's Clicking and Focus card, which also gives Pop Out the game's own window again. Retail, Classic Era and TBC Anniversary open quests as before. Requested by Vrgasek. Suggested by Tjuv.",
                "With Spoken installed on WoW Forever, Classic Era or TBC Anniversary, a quest Spoken has a voice-over for gets a small Play button at the right end of its title, and in the Quest Details window on Forever. Click it to hear the quest, and click it again to stop it, or to cancel it while it waits behind another line. It follows Spoken's own Show Play Button settings, the one for quest trackers on the titles and the one for the quest log in the window, so turning one off there hides that button here too. Suggested by Tjuv.",
            } },
        },
    },
    {
        version = "2.38.0", date = "2026-12-17",
        sections = {
            { head = "New Features", items = {
                "On WoW Forever, your controller can now move into this tracker while the Gamepad UI is on. Press LB+RB and D-pad Up, the Gamepad UI's Quest Tracker shortcut, and the cursor lands on the quest you follow, or the first quest if you follow none. Up and down on the D-pad walk your quests in the order the tracker shows them, right moves to a quest's item button and left moves back, and the list scrolls to keep the cursor in view while each quest shows its tooltip. A follows the quest, A on an item button uses the item, and B leaves the tracker. A faded tracker comes up to full while the cursor is in it, item buttons shown only on mouseover included. Quests in a collapsed section or zone are skipped, and the right-click menu and its actions, such as Open in Map, stay with the mouse, or with the game's own tracker through Use Blizzard's tracker while the Gamepad UI is on. The cursor leaves the tracker when a fight starts and cannot come in during one. /eqot pad and a new key binding, Move the gamepad cursor into the tracker, do the same as the shortcut. This was built from Blizzard's own code and has not been tested with a controller, so please tell us on CurseForge, GitHub or Discord how it works for you.",
            } },
        },
    },
    {
        version = "2.37.0", date = "2026-12-15",
        sections = {
            { head = "New Features", items = {
                "See one zone at a time, or a few together, from the filter button on the tracker. Its list now holds All zones and then every zone in your quest log, and clicking a zone shows only that zone's quests, whether you track them or not and wherever you are, so one click shows everything you have for a dungeon or a zone. Shift-click more zones to see them together, and Shift-click a picked zone to take it off again. The quest type boxes and the instance and finished pairs still apply, a pinned quest still shows, world quests and bonus objectives keep following their own boxes, and To-Do Mode's counts follow the picks. Each character keeps its picks until you click All zones or Reset filters to defaults, a zone drops out of them once its last quest leaves your log, and the funnel turns gold while a zone is picked. Hiding zones moves to the Hide zones button on the Tracker tab's Filters card, which works as before. Requested by Vrgasek.",
            } },
        },
    },
    {
        version = "2.36.1", date = "2026-12-14",
        sections = {
            { head = "Bug Fixes", items = {
                "On WoW Forever with Kerzo's Classic Quest Log installed, Open in Map & Quest Log opens the quest in Classic Quest Log again, and so does a quest title with Split quest click on, or a click shortcut set to Open in Map & Quest Log. Since 2.32.1 these opened the world map instead, because 2.32.1's change to how the map opens on Forever also stopped Classic Quest Log from hearing the click. The quest is now handed to Classic Quest Log's own call. If its Objective Tracker Click setting is Blizzard Default or one of its world map choices, the world map opens as before. As with the map, this does not work during a fight or while the Gamepad UI is on. Reported by BradXeno.",
            } },
        },
    },
    {
        version = "2.36.0", date = "2026-12-13",
        sections = {
            { head = "New Features", items = {
                "Click shortcuts, six new dropdowns on the Tracker tab's Clicking and Focus card. Each puts one item from a quest's right-click menu on a click of your choice, Shift, Ctrl or Alt with the left or right button, or the middle button. The six are Open in Map & Quest Log, Untrack Quest, Share Quest, Link Quest, Pin or Unpin, and Minimize or Maximize Quest. Untrack Quest starts on Shift + Left Click, which already untracked a quest, and the others start on None, so nothing changes until you pick one. Picking a click another shortcut already uses sets that one to None. A plain left click still follows or focuses the quest, a plain right click still opens the menu, and Shift-click with a chat box open still links the quest. A shortcut works wherever the quest's menu offers its item, so a quest you cannot share right now keeps its ordinary click, world quests and bonus objectives offer fewer of the six, and Minimize or Maximize Quest needs Show a +/- on each quest ticked, as the menu's own Minimize Quest does, except on a finished quest while Auto minimize finished quests is on.",
            } },
        },
    },
    {
        version = "2.35.1", date = "2026-12-13",
        sections = {
            { head = "Bug Fixes", items = {
                "With EllesmereUI's quest tracker styling the game's own tracker, rather than drawing its Custom Quest Tracker window, the game's quest tracker no longer flashes over this one for a moment when you target or loot a mob. EllesmereUI is now asked to keep the game's tracker hidden while this one is in use, as it already was for its own window, and this addon waits for a fight to end before asking. This was the known issue listed in 2.35.0, so if you turned off EllesmereUI Quest Tracker to stop it, you can turn it back on.",
            } },
        },
    },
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
}
