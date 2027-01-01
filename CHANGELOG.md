# Changelog

All notable changes to EQ Objective Tracker will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.44.1] - 2027-01-01

### Bug Fixes

- On WoW Forever, the Quest Details window could open with its lines drawn on top of each other the first time you opened it after starting the game, and looked right once you selected the quest again. It now waits for its text to be ready and lays it out properly the first time.

## [2.44.0] - 2026-12-31

### New Features

- With TipTac or TinyTooltip installed, the tracker's tooltips now take that addon's colors, border, background and scale, as the game's own tooltips do. This covers the tooltips of the tracker's buttons too, and there is nothing to turn on. Suggested by user_rvhiag3w839e9f3j.
- A new Tooltip Position dropdown, on the Tracker tab under Show quest tooltips, picks where the tooltip of a quest or any other row in the list opens. Beside the tracker is how it has always been. Same place as other tooltips puts it where the game shows its own, or where TipTac, TinyTooltip, ElvUI or EllesmereUI moves them, at the cursor included. If TinyTooltip or ElvUI is set to hide tooltips during a fight, this one stays hidden then too. The tooltips of the tracker's buttons stay beside the button. Beside the tracker is the default, so nothing moves until you change it. Suggested by user_rvhiag3w839e9f3j.

## [2.43.0] - 2026-12-27

### New Features

- A new Show quest tooltips box, on the Tracker tab under Quest Row Details, turns off the tooltip that opens when you point at a quest or any other row in the tracker's list. The tracker's own buttons keep their tooltips. While the box is unticked, Show the quest text in its tooltip is dimmed, and so is Let other addons add to quest tooltips on retail and WoW Forever, since both add to that tooltip. On by default, so nothing changes until you untick it. Requested by user_rvhiag3w839e9f3j.

## [2.42.0] - 2026-12-25

### Bug Fixes

- Picking a font whose file your version of the game does not have no longer stops the tracker from drawing. Other addons can put such a font in the list, AR HeiUHK BD on Classic Era for one, and picking it raised an error on every redraw, left the tracker nearly empty after a reload and could keep the Appearance tab from opening, so the font could not be changed back there. A Font like that now draws as the game's own font, and any other text set to one draws in the tracker's Font.

### New Features

- Titles, section headers and zone headers can each have a font of their own. Title Font and Header Font are on the Appearance tab's Text card, and Zone Header Font is on the Zone Headers card. Title Font covers the titles of quests, world quests, achievements and the other rows in the list. Header Font covers the section names and their counts, To-Do Mode's included. Zone Header Font covers the zone headers and the Dungeons header. Each starts on Same as tracker font, so nothing changes until you pick one, and the Font at the top of the Text card still covers the objectives and everything else. Font Outline and the text shadow apply to all of them, and applying a preset sets them back.
- Zone Order on the Zone Headers card has two new choices. Current zone last puts the zones with a quest on the map you are in at the bottom, with the zone you are standing in last of all, which suits a tracker that sits low on the screen or grows upward. Reverse alphabetical lists every zone from Z to A. Under Current zone last your zone goes below the Dungeons header too, unless Keep Dungeons at the bottom is ticked.

## [2.41.0] - 2026-12-24

### New Features

- On Classic Era and TBC Anniversary, Show only quests in current zone now knows where a quest is really done. Until now it could only go by the zone your quest log lists a quest under, so a quest from Westfall disappeared in Stormwind even when Stormwind is where you turn it in. With Everything Quests 2.39.0 or later installed, quests with something left to do in the zone you are in show there, and so do finished quests you turn in there. A quest listed under your zone still shows as before, so the filter only ever shows more. A quest Everything Quests cannot place shows only under its own zone. A quest you can work on in several zones shows in each of them, and a dungeon quest shows in the zone its entrance is in. To-Do Mode's zone counts and the Current zone first zone order follow the same rule. Without Everything Quests nothing changes, and retail and WoW Forever already ask the game.

### Improvements

- A quest that is ready to turn in no longer keeps its quest item button, on every version of the game. This matches the game's own tracker on retail and WoW Forever, and the button stays for the few quests where the game says the item is still needed. A quest that finishes during a fight keeps its button until the fight ends, and the button comes back if the quest stops being finished. A `/click EQOTQuestItem` macro and the quest item key follow the same rule.
- For addon authors: new `AddZoneSource`, `RemoveZoneSource` and `ZonesChanged` calls on the public API let an addon that knows where quests are done say whether a quest has something to do on the player's map, on Classic Era and TBC Anniversary.

## [2.40.0] - 2026-12-20

### New Features

- A quest's place in its chain can now follow its title. Tick the new Show chain progress after quest titles box on the Tracker tab's Quest Row Details card, and a quest that is part of a chain shows where it sits, in gray, such as (2/8). With XP or distance after titles on, the step comes first in the same brackets, as in (2/8, 450 XP, 120 yd). On retail the count follows the game's own storyline for that quest, and a campaign counts within its chapter. On WoW Forever, Classic Era and TBC Anniversary the game keeps no chains, so the count comes from Everything Quests' Chain Guide once an Everything Quests update adds it. There, quests you can do side by side share a step, and the total is the chain's longest path. A quest that is not part of a chain shows nothing. The box is off by default, and the Loaded preset ticks it. `/eqot status` has a new line for it. Requested by Vrgasek.

### Improvements

- WoW Forever TOC update for the upcoming 1.60.2 patch. The WoW Forever `.toc` now lists 1.60.1 and the upcoming 1.60.2, so EQ Objective Tracker does not show as out of date when that patch arrives.
- For addon authors: new `AddChainSource`, `RemoveChainSource` and `ChainChanged` calls on the public API let an addon that knows quest chains supply each quest's step and the chain's total where the game has none, as Everything Quests will on WoW Forever, Classic Era and TBC Anniversary.

## [2.39.0] - 2026-12-17

### New Features

- On WoW Forever, a quest's details open again from the tracker, now in a Quest Details window of the tracker's own beside it. A quest title with Split quest click on, Open in Map & Quest Log, a click shortcut set to it, and Pop Out Quest Details all open it. It shows the quest's objectives text and objectives, its description and its rewards, and pointing at an item reward shows the item. Its buttons show the quest on the map, share it while you are in a group, track or untrack it, and close the window, and a second click on the title closes it too. Show on Map follows the quest and opens the map on its zone. The window opens in a fight as well, but Show on Map does not open the map during a fight or while the Gamepad UI is on, and chat says so. Since 2.32.1 the title and Open in Map & Quest Log opened only the map, as did its click shortcut once 2.36.0 added it, because opening the game's own quest details from an addon on Forever was the likeliest cause of blocked-action errors from the map. With Kerzo's Classic Quest Log installed the quest still goes to Classic Quest Log first, Pop Out included, and the window opens instead during a fight, while the Gamepad UI is on, or when Classic Quest Log is set to Blizzard Default or a world map choice. To keep the map alone, untick the new Open quest details in the tracker's window box on the Tracker tab's Clicking and Focus card, which also gives Pop Out the game's own window again. Retail, Classic Era and TBC Anniversary open quests as before. Requested by Vrgasek. Suggested by Tjuv.
- With Spoken installed on WoW Forever, Classic Era or TBC Anniversary, a quest Spoken has a voice-over for gets a small Play button at the right end of its title, and in the Quest Details window on Forever. Click it to hear the quest, and click it again to stop it, or to cancel it while it waits behind another line. It follows Spoken's own Show Play Button settings, the one for quest trackers on the titles and the one for the quest log in the window, so turning one off there hides that button here too. Suggested by Tjuv.

## [2.38.0] - 2026-12-17

### New Features

- On WoW Forever, your controller can now move into this tracker while the Gamepad UI is on. Press LB+RB and D-pad Up, the Gamepad UI's Quest Tracker shortcut, and the cursor lands on the quest you follow, or the first quest if you follow none. Up and down on the D-pad walk your quests in the order the tracker shows them, right moves to a quest's item button and left moves back, and the list scrolls to keep the cursor in view while each quest shows its tooltip. A follows the quest, A on an item button uses the item, and B leaves the tracker. A faded tracker comes up to full while the cursor is in it, item buttons shown only on mouseover included. Quests in a collapsed section or zone are skipped, and the right-click menu and its actions, such as Open in Map, stay with the mouse, or with the game's own tracker through Use Blizzard's tracker while the Gamepad UI is on. The cursor leaves the tracker when a fight starts and cannot come in during one. `/eqot pad` and a new key binding, Move the gamepad cursor into the tracker, do the same as the shortcut. This was built from Blizzard's own code and has not been tested with a controller, so please tell us on CurseForge, GitHub or Discord how it works for you.

## [2.37.0] - 2026-12-15

### New Features

- See one zone at a time, or a few together, from the filter button on the tracker. Its list now holds All zones and then every zone in your quest log, and clicking a zone shows only that zone's quests, whether you track them or not and wherever you are, so one click shows everything you have for a dungeon or a zone. Shift-click more zones to see them together, and Shift-click a picked zone to take it off again. The quest type boxes and the instance and finished pairs still apply, a pinned quest still shows, world quests and bonus objectives keep following their own boxes, and To-Do Mode's counts follow the picks. Each character keeps its picks until you click All zones or Reset filters to defaults, a zone drops out of them once its last quest leaves your log, and the funnel turns gold while a zone is picked. Hiding zones moves to the Hide zones button on the Tracker tab's Filters card, which works as before. Requested by Vrgasek.

## [2.36.1] - 2026-12-14

### Bug Fixes

- On WoW Forever with Kerzo's Classic Quest Log installed, Open in Map & Quest Log opens the quest in Classic Quest Log again, and so does a quest title with Split quest click on, or a click shortcut set to Open in Map & Quest Log. Since 2.32.1 these opened the world map instead, because 2.32.1's change to how the map opens on Forever also stopped Classic Quest Log from hearing the click. The quest is now handed to Classic Quest Log's own call. If its Objective Tracker Click setting is Blizzard Default or one of its world map choices, the world map opens as before. As with the map, this does not work during a fight or while the Gamepad UI is on. Reported by BradXeno.

## [2.36.0] - 2026-12-13

### New Features

- Click shortcuts, six new dropdowns on the Tracker tab's Clicking and Focus card. Each puts one item from a quest's right-click menu on a click of your choice, Shift, Ctrl or Alt with the left or right button, or the middle button. The six are Open in Map & Quest Log, Untrack Quest, Share Quest, Link Quest, Pin or Unpin, and Minimize or Maximize Quest. Untrack Quest starts on Shift + Left Click, which already untracked a quest, and the others start on None, so nothing changes until you pick one. Picking a click another shortcut already uses sets that one to None. A plain left click still follows or focuses the quest, a plain right click still opens the menu, and Shift-click with a chat box open still links the quest. A shortcut works wherever the quest's menu offers its item, so a quest you cannot share right now keeps its ordinary click, world quests and bonus objectives offer fewer of the six, and Minimize or Maximize Quest needs Show a +/- on each quest ticked, as the menu's own Minimize Quest does, except on a finished quest while Auto minimize finished quests is on.

## [2.35.1] - 2026-12-13

### Bug Fixes

- With EllesmereUI's quest tracker styling the game's own tracker, rather than drawing its Custom Quest Tracker window, the game's quest tracker no longer flashes over this one for a moment when you target or loot a mob. EllesmereUI is now asked to keep the game's tracker hidden while this one is in use, as it already was for its own window, and this addon waits for a fight to end before asking. This was the known issue listed in 2.35.0, so if you turned off EllesmereUI Quest Tracker to stop it, you can turn it back on.

## [2.35.0] - 2026-12-10

### New Features

- Full opacity in combat, a new box on the Appearance tab under Full opacity on mouseover, off by default. While you are in combat, a tracker faded by Tracker Opacity fades up to full, and once the fight is over it stays up for Mouseover Hold before it fades back, both following Fade Duration. Hide tracker in combat on the General tab wins, so the box is dimmed while that one is ticked. Suggested by Tjuv.
- Pulse Hold, a new slider on the Appearance tab under Pulse the tracker when a quest or objective finishes. It sets how many seconds, from 1 to 30, a tracker faded by Tracker Opacity stays at full opacity after a pulse, counted from the start of the pulse, so you have time to see what changed. It starts at 4, about as long as the tracker stayed up before. Suggested by Tjuv.

### Known Issues

- On WoW Forever with EllesmereUI's quest tracker turned on, a second quest tracker can flash over this one for a moment when you target or loot a mob. It is not new in this update, and a fix is coming in the next one. Until then, turning off EllesmereUI Quest Tracker in the AddOns list, under EllesmereUI, stops it.

## [2.34.0] - 2026-12-07

### New Features

- The tracker can be minimized to its button bar. A new Show the minimize button on the tracker box, on the Tracker tab's Headers and Buttons card, puts a minus button at the right end of the bar. Clicking it folds away the quests, World Quests, the scenario, delve and Mythic+ panel and everything else but the bar, and the button turns into a plus that brings them back. Right-clicking the bar, a new key binding and `/eqot minimize` do the same, so the button is not needed for any of it. The tracker stays minimized on that character, through reloads and logouts, until you expand it. While minimized, the plus stays drawn even with Show the buttons only on mouseover on. The floating zone bar and the bonus objectives HUD stay up, as they do when the tracker fades. `/eqot status` has a new line for it.
- Two new boxes on the General tab, Minimize tracker in combat and Minimize tracker in instances, minimize the tracker for you and expand it again when the fight ends or you leave the instance. If you expand it yourself in the meantime, it stays open until the next fight or instance. A hide rule that also applies wins, so Hide tracker in combat still hides the whole tracker. With a quest item button out, a fold made during a fight hides the quests at once, but the box itself only shrinks when the fight ends, since the game does not let addons resize it until then. For the same reason a tracker already minimized when a fight starts with a quest item button out stays minimized until it ends, and says so in chat if you try to expand it. The two boxes and the minimize button are all off by default.

### Improvements

- Retail TOC update for the upcoming 12.2.0 patch. The retail `.toc` now lists 12.1.7 and the upcoming 12.2.0, so EQ Objective Tracker does not show as out of date when that patch arrives.

## [2.33.0] - 2026-12-06

### New Features

- Daily Quest Color, Weekly Quest Color and PvP Quest Color on the Appearance tab's Quest Colors card. Each starts unset, so no title changes until you pick one, and Clear turns it off again. A picked color colors that kind of quest's title in every Quest Title Color mode, PvP first for a PvP daily, and Weekly also covers quests that reset on the game's own schedule. A finished quest still follows Finished Quest Color and Use title color for completed quests. Each has a Class button, as most colors do.
- Fade the other quests while one is hovered, a new box on the Appearance tab's Quest Rows card, off by default. While you point at a quest, every other quest and its item button drops to half strength, so the one under the mouse stands out.
- Show quest item buttons only on mouseover, a new box on the Tracker tab under Show usable quest item buttons, off by default. The quest item buttons stay hidden until you point at the tracker, then fade in, following Mouseover Hold and Fade Duration. A key bound to the quest item still works while they are hidden.
- Zone Label Color on the Appearance tab's Zone Headers card, for the small zone label under quest titles, such as the one a quest in the Dungeons header keeps. It starts unset, so the label stays light blue until you pick one, and it has Clear and Class buttons like most colors. On retail a world quest's faction line under its title takes it too, and still turns gray once that reputation no longer rewards you.
- Link Quest in a quest's right-click menu, on every version of the game. With a chat box open it puts the quest's link there, and with none open it opens chat with the link in it.
- In a group on retail and WoW Forever, a quest the game will not let you share says "This quest cannot be shared." in its tooltip, which is why Share Quest is missing from its menu.

### Improvements

- Shift-clicking a quest into chat, and the new Link Quest, ask the game's current chat calls first, so they keep working on a client that does not load the game's older chat functions.
- /eqot status names the two new boxes on its fade line, how far the item buttons are shown and which quest is lit on its item buttons line, and the Zone Label Color on its title color line.

## [2.32.1] - 2026-12-05

### Bug Fixes

- On WoW Forever, Open in Map & Quest Log no longer leaves the world map in the state that is the likeliest cause of a blocked-action error naming EQ Objective Tracker ('Button:SetPassThroughButtons()' in BugSack), seen when a kill finished an objective in combat. The item, and the quest title when Split quest click is on, now open the map on the quest's zone, and you click the quest in the map's list to read it. A second title click no longer closes the map. In a fight, or while the Gamepad UI is on, the map is not opened from the tracker, and a line in chat says so. Retail, Classic Era and TBC Anniversary are unchanged.

## [2.32.0] - 2026-12-05

### New Features

- Objective counts at the right edge. Show objective numbers at the end on the Tracker tab is now a dropdown named Objective Numbers, with Before the text, After the text and At the right edge. At the right edge every objective's count lines up in one column at the right of the quest's text, left of any item button, and the objective's text wraps to its left. Nothing moves on update, since a profile with the old box ticked reads After the text. Retail and WoW Forever only, as the box was. Suggested by Tjuv.
- Mouseover Hold and Fade Duration, two new sliders under Tracker Opacity on the Appearance tab. Mouseover Hold sets how many seconds the tracker stays at full opacity after the mouse leaves it, from 0 to 5, and Fade Duration how many seconds a full fade takes, from 0 to 2, where 0 changes at once and a smaller change is quicker. They start at the half second and 0.2 seconds the tracker has always used, and Background on Mouseover follows them too. Suggested by Tjuv.
- Pulse the tracker when a quest or objective finishes, a new box on the Appearance tab, off by default. The tracker's edge glows twice when a quest it shows, or one of that quest's objectives, is finished, and a tracker faded by Tracker Opacity comes up to full opacity for a few seconds. Suggested by Tjuv.
- Highlight a quest when it makes progress, a new box beside it, off by default. A soft band lights up behind a quest when one of its counts goes up, and fades out over about 10 seconds. Suggested by Tjuv.

### Improvements

- /eqot status names the hold and fade times on its fade line, and a new pulse line says whether the two new boxes are on and how many pulses and highlights it has drawn.

## [2.31.0] - 2026-12-04

### New Features

- Hide tracker in instances now has four boxes under it on the General tab: Dungeons, Raids, Delves and scenarios (retail only), and Battlegrounds and arenas. Every box starts ticked, so the tracker still hides in every instance until you untick one, and then it stays up in that kind of instance. The boxes are dimmed while Hide tracker in instances is off.
- Hide tracker in pet battles (retail only) and Hide tracker in cities and inns, two new boxes on the General tab, both off by default. The second hides the tracker while you are resting, in a city or an inn, and brings it back when you leave.
- Follow the closest quest, a new key binding under the EQ Objective Tracker heading in Key Bindings, and the command /eqot closest. Both follow the nearest quest the tracker shows, world quests included on retail, or the nearest of your tracked quests while the game's tracker is in use or this one is hidden. If no quest has a distance that can be measured, the quest you follow stays as it is. On Classic Era and TBC Anniversary it needs Everything Quests for the distances, as the Distance sort does.
- Masque support. With Masque installed, the quest item buttons and the delve and scenario spell buttons take your Masque skin. Each kind gets its own group under EQ Objective Tracker in Masque's own options once the tracker has shown a button of that kind, and either group can be switched off there.
- Track achievements as you make progress, a new box on the Tracker tab's On-Screen Tracker card, on retail only, off by default. When you earn a step of an achievement you have not finished, the achievement is added to the tracker. Statistics and guild achievements are left out, and nothing is added once the game's tracking limit is full.

## [2.30.1] - 2026-12-03

### Improvements

- The options and the tracker's filter menu no longer show settings that can never do anything on your version of the game. On WoW Forever that is the World Quests, Bonus Objectives, Campaign quests and Scheduled quests filters, Always show campaign quests, the World Quests settings and World Quests Position, the Campaign, World Quests, Endeavors, Achievements and Profession section boxes, the Campaign, Bonus Objectives, Profession, Endeavors and Achievements rows of Section Order, Simplify tracked achievements, Show the Mythic+ timer, Hide tracker in Mythic+, and the Scenario and Scenario Bonus Objectives cards on the Appearance tab, whose preview no longer shows a sample Campaign section there either. On Classic Era and TBC Anniversary it is Simplify tracked achievements, Keep focused quest after relog, Hide tracker in Mythic+ and the Scenario card on the Appearance tab. Nothing you saved is changed.

## [2.30.0] - 2026-12-02

### New Features

- Finished quests last and Meta quests first, two new boxes under Sort Order on the Tracker tab's On-Screen Tracker card, both off by default. Finished quests last puts the quests ready to turn in below the rest of their section, or of their zone heading with zone headers on, whatever the Sort Order, and they stay last when you reverse it. Meta quests first, on retail, lifts the quests the game's own tracker lists first, such as meta quests, above the rest of their section or zone heading. With both on, a finished quest still goes last. Neither moves anything while the Sort Order is Manual.
- Search on YouTube, a new item in the right-click menu of quests, world quests and bonus objectives, right after Search on Wowhead. It opens a link box with a YouTube search for the quest's name, with WoW Forever, Classic or TBC Classic in front of it on those versions of the game, so the videos found are for the game you play.
- Show the faction on world quests, a new box on the Tracker tab's Tracker Visibility card, on retail only, off by default. A world quest that raises a reputation shows the faction's name under its title, in gray once that reputation no longer rewards you, such as at the top renown of a faction with no Paragon rewards.

### Improvements

- The quest log count on the tracker's button bar now counts the quests the log's limit counts, and on retail the Warband quests and callings, which the limit leaves out, follow it as +N, such as 19/35 +6. It turns red only when the first number reaches the limit. Before, the count was the game's own, and on retail it also took in Warband quests and some hidden ones, so it could read 36/35 on a log that still had room.
- The boxes that hand you a link to copy, from Search on Wowhead, Search on YouTube, the Discord button and the About tab's links, now close a moment after you press Ctrl+C (Cmd+C on a Mac). Export's box stays open.

### Bug Fixes

- Hovering a world quest on retail shows its faction in the tooltip again. The game no longer answers the calls the tooltip read it through, so the line was missing.

## [2.29.0] - 2026-12-01

### New Features

- Show objective numbers at the end, a new box on the Tracker tab's Quest Row Details card, off by default. It moves each objective's count, such as 0/8, from the start of its line to the end, so the line reads Kobold Vermin slain 0/8 and the counts are easier to read at a glance. It is on retail and WoW Forever only, since Classic Era and TBC Anniversary already write the count at the end. It is dimmed while Show objective progress numbers is off. Requested by Tjuv.
- Counts at the left edge, a new box on the Tracker tab's To-Do Mode card, on by default. While Show section names is unticked, the counts on the Quests and Campaign headers now start at the header's left edge, where the name was, instead of leaving an empty space in front of them. If you already had Show section names unticked, your counts move to the left with this update. Untick the new box to keep them beside the collapse sign. Requested by Tjuv.
- Tag Color, a new color on the Compact Mode card beside Short quest tags. It colors the letters and marks in a quest's short tag, such as g3 and !!, and the type word kept after the title when its type has no letter, so they stand apart from the level, which keeps the title's color. Until you pick one, the tag looks as it always has, and Clear puts it back that way. Requested by Tyrial.

### Improvements

- In Compact Mode, a quest the game resets on its own schedule, such as Trailing Xal'atath, now shows the !! mark in its short tag, as a weekly quest does. Requested by Tyrial.

## [2.28.1] - 2026-11-30

### Bug Fixes

- World quests appearing on the tracker or leaving it during a fight, with World Quests Position set to Top and once a quest item button had shown up, no longer cause a blocked-action error naming EQ Objective Tracker ('Frame:Show()' or 'Frame:Hide()' in BugSack). Once a quest item, delve or scenario spell button has shown up, the World Quests panel now waits for a fight to end before it appears, at the top or the bottom, and one that empties stays as an empty space until then. Reported by AphelionZero78.

## [2.28.0] - 2026-11-29

### New Features

- Keep world quests you have started, a new box on the Tracker tab's Tracker Visibility card, off by default. With it on, the first time a world quest's progress goes up while you are in its area, it is tracked for you, so it stays on the tracker after you leave the area, with its progress showing, until it is done, it expires or you untrack it. A world quest you untrack is not tracked again until you reload or log in, and one that gains progress during a fight is tracked once the fight ends. Requested by RubioTwitch.

### Improvements

- The World Quests filter and the World Quests section box on the Tracker tab are now one switch. Before, turning either one off hid world quests and the other could not bring them back. Now both always show the same state, ticking either one brings world quests back, Reset filters to defaults shows the section again, and the filter button on the tracker turns gold while world quests are hidden from either place. Reported by RubioTwitch.

## [2.27.0] - 2026-11-29

### New Features

- Presets give the tracker a finished look in one click. Pick one from the new Presets list on the General tab's Profiles card and press Apply. Forever looks like WoW Forever's own quest tracker, with level prefixes, difficulty colors and (Elite). Modern looks like the retail quest tracker. Class Color puts your class color on headers, titles and counts, with zone headers. Minimum shows the least on screen, the next objective of each quest with short tags. Loaded turns every option on, To-Do Mode included, showing all your quests. Old Default is the look the tracker had before this update. Each one makes a new profile named after it and keeps your position, size, sort, filters, clicks and sounds, while the rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included. Applying one reloads the interface, and a name that is already taken asks before that profile is replaced. Applying Loaded also opens the quests you folded by hand on that character. Requested by Rhinoplasty.
- The tracker has a new default look, the Forever preset's, so a new install looks almost exactly like WoW Forever's own quest tracker, in the game's own font.

### Improvements

- Quest item buttons now sit at the right end of their quest's row, as in the game's own tracker, so every quest's icon and title line up down the tracker.
- Use title color for completed quests now works with Quest Title Color set to By difficulty, so a finished quest keeps its difficulty color, as WoW Forever's own tracker draws it. Untick the box to keep finished quests green.
- For addon authors: a new `BlizzardTrackerReason` call on the public API says why the game's own quest tracker is in use this session, Use Blizzard's quest tracker or the Gamepad UI box, so a companion addon can show which.

### Notes

- If you changed how your tracker looks, its look does not change with this update. If you never did, it now has the new default look. Either way, the Old Default preset on the Profiles card brings back the look from before this update, and an export string made before this update imports with the look it had. Everything Quests uses this tracker, so its players see the new look too.

## [2.26.2] - 2026-11-28

### Bug Fixes

- Turning off Show a +/- on each quest now opens every quest you folded, at once and after a reload too. Before, each folded quest kept its + until you clicked it, so the box seemed to do nothing. Your folds are kept, so ticking the box again folds those quests again. With the box off, Shift-clicking a zone or section header collapses it as a plain click does, and the right-click menu offers Minimize Quest only on a finished quest that Auto minimize finished quests would fold. Auto minimize finished quests works as before, with or without the box.

## [2.26.1] - 2026-11-28

### Bug Fixes

- Quest titles colored By difficulty now match the game's own quest log on retail and WoW Forever. The tracker worked each color out from the gap between the quest's level and yours, so on WoW Forever a quest a few levels below you could show yellow where the quest log shows it green, and on retail a few quests showed yellow where the quest log shows them gray. It now asks the game how hard each quest is for you, as Blizzard's quest log does. Classic Era and TBC Anniversary are unchanged. Reported by saltbite.

## [2.26.0] - 2026-11-27

### New Features

- Controller players on WoW Forever can now use the game's own quest tracker whenever Blizzard's Gamepad UI is on, and EQ Objective Tracker the rest of the time. Tick the new Use Blizzard's tracker while the Gamepad UI is on box on the General tab, or answer Yes when the tracker asks the first time it sees the Gamepad UI on. The game's own tracker works with a controller, so its Quest Tracker shortcut (LB+RB and D-pad Up), D-pad navigation and quest items all work, and Everything Quests' arrow keeps following the quest you follow. If the question is closed some other way it asks again at your next login, at most three times in all, until you click Yes or No. With the box ticked, turning the Gamepad UI on or off while you play asks to reload, since the tracker is picked when you log in. The box shows only on game versions that have the Gamepad UI. This was built from Blizzard's own code and has not been tested with a controller yet, so please tell us on CurseForge, GitHub or Discord if anything goes wrong.
- A macro with /click EQOTQuestItem uses the item of the quest you follow, in combat too, on every game version. On WoW Forever, put it on a button of the Gamepad UI's action bars with Blizzard's own action bar editor to use quest items from your controller. If you follow another quest during a fight, the macro keeps the old item until the fight ends.
- /eqot next and /eqot prev follow the next or previous quest in the order the tracker shows them, going round to the start after the last one, and skip quests in collapsed sections. While Blizzard's tracker is in use, or this one is hidden, they go through your tracked quests instead. Everything Quests' arrow moves with them on WoW Forever, Classic Era and TBC Anniversary.
- New key bindings in Key Bindings, under the EQ Objective Tracker heading: Follow next quest, Follow previous quest, Use the followed quest's item, and Show or hide the tracker. While the Gamepad UI is on, addon key bindings may not reach controller buttons, so use the macros above there.

## [2.25.0] - 2026-11-27

### New Features

- Compact Mode makes the tracker take less room. Turn it on with the new Compact Mode card on the Tracker tab, right under To-Do Mode, and pick which of its three parts you want. Short quest tags puts a quest's level and type in one short tag in front of its title, such as [60g3!] for a level 60 group quest for three that resets daily, in place of the words after the title. The letters are g for group, d dungeon, hc heroic, r raid, r10 and r25 for the raid's size, de delve, s scenario and pvp, with + for elite, ! for daily and !! for weekly. The type shows even with Show quest type tags off, and the level only while Show quest level prefix is on. Short finished line shows Ready for turn-in under a finished quest in place of where to hand it in or its objectives, even with Show hand-in text on finished quests off, and a minimized finished quest shows that line too instead of (Complete) in its title. One line per text keeps long titles and objectives on one line, ending in "...", and hovering a row shows its whole title. Compact Mode is off by default, and nothing changes until you turn it on. Requested by Tyrial.

### Bug Fixes

- The boxes that hand you a link to copy, from Search on Wowhead, the Discord button, the About tab's links and Export, now hold the keyboard as they open, so Ctrl+C copies the link straight away. Before, the link looked selected but nothing was copied until you clicked in the box. The boxes you type or paste into, New Profile, Import's paste box and the imported profile's name, take your keys straight away too, where before they went to your key bindings. Reported by AnotherDamnDave.

### Improvements

- The About tab opens faster, since its text is no longer measured again for every line it adds.
- For addon authors: on retail the tracker now announces the quest you follow to addons listening through its focus calls, as it already did on WoW Forever, so companion addons such as Everything Quests can follow it. A world quest or bonus objective is announced under the world quests provider, a move from one provider to the other first tells the old one its quest lost focus, and clicking the world quest you already follow announces it again.

## [2.24.0] - 2026-11-24

### New Features

- Profiles can now move to another account, another game version or a friend. The General tab's Profiles card has two new buttons. Export shows the profile you are on as one string, already selected, so you can copy it with Ctrl+C. Import takes a string made with Export, asks what to call the new profile (the name it had when it was exported is filled in for you), then creates it, switches to it and reloads the interface. A name that is already taken asks before that profile is overwritten. The string carries every setting in the profile, the tracker's position and size included, but only the ones you changed, so anything you left alone keeps the default of the game version you import it on. It leaves behind each character's pins, folded quests, hidden zones and collapsed sections, the Manual sort order, the options window's size and spot, the After an update choice, and which quest trackers run (Use Blizzard's quest tracker and Hide Questie's quest tracker). Everything Quests' own settings are not part of it. A string another addon made, or one cut short when it was copied, is refused with a message saying why, and nothing changes. Settings this version does not know yet are skipped. If the tracker lands somewhere odd on a different screen, Reset position and size on the General tab puts it back. Requested by AphelionZero78.

## [2.23.0] - 2026-11-23

### New Features

- The tracker's filter button has new rows, and the Tracker tab's Filters card the same new boxes. Select all and Deselect all tick or untick every quest type at once, and the list stays open where it is. A new Instance quests and Quests outside instances pair shows or hides dungeon, raid and delve quests whatever their type, so unticking Quests outside instances leaves only your instance quests on the tracker. A new Unfinished quests and Finished quests pair shows only the quests you are still working on, or only the ones ready to turn in. A quest shows while its type box and both of its new boxes are ticked, a pinned quest always shows, and Reset filters to defaults ticks them all again. While To-Do Mode is on its counts decide what is finished, so the Unfinished and Finished pair is left out of the list and dimmed on the card, and the counts leave out what the instance pair hides. The filters line of /eqot status names the new boxes and counts what each pair hid. Requested by Tyrial.
- Show quest type tags now works on retail too, adding the game's own word for a quest's type after its title, such as (Dungeon), (Delve), (Raid), (Heroic), (Scenario), (PvP), or (Group 3) for a group quest with its suggested size. On retail it is off by default, so nothing changes until you tick it on the Tracker tab's Quest Row Details card. On every client the box now also adds Daily or Weekly in the game's own words, so a daily dungeon quest reads (Dungeon, Daily). On WoW Forever, Classic Era and TBC Anniversary the box stays on as before, so a daily quest there now shows (Daily) too. Requested by Tyrial.
- Addons that add lines to quest tooltips can now add them to the tracker's quest tooltips too, at the bottom, on retail and WoW Forever. It is on by default, and a new Let other addons add to quest tooltips box, at the end of the Quest Row Details card, turns it off if another addon's lines cause trouble. Some addons only add lines to tooltips they know by name, and those need an update on their side. /eqot status has a new tooltip hooks line. Requested by Tyrial.

### Bug Fixes

- World quests that are the only thing on the tracker, or on a section tab of their own, now use the tracker's whole height instead of stopping at the Maximum Height share or the custom World Quests height. Both sliders' tooltips now say so. Reported by Tyrial.
- A list that fits the tracker is no longer left scrolled part way down, with its first quest cut off at the top and a scroll bar showing. After the tracker changed size the game kept reporting the list as able to scroll, so the tracker now works out how far each list can scroll from its own heights, sends a list that fits back to its top, and asks the game to measure again a moment later. The mouse wheel no longer moves a list that fits. The scroll line of /eqot status now shows each list's scroll position and the game's own scroll range, and the Appearance tab's preview of the tracker scrolls by its own heights too. Reported by Tyrial.
- A pinned quest's star now shows as the game's yellow raid marker star. With most fonts, the tracker's default font included, it showed as a small box.

## [2.22.0] - 2026-11-22

### New Features

- A new Tracker Growth choice, on the Appearance tab's Tracker card right under Tracker Scale, lets the tracker's box fit its quests. Fixed size, the default, keeps the box at the size you set with the corner grip, as it has always been. Grow downward fits the box to its quests and grows it down from its top edge as quests are added, and Grow upward does the same from its bottom edge, which stays put, so a tracker at the bottom of the screen keeps its bottom where you put it. The box never grows past the size you set with the corner grip or past the edge of the screen, and Background and Border hug the quests. On Grow upward the corner grip moves to the top right corner, and the box waits until the mouse leaves the tracker before it changes size, so a header you click stays under the cursor. While the tracker is unlocked and the options window is open, or from the moment you unlock it until you lock it again, the box shows its full size and its corner grip, so you can set the room you are giving it. Outside those times the grip is hidden on a fitted box, and on an unlocked tracker the tooltip of the bar you drag it by says to open the options to resize it. The new growth line of /eqot status shows the choice, the box's height and the room it may take.

### Notes

- This was a big feature to add to the tracker, so there may be issues with something I missed. If you run into any, please let me know on CurseForge or on Discord.

## [2.21.0] - 2026-11-21

### New Features

- A new Show XP after quest titles box, on the Tracker tab's Quest Row Details card, adds the XP each quest gives after its title in gray, such as (450 XP). Nothing shows for a quest that gives no XP, as every quest does at the level cap. On Classic Era and TBC Anniversary a quest's XP shows once the tracker has read it, a moment after the quest joins your log. Off by default. Requested by Goreforged.
- A new Show distance after quest titles box, right under it, adds how far away each quest is after its title in gray, such as (120 yd), updated as you move. A quest ready to turn in measures to its turn-in point, and a quest with no known place shows nothing. It does not change the order of your quests, which only the Distance sort order does. Like the XP, it shows on the quests in your quest log, not on world quests or bonus objectives. On Classic Era and TBC Anniversary distances need Everything Quests 2.14.0 or later, as the Distance sort order does. Off by default. The distance line of /eqot status says when the box is on. Requested by Goreforged.
- You can now hide the quests of any zone you choose. The tracker's filter button lists every zone in your quest log with its number of quests, and a new Hide zones button on the Tracker tab's Filters card opens the same list. Untick a zone to hide its quests, and tick it again to bring them back. A pinned quest always shows, the filter button turns gold while a zone is hidden, and Reset filters to defaults shows every zone again. Hidden zones are kept for each character, and a zone is forgotten once its last quest leaves your log, so a quest you pick up there later shows as normal. The filters line of /eqot status counts the hidden zones. Requested by Vrgasek.
- A new Button Size slider, on the Tracker tab's Headers and Buttons card, sets the size of the cogwheel, the sort and filter buttons and any buttons other addons add to the tracker, from 10 to 24. The bar they sit on is sized to fit them, and the quest log count's text grows with larger buttons. 13 is the size they have always been. The button bar line of /eqot status names the size. Requested by Vrgasek.
- A new Show the quest text in its tooltip box, at the end of the Quest Row Details card, adds the quest log's own text to a quest's tooltip: the short paragraph saying what to do and who to go back to, right under the title, and the quest's story in gray after the rewards, so you can read a quest without opening the quest log. Off by default. /eqot status has a new quest text line. Requested by Vrgasek.

### Improvements

- The options window can now hang partly off the left, right or bottom edge of your screen, so it no longer has to cover the tracker while you set it up. Drag it by its title bar, and part of the title bar always stays on screen so you can drag it back. It opens where you left it, even after a /reload, on every character on your account, and Reset all settings puts it back in the middle.

## [2.20.0] - 2026-11-21

### New Features

- A quest that is ready to turn in now shows one line in place of its finished objectives, saying where to hand it in, as Blizzard's own tracker does. On retail and WoW Forever it is the game's own line, such as "Speak with Magatha in Thunder Bluff.", and a quest the game gives no such line shows "Ready for turn-in". Classic Era and TBC Anniversary have no such line, so a finished quest there shows "Ready for turn-in". A failed quest now shows "Failed" in red in place of its objectives. It is on by default, and the new Show hand-in text on finished quests box, on the Tracker tab's On-Screen Tracker card, turns it off. Simplify Mode and Hide finished objectives keep the line, Auto minimize finished quests still folds a finished quest down to its title, and a quest you hand in by clicking it keeps its click to complete line as before.
- Two new sounds on the Tracker tab's Sounds card, both off by default: Play a sound when an objective is finished, and Play a sound when you make progress on an objective, each with its own sound picker. They work for every quest the tracker can show, world quests and bonus objectives included, and a progress bar filling counts as progress. Only one sound plays at a time, the biggest one you have turned on, so the kill that finishes a quest plays only the quest's sound while Quest Sound is on. A new quiet Tick sound joins the sound lists as the progress sound's starting pick, and `/eqot status` has a new line counting what the two sounds heard and played.
- A new Sound Channel choice at the top of the Sounds card picks which of the game's volume sliders every EQ Objective Tracker sound follows: Master Volume, which they have always used, Effects, Music, Ambience or Dialog. Picking one plays your quest sound on it. Every sound list now also offers the sounds other addons share through LibSharedMedia, after EQ Objective Tracker's own.
- A new Show the quest log count on the tracker box, on the Tracker tab's Headers and Buttons card, shows how many quests are in your quest log and how many it can hold, such as 14/25, at the left end of the tracker's button bar. It turns red when your log is full and hides with the buttons while Show the buttons only on mouseover is on. On retail and WoW Forever it is the game's own count of your quests. It is off by default, and `/eqot status` has a new line for it.
- A ninth sort order, Progress, puts the quests furthest along first, by how much of each objective is done, with finished quests at the top and failed ones at the bottom. It is in the Sort Order list and on the sort button, and picking it again on the sort button reverses it, as with the other orders. Achievements and the other sections sort by their own progress too.

## [2.19.0] - 2026-11-20

### New Features

- You can now fold a quest down to its title. Right-click a quest and pick Minimize Quest to hide its objectives, and Maximize Quest to bring them back. A folded quest shows a + at the end of its title line, and clicking the + opens it again. Tick Show a +/- on each quest, on the Tracker tab's Quest Row Details card, to put a - on every quest you can fold. Shift-click a zone or section header to fold every quest under it, and Shift-click it again to open them all. A new Auto minimize finished quests box, on the On-Screen Tracker card, folds every finished quest to its title and (Complete): a quest you open stays open, and one you can hand in by clicking it stays open so its line saying so still shows. Both boxes are off by default. Folds are saved for each character and forgotten once a quest is handed in or abandoned, so a daily you folded comes back open.

### Bug Fixes

- With Show zone headers on and Zone Order set to Current zone first, the heading for the zone you are standing in now comes first. A quest from a neighboring zone whose map marker sits in your zone also counts as being here, and when that happened the two headings kept quest log order, so on WoW Forever Hillsbrad Foothills could sit above Silverpine Forest while you stood in Silverpine. The Dungeons header still goes to the top while one of its quests is in your zone, unless Keep Dungeons at the bottom is ticked.

## [2.18.0] - 2026-11-19

### New Features

- On Classic Era and TBC Anniversary, the Distance sort order now works with Everything Quests 2.14.0 or later installed. The nearest quest comes first and the list re-sorts as you move, a quest ready to turn in is measured to where you hand it in, and quests on another continent, inside a dungeon or raid, or with no known location go to the bottom. Picking Distance again on the sort button reverses it, as on retail. These versions of the game cannot measure how far away a quest is, so without Everything Quests the order still does nothing there, and its tooltip now says so.
- Other addons can now supply quest distances on versions of the game that have none of their own, through new calls on the public API: `AddDistanceSource`, which registers a function asked how many yards away a quest is, and `DistanceChanged`, which asks for a re-sort when those answers move (`RemoveDistanceSource` takes the function back). `/eqot status` counts them, and its distance line says where the distances come from.

## [2.17.0] - 2026-11-19

### New Features

- Share Quest is now in the right-click menu. While you are in a group, right-click a quest the game lets you share and pick Share Quest to offer it to your party, as the Share button in the quest log does. It works on every version of the game, Classic Era and TBC Anniversary included. It cannot be used during a fight, and says so in chat.
- Abandon Quest is now in the right-click menu on Classic Era and TBC Anniversary too, as it already was on retail and WoW Forever. It asks first with the game's own confirmation, which warns you about any quest items you would lose, and it cannot be used during a fight.
- On retail and WoW Forever, hovering a quest while you are in a group now also lists your party members' progress on it, under the game's own heading, whenever one of them has the quest, as Blizzard's quest log does. Classic Era and TBC Anniversary do not give addons this information, so nothing changes there.
- A new Hide finished objectives box on the Tracker tab, under Simplify Mode, hides the objectives you have already finished and keeps every one still left to do. It is off by default. Simplify Mode, which shows only the first objective left, works as before, and the new box is dimmed while it is on.

## [2.16.0] - 2026-11-17

### New Features

- Elite quests and quest types can now show in the tracker on WoW Forever, Classic Era and TBC Anniversary, the way Blizzard's own tracker shows them on WoW Forever. With Show quest level prefix ticked, on the Tracker tab's Quest Row Details card, an elite quest's level reads [21+], and a new box under it, Show quest type tags, adds the quest's type after its title, such as (Elite), (Dungeon), (Raid) or (PvP), in your game's own words. On TBC Anniversary the game calls elite quests group quests, so there they read (Group). Show quest type tags is on by default, because Blizzard's own quest log shows these, so untick it on the Tracker tab if you would rather not see them. Retail's own tracker shows neither for ordinary quests, so the box is not on the Tracker tab there. Requested by jaerb.

## [2.15.2] - 2026-11-14

### Bug Fixes

- A hidden tracker no longer blocks the mouse. Once a quest item button or a delve or scenario spell button had shown up, hiding the tracker, with `/eqot toggle` or any of the hide options on the General tab, only made it invisible, and its quest rows, headers, buttons and the bar you drag it by were still there catching clicks and the mouse wheel, so you could not click or target anything behind them. Every part of a hidden tracker now lets the mouse through to whatever is behind it, and takes it back when the tracker shows again. One exception, which the game sets: during a fight an addon cannot change whether the quest item and spell buttons take the mouse, so a tracker hidden mid-fight lets go of them, and of the quest list's mouse wheel, when the fight ends, and one shown mid-fight gets them back then. Reported by ccff00cf0.
- Hiding or showing the tracker in the middle of a fight, once a quest item or a delve or scenario spell button had shown up, or a delve or scenario spell button coming or going in a fight, no longer causes a blocked-action error naming EQ Objective Tracker ('Button:EnableMouse()' in BugSack).

### Improvements

- `/eqot status`'s visibility line now says how many parts of a hidden tracker let go of the mouse and the mouse wheel.

## [2.15.1] - 2026-11-13

### Bug Fixes

- The Quest Sound could play a minute or more after a quest became ready to turn in. This is the late Quest Sound on WoW Forever that 1.26.0's `/eqot status` lines were added to track down, though every version of the game could be affected. The tracker waits a fifth of a second before checking the quest log, and now and then a rounding error made that wait read a hair short of done when it ended, so the check waited for a later quest log update, which could be minutes away. The tracker now waits out that last moment instead, so the sound plays when the quest is ready. A change to the event and scenario widgets in the tracker could wait the same way, until something else redrew the tracker.

### Improvements

- `/eqot status`'s debounce line now ends with a waited out count: the waits that came up a moment short and were finished rather than dropped, so the fix above can be seen working.

## [2.15.0] - 2026-11-10

### New Features

- What's New. After an update that brings new features, a What's New window opens a few seconds after you log in, listing every update since the last one you read, newest first, with the same notes as the About tab's changelog. From this update on, if you skip a few updates it catches you up on all of them at once. Updates without new features stay quiet and are listed in the next window. It is on by default. The first window starts with a short note and a Go to this setting button that opens the option to change it, and Don't show these again, at the bottom of every window, turns it off. A fresh install opens nothing.
- A new Updates card on the General tab sets what happens after an update: Popup window, Chat link (one clickable line in chat instead of the window) or Off, shared by every character on your account. Its Show What's New button, the About tab's What's New button and `/eqot whatsnew` open the window any time. Reset all settings puts it back to Popup window. If Everything Quests has its own What's New to show when you log in, its window opens too, set slightly apart from this one.

### Improvements

- `/eqot status` now has a what's new line saying how you are told after an update, the last update you read and the last one announced in chat, and how many are still to tell.
- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and Traditional Chinese cover the new window and its settings, mostly in the words Cooldown Master and Everything Quests already use for their own What's New.

## [2.14.0] - 2026-11-09

### New Features

- Show the button bar at the bottom of the tracker, a new box on the Tracker tab's Headers and Buttons card, moves the bar along the top of the tracker, the one you drag it by and where the cogwheel, the sort and filter buttons and other addons' buttons sit, to the bottom edge beside the corner grip. The quests then start right at the top of the tracker, so it can sit flush against the top of the screen, and section tabs, if you use them, move up to the very top. The bar sits at the bottom of the tracker's box, where the corner grip is, so with Background off and a short quest list it can sit some way below the last quest. Off by default. Requested by Azazel.
- Show the buttons only on mouseover, on the same card, hides the cogwheel, the sort and filter buttons and other addons' buttons on the tracker until you point at the bar they sit on, at the top or the bottom, and keeps them up for half a second after you move away. Off by default.

### Improvements

- The cogwheel, sort button and filter button tooltips on the Tracker tab now say where each sits on the button bar, wherever the bar is.
- `/eqot status` now has a button bar line saying whether the bar sits at the top or the bottom, and whether its buttons are always shown or wait for the mouse.
- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and Traditional Chinese cover both new options and the reworded tooltips.

## [2.13.0] - 2026-11-07

### New Features

- On WoW Forever, the zone progress bar now works when Everything Quests 2.10.0 or later is installed. It shows how many of the zone's quests you have turned in, counted by Everything Quests from its own quest data: the quests its Chain Guide lists for the zone and any other quest that starts there, only those your character can take, with dungeon and raid, repeatable, profession and holiday quests left out, as are the quests of the Ahn'Qiraj war effort, which WoW Forever may never run. Most quests the game will no longer offer you, such as the other half of an either-or pair, leave the total, so in most zones the bar can reach 100%. A cave or building counts toward the zone around it, and each capital city is a zone of its own. Without Everything Quests the bar still shows nothing on WoW Forever, and the option's tooltip there now says so. Turn the bar on with Show zone progress bar on the Appearance tab.
- Other addons can now supply the zone progress bar's count, which is asked for before the tracker's own, through new calls on the public API: `AddZoneCounter`, which registers a function asked for the zone's done and total, and `ZoneCountChanged`, which asks for a recount when those numbers move (`RemoveZoneCounter` takes the function back). `ZoneBarShown` says whether Show zone progress bar is turned on.

## [2.12.0] - 2026-11-07

### New Features

- On WoW Forever, Shortest Path Forever's journey column now sits right under the tracker's quests rather than over them, or above or beside the tracker when there is no room below. It follows the list as it grows and shrinks. With Background or Border on, or move mode's outline showing, it keeps clear of the whole tracker box. This needs Shortest Path Forever 1.22.35 or later. Reported by AnotherDamnDave.
- On WoW Forever, EllesmereUI's Custom Quest Tracker, a quest tracker window of its own, now hides while this tracker is in use, as EllesmereUI's tracker did before that option existed, so the two no longer sit side by side. If a fight is on, it hides when the fight ends. With Use Blizzard's quest tracker on, EllesmereUI's tracker is left alone.
- Other addons can keep their own frames clear of the quest list through new calls on the public API: `GetListBounds`, which says where the list is drawn, and `AddLayoutListener`, which registers a function called whenever that changes (`RemoveLayoutListener` takes it back).

## [2.11.0] - 2026-11-05

### New Features

- To-Do Mode's card on the Tracker tab has a new Show section names box. Untick it and the Quests header, and the Campaign header on retail, keep their counts and the collapse sign without their names, so the counts sit on their own. Zone headers keep theirs. To make the names smaller instead, the Header Size Offset button beside the box opens the Appearance tab at that slider. The counts follow it, and Count Size Offset sizes them back. The box starts ticked, so nothing changes until you untick it. Requested by Tjuv.

## [2.10.3] - 2026-11-03

### Bug Fixes

- With Simplify tracked achievements on, an achievement with more than twelve criteria and its first twelve done showed a single finished criterion instead of the ones still left to do. Finished criteria that Simplify hides no longer use up the twelve lines an achievement shows, so up to twelve unfinished ones now appear, and Simplify Mode, which did the same, now shows the first unfinished one. Reported by Rubio9.

## [2.10.2] - 2026-11-01

### Bug Fixes

- Classic Era and TBC: with the quest log scrolled, its tracked checks landed on the wrong rows and Shift-clicking a quest could toggle a different one. Checks now stay on their own quests, and Shift-click toggles the quest you clicked.
- Classic Era and TBC: Shift-clicking a quest in the quest log to link it with a chat box open also changed whether it was tracked. It now only links.
- A world quest you tracked yourself could be lost at login if the game had auto-watched it first, such as when you log in standing in its area. It now stays tracked.
- A quest item button now updates its cooldown sweep and charges right after you use the item, rather than at the tracker's next update.
- Under the Distance sort, a quest accepted while standing still now takes its place right away rather than sitting at the bottom until you move.
- A tracked recipe's currency reagent count now updates when the currency changes.
- A tracked recipe with a reagent the game could not answer for could stop the whole tracker from drawing. The tracker now keeps drawing, though that reagent's count may read low.

## [2.10.1] - 2026-11-01

### Bug Fixes

- The first quest you accept after logging in with an empty quest log, such as a new character's first quest, now shows its NEW tag. It was being saved as a quest you already had, so it never got one.
- The first click on the About tab after logging in could end in a "script ran too long" error on Classic Era. Its changelog now lists the 30 newest versions instead of all of them, which makes that click far lighter, and the rest are on CurseForge.

## [2.10.0] - 2026-10-30

### New Features

- Every sort order except Zone and Manual can now be reversed. On the sort button's menu (turn on Show the sort button on the tracker), pick the order already in use again to reverse it, and once more to turn it back: Level then runs from highest to lowest, Title from Z to A, Distance from farthest to nearest, and so on. Quests that tie on the order stay in alphabetical order, quests with no known distance stay at the bottom, and the sort button's tooltip says when the order is reversed. Picking another order, on the sort button or on the Tracker tab's Sort Order list, or hiding the sort button turns the reverse off. Requested by Hermonii.

### Bug Fixes

- During Abundance, the Abundance Bag bar now shows under the event's objective, as it does in Blizzard's tracker. Blizzard's scenario tracker draws two groups of event widgets under a scenario's objectives, and EQ Objective Tracker never drew either, so anything placed there was missing. Other events and delves that use them now show them too. Reported by hohoook.
- With Questie installed and Hide Questie's quest tracker on, killing quest mobs in a fight no longer causes a blocked action error ("Interface action failed because of an AddOn", which error reports named as Questie's). EQ Objective Tracker now waits for the fight to end before hiding Questie's tracker, and unticking the box during a fight brings Questie's tracker back when the fight ends. Unticking it now brings back only a tracker EQ Objective Tracker hid, so a Questie tracker that Questie had already hidden itself, with no quests tracked or by its own option to hide in instances, stays hidden.
- The zone progress bar now shows in Eversong Woods outside Silvermoon City on game clients that are not in English. It found that zone by its English name, so on every other language it drew nothing there.
- In a scenario or delve, an objective whose text only just wraps onto a second line no longer overlaps the objectives around it. Its height was worked out for a slightly wider line than the one drawn.
- `/eqot status` no longer prints the word twice in its scenario spells reading ("spells spells secret").
- On Russian game clients, the font lists now offer the 25 bundled fonts that have Russian letters, plus WoW Default (Friz Quadrata) and WoW Arial Narrow. Until now none of the bundled fonts was offered there, so the tracker's default font, GothamXNarrow Black, could not load, and the tracker quietly used Friz Quadrata instead. If you play on a Russian client and never picked a font, your tracker now shows GothamXNarrow Black, the default font it was always meant to have. Fonts without Russian letters stay out of the lists there, so no font can turn Russian text into blanks. Korean and Chinese clients are unchanged: none of the bundled fonts has Korean or Chinese characters, so the game's own fonts for those languages stay in use.

### Improvements

- `/eqot status` now names the two groups of event widgets under a scenario's objectives on its widgets line, lists a widget type it cannot read instead of leaving it out, and says when the sort order is reversed.
- Updated for World of Warcraft patch 12.1.7.

## [2.9.0] - 2026-10-24

### New Features

- To-Do Mode, on its own card on the Tracker tab, turns the Quests header, and the Campaign header on retail, into four counts: your unfinished quests in the zone you are in, the ones ready to turn in there, every quest there and every quest you have. Click a count and the section shows exactly those quests, with the count you picked underlined. It starts on your unfinished quests in the zone, each character remembers the count it picked, and a header stays up while a count you show is above 0, so you can always switch back. While it is on it decides which quests are in your zone, so Show only quests in current zone is dimmed and keeps your own setting for when you turn it off. The quest type filters, Show only tracked quests, pinned quests and every other section stay as they are, and the counts follow them. Quest popup boxes and pinned quests show whichever count you pick, as they always have. The card can hide any of the four counts, give each one its own color with a Class button, and size them. Off by default, on every version of the game. Requested by Tjuv.
- Two new count colors on the Appearance tab's Quest Colors card, Count Color: Half Done and Count Color: Mostly Done, color a count like 5/10 from half done and one like 7/10 from seven tenths done. Both start unset, so no count changes color until you pick one, and Mostly Done takes Half Done's color while it is unset. Requested by Tjuv.

### Improvements

- `/eqot status` now has a To-Do Mode line naming the count you picked and the four counts of each quest section.

## [2.8.1] - 2026-10-21

### Bug Fixes

- On Classic Era and TBC Anniversary, a quest's reward tooltip now lists that quest's own choice of rewards, and the item level beside each reward is that item's own. On Era both came from whichever quest was selected in your quest log, the same problem the XP line once had, so they are now read the way the XP line is and appear a moment after you log in.
- On Classic Era and TBC Anniversary, Open in Map & Quest Log in a quest's right-click menu no longer closes a quest log that is already open. It shows that quest in the log instead. With Split quest click on, clicking another quest's title while the log is open now does the same, and clicking the title of the quest the log is already showing still closes it, as on retail. The log cannot switch to a quest whose zone is collapsed in it, so for such a quest the title closes an open log, Open in Map & Quest Log leaves it as it is, and either one opens a closed log on the quest it showed last.

### Improvements

- On Classic Era and TBC Anniversary, `/eqot status` now has a quest timers line, as retail has had since 2.6.0. It says how many quest timers the game reported, how many of them matched an entry in your quest log and which quests are counting down, so a timer missing from the tracker can be traced from one `/eqot status` report.
- The Korean wording is updated throughout the options and the tracker. Translated by labrie75.

### Coming Next

- To-Do Mode is coming in a later update: a way to turn the tracker into a short list of the quests you still have to do in the zone you are in. Requested by Tjuv.

## [2.8.0] - 2026-10-20

### Bug Fixes

- Two tooltips now say what their option really does. Split quest click's tooltip also says that a second click on the title closes the quest log, and that a finished quest you can hand in from the tracker is handed in from its title. The Appearance tab's Reset to Defaults tooltip no longer claims to reset everything: it names what it leaves alone, which is the switches for zone headers, the Dungeons header, section tabs, the zone progress bar and the bonus objectives HUD, along with Zone Order, Keep Dungeons at the bottom, Float as a movable bar and where you dragged the zone bar and the HUD.

### New Features

- Background on Mouseover, on the Appearance tab's Tracker card, gives the tracker a background while the mouse is over its quests or headers, with a slider for how solid it is. It uses Background Color's color and works with Background off too, so the background shows only while you hover. It starts at Off, so nothing changes until you move it. Requested by silhouetteone.
- On retail and WoW Forever, with Split quest click on, clicking a quest's title again now closes the map when the map is showing that quest. Clicking another quest's title still moves the map to that quest, and during combat the map stays open. Classic Era and TBC Anniversary already closed the quest log on a second click. Requested by silhouetteone.
- A Section Tabs card on the Appearance tab styles the section tabs: the line under the tab you are on, gold until you change it, the line under the other tabs, how thick both lines are, the fill and name color of the tab you are on and of the others, the size of the names and the height of the tabs. Every color has its own opacity and the Class button. The card also has Show section tabs, the same switch as on the Tracker tab, and the preview shows two sample tabs while it is on. The tab names now use the Font and Font Outline from the Text card, at the same size as before. Retail only, where section tabs are offered.

### Improvements

- With Full opacity on mouseover, the tracker now starts fading back half a second after the mouse leaves it, instead of a full second. Background on Mouseover waits the same half second.

## [2.7.0] - 2026-10-18

### Bug Fixes

- The check mark on a finished objective now always sits beside its own line. With a large Line Spacing every check was drawn above its line, and now and then one was at 0 too. A finished objective long enough to wrap now starts its second line under its text rather than under the check.
- The bonus objectives HUD's Nemesis Strongbox line now reads the game's own count, the one the delve's tier row shows, so the two always agree. It counted fewer kills when the HUD was switched on partway through a delve, and it now shows from the moment you enter a Tier 4 or higher delve.
- If another addon opened the color picker while one of this addon's colors was open in it, closing the options window shut that addon's picker and set this addon's color back. Another addon's picker is now left alone.
- In a tracker narrower than about 280 pixels, the scenario and delve banner no longer sticks out past the tracker. It now shrinks to fit, text and all, and the tier row and objectives below it move up to meet it. Reported by Tyrial.
- A Quest Complete! or Quest Discovered! box's text no longer runs under its icon in a narrow tracker. The text now has a column of its own beside the icon, centered there and wrapped to fit. Reported by Tyrial.
- With Show objective progress numbers off, a finished objective that is only a count, such as a progress bar with no text of its own, now keeps its count beside the check mark rather than showing the check mark alone. Simplify Mode's last line, once everything is finished, does the same.

### New Features

- Scroll Bar Texture on the Appearance tab's Scroll Bar card draws the scroll bar's track in any bar texture, the same list the progress bars offer, tinted by Scroll Bar Color. It starts at None, the flat track it has always been, so nothing changes until you pick one. Requested by Tyrial.
- Every color on the Appearance tab but three now has a Class button beside its swatch. Turned on, that color follows the class color of the character you are logged in on, at the opacity picked for it, and turned off, a color you had picked comes back. Section Header Color, Zone Header Color and Custom Title Color have no button, since they keep the class color options they already had.
- Show the stage banner, on the Appearance tab's Scenario card, can hide the scenario and delve banner. The stage then shows as one plain line under the event title, with the stage's name after it unless that name repeats the title above, as a delve's does. It is on by default, so nothing changes until you untick it. Requested by Tyrial.

### Improvements

- Bar Style and Soft edges on the Section Headers card now shape the zone header bars too, the Dungeons header included, so every header bar can share one look. Each kind of bar keeps its own switch and color, and a zone bar still fills its own header.
- The settings search now also finds the colors that sit at the end of a checkbox's row, such as Shadow Color beside Text Shadow and Thumb Color beside Solid color thumb, and lists each one right after its row.

## [2.6.0] - 2026-10-17

### Bug Fixes

- On retail and WoW Forever, dragging the opacity bar in a color picker now changes the color as you drag.
  Before, the new opacity applied only when you pressed Okay. Cancel still puts back the color you started
  with, and Classic Era and TBC Anniversary already worked this way.
- The settings window's scroll bar no longer jumps to the far end when you press its thumb. The thumb now
  stays under the cursor from wherever you grab it, so dragging moves the list the way you drag.
- On WoW Forever, Show only quests in current zone no longer hides the quests listed under the zone you are
  in, and Current zone first brings that zone's header to the top. A quest whose quest log heading names your
  zone now counts as in it, as on Classic Era and TBC Anniversary, as well as a quest whose map marker is there.

### New Features

- Timed quests count down on retail and WoW Forever, on the quest's row and in its tooltip, as they
  already did on Classic Era and TBC Anniversary. The game's own tracker drew that timer, so it went
  missing along with that tracker. The last minute counts down in seconds, and /eqot timer test puts a
  two-minute sample on one of your quests so you can see it without finding a timed quest. Reported by
  frkstram.
- Two new boxes under Show event and scenario widgets on the Tracker tab, both on by default, put a
  delve's lives and its nemesis groups on the tier's row, each with the game's own icon and tooltip. The
  lives turn orange at 2 and red at 1, and the nemesis count shows how many groups of the nemesis's
  minions have been killed, as the bonus objectives HUD counts them, with a check mark once all of them
  are dead. Both start at Tier 4, on retail. Requested by Tyrial.
- A search field at the top of the settings window's sidebar finds any setting as you type. Each match
  shows where it lives, such as Tracker > Quest Row Details, and clicking it, or pressing Enter for the
  first one, opens that tab, scrolls to the setting and flashes it. It searches setting names, card titles
  and tab names as your game's language shows them.

### Improvements

- The Tracker tab's long Options card is now five cards, so each option is easier to find: Quest Row
  Details for what each quest's row shows, Headers and Buttons, Clicking and Focus, Scenarios and Popups,
  and Sounds. Every option keeps its setting, the cards above them are unchanged, and the new card titles
  are translated in every language.
- With section tabs on, a Quest Discovered or Quest Complete box now shows on every tab, not only on the
  tab holding its section. On another tab the section's header is drawn in its usual place with just the
  box under it, its count reading the boxes alone. /eqot popup test draws a sample Quest Discovered box,
  which does nothing when clicked, so you can see where the boxes land.
- The boxes that hand you a link to copy, from Search on Wowhead, the Discord button and the About tab's
  links, can no longer be typed in, so a stray key cannot change the link before you press Ctrl+C.
- Show section tabs is no longer offered on WoW Forever, where only the quests section ever fills, as on
  Classic Era and TBC Anniversary. A Forever profile that had tabs on shows one list again, and the tab
  each section was given stays saved.

## [2.5.0] - 2026-10-16

### Bug Fixes

- Pop Out Quest Details on a quest's right-click menu opened an empty window on WoW Forever. It now
  opens the quest's details through the game's own quest log code. Reported by DugFromTheEarth.
- On Classic Era and TBC Anniversary with no color picker addon installed, the opacity slider in the
  color picker ran backwards for this addon's colors, so moving it toward opaque made a color more
  see-through. It now runs the same way as the game's own.
- A font that another addon registered but whose file is missing no longer breaks the font list in the
  options window.

### New Features

- A filter button at the top-left of the tracker, beside the sort button. A click opens a list with
  Show only quests in current zone at the top, then the quest types from the Filters card, then Reset
  filters to defaults, and the list stays open while you check boxes, so several filters can be changed
  in one go. The funnel turns gold while any filter in the list is set to hide quests. Show the filter
  button on the tracker on the Tracker tab turns it on, and it is off by default. Requested by Tyrial and
  bramer26.
- Section tabs. Show section tabs on the Tracker tab's Section Order card splits the tracker into up to
  three tabs: the number beside each section, World Quests included, picks its tab, and once two tabs
  hold a section a strip under the top of the tracker switches between them. Each tab is named after its
  sections, and hovering one lists them in full. The scenario panel shows on every tab, a tab opens at
  its top, and the tab on screen is remembered for each character. Once a quest item or scenario spell
  button has been on the tracker since the last login or reload, a tab picked during a fight opens when
  the fight ends, since those buttons cannot move in combat. A section the tracker does not draw, such
  as a hidden one or a floating zone bar, has its number dimmed and keeps its tab for when it comes
  back. It is off by default, and appears on retail and WoW Forever, since Classic Era and TBC
  Anniversary have one quest section. Requested by bramer26.
- Scroll Bar Width on the Appearance tab's Scroll Bar card sets how wide the tracker's scroll bar is,
  from 4 to 16. At 16, the default, it is the game's own bar. Narrower, it becomes a flat strip in the
  Thumb Color with no arrows, and the quest text gets the room it frees. Requested by Tyrial.

### Improvements

- Moving the tracker is easier to find. While the tracker is unlocked, either with the options window
  open or after unlocking it, the strip along its top turns gold and reads "Drag to move, corner grip to
  resize." beside a check button that locks it again, and a gold outline shows the tracker's edges.
  Right-clicking that strip or the cogwheel opens Unlock (allow moving) or Lock position, Reset position
  and size, and Open the options panel. The strip's hover highlight now shows only while the tracker is
  unlocked. Reported by boondox3906.
- The zone progress bar in Eversong Woods counts the new Into the Labyrinth questline.
- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and
  Traditional Chinese cover every new option, along with a few small wording fixes.

## [2.4.0] - 2026-10-11

### New Features

- Mythic+ runs show the key's own panel at the top of the tracker, the way the default tracker does: the
  keystone level, the affix icons with each affix's name and description when you hover one, the time
  left, which turns red when time is up, with a bar that runs down under it, and the deaths, with the
  time they cost when you hover the count. It marks a key that started depleted, and once time runs out
  it marks whether the run still gets its loot. Beyond what the default tracker shows, the time left for
  +3 and +2 is listed under the bar, each turning gray once it has passed, and the bar is marked where
  each one runs out, worked out the usual way at 60 and 80 percent of the time limit. The panel takes the
  stage banner's place during a key, with the boss and Enemy Forces lines under it as before. Until now
  this tracker showed only the stage banner and those lines, because the timer, the affixes and the
  deaths are drawn by the default tracker, which this one replaces. It is on by default, and Show the
  Mythic+ timer on the Tracker tab turns it off for anyone using a separate timer addon. This could not
  be tested in a real key before release, so please report anything that looks wrong, ideally with what
  /eqot mplus prints during the key. Reported by Hermonii.
- /eqot mplus prints what the tracker read for the current key. /eqot mplus test draws a sample key in
  the tracker while no scenario is running, so the panel can be seen without running a key, and /eqot
  mplus late draws a depleted one starting fifteen seconds before time runs out. The same command again
  clears it, and a real scenario starting ends it. /eqot status carries the same two lines.

### Improvements

- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and
  Traditional Chinese cover the new Show the Mythic+ timer option.

## [2.3.0] - 2026-10-11

### New Features

- A sort button at the top-left of the tracker. A click opens a list of the sort orders with the
  current one named at the top, and picking one switches the tracker to it, so changing between,
  say, Level and Distance takes two clicks. It changes the same Sort Order as the Tracker tab. It is
  off by default: turn on Show the sort button on the tracker, on the Tracker tab under the cogwheel's
  switch. Requested by Andreon.
- Group dungeon quests under one header, on the Appearance tab's Zone Headers card. Every quest the
  game marks as a dungeon quest, heroic dungeon quests included, moves into a Dungeons header in each
  of the Quests and Campaign sections, styled by the zone header controls on the same card. It works
  with zone headers on or off: with them off, every other quest stays as it is and Dungeons comes last,
  and with them on, dungeon quests leave their zones for it and, under Current zone first, it comes to
  the top while one of its quests is in your zone. Keep Dungeons at the bottom, just under it, keeps the
  header last even then. A quest under the Dungeons header keeps its zone label, even with zone headers
  on, so you can still tell which dungeon it is for, and Show zone label under quest titles, on the
  Tracker tab, stays lit while the Dungeons header is on. With zone headers off, the Dungeons header
  scrolls with the list rather than staying in view under its section header. Both are off by default,
  and Reset to Defaults leaves both as they are, as it does Show zone headers. The preview beside the
  settings has a sample dungeon quest to show it. Requested by Andreon.
- Finished Quest Color, on the Appearance tab's Quest Colors card, colors the title of a quest whose
  objectives are all done. It starts unset, so finished quests stay green, or keep the title color
  while Use title color for completed quests gives one, until you pick a color. Once picked it applies
  in every Quest Title Color mode, and Clear puts the old color back. Finished objectives keep their
  own color, Finished Objective Color.
- NEW Tag Color, on the same card, colors the NEW tag on quests accepted in the last hour. It starts
  as the blue the tag has always had, and Reset to Defaults puts that blue back.

### Improvements

- Heroic dungeon quests, such as TBC Anniversary's heroic dailies, count as dungeon quests, so Tint
  cards by quest type gives them the Dungeon color too.
- `/eqot status` reports the Dungeons header and Keep Dungeons at the bottom on its zone headers line,
  counting only the zones that draw a header, and Finished Quest Color and NEW Tag Color on its title
  color line.
- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and
  Traditional Chinese cover every new option in this release, including the sort button, the Dungeons
  header and the two new colors.

## [2.2.0] - 2026-10-05

### New Features

- Zone headers, on a new Zone Headers card on the Appearance tab. Show zone headers groups the
  quests in the Quests and Campaign sections under the quest log heading each one sits under, which
  is its zone for most quests. Each zone gets a header with a count, the way a section does, and
  collapses on its own, and expanding one scrolls it into view. Off by default. On retail the quest log
  heads campaign quests with the campaign's name, so the Campaign section shows a header for each
  campaign rather than one for each zone. On Classic Era and TBC Anniversary it groups the Quests
  section.
- Zone Order, just under it, puts the zones with a quest on the map you are in first and the rest in
  the order your quest log lists them, or lists every zone in alphabetical order. Quests inside a zone
  still follow Sort Order, and with the manual sort order a quest is dragged within its own zone.
- The zone headers have a look of their own on the same card: a size added on top of the Font Size,
  a color or your class color, an optional bar and divider line with colors of their own, and how far
  the quests under each header are moved in. The preview beside the settings shows two sample zones
  while zone headers are on. Reset to Defaults puts the look back without turning zone headers off or
  changing Zone Order.
- With Keep section headers in view while scrolling on, the header of the zone you are scrolled into
  stays in view too, just under its section's header.
- Two new options on the Tracker tab, on retail and WoW Forever. Click a focused quest to unfocus it,
  off by default, makes a click on the quest you are following unfocus it, or a click on its icon
  while Split quest click is on. Focus newly accepted quests, on by default because that is what the
  game does, can be turned off so a quest you accept while nothing is focused is left unfocused, which
  on WoW Forever also keeps the Everything Quests TomTom arrow from jumping to it. Like Keep focused
  quest after relog, it waits while Use Blizzard's quest tracker is on. Requested by jackfbrownii.

### Improvements

- The zone label under quest titles is not shown while zone headers are on, since the header above
  already names the zone. The setting keeps its value, and its box on the Tracker tab is dimmed while
  zone headers are on, with a tooltip saying why.
- `/eqot status` reports the zone headers, with their order, how many are collapsed and which zones
  count as the one you are in, and the two focus options, with how many times the game asked to focus a
  new quest while nothing was focused and how many of those focuses were taken back.
- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and
  Traditional Chinese cover every new option in this release, including zone headers and the two
  focus options.

### Bug Fixes

- A color swatch at the end of a checkbox row on the Appearance tab, such as Bar Color beside Show
  header bars, no longer has its name run under the swatch.

## [2.1.0] - 2026-10-03

### New Features

- Keep section headers in view while scrolling (Tracker tab): the header of the section you are
  scrolled into stays at the top of the quest list, and the next section's header pushes it out of
  the way as you reach it. Clicking it still collapses the section. On by default.
- Quest Title Color (Appearance tab) colors quest titles By difficulty, in Gold color, in your Class color,
  in a Custom color, or in Original Style, the way Blizzard's own tracker colors them on your version
  of the game. It replaces Use class color for titles and the Tracker tab's Quest Title Color By
  Difficulty. The Quest Title Color Override picker moves under it as Custom Title Color, and
  whatever those were set to carries over unchanged.
- The objective text, the color of a count like 0/5 (none done, in progress and done), and finished
  objectives can each be given their own color on the Appearance tab. Every one starts at the color it
  has always been. Until a finished objective is given its own color, it follows the done color, or
  the title color while Use title color for completed quests is on and Quest Title Color gives one
  (Class color, Custom color or Original Style). Requested by Rhinoplasty.

### Improvements

- The Appearance tab is reorganized with the most used settings first: Text, Quest Colors, Tracker,
  Section Headers and Spacing, then Quest Rows, Progress Bars, the Scroll Bar, the Scenario panel,
  the Scenario Bonus Objectives and the Zone Progress Bar. Every setting keeps its value.
- The switch that hides the cogwheel at the top of the tracker is now called Show the options cogwheel
  on the tracker, so it can be found. It is on the Tracker tab, and /eqot still opens the options
  with the cogwheel hidden. Requested by zeldakostv.
- Every language stays fully translated. German, French, Russian, Korean, Simplified Chinese and
  Traditional Chinese cover every new option in this release, including Quest Title Color, the
  objective and count colors, and the sticky section headers.

## [2.0.0] - 2026-10-03

### Improvements

- The options window has a new look: a sidebar for its four tabs, settings grouped into cards on
  every tab, and redesigned checkboxes, sliders, dropdowns and color swatches. No setting or saved
  value changes.
- The Appearance tab shows a live preview beside its settings: a sample tracker drawn the way your
  tracker draws, which changes as you adjust fonts, colors, header bars, quest cards, progress bars,
  the scroll bar, the background and border, and the docked zone bar.
- The About tab uses the same cards, with its links as buttons and the changelog listed by version.
- Confirmation prompts, the new profile name prompt and the copy-a-link popups match the new look.
- The right-click menus on quests, the floating zone progress bar and the bonus objectives HUD match the
  new look.

### Bug Fixes

- A confirmation left open when a fight started no longer keeps every key from reaching the game after
  Enter was pressed on it.

### Notes

- Everything Quests is next in line for this overhaul, so its windows will get the same new look.

## [1.28.0] - 2026-09-30

### New Features

- Use Blizzard's quest tracker, a new option at the top of the General tab, turns off the EQ
  Objective Tracker window and brings back the game's own quest tracker. The parts that do not
  need the window keep working, including quest sounds, the flight point highlight on retail and the zone
  progress bar, which floats on its own while the window is off, and on WoW Forever the TomTom
  arrow Everything Quests draws for the quest you follow. Settings for the window itself, such as
  its hide rules, the bonus objectives HUD and hiding Questie's tracker, wait until you switch back.
  The interface reloads to switch, in either direction. Everything Quests has the same checkbox in
  the Tracker section of its General tab. Requested by diana_winter.
- On retail and WoW Forever both trackers use the game's own list of tracked quests, so what you
  track carries over when you switch. On Classic Era and TBC Anniversary the game's tracker starts
  with nothing watched, and you add quests from the quest log as usual. The EQ Objective Tracker
  window keeps its own list, which still auto-tracks quests you accept in the meantime, and
  switching back empties the game's watch list again so its five-quest limit never gets in the way.

### Bug Fixes

- On Classic Era and TBC Anniversary with Questie installed, EQ Objective Tracker empties the
  game's watch list behind every quest the game adds to it, and Questie could take that for you
  untracking the quest, which could leave it marked as untracked in Questie's own settings. Those
  removals are now flagged the way Questie flags its own.

## [1.27.0] - 2026-09-29

### New Features

- On WoW Forever, the quest you follow now gets a TomTom arrow when Everything Quests and TomTom
  are both installed, as a focused quest already does on Classic Era and TBC Anniversary. It works
  for any quest Everything Quests knows the location of. Following a different quest, from the
  tracker or the map, moves the arrow, clicking the quest you already follow brings it back after
  TomTom clears it on arrival, and stopping following clears it.

### Notes

- WoW Forever no longer forgets every addon's settings when the game restarts. Blizzard fixed the
  beta client bug listed under Known Issues in 1.25.0 on build 1.60.1.70009.

## [1.26.0] - 2026-09-27

### New Features

- Always show campaign quests, a new retail option on the Tracker tab, keeps your campaign quests
  from every zone on the tracker, even while Show only quests in current zone is on. It sits just
  under that filter and is off by default. Unchecking Campaign quests still hides them, and so does
  Show only tracked quests for a campaign quest you have untracked. Requested by Lokir.
- Tracker Opacity, a new slider on the Appearance tab, fades the whole tracker so the game shows
  through it. Moving the mouse onto your quests or headers brings it back to full, and the quest
  you are following stays fully solid while the rest is faded. Each of those has its own switch
  under the slider. The slider starts at 100, so nothing changes until you move it. During
  combat the followed quest's item button fades along with the rest. Requested by Flamed_1984.

### Improvements

- Every language is fully translated again. German, French, Russian, Korean, Simplified Chinese
  and Traditional Chinese now cover the whole addon, including both new options, the quest
  accepted and turned in sounds, the progress bar settings, and the reworded Reset all settings
  tooltip.
- `/eqot status` now shows when the tracker last asked the game to play one of its sounds and
  what the game answered, and, for the quests that are complete right now, how many the tracker
  has on record as complete, as unfinished, or not at all. Both are there to help find out why
  the Quest Sound can play minutes late on WoW Forever.

## [1.25.1] - 2026-09-19

### Bug Fixes

- A finished quest that is turned in from the objective tracker rather than at an NPC, such as a
  Prey hunt for Astalor Bloodsworn, can now be turned in with this tracker. Left-clicking it opens
  the reward window, as the default tracker does, and the quest shows the default tracker's
  "click to complete" line. Until now this tracker offered only the Quest Complete box, and a
  quest that never showed one could not be turned in without the default tracker. This one could
  not be tested on a finished hunt before release, so please report anything that looks wrong.
- Pressing a quest in the tracker and letting go of the mouse button somewhere else no longer
  counts as clicking it.
- A quest whose text wraps onto several lines is no longer drawn over by the quest below it. The
  tracker now measures each quest again once it has been drawn, and lays itself out again when
  a height has changed. This was seen on WoW Forever.

## [1.25.0] - 2026-09-18

### New Features

- WoW Forever is now supported, as a work in progress, so expect bugs, and please report anything
  that looks wrong. The tracker follows your quests there. The retail-only sections, such as world
  quests and scenarios, have stayed empty there so far.
- On WoW Forever, Search on Wowhead in a quest's right-click menu opens Wowhead's Forever pages.

### Improvements

- Your tracked neighborhood tasks under Endeavors are now also requested when you enter a new
  zone, as the default tracker does, so they can appear without waiting for a loading screen.

### Bug Fixes

- On WoW Forever, logging in or passing a loading screen with the tracker enabled no longer
  disconnects you, and neither does `/eqot status`. Each was asking for neighborhood initiative
  data, the tasks retail shows under Endeavors, which Forever reports as unavailable. The tracker
  now asks only when the initiative is available to your character, the same check it already
  made before showing those tasks.

### Known Issues

- Right now the Forever beta forgets every addon's settings when the game restarts. That is a bug
  in the beta client itself, reported to Blizzard, and until it is fixed the tracker starts from
  its default settings on each launch.

## [1.24.2] - 2026-09-16

### Bug Fixes

- A quest's tooltip on Classic shows the XP that quest actually awards. On Classic Era the game
  only reports XP for whichever quest is selected in your quest log, so every quest showed that
  one quest's figure, and the number jumped whenever something changed the selection. Each
  quest's XP is now read once with the selection moved onto it and then put back, so your quest
  log stays where you left it, and it is read again when you level up, since a quest pays less
  once you outlevel it. Right after logging in or a reload, the XP line can take a little while to
  appear.

## [1.24.1] - 2026-09-13

### Bug Fixes

- Colors you set no longer come back invisible when ElvUI is loaded on Classic Era or Burning
  Crusade. ElvUI adds its own controls to the game's color picker, and its opacity box and the
  opacity slider disagreed about which end meant opaque, so clicking its Class button stored a
  color with nothing left of it to draw. Header bars were the clearest casualty: they vanished
  the moment you changed their color, nothing brought them back, and ElvUI's own box went on
  reporting the color as perfectly normal. The picker now agrees with the opacity ElvUI is
  showing you, and a color already stored invisible comes back as soon as you set it once more.
  Nothing about how opacity is read changes on a client whose color picker is the game's own.

- Opening a second color swatch without closing the color picker first no longer carries the
  previous swatch's opacity across. The picker loads its opacity control only when it opens, so
  aiming an already open picker at a different setting left the old value sitting in it, and
  whatever color you then picked was stored with an opacity you never chose. On Classic that
  could also leave the picker with no opacity control visible at all.

- The tracker no longer adds a second Class button to the color picker when another addon has
  already put one there. It stood down for ElvUI alone, so anyone running Color Picker Plus
  itself, or another fork of it, got two.

## [1.24.0] - 2026-09-12

### New Features

- The event title above the scenario banner can be sized and colored. That is the line naming
  the scenario itself, and it had no controls of its own while the banner text below it had
  several. Both settings live in the Scenario group on the Appearance tab, named Event Title
  Text Size and Event Title Color, and both start at exactly what the tracker already drew, so
  nothing on your screen moves until you change one. The color is set separately from Section
  Header Color even though it matches it by default, because the scenario panel is not one of
  the tracker's sections. Asked for by Entmoot.

## [1.23.0] - 2026-09-11

### New Features

- Timed quests count down on the tracker in Classic Era and Burning Crusade. An escort or a
  bombing run shows the time left on its row, in the same place a world quest shows its expiry
  on retail, and the last minute counts down in seconds rather than dropping off.

### Bug Fixes

- The game's own floating quest timer box no longer sits beside the tracker. It is a separate
  frame from the quest tracker, so hiding the tracker never hid it, and it left you with a
  Blizzard timer next to an EQOT row that said nothing about the timer. It is hidden now, and
  only where the tracker draws the countdown itself, so nobody loses a timer without getting
  one back. If you would rather keep the game's own box, /eqot disable Blizzard and a reload
  turns this addon's suppression off. That switch covers the game's whole tracker rather
  than just the timer box, so its quest watch frame comes back with it.

- Quests you have had for a while no longer turn up marked as new after a slow login. The
  tracker decided what you already had from the first quest log it managed to read, and the game
  hands that log back a piece at a time when you first log in, so anything that had not arrived
  yet was recorded as brand new. It carried the New tag for an hour, and it sat at the top of
  the Recent order until you turned it in, because that first reading is saved per character.
  It now waits for the game to say the log is all there before taking that reading.

- The tracker no longer trusts the quest log for the moment after a loading screen, while the
  game is still rebuilding it. A reading taken in that window could show a completed quest as
  unfinished and an objective as further from done than it is, which is enough to play the
  objectives sound again for a quest you had finished long before you zoned.

- Quests that are simply slow to arrive are no longer mistaken for quests you have dropped. The
  tracker keeps a little state per quest and clears out anything that leaves your log, and a
  quest log still streaming in looks exactly like a log with quests missing from it, so a slow
  login could spend that patience on quests that were only late.

## [1.22.0] - 2026-09-08

### New Features

- Bonus objectives now show up on the tracker. Walking into one, such as a Temple Patrol in the
  Vaults of Atal'Utek, gave you an objective the game was tracking and the tracker was not, with
  nothing on screen to say why and no setting that brought it back. They now have a Bonus
  Objectives section of their own, the way the default tracker gives them one, and the Bonus
  Objectives filter turns them off again. It arrives under Quests, or at the bottom of the run if
  you have already rearranged your sections, and you can move it wherever you want it under
  Tracker, Section Order, the same as any other. Reported by Entmoot.

### Bug Fixes

- A long scenario name no longer runs off the side of the tracker. Names such as "Temple
  Incursion: Cache of the Three" were drawn on a single line that simply carried on past the
  edge of the frame. They wrap onto a second line now, and the header grows to fit. The
  category line above the name wraps with it. Reported by Entmoot.
- The stage name inside the scenario banner wraps instead of being cut short. "Defeat the Looming
  Mutagenitor" read "Defeat the Looming Mutageni..." where the default tracker showed it in full.
  A name too long for the banner art is still shortened, since there is only so much room on it.
- The text inside the scenario banner is centered properly. It was lined up on the banner's frame
  rather than on the banner art itself, and the two are not the same width, so the stage and its
  name both sat noticeably to the left of the plaque they are drawn on. Reported by Entmoot.
- Banner Alignment now puts the banner where it says it will. The banner art is wider than the
  invisible frame it hangs in, and Left, Center and Right all lined up that frame rather than the
  art you actually see. Right pushed the banner well off the side of the tracker, Center sat
  noticeably right of center, and Left was the only setting that looked correct. The frame follows
  the art now, so all three land where you would expect.

## [1.21.0] - 2026-09-07

### New Features

- Find Group is now on a quest's right-click menu, so you no longer have to hit the small eye
  icon on the row to reach it. It is there on ordinary quests and on world quests, and only on
  a quest the game will actually form a group for, so the menu does not offer it where it
  cannot work. Asked for by AIR.

## [1.20.1] - 2026-09-05

### Bug Fixes

- Fixed the tracker going stale and staying that way until you reloaded. Accepting a quest,
  finishing an objective or handing a quest in would all leave it showing whatever it showed
  before, and the only way back was to force a redraw yourself by toggling a setting, opening the
  options window or reloading. Reported by AIR.
- Behind it, the tracker gathers up a burst of game events and redraws once a fraction of a second
  later, rather than redrawing for every event on its own. If the game ever dropped that scheduled
  redraw, nothing noticed and nothing scheduled another, so every later request to redraw was
  folded into one that was never coming. The tracker went quiet for the rest of the session with
  no error on screen to explain it, and the quest completion sound could stop the same way. A
  redraw asked for well past its due time now schedules a fresh one, so a dropped redraw costs you
  one or two rather than all of them.

## [1.20.0] - 2026-09-05

### Notes

- The note in 1.19.1 said that with no chat box open, shift-clicking a quest on the tracker does
  whatever your ordinary left-click does. That is no longer true as of this release: it untracks
  the quest. See the first entry below.

### New Features

- The bonus objectives HUD can be styled. Its background and its border have a box each and a
  color each, so the panel can be recolored, made more or less transparent, or have its frame
  taken away entirely to leave the text floating over the world. Unticking both boxes is what
  removes the frame. Until you pick a background color it keeps the plain black fill it has
  always had, which fades a little once the HUD is locked, and picking one hands that opacity
  to you.
- Shift-clicking a quest on the tracker untracks it again, whenever no chat box is open. With a
  chat box open it still drops the quest into chat, which is what 1.19.0 added, so the two halves
  of the gesture no longer get in each other's way: start typing and shift-click links the quest,
  shift-click with chat closed and the quest is untracked. This is not the old hide
  gesture returning. That was removed in 1.19.0, on every version of the game. The quest stays
  in your quest log and you track it again from there, the way you always have.
- Worth knowing, because the row does not always vanish when you do it: a quest only leaves the
  tracker if Show only tracked quests is on. With that setting off, for a pinned quest, and for a
  world quest listed because it is in your zone, the quest is untracked but the row stays where it
  is.

### Bug Fixes

- Fixed a stream of Lua errors reading "Auras cannot be accessed when secret while tainted by
  'EQObjectiveTracker'", reported in scenarios and other instanced content. The game's own
  objective tracker goes on laying its sections out even while it is hidden, and its scenario
  section reads one of your buffs without the check that reading a buff now needs, so the read
  failed and the error named whichever addon was in the way. This one always is, because hiding
  the game's tracker is the whole job. It now takes those sections off the hidden tracker instead,
  so there is nothing left on that path for the game to lay out. Reported by tflo.

- A world quest no longer takes up to half a minute to appear after you walk into its area.
  The tracker had the quest ready the whole time and simply was not redrawing: it noticed
  world quests coming and going only when the game happened to send it an unrelated quest
  update, so the row waited, and anything that forced a redraw - opening the options window,
  toggling a setting - made it appear at once. It now redraws when quests appear around you, and
  the row arrives at about the same moment the default tracker's does.
- A world quest you are super-tracking now appears on the tracker wherever you are standing.
  The game draws its arrow the moment you click one on the map, and the default tracker lists
  it, but this one only ever listed world quests you had watched, ones on the map under your
  feet, or ones already in your quest log. A quest you picked from the map and then flew away
  from matched none of those, so you were left with an arrow pointing at something the tracker
  never showed, and it came and went as you crossed zones. It is now listed for as long as it
  is the quest you are super-tracking.
- On Classic Era and TBC Anniversary, the tracker's right-click menu offered Track on a quest
  that was already being tracked, on any character that had never untracked anything. The
  tracker keeps its own tracking list on those versions and reads an untouched list as
  everything tracked, which is what makes the whole log show; the menu was the one place
  reading it the other way round. It now agrees with the rest, so the menu says Untrack, and
  the new shift-click untrack above works on those characters instead of doing nothing.

### Improvements

- The bonus objectives HUD's settings moved from the Tracker tab to the Appearance tab, under
  a Scenario Bonus Objectives heading, next to the new frame controls above. The switch that
  turns the HUD on, the Test button and the HUD Scale slider are the same controls doing the
  same thing, only somewhere else. It is the move the zone progress bar made in 1.18.0 and for
  the same reason: a switch sitting two tabs away from the settings it governs leaves you with
  no way to work out why they appear to do nothing.
- Reset to Defaults on the Appearance tab now also restores the bonus objectives HUD's frame
  and its scale. It deliberately leaves the HUD's own switch and its position alone, so a
  reset never switches the HUD off and never moves it back to the middle of your screen.
- The Lives count in the delve readout is read from the game's own delve header now, rather than
  being scraped off the text of the hidden tracker. The scrape was why it was unreliable: it could
  pick up a neighboring number instead, and it only ever worked on an English client. It had to
  move for the fix above as well, which stops that text being drawn at all.

## [1.19.1] - 2026-09-03

### Notes

- A note on the shift-click change in 1.19.0, which has caused some confusion. It applies to
  every version of the game, Retail included, and shift-clicking a quest on the tracker has not
  been removed. What that entry did not make clear is that the replacement needs a chat box to
  be open: shift-click puts the quest into chat while you are typing, and with no chat box open
  it does whatever your ordinary left-click does. That is what makes it look like the gesture
  stopped working. Open chat first and it will link.

### Bug Fixes

- The zone progress bar now draws in a zone that sits inside another zone. Standing anywhere in
  Voidstorm it stayed blank, because the tracker stopped at the first zone it found and a
  sub-area like Slayer's Rise has no quest routing of its own. It now looks past a zone that
  nothing is routed to and uses the one that is. Zones that already showed a bar are unchanged.
- A world quest you are tracking in a different zone no longer disappears from the tracker. It
  worked out whether a world quest was still live from its timer, the map you are standing on
  and your quest log, so a lair quest with no timer, in a zone you have since left, failed all
  three tests and the row was dropped while Blizzard's own tracker kept showing it. It now asks
  the game whether the quest is active, so the row stays until the quest really ends.

## [1.19.0] - 2026-09-02

### New Features

- Shift-clicking a quest on the tracker now puts it into an open chat box, the way the modifier
  works everywhere else in the game. On retail it shares the client's own quest link. On
  Classic Era and TBC Anniversary it sends the same readable text that Everything Quests' quest
  browser uses, so a quest shared from either addon reads the same and anyone running Everything
  Quests sees it as a clickable link. It only fires while a chat box is actually open, so an
  ordinary shift-click still does whatever your left-click normally does.

### Bug Fixes

- Shift-clicking a quest on the tracker no longer hides it. That gesture removed the quest from
  the tracker for that character, with nothing on screen to say what had happened and no way
  back except a slash command, and people trying to link a quest into chat lost quests to it.

### Improvements

- Hiding individual entries has been removed. Nothing on the tracker ever showed that an entry
  was hidden, the only way in was a shift-click and the only way back was a slash command, and
  untracking a quest, the seven category filters and the two only-show rules all do the same job
  in a place you can find. Anything you had hidden comes back on its own, and `/eqot unhide` is
  gone with it.
- Shift-clicking a row that is not a quest now does whatever an ordinary left-click on it
  does, so a tracked achievement opens the achievement and a recipe opens the recipe. That
  gesture used to hide the row instead.
- Reset to Defaults on the Appearance tab now also restores the three Show progress bars
  switches. It used to leave them alone while its tooltip said it restored every control on
  the tab. All three are on by default, so a reset turns the bars back on rather than off.

## [1.18.0] - 2026-08-31

### Improvements

- A progress bar no longer draws its objective's text inside itself. The text sits on its own
  line above the bar and the bar shows only its percentage or count, centered, which is how the
  default tracker draws it and how this tracker has always drawn the scenario criteria. On a
  long objective the text used to run into the numbers at the other end of the bar.
- There is more room between an objective's text and its bar. The bar's border is drawn just
  outside the bar itself, so the old spacing left a single pixel showing and the bar read as
  though it were touching the line above it. Scenario and delve criteria gained the same room.
- Progress bars can be styled. A new Progress Bars group on the Appearance tab sets the fill
  texture, the fill color, the background, the border and the height, and applies to the bars on
  quest rows and the ones under a scenario or delve banner alike. Textures from other media
  addons, such as SharedMedia, ElvUI or Details, appear in the list.
- Quest rows and scenario criteria now have a switch each, under the same Show progress bars
  box that has always controlled them together. Turning that box off still turns off both, so
  nothing changes for anyone who had already switched progress bars off.
- Show progress bars has moved from the Tracker tab to the new Progress Bars group on the
  Appearance tab, so the switch that turns the bars on sits with the settings that style them.
  This is the same move the zone progress bar's own switches made.

## [1.17.0] - 2026-08-30

### Bug Fixes

- The sound for a quest being ready to turn in now plays when its last objective falls, which
  is what it was always meant to do and what the option has always said. On Classic Era and
  Burning Crusade it had never done that: it was reading three quest log functions that only
  exist on retail, so it found nothing to read at all and the sound was left to a chat message
  that arrives at the quest giver instead. Reported by the author on Classic Era.
- A quest counts as ready when all of its objectives are finished, whether or not the game has
  marked the quest itself complete. Blizzard leaves stray empty objectives on some quests and
  never flips their flag, so those quests used to pass in silence.
- A failed quest no longer chimes as though it were ready to turn in. The game reports it as
  not complete and the tracker agreed, but a second check asking whether every objective was
  finished could still answer yes for a failed escort and the sound played anyway.
- The tracker used far more memory than it needed to on retail, climbing steadily until the
  game collected it and then climbing again. A widget changing anywhere in the game, on any bar
  or timer the tracker does not even draw, made it rebuild everything it tracks several times a
  second. It now listens only for the two it actually reads. Classic was never affected, since
  it has none of those widgets to begin with.
- A quest that fills a percentage bar now draws one, the way the default tracker does. World
  quests are where you will see this most, but it reaches any quest with an objective of that
  kind. These objectives report themselves as nothing more than 0 or 1 done, so the tracker read
  them as a plain yes or no and drew the text alone, with the percentage the game bakes into the
  wording as the only sign there was a bar to draw. The real figure is asked for directly now.
  This is the first time a progress bar has appeared on a quest row at all. An objective of
  that kind that does carry a real count, such as 3 of 5, now reads as a percentage too, which
  is how the default tracker has always drawn them. Turning off "Show progress bars" under
  Tracker still returns them to text, worded exactly as before.

### New Features

- A sound can play when you hand a quest in at the quest giver, with its own switch and its own
  sound under Tracker. It is off by default. This is the moment the ready to turn in sound was
  landing on by accident, on every version of the game rather than only on Classic, so if you
  liked hearing it there this is the one to switch on and you can now have both. If you had the
  ready to turn in sound on and never changed it, that chime moves to the last objective where
  it belongs, and this switch is how you get the one at the quest giver back. It does not play
  for a world quest or a bonus objective, which hand themselves in wherever you happen to be
  standing.
- The Endeavors section now shows the neighborhood tasks you have tracked, which is what the
  default tracker draws under its own Endeavors header. These come from the Midnight housing
  initiative and are a separate thing from the Traveler's Log monthly activities the section
  already showed, so the two now sit together under one header exactly as they do in the default
  tracker. Nothing to switch on, and the section stays hidden when you have neither.

## [1.16.0] - 2026-08-29

### New Features

- The scenario panel at the top of the tracker can be drawn on a card of its own, matching the
  quest cards below it. Delves, dungeons, raids, Mythic Plus runs and world events all use that
  panel, and it was the one part of the tracker the card layout never reached. It takes the same
  background color, border color, border thickness and padding the quest cards already use, so
  there is nothing extra to set up, and it has a switch of its own under Appearance for anyone
  who wants the quest cards without it. It is on by default and only ever appears while Row
  Layout is set to Card, so nothing changes for anyone on the plain layout. Tint cards by quest
  type does not reach it, since the panel is not a quest. Asked for by Da Warrior.
- Let me know if something is off or not working correctly, and I can address it.

### Improvements

- Traditional Chinese now covers the last of what earlier releases added: the hide the tracker
  when no quests are showing rule and its tooltip, the quest accepted sound with its own
  picker, and the event and scenario widgets switch that had been waiting since 1.12.0. That
  takes it to 408 of the addon's 410 phrases, the two outstanding being the new scenario card
  option above. Contributed by BNS333.
- Let me know if something is off or not working correctly, and I can address it.

## [1.15.0] - 2026-08-29

### New Features

- A new option under General, "Hide tracker when no quests are showing", takes the whole
  tracker off screen while you have no quest or campaign rows, and brings it back the moment
  you accept one. It is off by default. It counts quest and campaign rows only, so nothing else
  keeps the tracker on screen by itself: world quests, achievements, the zone progress bar, and
  the delve or scenario panel all go with it. If you want the tracker up for those, leave this
  switched off. Asked for by RobSaab.
- A sound can play when you accept a quest, where before there was only one for a quest
  becoming ready to turn in. It has its own switch and its own sound under Tracker, so the two
  can be told apart or either one turned off on its own, and it is off by default. World
  quests and bonus objectives stay silent, since walking into one accepts it without you
  doing anything. Asked for by CF-Aphelion78.
- Four short chimes have been added to the sound picker, at the top of the list ahead of the
  voice lines: Quest Ding, Quest Open, Ready Check and Raid Warning. The list had no chime in
  it before, only the Work Complete line and the race greetings. Quest Ding is the one the new
  accept sound starts on, and the other three are a click away in the picker, which plays each
  as you scroll it. Any your game does not have is left out of the list rather than offered as
  silence.

### Improvements

- The tracker asked the game for its event and scenario widget information on every repaint,
  which on an ordinary quest day is many times a minute even when there are no such widgets to
  draw at all. It now asks only when the game says that information has changed. This does not
  on its own fix any reported error and is not claimed to. It is here to reduce how often the
  addon touches that part of the interface, which is where the outstanding Lua error reports
  from the world map appear to live. A scenario countdown moved with it: its deadline is now
  set when the game pushes a new time rather than every time the tracker repaints, so an
  ordinary repaint, or an unrelated widget in the same panel changing, no longer restarts the
  clock on screen.

## [1.14.0] - 2026-08-26

### New Features

- The bonus objectives HUD now shows how many lives a delve has left and how many times you
  have died on this run. Both survive a reload, and both are cleared when you leave the delve.
  Lives are the whole group's, so in a party that number and your own death count will not
  agree, which is correct rather than a mistake.

### Bug Fixes

- The bonus objectives HUD showed nothing at all inside a delve. It recognizes the nemesis
  packs by a single marker, and this season changed that marker, so it never started counting
  and the strongbox line was never drawn. It now recognizes every season's marker and keeps
  the older ones, because older delves still use them. This was named as a known issue in
  1.13.0.
- A single marker the game would not describe could stop that count finding anything at all,
  with nothing on screen to say so. Each marker is now read on its own, so one bad one costs
  its own line and nothing else.
- The pack count could show as complete, in green, while both packs were still alive, and then
  come back from the next reload reading 2/4 in a delve that only has two. A loading screen
  empties the list that count is read from, and an empty list was being taken to mean every
  pack had died. It is now treated as no reading at all, and the last good count stands.
- The Sanctified Banner line could jump to "Grand Spoils earned" during a loading screen, for
  the same reason as the pack count above, and that line only ever moves forward, so it stayed
  wrong for the rest of the run.
- A delve run from an earlier session could resume onto a new one and bring its deaths and
  pack count with it, if you logged out inside a delve and logged back in somewhere else. The
  saved record is now cleared whenever you are not in a delve, rather than only when the
  current session watched you leave one.
- The HUD saved a per-character record for everyone who walked into a delve, including the
  large majority who have never switched it on. Nothing was shown to them, but the data was
  still being written. It now writes nothing at all unless the HUD is turned on.
- On any client that is not English, the lives count could be a completely different number.
  The reader stopped at two English words, which the game draws translated, so on a translated
  client it never stopped and could pick up an unrelated counter instead. It no longer depends
  on any wording.
- `/eqot disable Widgets` reported the module as off while it carried on doing its work, so it
  could not be used to narrow down where a problem was coming from.
- `/eqot bonushud` could stop printing partway through if the game handed it a value it could
  not display, which took the rest of the report with it. It now prints one line saying so and
  carries on.
- `Reset all settings` left the delve run tally behind, which is stored per character.

### Notes

- With the bonus objectives HUD switched on, a delve now draws a run readout even where that
  delve has no bonus mechanics at all, so the lives and death counts are always there.

## [1.13.0] - 2026-08-21

### New Features

- A scenario that hands you a spell now draws that spell as a clickable button under its
  objectives, where the default tracker puts it. In a delve this is the one that puts a stuck
  headball back onto the field. Because this tracker replaces the default one, that button was
  not being drawn anywhere.

### Bug Fixes

- A tracked world quest with no expiry timer, such as a lair, disappeared from the tracker while
  you were inside a delve or another instance, and came back when you left. This was named as a
  known issue in 1.12.0 and is the fix for it. The tracker was asking whether the quest is on the
  map you are standing on, which nothing inside an instance can answer, and reading that silence
  as the quest being gone. It now keeps a quest it cannot get an answer about, rather than
  dropping it.
- Quest rows were taller than their contents needed, so a gap remained between them however far
  down you turned Block Spacing. The tracker was reserving the full height of the quest icon for
  the title line alone and then stacking the objectives underneath it. A row is now as tall as
  the taller of its two columns. Rows with no objectives are unchanged, and so are rows at larger
  font sizes, where the title already fills that space. Reported and fixed by Rubio9.

### Known Issues, and what is next

- The bonus objectives HUD does not appear inside a delve. It looks for a marker that this season
  moved, so it never starts counting, and everything else about the HUD is working behind that.
  It is off by default, so you have only seen this if you turned it on. This is the next thing
  being fixed.
- The Endeavors section stays empty in places where the default tracker lists a monthly activity.
  This is older than this update rather than new in it, and it is being worked on next as well.

### Notes

- A button that can cast a spell is a protected frame, so while one is on screen the tracker
  cannot resize or re-anchor itself during combat. That has always been true for anyone tracking
  a quest with a usable item. From this update it also begins the first time you enter a scenario
  that hands you a spell, and it lasts until you reload. The button stays clickable throughout,
  and it comes back on its own if the spell goes away and returns during a fight. If you would
  rather these buttons were never drawn, `/eqot disable ScenarioSpells` stops them from the next
  render, and a `/reload` after it also clears the combat restriction above.

## [1.12.0] - 2026-08-21

Answers a report from Souseiseki87 about the World Quests panel, and about information that
goes missing during scenarios, delves and the events that borrow the scenario panel.

### New Features

- The tracker now draws the extra bars and status lines the game's own tracker shows during
  world events, delves and scenarios. Because this tracker replaces the default one, those
  were not being shown anywhere at all. A new "Show event and scenario widgets" option on the
  Tracker tab turns them off.
- Scenario countdowns are shown again, under the stage banner, where the default tracker puts
  them. The Curse Surge on The Coiled Isle is one of these.
- A delve's tier is on screen again. The changelog for 1.9.1 said it would come back and this
  is that.
- Objectives that report a percentage or a running total now draw a filled bar instead of a
  plain line of text, the way the default tracker does. Applies to quests, World Quests,
  achievements and scenario objectives. A new "Show progress bars" option turns it off. An
  objective that is really a yes or no, such as 0/1, stays as text.
- The group finder eye now appears on ordinary quests that can form a group, not only on World
  Quests. The default tracker has always shown it on both.

### Bug Fixes

- The World Quests section filled up with quests from other zones. The tracker was walking up
  the map hierarchy without a limit, which reaches the whole continent within two steps, and a
  continent lists every world quest in progress anywhere on it. It now stops at the zone.
  Reported by Souseiseki87.
- World quests in your current zone were sometimes not listed, even while you were standing in
  the quest area. The game files those quests against the zone, and reports none at all for the
  smaller maps inside it, so standing in a cave or a building meant an empty list. The tracker
  now asks the zone around it, and only when the map you are on lists nothing of its own.
  Reported by Souseiseki87.
- A tracked world quest with no expiry timer, such as a lair, disappeared from the tracker. It
  was being treated as an expired quest that had not been cleaned up. Having no timer and
  having run out of time are not the same thing, and the tracker now checks whether the quest
  is still on the map or still in your log before dropping it.
- Known, and the next thing being fixed: inside a delve or another instance, a tracked world
  quest that has no expiry timer drops off the list until you leave, and comes back on its own
  once you are outside. The tracker asks whether the quest is on the map you are standing on,
  and inside an instance nothing can answer that, so it reads as gone. Nothing is lost while it
  is hidden.

## [1.11.1] - 2026-08-20

A hotfix for two quest tracker problems, one of them introduced by 1.11.0.

### Bug Fixes

- Opening the world map could put a line in your chat naming this addon next to a game function
  called Button:SetPassThroughButtons. It affected anyone with "Hide tracker when world map is
  open" switched on, and it was new in 1.11.0. The tracker was hiding itself from inside the
  game's own map code, and now waits a moment and does it just after instead. Reported by
  DrahgunFyre.
- "Show only quests in current zone" hid your quests while you were standing in a sub-area of
  the zone they belong to, such as a covenant sanctum, a building interior or a dungeon. The
  game files quests against the zone itself and reports none at all for those smaller maps, so
  the filter saw an empty list and hid everything. When the map you are standing on has no
  quests of its own, the tracker now asks the zone around it instead. Reported by RobSaab, and
  found with his help.
- Worth knowing, since it follows from the same change: inside a dungeon or another instance
  that has no quests of its own, the tracker now lists the quests for the zone around it
  rather than reading empty. You are still in that zone, just inside something within it. A
  map that already showed quests is not affected in any way.

## [1.11.0] - 2026-08-19

Every language complete, and a long round of fixes from a full audit of the addon.

### New Features

- Scheduled quests are their own filter category. Retail has a fourth kind of quest reset
  that this addon did not recognize, so Special Assignments and some meta quests carried no
  category at all, filtered as normal quests, and sorted above weekly ones with nothing
  naming them. They now have their own checkbox and their own place in the Type sort.

### Bug Fixes

- Manual sort dropped a quest one row below the gold line it had just drawn, on every
  downward drag. Nudging a quest into the gap just below itself, which the line drew as no
  change, quietly moved it down one, so repeated drags walked it steadily to the bottom.
- Starting combat mid drag kept the tracker glued to the cursor for the rest of the fight,
  then saved wherever the cursor happened to end up as its new position.
- Hiding the tracker and then entering combat could leave it hidden: with a quest item
  button on screen, the toggle silently did nothing until the fight ended.
- The Recent sort was the same as sorting by title for every quest accepted before the
  current session, and went back to that after every reload.
- Expanding a section near the bottom of a long tracker looked like nothing happened,
  because its rows landed below the visible area. The section now scrolls into view.
- A list that got shorter, such as the World Quests area after untracking one, left blank
  space where the rows used to be until you scrolled back up.
- Quest titles colored by difficulty did not recolor when you leveled up.
- Section header bars stayed a fixed height whatever the Header Size Offset was set to, so
  large text spilled outside the bar.
- Abandoning a quest from the row menu did nothing and said nothing when it could not be
  done, most often because you were in combat. It now tells you why.
- Clicking Abandon, Focus or Pop Out no longer risks acting on a stale quest.
- The scroll bar still worked while the tracker was invisible in combat, so a click in the
  empty gutter scrolled a tracker you could not see.
- The mouse wheel stopped working over the World Quests area during combat, which it never
  needed to.
- The options window scale slider reported sizes the window could not actually take.
- Classic: shift clicking a quest in the quest log to link it in chat also toggled whether
  it was tracked.
- Classic: the tracker's own quest order grew without limit and was never trimmed.
- Classic: the World Quest and Scenario Bonus options appeared with nothing behind them.
- The two color settings that do nothing until another setting is on now dim to say so.
- The Quest Complete Sound list reads None in your own language.
- The reward tooltip rebuilt itself two and a half times a second, for as long as you hovered
  a quest whose rewards had not finished loading.
- Moving between two quests whose rewards were still loading could leave the second one
  showing no rewards at all until you moved away and hovered it again.
- Pressing Cancel on the Quest Title Color Override left "Use title color for completed
  quests" looking available when it was not.
- Hiding the scenario bonus display while hovering its reward icon could strand a tooltip on
  screen.
- A quest log that had not finished loading could drop the times quests were first seen,
  which marked quests you already had as new for an hour and put them wrong in the Recent
  sort.

### Improvements

- Every language is now fully translated. German, French, Korean, Russian, Simplified Chinese
  and Traditional Chinese all cover the whole addon, including the new scheduled quest filter.
- Turning one module back on after `/eqot disable all` now works. It reported success and
  changed nothing, which defeated the purpose of the tool.
- `/eqot status` no longer stops halfway if one part of the addon fails to report.
- Reset all settings now also clears safe mode, so an addon left switched off by
  `/eqot disable all` and forgotten about comes back.

## [1.10.0] - 2026-08-18

German, and it is the most complete translation the addon has.

### New Features

- German. The tracker and its options panel now read in German on a deDE client, covering 386
  of the addon's 390 phrases, which is the most complete translation the addon has.
  Contributed by Stonetwist.

## [1.9.1] - 2026-08-18

Two fixes for errors users reported this addon being named in.

### Bug Fixes

- Scenarios where the game supplies its own display block, which includes delves, now draw the
  addon's own stage banner instead of hosting it. Hosting it meant registering against a widget
  set the game shares with its tooltips, and that was reported breaking the next tooltip to
  close with widgets on it, with an error naming this addon that lasted until the next reload.
  Inside a delve the banner shows the stage and the delve name in the addon's own artwork now,
  and the delve tier that the game's block used to show is not drawn. Getting the tier back
  onto the banner is being worked on and is planned for the next update. The scenario banner
  font size, text shadow and alignment settings apply in these scenarios now, where before
  they did nothing. Reported on Discord.

- Blizzard's own tracker is hidden one frame after it tries to show itself now, rather than
  from inside the code that showed it. Hiding it from there could leave this addon named on a
  blocked action from Blizzard's world map quest pins, reported as "tried to call the protected
  function Button:SetPassThroughButtons()" off a stack carrying none of this addon's code. The
  tracker is still hidden, in combat as well as out of it. Reported by AIR.

## [1.9.0] - 2026-08-17

Traditional Chinese, and the zone filter hides what it says it hides.

### New Features

- Traditional Chinese. The tracker and its options panel now read in Chinese on a zhTW client,
  covering 385 of the addon's 389 phrases, which is the most complete translation the addon
  has. Contributed by BNS333.

### Bug Fixes

- Retail: "Show only quests in current zone" now hides the quests that are not in your zone.
  It had been hiding a quest only when the game could hand back a map pin for it, so on a
  sixteen quest log standing in The Coiled Isle it removed two quests and left fourteen, only
  two of which were actually in the zone. Quests that have no location at all, such as
  profession, battleground and meta quests, are hidden by this filter now as well, since they
  are not in your zone either. In a place that has no quests of its own, such as a capital city
  or inside a dungeon, the tracker reads empty while this setting is on. The setting is off by
  default and is unchanged on Classic Era and TBC Anniversary,
  which decide this a different way.

### Improvements

- The About tab credits Keriaovo for the Simplified Chinese translation and BNS333 for the
  Traditional Chinese.
- The description under the Questie option is more precise about what hiding Questie's tracker
  does and does not change.

## [1.8.0] - 2026-08-16

Classic Era and TBC Anniversary now keep their own tracked quest list.

### Bug Fixes

- Classic Era and TBC Anniversary: the tracker now keeps its own list of which quests you are
  tracking, rather than using the game's. The game only lets you watch five quests at a time and
  puts a red error on screen for the sixth, so "Show only tracked quests" could never show more
  than five of your log however you set it. There is no limit now, and shift clicking in the
  game's own quest log still tracks and untracks exactly as it did, with its checkmarks showing
  the tracker's list rather than the game's shorter one.
- Classic Era and TBC Anniversary: "Auto-track accepted quests" works. It had been shipping turned
  on and doing nothing at all, because this game version has no function for it and the five quest
  limit made the obvious substitute worse than useless.
- Classic Era and TBC Anniversary: "Show only tracked quests" now ships turned off. Until this
  update no character on these game versions had a tracked list of their own, so switching the
  filter on by default would hide a quest log nobody had chosen to filter. If you had deliberately
  left the setting on, it will be off once after this update and you can simply turn it back on.
  Retail is unchanged.
- Classic Era and TBC Anniversary: a quest that comes with a usable item now puts that item on
  the tracker as a button, so you can use it without digging through your bags. The button, its
  cooldown and its range check were all there already, switched off by a check for a function
  that only exists on retail.
- Classic Era and TBC Anniversary: tracking or untracking a quest in Blizzard's own quest log now
  updates the tracker straight away. It used to take a reload, because this game version
  announces nothing at all when the watch list changes.
- "Search on Wowhead" now opens the site for the game version you are playing, and in your own
  language where Wowhead has one. On Classic Era and TBC it was opening the retail page, where
  the same quest number is a different quest or nothing at all.
- Scrolling the tracker with the mouse wheel during combat could put a blocked action error on
  screen, on any game version, whenever a quest with a usable item was on the tracker. The wheel
  now does nothing until combat ends, which is as much as the game permits there.
- Quest progress now refreshes when you close a bank, mailbox, vendor, trade or auction window.
  The game only announces a quest item arriving when you loot it, so taking five of eight out of
  the bank left the tracker reading three of eight until something unrelated came along.
- Classic Era and TBC Anniversary: with another quest addon loaded, the tracker could come up
  empty after logging in and stay that way until you ran a command or changed a setting. That
  addon replaces one of the game's own quest tracking functions a few seconds into login, and the
  tracker was still reading the old answer. It no longer reads that function at all.
- Classic Era and TBC Anniversary: tracking and untracking from the tracker's own row menu no
  longer write into another quest addon's saved data, because neither one calls the game's
  tracking functions any more.
- Classic Era and TBC Anniversary: turning "Auto-track accepted quests" off and then accepting a
  quest could quietly switch every other quest in your log to untracked, for good. If you then
  turned "Show only tracked quests" on, the tracker came up empty with no way back but tracking
  each quest by hand. The same thing could happen if you accepted a quest while the tracker was
  hidden by one of the visibility rules.
- Hiding another quest addon's tracker now takes effect on its own. It could need the setting
  toggled off and on again, because the tracker gave up looking for that addon's frame before
  the addon had built it.
- Retail: daily and weekly quests could have been tagged as the wrong kind on a client that
  reports quest frequency the older way. No live client does, so nothing was mis-tagged in
  practice.

### Improvements

- Section headers now always show both numbers when "Show the visible / total count on section
  headers" is on, so a section with nothing filtered out reads 14/14 rather than dropping to a
  bare 14. The count no longer changes shape depending on what is hidden.

## [1.7.0] - 2026-08-15

Simplified Chinese.

### New Features

- Simplified Chinese. The tracker and its options panel now read in Chinese on a zhCN client,
  covering 380 of the addon's 387 phrases. The seven still in English are the Questie
  coexistence strings and the two Classic focus hints, which are untranslated in every
  language. Contributed by Keriaovo, over the Discord.

## [1.6.1] - 2026-08-13

A fix for the tracker coming up empty on Classic Era and TBC Anniversary.

### Bug Fixes

- Classic Era and TBC Anniversary: the tracker could come up completely empty after logging in
  or reloading, and stay that way until you changed any setting or ran a command. The game
  reports every quest as untracked for a moment during login, and with "Show only tracked
  quests" on, which is the default, that hid the entire quest log. Nothing asked again
  afterwards, so it stayed hidden. The tracker now re-reads the watch list a second later when
  it sees a full quest log with nothing tracked in it, which is not a state this game version
  produces on its own. A quest whose tracked state cannot be read yet is also shown rather than
  hidden, instead of being treated as untracked.

## [1.6.0] - 2026-08-13

Focus a quest on Classic Era and TBC Anniversary, and a fix for overlapping controls on the
Appearance tab.

### New Features

- Classic Era and TBC Anniversary: clicking a quest's icon in the tracker now focuses that
  quest, and clicking the icon again clears it. The focused quest's title is tinted so you can
  see at a glance which one you picked. Retail is unchanged, because it already marks the
  super-tracked quest with its own artwork.
- Classic Era and TBC Anniversary: if Everything Quests is also installed, focusing a quest
  drops a TomTom arrow on it, and a quest that is ready to hand in points at the person who
  takes it rather than at the place you farmed it. The arrow clears itself when you turn the
  quest in or abandon it. The tracker on its own carries no quest coordinates, so without
  Everything Quests and TomTom the focus is the tint alone.
- Classic Era and TBC Anniversary: Focus and Unfocus are in the right-click row menu too, in
  the same place they sit on retail.
- Other addons can follow the focused quest through a new `AddFocusListener` call on the public
  API, alongside the existing `AddMenuItem` and `AddHeaderIcon`.

### Bug Fixes

- Appearance tab: several color pickers overlapped the checkbox beside them, so "Show header
  bars" ran into "Bar Color" and the zone bar's "Background" ran into "Background Color". The
  color pickers now measure the checkbox label they sit next to instead of assuming a width.
  This was worst in French and Russian, where the affected labels are around half again as wide
  as the English ones.

### Changed

- Classic Era and TBC Anniversary: with Split quest click on, left-clicking a quest's title
  opens the quest log and left-clicking its icon sets the focus. Left-clicking anywhere on the
  row used to open the quest log. With Split quest click off the whole row sets the focus and
  the quest log is reached from the right-click menu, which is how retail already behaves.

## [1.5.2] - 2026-08-11

Two fixes for quests going missing from the tracker, and zone progress for the new 12.1 zone.

### Bug Fixes

- A possible fix for quest markers sometimes drawing as a square instead of the round icon.
  Tracker rows get recycled as your quest list changes, and a row that had previously drawn a
  world quest handed on the crop it was using for the world quest ring, so the next quest to
  reuse that row drew its marker through the wrong window. That matched every reading taken
  while it was happening. It was never reproducible on demand, so this is reported as a likely
  rather than a confirmed fix. It turned up most often shortly after logging in and cleared on
  a reload, so if you still see it, please say so.
- "Only current zone" no longer hides quests that are not in any zone. Midnight groups the
  quest log into categories such as Battlegrounds, Dungeon, Professions and Ritual Sites, and
  those quests have no location on any map. The filter was reading "not on this map" as
  "somewhere else" and hiding them, which with that setting turned on could leave the Quests
  section nearly empty. Quests the game can point you to somewhere on the map are still
  hidden, which is what the setting is for.

### Improvements

- The zone progress bar now covers The Coiled Isle, the zone added in patch 12.1.
- `/eqot status` reports more about the quest list: how many entries the game reports against
  how many the tracker read, how many quests it thinks are tracked against how many the game
  says are, and how many the game places in your current zone. Useful when reporting a quest
  that is missing from the tracker.

## [1.5.1] - 2026-08-11

A fix for a Lua error the world map could throw while this addon was loaded.

### Bug Fixes

- The tracker no longer causes the "secret value" Lua error that Blizzard's world map throws
  when you hover a point of interest. It drew its own tooltips on the game's shared tooltip
  frame, which left them carrying the addon's taint, and under Midnight's UI protection rules
  Blizzard's own map tooltip then failed while laying itself out. Every tooltip the tracker
  draws now goes on its own private frame and the shared one is never touched. That error names
  whichever addon last used the shared tooltip, so it can still turn up from something else,
  but the tracker is no longer one of them. Reported by caladorn.

### Improvements

- `/eqot status` now reports what the filters are actually set to and which rule rejected each
  entry, so a quest missing from the tracker can be traced to the setting hiding it instead of
  just showing a count. Useful when reporting a problem.

## [1.5.0] - 2026-08-08

EQ Objective Tracker now runs on Classic Era and Burning Crusade Anniversary. Classic support
is early and a work in progress, so expect rough edges and please report anything you find.
Retail behaviour is unchanged.

### New Features

- Classic Era (1.15.9) and Burning Crusade Anniversary (2.5.6) are now supported. The tracker
  draws your quests with zone subtitles, objective counts and progress, and everything built
  around them comes with it: eight sort modes, manual drag ordering, per-quest pinning, the
  filter list, section visibility and ordering, the card layout, all 42 fonts and the colour
  options, profiles, row tooltips and the row right-click menu.
- Blizzard's own quest watch list is suppressed on Classic, so you do not end up with two
  trackers on screen.
- If Questie is loaded, the tracker offers once to hide Questie's tracker, and that choice
  becomes a permanent toggle on the General tab. It hides the frame and nothing else. Questie's
  own settings and its tracked quests are left alone, and its own disable path is never used.

### Improvements

- The Classic builds track quests only. World quests, scenarios, achievements, endeavors and
  tracked recipes need APIs those clients do not have, so those sections simply do not appear
  rather than showing up empty. The zone progress bar stays empty for the same reason, and
  distance sorting does nothing there.
- Five new phrases came with the Questie option and are English-only for now, so French,
  Russian and Korean sit a little below their previous full coverage until they are picked up.

## [1.4.2] - 2026-08-07

French and Russian are complete.

### Improvements

- French and Russian now cover all 380 of the addon's phrases, up from 255 each, so every
  label, tooltip, message and command reply in the tracker and the options panel reads in your
  language. Translated by Zox and Malevi4. Korean is at 378 of the 380, the two outstanding
  being the World Quests tooltips reworded in 1.4.1.

## [1.4.1] - 2026-08-07

The World Quests section gets the space it was always meant to have and now lists your whole
zone, the font pickers show what each font actually looks like, and Korean covers nearly the
entire addon.

### Bug Fixes

- The World Quests section was squeezed to a single clipped row whenever the quest list was
  long. Quests were handed all the vertical space they asked for and world quests were left a
  68 pixel floor, so once your quest list filled the tracker the Maximum Height setting stopped
  having any say. That cap now applies first and the quest list takes the space that is left,
  which costs it only a scroll. A short world quest list still takes only the room it needs.
- Section headers showed an empty box where the expand marker belongs on a Korean client. The
  marker was an en dash, which the Korean game font has no glyph for, and it is a plain hyphen
  now. Reported with a screenshot by labrie75.

### Improvements

- The world quests in your current zone are now listed by default, rather than only the ones
  you have tracked yourself. Untick Auto-list current-zone world quests on the Tracker tab if
  you would rather see only what you track. If you had already turned that off, this update
  switches it back on once and you will need to untick it again.
- Ticking Set a custom World Quests height now starts at 200 pixels rather than 120, which is
  enough room to be worth turning on.
- The font pickers now draw every font's name in that font, both in the open list and on the
  closed dropdown, so you can tell the 42 bundled typefaces apart without applying one to find
  out what it looks like.
- Korean now covers 378 of the addon's 380 phrases, up from 256, so very nearly every label,
  tooltip and message in the tracker and the options panel reads in Korean. Translated by
  labrie75. The two still in English are the World Quests tooltips reworded in this release.

## [1.4.0] - 2026-08-06

The About tab now tells you what changed, where to get help, and who to thank.

### New Features

- The About tab now carries the full changelog, so what changed in every release can be read
  in game rather than on the addon page.
- A Thanks section on the About tab, crediting DrahgunFyre for the features, fixes and
  reports that shaped the tracker, and Zox, Malevi4 and labrie75 for the French, Russian and
  Korean translations that every non-English string in the addon comes from.
- A Discord link in the top left of the options window and on the About tab, alongside links
  to CurseForge, GitHub and the bug tracker. Clicking one offers the address as selectable
  text, since the game cannot open a browser.

### Improvements

- The About tab's command list now includes `/eqot unhide` and `/eqot importeq`, and lines its
  descriptions up in a column. Both were missing, and they are the two commands you need when
  something has gone wrong: nothing else brings back an entry you hid by shift-clicking it, or
  re-runs the Everything Quests import.

## [1.3.1] - 2026-08-06

Fixes for the right-click menu and the Everything Quests import that shipped in 1.3.0.

### Bug Fixes

- Importing your Everything Quests state now runs on every character. It previously ran only
  on the first character you logged into after installing, so every other character silently
  lost its pinned quests, hidden quests, collapsed sections and saved world quest watches.
- Abandoning a quest from the menu now confirms the quest you actually clicked. If the quest
  left your log while the menu was open it could offer to abandon a different one.
- The abandon confirmation now names the quest even when its details have not loaded yet,
  instead of showing a placeholder.
- `/eqot disable all` now switches off the right-click menu too. It stayed active, which
  defeated the point when using it to track down a fault.
- A star on a pinned quest now sits after the NEW tag rather than before it, matching
  Everything Quests.

### Improvements

- Addons adding their own icons to the tracker header can now remove them again, and can set
  where each one sits. Removing one previously left it on screen until a reload, and adding
  one back could move the others.

## [1.3.0] - 2026-08-06

Right-clicking a quest now opens a menu instead of just untracking it, and quests can be
pinned so they stay on the tracker no matter how you have your filters set.

### New Features

- Right-click a quest for a menu: pin it, track or untrack it, focus it, open it in the map
  and quest log, pop out its details, look it up on Wowhead, or abandon it. World quests get
  their own shorter menu. Achievements, professions and endeavors are unchanged, and still
  untrack on a right-click.
- Pin a quest to keep it on the tracker whatever your filters and "only show tracked" say. A
  pinned quest carries a star, and pinning one you had hidden unhides it.
- Other addons can add their own entries to the row menu and their own icons to the tracker
  header, so a companion addon can put its features where you expect them.

### Improvements

- Importing from Everything Quests now also carries your per-character state: pinned and
  hidden quests, which sections you had collapsed, and your saved world quest watches. Only
  your settings came across before.
- `/eqot status` reports how many quests are pinned.

## [1.2.0] - 2026-08-05

A correctness pass over the whole addon, following a full read of the code. Most of what
changed is settings and saved state that could be lost or quietly ignored, so day to day the
tracker behaves as it did.

### New Features

- `/eqot unhide` brings back every entry you have hidden by shift-clicking it. Hiding was
  previously one way, short of resetting the whole profile.

### Improvements

- Quest icons are drawn at their full size, so the icon fills its ring instead of sitting
  small inside it.
- Importing from Everything Quests now carries the zone progress bar's styling as well as its
  position: bar texture, bar color, border color, zone name color, count color and font.
- Several internal caches are now pruned as you play, instead of growing for a whole session.
- `/eqot status` reports how many entries are hidden, and which sections they came from.

### Bug Fixes

- Reset to Defaults on the Appearance tab no longer switches off a configured zone progress
  bar, or pulls a docked one back out into a floating bar. It restyles the tracker, which is
  what it says it does.
- Canceling the color picker no longer writes a value. Opening Quest Title Color Override
  and pressing Escape used to turn every quest title flat white and silently switch off
  coloring by difficulty. Closing the options window part way through a pick is covered too.
- World quests you tracked by hand are no longer dropped from the saved watch list, so they
  are still tracked when you log back in.
- Bonus objectives reset on leaving a delve, instead of carrying the previous run's progress
  into the next one.
- Quest sounds stop as soon as the setting is switched off, rather than only after a reload.
- Hiding an entry now keeps it hidden. It could previously come back under a different
  section.
- A quest that turns out to be Legendary now takes the matching card tint, not just the
  matching icon.
- Blizzard's quest log no longer opens on a quest you did not select.
- The tracker no longer resizes its contents while you are in combat.

## [1.1.0] - 2026-08-04

Richer tracker tooltips, and a pass over the whole options panel: controls that do nothing
right now are dimmed instead of looking active, related settings are grouped together, and a
number of labels and tooltips that described the wrong thing have been corrected.

### New Features

- Hovering a quest in the tracker now shows its objectives and its full rewards: money,
  currencies, and items with an item level comparison against what you have equipped.
  Previously it showed only the quest name and a note about clicking.
- Hovering a world quest additionally shows its faction and how long is left, with the time
  colored by how close it is to expiring, matching the countdown on the row itself.
- A control that only applies while another setting is on is now dimmed while that setting
  is off, so it is clear at a glance which settings are actually in effect.
- Each of the eight sort orders now explains what it sorts by on hover.
- The zone progress bar has a Background Color of its own. Left unset it keeps the plain
  black fill that fades slightly once the bar is locked.
- The Scenario Bonus Objectives group has a Test button, so the HUD can be positioned and
  sized without waiting to be inside a scenario or delve.

### Improvements

- The zone progress bar's settings are all in one place. Its two switches moved from the
  Tracker tab to join its styling on the Appearance tab.
- Hide scroll bar moved to the Appearance tab, at the top of the scroll bar settings it
  turns off, rather than sitting two tabs away from them.
- Buttons, tabs, dropdowns and color swatches now respond to the mouse.
- Color settings line up in a column, and the whole row is clickable rather than just the
  small swatch.
- A dropdown list marks the setting you are using, opens scrolled to it, and opens upward
  when there is no room below.
- Control text is white throughout instead of gold.
- Spacing around section headings is consistent across all four tabs.
- Show only watched quests is now Show only tracked quests, matching the word the game and
  the rest of the addon use, and its tooltip explains what it hides.
- Show tracked / total on the Quests & Campaign headers is now Show the visible / total
  count on section headers, which is what it has always done.
- The click hint has been removed from quest and world quest tooltips. It described only
  half of what a click does once Split quest click is turned on.

### Bug Fixes

- Canceling the color picker no longer writes a color. Opening an unset color and
  pressing Cancel or Escape used to save white, which turned every quest title white and
  silently stopped difficulty coloring from applying.
- Options Window Scale can no longer push the window's tabs and close button off the top of
  the screen, and the window is kept on screen if dragged to an edge.
- The section visibility tooltips said they hide a section when the box shows it.
- Reset all settings said only the active profile was affected. It also clears the Options
  Window Scale, which every character shares, and this character's collapsed sections and
  hidden entries. The confirmation now says so, and both reset dialogs mention the reload.
- The Appearance tab's Reset to Defaults no longer changes two settings on the Tracker tab.
- Quest Title Color By Difficulty and Show zone label under quest titles could not be
  clicked by their labels, unlike every other checkbox.
- Reset filters to defaults no longer turns Show only tracked quests back on.
- Dropdown lists follow the options window scale, and a list or color picker left open no
  longer floats over the game world after the window is closed.
- The Maximum height slider had no effect while a custom World Quests height was set, with
  nothing to indicate it.
- Creating a profile with an empty name closed the dialog without creating anything.
- Pressing Enter on a confirmation dialog opened the chat box behind it.
- The section reorder arrows kept naming the previous section after a move.
- Filter tooltips read "Show or hide world quests entries in the tracker."
- The tracker no longer rebuilds twice every time a checkbox or color is changed.

## [1.0.0] - 2026-08-03

Out of beta. The options panel has been rebuilt to match Everything Quests control for
control, so moving between the two addons no longer means learning a second layout.

### Improvements

- The options window is rebuilt throughout: wider, laid out in two columns, and restyled to
  match Everything Quests. Dropdowns, buttons, sliders, color swatches and section headers
  all follow the same look now.
- Sort order is a row of buttons instead of a button you had to click through to find the
  mode you wanted. All eight modes are visible at once.
- Section order uses arrows, and section visibility is a plain checkbox list, so reordering
  and hiding are no longer tangled together in one row.
- The Sections tab is gone. Everything on it now lives on a new Tracker tab, alongside the
  tracker settings that used to be spread across General. The tabs are General, Tracker,
  Appearance and About.
- Quest sorting by type is available, ordering weekly above daily above normal.
- Font outline offers the three monochrome options as well, for six in total.
- A new Options Window Scale slider resizes the options window itself.
- Wording throughout the panel now matches Everything Quests, which also means far more of
  it arrives already translated. French and Russian cover 72% of the addon's phrases and
  Korean 66%, up from 44%.
- Many controls gained explanations on hover, and existing ones were reworded to match.

### Bug Fixes

- Reset all settings now genuinely resets everything. The tracker's size and position, any
  collapsed or hidden sections, and the options window scale all return to their defaults;
  previously they survived the reset. Your tracked world quests are deliberately left alone.
- Sliders no longer quietly rewrite a saved value that sits outside their range simply
  because you opened the tab they live on.
- Picking an option from a dropdown stores the setting itself rather than the label shown on
  screen, so dropdowns keep working correctly in every language.
- On-panel description text no longer overflows the window; explanations are on hover.

## [0.7.1] - 2026-08-02

Fixes to the drag ghost and to how equipment slots are named, found by comparing notes with
Everything Quests after v0.7.0 shipped.

### Bug Fixes

- The drag ghost is now genuinely see-through, so you can read the quest you are dropping
  onto. It had a gold outline but a solid interior, which hid the row underneath.
- The drag ghost is now the right width when the tracker is scaled. It was sized in the
  row's own space rather than the screen's, so it came out too narrow on a scaled-up
  tracker and too wide on a scaled-down one.
- Equipment slot names in the quest reward tooltip now come from the game itself, so they
  appear in your language and match the wording on the item tooltip you are comparing
  against. They were previously an English list that only ever showed English.

### Notes

- Three slot names change wording slightly to match the game's own terms.
- The locale check used by the release build now understands the game's numbered format
  placeholders, so a translation that reorders them is no longer reported as an error.

## [0.7.0] - 2026-08-02

The tracker speaks more than English now.

### New Features

- Translations. The addon is partly translated into French, Russian and Korean, and picks
  the language up from your game client automatically. Anything not yet translated shows in
  English on its own, so a partial translation is never a broken one.
- `Locales/` holds the phrase list and one file per language. Adding or correcting a
  translation is a matter of editing the file for that language, and adding a new language
  is a matter of copying one.

### Improvements

- Every dropdown in the options panel now keeps the setting it saves separate from the text
  it shows. Picking an option stores the same value whatever language you play in.
- The Sort button reads Sort: Zone rather than Sort: zone, and the sort names translate with
  the rest of the panel.

### Notes

- A handful of labels changed capitalization to match Everything Quests exactly, such as
  Font Size and Border Color. This is what lets the two addons share translations.
- Fonts, status bar textures and sound names are deliberately left untranslated. Your
  profile stores them by name, so translating them would silently reset your choices.

## [0.6.0] - 2026-08-01

The last of the display options from Everything Quests.

### New Features

- Show a quest's level in front of its title, as [60] Title. Off by default.
- Show a quest's ID after its title, which is handy when reporting a bug. Off by default.
- A NEW tag on quests accepted in the last hour. On by default.
- Split quest click: click a quest's icon to focus it, click its title to open the quest log
  instead. Off by default, so a click anywhere on the row still focuses the quest.
- A cogwheel at the top-right of the tracker that opens the options panel. On by default,
  and it can be turned off under General.

### Notes

- The level, ID and NEW tag appear on quests and campaign quests only, matching Everything
  Quests. Achievements, professions, endeavors and world quests are unaffected.

## [0.5.0] - 2026-08-01

Bringing your setup with you. Settings can now live in named profiles, and if you already run
Everything Quests your tracker settings come across on first install.

### New Features

- Distance sorting. Pick Distance under Sorting on the General tab and quests order by how
  close their objective is, re-sorting as you move. Quests ready to hand in sort by where you
  hand them in, rather than dropping to the bottom of the list.
- Profiles. Keep separate setups and switch between them from the General tab, with a New
  profile button that starts from a copy of your current settings. Profiles are shared across
  all your characters.
- Reset all settings, which returns the active profile to defaults behind a confirmation.
- Everything Quests settings are imported automatically the first time this addon runs, if
  Everything Quests is installed. Position, size, fonts, colors, filters, section order,
  sorting and your manual quest order all come across. Nothing is imported over an existing
  setup, and `/eqot importeq` runs it by hand if you want it later.
- `/eqot status` reports distance sorting state, and whether an Everything Quests
  configuration was found and imported.

### Notes

- Switching, creating or resetting a profile reloads the interface, matching Everything
  Quests.
- The profile list is sorted by name. The library underneath returns it in no particular
  order, which meant it could rearrange itself between sessions on its own.

## [0.4.0] - 2026-08-01

Put the quests in whatever order you want them.

### New Features

- Manual sorting. Pick Manual under Sorting on the General tab, then drag any quest or
  campaign quest to where you want it. A gold line shows where it will land, and the order
  survives logging out. Quests you are not currently showing keep their place in the order,
  so filtering the tracker and rearranging it no longer discards the rest.
- `/eqot status` reports how many quests carry a manual position and how many of those are
  still in your log.

### Notes

- Only quests and campaign quests can be dragged, matching Everything Quests. The drop line
  stays inside the section you picked the quest up from, since a quest cannot move between
  Campaign and Quests.
- The dragged quest is shown on a translucent panel with a gold edge, so the row you are
  dropping it onto stays readable underneath it. Everything Quests draws that panel opaque,
  which covers the row you are aiming at.

## [0.3.0] - 2026-08-01

Getting the tracker out of your way without missing anything. It can now hide itself in
combat, in instances and while the map is open. Quests carrying a usable item get a button
on their row, newly discovered and completed quests get popups, and bonus objectives get
their own movable HUD. Two separate causes of a blocked-action error around the world map
are also fixed.

### New Features

- Bonus objectives HUD, off by default. A small movable checklist of the extra bonus
  objectives that appear during some scenarios and delves, so their rewards are not
  missed. Inside a delve it follows the bonus loot mechanics as well. Drag it anywhere,
  right-click to lock it or reset its position, and size it with its own scale slider.
  Turn it on under General, Scenario Bonus Objectives.
- Hovering a bonus objective's reward icon shows what that step pays out, with each item's
  level and how it compares against what you have equipped.
- Usable quest items now appear as a button on the row of any quest that carries one, with
  its charges, its cooldown, and a tint while the target is out of range. Only rows that
  have an item pay for the space.
- Popups for newly discovered quests and for quests that can be handed in remotely, drawn
  at the top of their section and counted in its header. On by default.
- Accepted quests are now tracked automatically, matching the default UI. On by default.
- Visibility rules: the tracker can hide itself during combat, inside instances, during a
  Mythic+ run, and while the world map is open. Each is its own toggle.
- The zone progress bar can be docked into the tracker as an ordinary section instead of
  floating, and reordered along with the rest.
- Zone progress bar appearance options: bar texture with a live preview of the artwork,
  bar color, scale, font, zone name and count colors, background, border and border color.
- `/eqot bonushud` reports what the bonus objectives HUD can see, and `/eqot bonushud test`
  draws a sample so it can be positioned without being in a delve.
- `/eqot modules`, `/eqot disable <name>` and `/eqot enable <name>` switch individual parts
  of the addon off for a session, to narrow a fault down to one of them. `/eqot disable
  all` is a safe mode that turns off every optional part at once.

### Bug Fixes

- Opening the world map in combat could produce a blocked-action error naming this addon,
  from a stack containing none of its code. Two separate causes are fixed: the options
  window no longer registers for Escape-to-close through the list the panel manager reads
  by name, and the world quest group finder check now resolves off the render path.
- Blizzard's tracker could reappear beside this one for the rest of a fight, because the
  re-hide stood down while in combat. It now runs in combat as well.
- The tracker no longer drifts across the screen as its scale changes. Positions are
  stored in screen units, and a position saved under the old units is converted once.
- The floating zone progress bar no longer drifts as its scale changes, for the same
  reason.
- Turning the scroll bar skin back off could erase the thumb outright rather than restore
  it, where the stock thumb was neither an atlas nor a plain texture. A thumb whose width
  was read before it had been sized also never got that width back.
- An endeavor requirement beginning with a negative number lost its minus sign.

### Improvements

- The tracker is now hidden outright rather than only faded wherever the game allows it.
  In the one case where it can only fade, it no longer swallows clicks, tooltips or the
  mouse wheel.

### Notes

- Blizzard's tracker sub-modules are no longer silenced. Doing that meant writing to
  eleven of its frames, which feed the quest marker system, and Everything Quests has
  never done it.

## [0.2.0] - 2026-07-28

A large step toward the parity needed before Everything Quests can drop its own tracker
and depend on this one. The appearance options, the world quest area, professions,
endeavors and the full scenario and delve display are all ported across.

### New Features

- Title colors: difficulty coloring can now be turned off, titles take an explicit
  color override with a Clear button to undo it, and either titles or section
  headings can use your character's class color.
- Completed entries can use the title color instead of green. This applies to
  finished objective lines as well as titles, so quests, world quests and
  achievements all follow the same setting.
- Card row layout: each entry is drawn on its own bordered panel, with separate
  background and border colors, adjustable border thickness and padding.
- Cards can be tinted by type, giving campaign, legendary, dungeon and raid entries
  their own color. Instance types take priority over storyline ones.
- Section header bars: an optional gradient bar behind each heading, in horizontal
  or vertical style, with its own color, height, and feathered edges.
- Scroll bar skinning: a track background with its own color, a flat single color
  thumb with adjustable color and width, and options to hide the end arrows or the
  scroll bar entirely. Hiding the bar gives its gutter back to the text.
- `/eqot status` now reports the scroll bar's live state, including which thumb
  widget the current client actually uses.
- World quests now render in their own capped, separately scrolling area pinned above
  or below the quest list, rather than as an ordinary section. Its share of the
  tracker is capped, and the quest sections are given their space first, so a long
  world quest list can no longer push quests off screen. The cap is adjustable, or it
  can be replaced with a fixed height.
- Optionally list every world quest on your current map without tracking each one.
- Tracked profession recipes are now shown, with their required reagents and how many
  of each you hold. Reagent counts sum every quality tier, so a stack of nothing but
  rank two or rank three still counts toward the total. Reagents whose amount depends
  on choices made in the crafting window show their range instead of a false total. A
  recipe tracked both normally and as a recraft gets a row for each.
- Endeavors are now tracked, showing each activity and its requirements. Completed
  requirements follow your complete-entry color like every other section, rather than
  being locked to green.
- Tracked world quests now survive logout. Blizzard drops world quest watches between
  sessions, so they are saved per character and restored shortly after login, once the
  world quest data exists. Expired ones are pruned rather than restored, and quests the
  game auto-watches as you walk past are not saved.
- Simplify tracked achievements: show only the criteria you have not finished yet.
- Keep focused quest after relog, on by default. With it off, the waypoint arrow is
  cleared shortly after you log in. Reloading and changing zone never disturb it either
  way.
- Opening the flight map highlights the flight point nearest your focused quest.
- A sound plays when a quest becomes ready to turn in, with 27 voices to pick from and
  a preview when you choose one. On by default, and it can be turned off.
- Everything Quests' seven status bar textures are bundled and offered through
  LibSharedMedia, so they are available to other addons as well.
- Zone progress bar, off by default. Shows how much of the current zone's questlines you
  have finished, as a movable bar you can drag anywhere, with right-click to lock it or
  reset its position. Standing in a capital shows the surrounding zone's progress.
- World quests that support it now carry a Find Group button, which opens the Premade
  Group Finder for that quest. It only appears where a group can actually be made for
  the quest, so most rows will not show one.
- Scenarios, delves, dungeons and battlegrounds now show their current stage and its
  criteria, with progress counts and completion. The content type is worked out from the
  scenario type, texture kit and difficulty together, so Ritual Sites are told apart from
  Delves and Follower Dungeons from ordinary ones, and it is shown in the entry's tooltip.
  Unreleased steps that report an internal build string in place of real criteria text no
  longer show that string. Scenarios draw in their own area pinned above the quest list
  rather than scrolling with it, so the rest of the tracker moves down to make room.
- The scenario banner, with its stage artwork, the content type above the instance name,
  the final-stage filigree on the last stage, and the themed tint some scenarios carry.
  Where a scenario supplies its own display widgets, those replace the banner as they do
  in the default tracker. Criteria that track a percentage draw a progress bar.
- Appearance options for the scenario banner: its own text shadow with color and
  distance, kept separate from the tracker's text shadow, plus banner alignment, banner
  text size and criteria text size.

### Bug Fixes

- World quests now show the quest type on their marker, matching Everything Quests and
  the default tracker: a map pin ring, which brightens while super-tracked, with the
  pet battle, profession or other type icon on it. They previously showed the quest's
  reward instead, which also meant the icon visibly changed as reward data loaded, most
  noticeably when listing every world quest in the zone at once.

### Improvements

- A finished progress bar now reads as its label alone. The tracker was still showing
  the count beside it, so a completed bar read as "100/100 Rescued Villagers" where the
  default tracker and Everything Quests both show just the label.

### Notes

- Entry spacing has a 4px floor while the card layout is on. Below that, adjacent
  card borders touch and a list reads as one merged card.
- World Quests no longer appears in the section reorder list, because a pinned region
  has no position within the scrolling run. Its Top or Bottom placement, and its
  show and hide toggle, moved to the World Quests group on the Sections tab.
- Turning the solid color thumb back off restores the original scroll bar thumb.
  Everything Quests only restores an atlas-based thumb, so where the stock thumb is a
  plain texture it stays stuck as a solid block until the UI is reloaded.

## [0.1.0] - 2026-07-26

First milestone. Not yet released.

### New Features

- Replaces the default objective tracker with a movable, resizable frame that
  remembers its position, size, and collapsed sections across sessions.
- Tracks quests from the quest log, with objective progress, completion state,
  and super-tracking on left-click.
- Section headers show visible and total counts and collapse on click.
- Options panel and slash commands: `/eqot`, plus `lock`, `unlock`, `reset`,
  `toggle`, `status`, `debug`.
- Separate Campaign and Quests sections.
- Tracks watched world quests with their reward icon and a colored expiry countdown.
- Tracks achievements with their criteria and progress bars.
- Filter by quest type: campaign, daily, weekly, normal, and this zone only.
- Sort by zone, title, status, level, or recently added.
- Shift-click a row to hide it from the tracker.
- Appearance options for text and frame: font through LibSharedMedia with 42 bundled
  fonts, size, outline, title and header size offsets, text shadow with its own color
  and distance, tracker scale, line and header spacing, section header and divider
  colors, and a background and border with colors and thickness.
- Every option carries a mouseover description.

### Notes

- Retail only for now. The architecture gates flavor differences at load time, so
  Classic support is additive.
- World quests render as an ordinary section. The capped, separately placed region
  from Everything Quests is not in this milestone.
- Professions, scenarios and quest-item buttons are not in this milestone.
