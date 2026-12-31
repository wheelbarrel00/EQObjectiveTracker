-- Locales/enUS.lua
-- Default locale + source-of-truth phrase list for EQ Objective Tracker.
--
-- ns.L["English string"] returns the localized text for the player's client
-- (per GetLocale()), or the English string itself when no translation exists
-- (the metatable __index below). So EVERY wrapped string is safe to use even
-- with zero translations loaded. Untranslated text simply renders in English.
--
-- Translations are bundled directly in the other Locales/*.lua files as
-- L["key"] = "value" lines, NOT fetched through an @localization@ packager
-- token. That token fails the CurseForge build with errorCode 1002 on a project
-- without localization enabled, so it must never be added here.
--
-- Pattern: the English string IS the key (no semantic IDs). Keep keys in sync
-- with the code. If you reword an English string, update it here too or the
-- existing translation orphans (and the new text falls back to English).
--
-- GENERATED FILE: the phrase list is a pure function of the L[...] usages in the
-- code. Do not hand-edit. It is rebuilt by scan.py in the EverythingLocales repo,
-- which also regenerates the translation files from the shared store.


local _, ns = ...

ns.L = setmetatable({}, { __index = function(_, k) return k end })
local L = ns.L

-- Options/TabGeneral.lua
L["General"] = true
L["Reset all settings"] = true
L["Reset every EQ Objective Tracker setting to defaults? The interface will reload."] = true
L["Reset"] = true
L["Cancel"] = true
L["Restores every setting on every tab to its default and reloads the interface. This also resets the Options Window Scale, where the options window sits and After an update, which every character shares, and clears this character's collapsed sections, folded quests, hidden and picked zones and pinned entries. Since 2.27.0 the defaults look like WoW Forever's own quest tracker. The Old Default preset on the Profiles card brings back the look from before 2.27.0."] = true
L["Reset position and size"] = true
L["Returns the tracker to its default position and size."] = true
L["The interface did not reload. Type /reload to finish."] = true
L["Use Blizzard's quest tracker"] = true
L["Switch to Blizzard's quest tracker? The interface will reload."] = true
L["Switch back to the EQ Objective Tracker window? The interface will reload."] = true
L["Yes"] = true
L["Turns off the EQ Objective Tracker window and brings back the game's own quest tracker. EQ Objective Tracker's other features, such as quest sounds, keep working. The interface reloads to switch."] = true
L["Use Blizzard's tracker while the Gamepad UI is on"] = true
L["Uses the game's own quest tracker, which works with a controller, whenever the Gamepad UI is on, and this window the rest of the time. The interface reloads to switch. Built from Blizzard's code and not yet tested with a controller, so please report anything that goes wrong."] = true
L["Lock tracker"] = true
L["Disable drag-to-move and resize."] = true
L["Hide tracker in combat"] = true
L["Hides the tracker while you are in combat and brings it back when you leave."] = true
L["Hide tracker in instances"] = true
L["Hides the tracker inside an instance and brings it back when you leave. The boxes below pick which kinds of instance count."] = true
L["Untick to keep the tracker up in this kind of instance while Hide tracker in instances is on."] = true
L["Dungeons"] = true
L["Raids"] = true
L["Delves and scenarios"] = true
L["Battlegrounds and arenas"] = true
L["Hide tracker when world map is open"] = true
L["Hides the tracker while the world map is up, so it does not sit over the map."] = true
L["Hide tracker in Mythic+"] = true
L["Hides the tracker during an active Mythic+ run, then brings it back when the run ends."] = true
L["Hide tracker in pet battles"] = true
L["Hides the tracker during a pet battle and brings it back when the battle ends."] = true
L["Hide tracker in cities and inns"] = true
L["Hides the tracker while you are resting, in a city or an inn, and brings it back when you leave."] = true
L["Hide tracker when no quests are showing"] = true
L["Hides the whole tracker while you have no quest or campaign rows, and brings it back the moment you accept one. Nothing else keeps it on screen by itself, including world quests, achievements, the zone progress bar, and the delve or scenario panel."] = true
L["Minimize tracker in combat"] = true
L["Minimizes the tracker to its button bar while you are in combat and expands it again when you leave. Expanding it yourself during the fight keeps it open. Hide tracker in combat wins over this."] = true
L["Minimize tracker in instances"] = true
L["Minimizes the tracker to its button bar inside any instance and expands it again when you leave. Expanding it yourself inside keeps it open."] = true
L["Auto-track accepted quests"] = true
L["Matches Blizzard's default."] = true
L["Keep focused quest after relog"] = true
L["Restores the waypoint arrow."] = true
L["Hide Questie's quest tracker"] = true
L["Hides Questie's tracker frame while EQ Objective Tracker is running. It only hides the frame, and Questie's own disable path is never called."] = true
L["Options Window Scale"] = true
L["Resizes this EQ Objective Tracker options window only. It does not change the quest tracker or anything shown in the game world. The new size applies when you let go of the slider."] = true
L["Updates"] = true
L["After an update"] = true
L["Popup window"] = true
L["Chat link"] = true
L["Off"] = true
L["How EQ Objective Tracker tells you about a version that brings new features: a Popup window, a quiet clickable Chat link in your chat, or Off. Releases with only fixes stay quiet, and the next feature release shows them too. Reopen the notes any time with /eqot whatsnew."] = true
L["Show What's New"] = true
L["Profiles"] = true
L["Switching profiles reloads the UI. Profiles are shared across characters. Use them to keep different setups such as raid and solo. |cffEBB706New Profile|r prompts for a name and creates it on the spot. |cffEBB706Presets|r make a new profile with a finished look and keep your position, size, sort and filters. The rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included. |cffEBB706Export|r and |cffEBB706Import|r move a profile to another account or game version as a string you copy and paste."] = true
L["Active profile"] = true
L["Switches to another saved settings profile. The interface reloads immediately when you pick one."] = true
L["New Profile"] = true
L["Profile name:"] = true
L["Create"] = true
L["Overwrite profile?"] = true
L["A profile named \"%s\" already exists. Overwrite it with a copy of your current settings?"] = true
L["Overwrite"] = true
L["Prompts for a name, then creates a profile holding a copy of your current settings and switches to it. The interface reloads."] = true
L["Presets"] = true
L["Pick a finished look, then press Apply. Each one makes a new profile named after it."] = true
L["Apply"] = true
L["Apply preset?"] = true
L["Apply the %s preset? This makes a new profile with that name and that look, keeps your position, size, sort and filters, and reloads the interface. The rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included."] = true
L["A profile with that name already exists. Replace it with this preset?"] = true
L["Makes a new profile with the picked preset's look, keeping your position, size, sort and filters, and switches to it. The rest of the look and layout follows the preset, Tracker Growth, zone headers and the zone bar included. The interface reloads."] = true
L["empty string"] = true
L["not a valid import string"] = true
L["it was made by a newer version of EQ Objective Tracker"] = true
L["A profile with that name already exists. Overwrite it with the imported settings?"] = true
L["Export"] = true
L["Export Profile"] = true
L["Export failed."] = true
L["Press Ctrl+C to copy this string, then use Import on the other account or game version."] = true
L["Close"] = true
L["Shows this profile's settings as a string to copy, so you can import them on another account, another game version or for a friend. Your characters' pins, folded quests and hidden zones stay behind, and so does your choice of which quest trackers run."] = true
L["Import"] = true
L["Import Profile"] = true
L["Paste a string made with Export."] = true
L["Import failed: %s"] = true
L["Paste a string made with Export to make a new profile from it. The interface reloads."] = true

-- Options/TabTracker.lua
L["Zone"] = true
L["Groups entries under the heading they sit under in your quest log."] = true
L["Title"] = true
L["Alphabetical by name."] = true
L["Status"] = true
L["Puts everything that is ready to turn in at the top."] = true
L["Progress"] = true
L["Furthest along first, by how much of each objective is done. Ties go in alphabetical order."] = true
L["Type"] = true
L["Weekly first, then daily, then everything else. Only quests carry a type, so other sections fall back to alphabetical."] = true
L["Level"] = true
L["Lowest quest level first."] = true
L["Distance"] = true
L["Nearest objective first, updated as you move. A quest ready to turn in measures to its turn-in point."] = true
L["Nearest objective first, updated as you move. A quest ready to turn in measures to its turn-in point. On this version of the game, this order needs Everything Quests installed."] = true
L["Recent"] = true
L["Most recently accepted first."] = true
L["Manual"] = true
L["Your own order. Drag quests up and down in the tracker to set it."] = true
L["Shows world quests. The World Quests section box on the Tracker Visibility card is the same switch, so ticking either one brings them back."] = true
L["Quests the game resets on its own schedule rather than daily or weekly. Special Assignments and some meta quests are what you will see here."] = true
L["Shows your dungeon, raid and delve quests, as long as their type's box is ticked too. A pinned quest always shows."] = true
L["Shows your other quests, as long as their type's box is ticked too. Untick it to see only your dungeon, raid and delve quests. A pinned quest always shows."] = true
L["Shows the quests you are still working on. A pinned quest always shows. While To-Do Mode is on, this box is set aside and the quest sections follow its picked count."] = true
L["Shows the quests ready to turn in. A pinned quest always shows. While To-Do Mode is on, this box is set aside and the quest sections follow its picked count."] = true
L["Campaign section"] = true
L["Quests section"] = true
L["Profession section"] = true
L["Endeavors section"] = true
L["Achievements section"] = true
L["World Quests section"] = true
L["Top"] = true
L["Bottom"] = true
L["Unfinished here"] = true
L["Ready to turn in here"] = true
L["All here"] = true
L["All quests"] = true
L["To-Do Mode"] = true
L["Turn on To-Do Mode"] = true
L["Turns the quest headers into four counts: your unfinished quests in this zone, the ones ready to turn in here, every quest here and every quest you have. Click a count to show only those quests. It starts on the unfinished ones."] = true
L["Shows this count on the quest headers."] = true
L["Color"] = true
L["Color of this count on the quest headers."] = true
L["Count Size Offset"] = true
L["Sizes the counts on the quest headers. 0 keeps them the size the header count has today."] = true
L["Show section names"] = true
L["Shows the names Quests and Campaign on the quest headers. Untick it to keep only the counts. To make the names smaller instead, use Header Size Offset on the Appearance tab, which the button beside this box opens. The counts follow it, and Count Size Offset sizes them back."] = true
L["Header Size Offset"] = true
L["Counts at the left edge"] = true
L["While Show section names is off, the counts start at the left edge of the header, where the name was. Untick this box to keep them beside the collapse sign."] = true
L["Short quest tags"] = true
L["Shows a quest's level and type as one short tag in front of its title, such as [60g3!]: g group, with its size, d dungeon, hc heroic, r raid, r10 and r25 its size, de delve, s scenario, pvp player versus player, + elite, ! daily, !! weekly or reset on the game's own schedule. The type shows even with Show quest type tags off, and the level only while Show quest level prefix is on."] = true
L["Short finished line"] = true
L["A finished quest shows Ready for turn-in under its title in place of where to hand it in or its objectives, minimized or not."] = true
L["One line per text"] = true
L["Long quest titles and objectives stay on one line and end in ... instead of wrapping. While Show quest tooltips is on, hover a quest to read its whole title."] = true
L["Compact Mode"] = true
L["Turn on Compact Mode"] = true
L["Makes the tracker take less room: a short tag in front of quest titles, a short line for finished quests and one line for each title and objective. Choose which below. Nothing changes while this is off."] = true
L["Tag Color"] = true
L["Color of the letters and marks in the short tag, such as g3 and !!. The level keeps the title's color. Unset, the whole tag follows the title."] = true
L["Move %s up"] = true
L["Move %s down"] = true
L["Reorders where this section sits in the tracker. A section only shows while it has something in it, so empty sections won't visibly move."] = true
L["Which tab this section sits on. Click to move it to the next tab."] = true
L["Tracker"] = true
L["On-Screen Tracker"] = true
L["Changes apply immediately to the on-screen tracker."] = true
L["Show only tracked quests"] = true
L["Hides quests that are in your log but not tracked. Matches Blizzard's default tracker."] = true
L["Simplify Mode"] = true
L["Show only the first incomplete objective per quest."] = true
L["Hide finished objectives"] = true
L["Hides objectives you have already finished and keeps every one still left to do. A quest with all of them finished keeps its last one. Simplify Mode shows only the first one left, so this box is dimmed while Simplify Mode is on."] = true
L["Auto minimize finished quests"] = true
L["Folds every finished quest to its title and (Complete). Open one with its + or the right-click menu and it stays open. A quest you can hand in by clicking it stays open, so its line saying so still shows."] = true
L["Show hand-in text on finished quests"] = true
L["A quest ready to turn in shows one line in place of its finished objectives, saying where to hand it in when the game says, or that it is ready for turn-in. A failed quest shows that it failed. On by default. Compact Mode's short finished line shows Ready for turn-in even with this box off."] = true
L["Simplify tracked achievements"] = true
L["Show only incomplete criteria for tracked achievements."] = true
L["Track achievements as you make progress"] = true
L["When you earn a step of an achievement you have not finished, it is added to the tracker. Statistics and guild achievements are left out, and nothing is added once the game's tracking limit is full."] = true
L["Sort Order"] = true
L["Drag and drop the quests in the tracker to reorder them however you like."] = true
L["Finished quests last"] = true
L["Quests ready to turn in sort below the rest of their section, or of their zone heading with zone headers on, whatever the Sort Order, and stay last when you reverse it. Manual keeps your own order. Off by default."] = true
L["Meta quests first"] = true
L["Quests the game's own tracker lists first, such as meta quests, sort above the rest of their section, or of their zone heading with zone headers on, whatever the Sort Order. Finished quests last still puts a finished one at the bottom. Manual keeps your own order. Off by default."] = true
L["Filters"] = true
L["Show or hide this category of entry in the tracker."] = true
L["Show only quests in current zone"] = true
L["Only show quests your quest log lists under your current zone. With Everything Quests installed, quests with something left to do in your zone and finished quests you turn in there show too. While To-Do Mode is on, its picked count decides this instead."] = true
L["Only show entries with an objective on your current map. Entries whose provider cannot tell are always shown. While To-Do Mode is on, its picked count decides this instead."] = true
L["Always show campaign quests"] = true
L["Campaign quests from every zone stay on the tracker, even while Show only quests in current zone is on. In To-Do Mode they also show, and count, in the views for your zone."] = true
L["Hide zones"] = true
L["Opens a list of the zones in your quest log. Untick a zone to hide its quests from the tracker, and tick it again to bring them back. A pinned quest always shows. A zone stays hidden until you tick it again or its last quest leaves your log."] = true
L["Reset filters to defaults"] = true
L["Turns every category filter back on, along with the four boxes under them, shows the World Quests section again, clears the current-zone filter, turns off Always show campaign quests and shows every zone again. Nothing else on this tab is changed."] = true
L["Turns every category filter back on, along with the four boxes under them, shows the World Quests section again, clears the current-zone filter and shows every zone again. Nothing else on this tab is changed."] = true
L["Turns every category filter back on, along with the four boxes under them, clears the current-zone filter, turns off Always show campaign quests and shows every zone again. Nothing else on this tab is changed."] = true
L["Turns every category filter back on, along with the four boxes under them, clears the current-zone filter and shows every zone again. Nothing else on this tab is changed."] = true
L["Tracker Visibility"] = true
L["Uncheck to hide this section from the tracker even while it has entries. The World Quests filter is the same switch, so ticking either one brings world quests back."] = true
L["Uncheck to hide this section from the tracker even while it has entries."] = true
L["Auto-list current-zone world quests"] = true
L["Lists every WQ in your zone without tracking each."] = true
L["Keep world quests you have started"] = true
L["When a world quest's progress goes up while you are in its area, it is tracked for you, so it stays on your tracker after you leave until it is done, it expires or you untrack it. If you untrack one, it is not tracked again until you reload or log in."] = true
L["Show the faction on world quests"] = true
L["Shows the faction a world quest raises under its title, in gray once that reputation no longer rewards you. Off by default."] = true
L["Set a custom World Quests height"] = true
L["By default the World Quests area is capped to a share of the tracker, set by the slider below that. Turn this on to give it a fixed height in pixels instead."] = true
L["World Quests Height"] = true
L["Height in pixels for the world quest area. Only used while Set a custom World Quests height is on. When world quests are the only thing on the tracker, or on their tab, they use all of its height."] = true
L["Maximum Height (percent of tracker)"] = true
L["The most of the tracker the world quest area may take. It is capped here first and your quest list takes the space that is left, scrolling for whatever does not fit. Only used while Set a custom World Quests height is off. When world quests are the only thing on the tracker, or on their tab, they use all of its height."] = true
L["Section Order"] = true
L["Rearrange the tracker's sections with the arrows below. A section only appears on the tracker while it has something in it, so reordering an empty section won't look like anything changed. World Quests scroll in their own panel and can only sit at the very top or bottom, so use the Top/Bottom control."] = true
L["World Quests Position"] = true
L["Where the World Quests panel sits on the tracker. |cffffffffTop|r puts it above your quests. |cffffffffBottom|r keeps it below your quests, which is the default. World Quests scroll in their own capped panel, which is why they can't be mixed in between the other sections."] = true
L["Show section tabs"] = true
L["Splits the tracker into up to three tabs. Use the number beside each section below to choose its tab, then click a tab at the top of the tracker to show only the sections on it. The scenario panel shows on every tab, and the tabs appear once two of them hold a section."] = true
L["Quest Row Details"] = true
L["Show quest level prefix"] = true
L["For example, [60] Title, or [60+] for an elite or group quest. With Compact Mode's short tags on, the level and the type share one tag in front of the title."] = true
L["For example, [60] Title. With Compact Mode's short tags on, the level and the type share one tag in front of the title."] = true
L["Show quest type tags"] = true
L["Adds the quest's type after its title in your game's own words, such as (Dungeon) or (Daily). A quest with two shows both, such as (Dungeon, Daily). With Compact Mode's short tags on, the type shows as letters in one tag in front of the title, even with this box off."] = true
L["Show zone label under quest titles"] = true
L["Adds the quest log heading each quest came from as a small line under its title. While Show zone headers is on, on the Appearance tab, only quests in the Dungeons header show it."] = true
L["Show objective progress numbers"] = true
L["For example, 0/4, 1/1, etc."] = true
L["Objective Numbers"] = true
L["Before the text"] = true
L["After the text"] = true
L["At the right edge"] = true
L["Where the count of each objective, such as 0/8, sits on its line. At the right edge lines the counts up in one column at the right of the quest's text, left of any item button, and the text wraps to their left."] = true
L["Show quest ID"] = true
L["Useful for bug reports."] = true
L["Show XP after quest titles"] = true
L["Adds the XP each quest gives after its title, in gray, such as (450 XP). A quest that gives no XP, as every quest does at the level cap, shows nothing. Off by default."] = true
L["Show distance after quest titles"] = true
L["Adds how far away each quest is after its title, in gray, such as (120 yd), updated as you move. A quest ready to turn in measures to its turn-in point, and a quest with no known place shows nothing. Off by default."] = true
L["Adds how far away each quest is after its title, in gray, such as (120 yd), updated as you move. A quest ready to turn in measures to its turn-in point, and a quest with no known place shows nothing. Off by default. On this version of the game, distances need Everything Quests installed."] = true
L["Show chain progress after quest titles"] = true
L["Adds a quest's place in its quest chain after its title, in gray, such as (2/8), counted along the game's own storyline. A quest that is not part of a chain shows nothing. Off by default."] = true
L["Adds a quest's step in its quest chain after its title, in gray, such as (2/8). Quests you can do side by side share a step. A quest that is not part of a chain shows nothing. Off by default. On this version of the game, chain progress needs Everything Quests installed."] = true
L["Show usable quest item buttons"] = true
L["Puts a button on the tracker row of any quest that carries a usable item, so you can use it without opening your bags."] = true
L["Show quest item buttons only on mouseover"] = true
L["Hides the quest item buttons until you point at the tracker, then fades them in, following Mouseover Hold and Fade Duration on the Appearance tab. A key bound to the quest item still works while they are hidden. Off by default."] = true
L["Show a +/- on each quest"] = true
L["Puts a - at the end of each quest's title line. Click it to fold the quest to its title, and click the + to open it again. Shift-click a zone or section header to fold or open every quest under it. Turn it off to open every quest you folded, and they fold again when you turn it back on."] = true
L["Show NEW tag on recently accepted quests"] = true
L["For about an hour after accepting."] = true
L["Show quest tooltips"] = true
L["Shows a tooltip when you point at a quest or any other row in the tracker's list. The tracker's buttons keep their own tooltips when this is off. On by default."] = true
L["Tooltip Position"] = true
L["Beside the tracker"] = true
L["Same place as other tooltips"] = true
L["Where the tooltip of a quest or any other row in the list opens. Same place as other tooltips puts it where the game shows its own, or where an addon such as TipTac, TinyTooltip, ElvUI or EllesmereUI moves them, at the cursor included."] = true
L["Show the quest text in its tooltip"] = true
L["When you point at a quest, its tooltip also shows the quest log's own text: first the short paragraph saying what to do and who to go back to, then the quest's story in gray. Off by default."] = true
L["Let other addons add to quest tooltips"] = true
L["Addons that add lines to quest tooltips can add them at the bottom of a quest's tooltip here too. Turn this off if another addon's lines cause trouble. On by default."] = true
L["Headers and Buttons"] = true
L["Show the visible / total count on section headers"] = true
L["For example, 3/9. Applies to every section header and zone header, except the Quests and Campaign headers while To-Do Mode is on."] = true
L["Keep section headers in view while scrolling"] = true
L["The header of the section you are scrolled into stays at the top of the quest list, so you can always see which section you are in. With zone headers on, the header of the zone you are scrolled into stays just under it. On by default."] = true
L["Show the options cogwheel on the tracker"] = true
L["A small cogwheel at the right end of the tracker's button bar that opens the options panel."] = true
L["Show the sort button on the tracker"] = true
L["A small button at the left end of the tracker's button bar that opens a list of the sort orders, so you can switch between them in two clicks. It changes the same Sort Order as the On-Screen Tracker card. Off by default."] = true
L["Show the filter button on the tracker"] = true
L["A small funnel at the left end of the tracker's button bar that opens a list of the filters, so you can turn quest types and the current-zone filter on and off in a couple of clicks, or pick one zone from your quest log to see its quests alone, tracked or not. Shift-click more zones to see them together. The list stays open while you check boxes, and the funnel turns gold while any filter in it is set to hide quests. Apart from the zone pick, it changes the same filters as the Filters card. Off by default."] = true
L["Show the quest log count on the tracker"] = true
L["Shows how many quests are in your quest log and how many it can hold, such as 14/25, at the left end of the tracker's button bar. It turns red when your log is full. On retail, Warband quests and callings, which the limit leaves out, follow it, such as 14/35 +3. Off by default."] = true
L["Show the button bar at the bottom of the tracker"] = true
L["Moves the bar along the top of the tracker, the one you drag it by, with the cogwheel and the other buttons on it, to the bottom edge beside the corner grip. The quests then start at the very top, so the tracker can sit flush against the top of the screen. Off by default."] = true
L["Show the buttons only on mouseover"] = true
L["Hides the cogwheel, the sort and filter buttons, the quest log count and any buttons other addons add to the tracker until you point at the bar they sit on, at the top or the bottom of the tracker. Off by default."] = true
L["Show the minimize button on the tracker"] = true
L["A small button at the right end of the tracker's button bar that minimizes the tracker to that bar, and expands it again. Right-clicking the bar, the key binding and /eqot minimize do the same. The tracker stays minimized on this character until you expand it. Off by default."] = true
L["Button Size"] = true
L["How big the cogwheel, the sort and filter buttons and any buttons other addons add to the tracker's button bar are. The bar is sized to fit them, and the quest log count's text grows with larger buttons. 13 is the default."] = true
L["Clicking and Focus"] = true
L["Split quest click"] = true
L["Click the icon to focus, click the title to open the quest log. Click the title again to close it. A finished quest that can be handed in from the tracker is handed in from its title."] = true
L["Open quest details in the tracker's window"] = true
L["On WoW Forever, a quest title with Split quest click on, Open in Map & Quest Log and Pop Out Quest Details open the quest's details in a window beside the tracker. Untick it to have them open the map on the quest's zone, and Pop Out the game's own window, as before."] = true
L["Click a focused quest to unfocus it"] = true
L["Click the focused quest again to unfocus it. With Split quest click on, click its icon."] = true
L["Focus newly accepted quests"] = true
L["While nothing is focused, the game focuses each quest you accept. Turn this off to leave new quests unfocused."] = true
L["None"] = true
L["Shift + Left Click"] = true
L["Ctrl + Left Click"] = true
L["Alt + Left Click"] = true
L["Shift + Right Click"] = true
L["Ctrl + Right Click"] = true
L["Alt + Right Click"] = true
L["Middle Click"] = true
L["Open in Map & Quest Log"] = true
L["Untrack Quest"] = true
L["Link Quest"] = true
L["Pin or Unpin"] = true
L["Minimize or Maximize Quest"] = true
L["The click that does what this item in a quest's right-click menu does. A quest whose menu does not offer the item keeps its ordinary click. Picking a click another shortcut already uses sets that one to None. With a chat box open, Shift-click always links the quest."] = true
L["The click that does what this item in a quest's right-click menu does. A quest whose menu does not offer the item keeps its ordinary click. Picking a click another shortcut already uses sets that one to None. With a chat box open, Shift-click always links the quest. Like the menu's Minimize Quest, this shortcut needs Show a +/- on each quest ticked, except on a finished quest while Auto minimize finished quests is on."] = true
L["Scenarios and Popups"] = true
L["Show event and scenario widgets"] = true
L["Draws the extra bars and status lines the default tracker shows during world events, delves and scenarios, such as an event's progress bar or a delve's tier. This tracker replaces the default one, so without this those are not shown anywhere."] = true
L["Show delve lives"] = true
L["In a delve of Tier 4 or higher, shows the lives left beside the delve's tier. The number turns orange at 2 lives and red at 1."] = true
L["Show nemesis groups"] = true
L["In a delve with a Nemesis Strongbox, shows beside the delve's tier how many groups of the nemesis's minions have been killed, and a check mark once all of them are dead. Hover the icon for the game's own description."] = true
L["Show the Mythic+ timer"] = true
L["During a Mythic+ run, draws the keystone level, the affixes, the time left with the +2 and +3 times, and the deaths in place of the stage banner. This tracker replaces the default one, so without this they are not shown anywhere."] = true
L["Show Quest Discovered popups"] = true
L["Boxes for newly discovered / completed quests."] = true
L["Sounds"] = true
L["Sound Channel"] = true
L["Which volume slider in the game's sound settings these sounds follow. Master Volume by default."] = true
L["Quest Sound"] = true
L["Plays when a quest is ready to turn in."] = true
L["Quest Complete Sound"] = true
L["Which sound plays when a quest becomes ready to turn in."] = true
L["Play a sound when you accept a quest"] = true
L["Off by default. It has its own sound below, so accepting and completing can be told apart."] = true
L["Quest Accepted Sound"] = true
L["Which sound plays when you accept a quest. World quests and bonus objectives are left silent, since walking into one accepts it."] = true
L["Play a sound when you turn a quest in"] = true
L["Off by default. It has its own sound below, so handing a quest in and finishing its objectives can be told apart."] = true
L["Quest Turned In Sound"] = true
L["Which sound plays when you hand a quest in at the quest giver."] = true
L["Play a sound when an objective is finished"] = true
L["Off by default. It has its own sound below. When the same moment also finishes a quest and Quest Sound is on, only the quest's sound plays."] = true
L["Objective Finished Sound"] = true
L["Which sound plays when you finish one of a quest's objectives."] = true
L["Play a sound when you make progress on an objective"] = true
L["Off by default. Plays for each step, such as 3/10 to 4/10. Only one sound plays at a time, so a step that also finishes an objective or a quest plays that sound instead, if it is turned on."] = true
L["Objective Progress Sound"] = true
L["Which sound plays when an objective moves forward."] = true

-- Options/TabAppearance.lua
L["Outline"] = true
L["Thick"] = true
L["Mono"] = true
L["Mono Outline"] = true
L["Mono Thick"] = true
L["Plain"] = true
L["Card"] = true
L["Header Bar 1"] = true
L["Header Bar 2"] = true
L["By difficulty"] = true
L["Each quest title takes the color of how hard it is for your level, the way the quest log does. Entries with no level are gold."] = true
L["Gold color"] = true
L["Every title in the same gold."] = true
L["Class color"] = true
L["Every title in the class color of the character you are logged in on."] = true
L["Custom color"] = true
L["Every title in the color you pick under this."] = true
L["Original Style"] = true
L["Titles colored the way Blizzard's own tracker colors them on this version of the game."] = true
L["Current zone first"] = true
L["Zones with a quest on the map you are in come first, then the rest in the order your quest log lists them."] = true
L["Current zone last"] = true
L["Zones with a quest on the map you are in come last, below the Dungeons header too unless Keep Dungeons at the bottom is ticked. The rest keep the order your quest log lists them in."] = true
L["Alphabetical"] = true
L["Every zone in alphabetical order."] = true
L["Reverse alphabetical"] = true
L["Every zone in reverse alphabetical order."] = true
L["Left"] = true
L["Center"] = true
L["Right"] = true
L["Same as tracker font"] = true
L["Appearance"] = true
L["Reset to Defaults"] = true
L["Reset every setting on this tab to its defaults? The interface will reload."] = true
L["Restores every control on this tab to its default, except the switches for zone headers, the Dungeons header, section tabs, the zone progress bar and the bonus objectives HUD, Zone Order, Keep Dungeons at the bottom and Float as a movable bar. Where the zone bar and the HUD were dragged to is kept too. Other tabs are left alone. Since 2.27.0 the defaults look like WoW Forever's own quest tracker. The Old Default preset on the Profiles card brings back the look from before 2.27.0."] = true
L["Text"] = true
L["Font"] = true
L["Fonts registered through LibSharedMedia, so anything from ElvUI or SharedMedia appears here too."] = true
L["Font Size"] = true
L["Base size for objective text. Titles and headers offset from this."] = true
L["Title Size Offset"] = true
L["Sizes quest and achievement titles separately from the objective text. This value is added to the Font Size above: 0 keeps titles the same size as the base font, positive makes them larger, negative smaller."] = true
L["Title Font"] = true
L["Font for the titles of quests, achievements and the other rows in the list. The objectives under them keep the Font above."] = true
L["Sizes the section headers (Quests, Campaign, and so on) independently of the quest text. Added on top of the Font Size above: the default is 5, lower shrinks them (handy on a low UI scale), higher enlarges them."] = true
L["Header Font"] = true
L["Font for the section headers (Quests, Campaign, and so on) and their counts, the To-Do counts included. Zone headers have their own on the Zone Headers card."] = true
L["Font Outline"] = true
L["Outlines keep small text legible over bright terrain."] = true
L["Text Shadow"] = true
L["Draws a soft drop-shadow behind all tracker text so it stays readable over bright or busy backgrounds. Use Shadow Color to tint it and Shadow Size to set how far it's cast."] = true
L["Shadow Color"] = true
L["Shadow color and opacity."] = true
L["Shadow Size"] = true
L["How far the text drop-shadow is cast behind the letters. Higher values give a larger, more pronounced shadow. Lower values keep it tight. Only applies while Text Shadow is on."] = true
L["Quest Colors"] = true
L["Quest Title Color"] = true
L["How quest, achievement and endeavor titles are colored. Failed quests are always red, and finished ones green unless Use title color for completed quests keeps their color or a Finished Quest Color is picked."] = true
L["Custom Title Color"] = true
L["The color every title takes while Quest Title Color is set to Custom color. Until one is picked they are gold."] = true
L["Use title color for completed quests"] = true
L["A finished quest's title keeps the title color instead of turning green. Under By difficulty it keeps its difficulty color. A picked Finished Quest Color wins over it. Under Class color, Custom color and Original Style its finished objectives take the title color too, unless a Finished Objective Color is picked. Gold color gives no title color to keep, but a picked Daily, Weekly or PvP Quest Color is kept in every mode."] = true
L["Finished Quest Color"] = true
L["Color of a quest's title once all of its objectives are done, in every Quest Title Color mode. While unset, finished quests are green, or keep their title or difficulty color when Use title color for completed quests is on."] = true
L["Daily Quest Color"] = true
L["Color of a daily quest's title, in every Quest Title Color mode. While unset it takes the title color as any other quest does. Once finished it follows Finished Quest Color and Use title color for completed quests."] = true
L["Weekly Quest Color"] = true
L["Color of the title of a weekly quest, or of one that resets on the game's own schedule, in every Quest Title Color mode. While unset it takes the title color as any other quest does. Once finished it follows Finished Quest Color and Use title color for completed quests."] = true
L["PvP Quest Color"] = true
L["Color of a player versus player quest's title, in every Quest Title Color mode, ahead of Daily Quest Color and Weekly Quest Color. While unset it takes the title color as any other quest does. Once finished it follows Finished Quest Color and Use title color for completed quests."] = true
L["NEW Tag Color"] = true
L["Color of the NEW tag on quests accepted in the last hour. The tag is switched on and off on the Tracker tab."] = true
L["Objective Text Color"] = true
L["Color of the objective lines under each title. The count on each line has its own colors below."] = true
L["Count Color: None Done"] = true
L["Color of a count like 0/5, while none of it is done."] = true
L["Count Color: In Progress"] = true
L["Color of a count like 2/5, while some of it is done."] = true
L["Count Color: Half Done"] = true
L["Color of a count like 5/10, from half done. While unset it takes Count Color: In Progress."] = true
L["Count Color: Mostly Done"] = true
L["Color of a count like 7/10, from seven tenths done. While unset it takes Count Color: Half Done."] = true
L["Count Color: Done"] = true
L["Color of a count like 5/5 once all of it is done. Finished objectives take it too, unless a Finished Objective Color is picked, or Use title color for completed quests is on with Quest Title Color set to Class color, Custom color or Original Style."] = true
L["Finished Objective Color"] = true
L["Color of an objective you have finished. While unset it follows Count Color: Done, or the title color when Use title color for completed quests gives one."] = true
L["Tracker Scale"] = true
L["Scales the whole tracker. Takes effect immediately out of combat."] = true
L["Tracker Growth"] = true
L["Fixed size"] = true
L["Grow downward"] = true
L["Grow upward"] = true
L["How the tracker's box changes size. Fixed size keeps the size you set with the corner grip. Grow downward and Grow upward fit the box to its quests, growing down from its top edge or up from its bottom edge, and never past the size you set or the edge of the screen. Grow upward suits a tracker at the bottom of the screen, and waits for the mouse to leave the tracker before it changes size. While this window is open and the tracker is unlocked, the box shows its full size and its corner grip, so you can set the room you are giving it."] = true
L["Tracker Opacity"] = true
L["How solid the tracker is. At 100 it is fully solid, and lower values let the game show through it."] = true
L["Full opacity on mouseover"] = true
L["Brings the tracker back to full while the mouse is over its quests or headers. Only used while Tracker Opacity is below 100."] = true
L["Full opacity in combat"] = true
L["Brings the tracker up to full while you are in combat, and lets it fade back once the fight is over and Mouseover Hold has passed. Dimmed while Tracker Opacity is 100, since the tracker never fades then. Hide tracker in combat on the General tab wins, so this box is also dimmed while that one is ticked."] = true
L["Keep the focused quest at full opacity"] = true
L["The quest you are following stays fully solid while the rest of the tracker is faded. Only used while Tracker Opacity is below 100."] = true
L["Mouseover Hold"] = true
L["How many seconds the tracker stays at full opacity after the mouse leaves it, or after a fight, before it fades back. Used by Full opacity on mouseover, Full opacity in combat, Background on Mouseover and Show quest item buttons only on mouseover. 0.5 by default."] = true
L["Fade Duration"] = true
L["How many seconds a full fade takes, from fully clear to fully solid. A smaller change takes less. At 0 it changes at once. 0.2 by default."] = true
L["Pulse the tracker when a quest or objective finishes"] = true
L["The tracker's edge glows twice when a quest it shows, or one of that quest's objectives, is finished. While Tracker Opacity is below 100, the tracker also comes up to full opacity for as long as Pulse Hold sets. Off by default."] = true
L["Pulse Hold"] = true
L["How many seconds the tracker stays at full opacity after a pulse, counted from the pulse's start, before it fades back. Dimmed while Tracker Opacity is 100, since the tracker never fades then. 4 by default."] = true
L["Highlight a quest when it makes progress"] = true
L["A soft band lights up behind a quest when it makes progress, and fades out over about 10 seconds. Off by default."] = true
L["Background"] = true
L["Fills the tracker behind the text. Useful over bright terrain."] = true
L["Background Color"] = true
L["Background color and opacity."] = true
L["Background on Mouseover"] = true
L["Fills the tracker behind the text while the mouse is over its quests or headers, at this opacity and in the Background Color. It works with Background off too, so the fill shows only then. Off by default."] = true
L["Border"] = true
L["Draws a border around the tracker."] = true
L["Border Color"] = true
L["Border color and opacity."] = true
L["Border Thickness"] = true
L["Border thickness in pixels."] = true
L["Section Headers"] = true
L["Use class color for headers"] = true
L["Colors the section headers (Quests, Campaign, and so on) with the class color of the character you are currently logged in on. Overrides the color below while it is on. Off by default."] = true
L["Section Header Color"] = true
L["Color of the Quests, Campaign and World Quests headings."] = true
L["Divider Line Color"] = true
L["Sets the color of the thin line under each section header."] = true
L["Show header bars"] = true
L["Draws a colored gradient bar behind each section header (Quests, Campaign, World Quests, and so on), for a look closer to the default Blizzard tracker. On by default."] = true
L["Bar Color"] = true
L["Brightest end of the bar gradient. The other end is the same color darkened."] = true
L["Bar Style"] = true
L["Header Bar 1 is a horizontal gradient (bright on the left, dark on the right). Header Bar 2 is a vertical gradient (bright at the top, dark at the bottom). Bar Color, Bar Height, and Soft edges all apply to whichever style you pick, and the zone header bars take the same style."] = true
L["Bar Height"] = true
L["How tall the section-header bar is. The bar is centered on the header row, so larger values fill more of it."] = true
L["Soft edges"] = true
L["Feathers the top, left, and right edges of the section and zone header bars so they blend into the UI instead of sitting in a hard box. The gradient color is unchanged. On by default."] = true
L["Edge Softness"] = true
L["How soft the header bar's feathered edges are when Soft edges is on. Higher is softer, lower tightens toward a hard edge."] = true
L["Zone Headers"] = true
L["Show zone headers"] = true
L["Groups the quests in the Quests and Campaign sections under the quest log heading each one sits under, which is its zone for most quests. Each zone collapses on its own. Off by default."] = true
L["Zone Order"] = true
L["The order of the zones inside each section. Quests inside a zone still follow Sort Order on the Tracker tab."] = true
L["Group dungeon quests under one header"] = true
L["Moves every quest the game marks as a dungeon quest into one Dungeons header in the Quests and Campaign sections, drawn like the zone headers below. With Show zone headers off, every other quest stays as it is and Dungeons comes last. With it on, dungeon quests leave their zones for it, and under Current zone first it comes to the top while one of its quests is in your zone. Off by default."] = true
L["Keep Dungeons at the bottom"] = true
L["Keeps the Dungeons header last in its section. Without this, Current zone first brings it to the top while the game shows one of its quests on the map you are in, and Current zone last puts your zone below it. Off by default."] = true
L["Zone Header Size Offset"] = true
L["Sizes the zone headers, added on top of the Font Size on the Text card. The default 2 sits between the quest titles and the section headers."] = true
L["Zone Header Font"] = true
L["Font for the zone headers, the Dungeons header and their counts."] = true
L["Use class color for zone headers"] = true
L["Colors the zone headers with the class color of the character you are logged in on. Overrides the color below while it is on."] = true
L["Zone Header Color"] = true
L["Color of the zone names, their counts and their collapse signs. Gold by default."] = true
L["Zone Label Color"] = true
L["Color of the zone label under quest titles, switched on by Show zone label under quest titles on the Tracker tab. While unset it is light blue."] = true
L["Show zone header bars"] = true
L["Draws a colored gradient bar behind each zone header, in the Bar Style and Soft edges chosen on the Section Headers card. Off by default."] = true
L["Show zone header divider"] = true
L["Draws a thin line under each zone header. Off by default."] = true
L["Color of the thin line under each zone header."] = true
L["Quest Indent"] = true
L["How far the quests under each zone header are moved in from the left edge."] = true
L["Section Tabs"] = true
L["The same switch as on the Tracker tab, where the number beside each section chooses its tab. The tabs appear once two of them hold a section. Off by default."] = true
L["Active Tab Line Color"] = true
L["The line under the tab you are on. Gold by default."] = true
L["Line Thickness"] = true
L["How thick the line under each tab is, in pixels."] = true
L["Inactive Tab Line Color"] = true
L["The line under the other tabs. Set its opacity to 0 to hide it."] = true
L["Active Tab Color"] = true
L["Fills the tab you are on."] = true
L["Inactive Tab Color"] = true
L["Fills the other tabs."] = true
L["Active Text Color"] = true
L["The section names on the tab you are on."] = true
L["Inactive Text Color"] = true
L["The section names on the other tabs."] = true
L["Tab Text Size"] = true
L["The size of the section names on the tabs, which use the Font and Font Outline from the Text card."] = true
L["Tab Height"] = true
L["How tall the tabs are. Raise it to fit larger names."] = true
L["Spacing"] = true
L["Block Spacing"] = true
L["Vertical gap between each entry and between sections."] = true
L["Line Spacing"] = true
L["Adds vertical space between a quest's objective lines, across the whole tracker. 0 adds none."] = true
L["Header Spacing"] = true
L["Adds or removes space around section headers and beneath each quest's title. At 0 nothing is added or removed."] = true
L["Quest Rows"] = true
L["Row Layout"] = true
L["How each quest is drawn in the tracker. |cffffffffPlain|r is the default look - text straight on the tracker background. |cffffffffCard|r gives every quest its own panel with a background and border, which makes long lists easier to read apart."] = true
L["Fill color behind each quest card. Only used while Row Layout is set to Card."] = true
L["Outline color around each quest card. Only used while Row Layout is set to Card."] = true
L["How thick the card outline is, in pixels. 0 hides the outline and leaves just the fill."] = true
L["Card Padding"] = true
L["Breathing room between a card's edge and the text inside it. Larger values make taller cards."] = true
L["Card behind the scenario panel"] = true
L["Draws the delve, dungeon, raid and world event panel at the top of the tracker on a card of its own, matching the quest cards below it. Only used while Row Layout is set to Card."] = true
L["Tint cards by quest type"] = true
L["Gives campaign, legendary, dungeon and raid entries their own card color. Anything else uses the plain background color above."] = true
L["Campaign"] = true
L["Card color for campaign entries. Needs Tint cards by quest type switched on."] = true
L["Legendary"] = true
L["Card color for legendary entries. Needs Tint cards by quest type switched on."] = true
L["Dungeon"] = true
L["Card color for dungeon entries. Needs Tint cards by quest type switched on."] = true
L["Raid"] = true
L["Card color for raid entries. Needs Tint cards by quest type switched on."] = true
L["Fade the other quests while one is hovered"] = true
L["While you point at a quest, every other quest and its item button drops to half strength, so the one under the mouse stands out. Off by default."] = true
L["Progress Bars"] = true
L["Show progress bars"] = true
L["Draws a filled bar for objectives that report a percentage or a running total, the way the default tracker does, instead of a plain line of text. The two boxes under this pick which of them get one."] = true
L["Bars on quest, World Quest and achievement rows. The objective's own text is drawn above its bar, matching the default tracker."] = true
L["Scenario Criteria"] = true
L["Bars on the objective lines shown under a scenario or delve banner."] = true
L["Fills the unfinished part of the bar. Unticked, only the filled part is drawn."] = true
L["Color and opacity of the unfilled part of the bar."] = true
L["Draws a one pixel border around the bar."] = true
L["Color and opacity of the bar's border."] = true
L["How tall each progress bar is drawn."] = true
L["Bar Texture"] = true
L["Sets the fill texture of the progress bars. Textures added by other media addons (such as SharedMedia, ElvUI, or Details) appear here too."] = true
L["Fill color and opacity of the bar itself."] = true
L["Scroll Bar"] = true
L["Hide scroll bar"] = true
L["Removes the tracker's scroll bar entirely and scrolls with the mouse wheel instead. Everything else in this group styles that bar, so it all stops applying while this is on."] = true
L["Scroll Bar Width"] = true
L["How wide the scroll bar is. At 16 it is the game's own bar. Narrower, it becomes a flat strip in the Thumb Color with no arrows, and the quest text gets the room it frees."] = true
L["Scroll Bar Background"] = true
L["Draws a track behind the scroll bar so it stays visible over bright terrain."] = true
L["Scroll Bar Color"] = true
L["Color and opacity of the scroll bar track."] = true
L["Scroll Bar Texture"] = true
L["Draws the scroll bar track in a texture, tinted by Scroll Bar Color. None keeps the flat color. Textures added by other media addons (such as SharedMedia, ElvUI, or Details) appear here too."] = true
L["Solid color thumb"] = true
L["Replaces the tracker scroll bar's textured thumb (the draggable block) with a flat single-color block. Use the Thumb Color and Thumb Width controls to style it. Off restores the stock Blizzard bar. Below a Scroll Bar Width of 16 the thumb is always solid, so this box is dimmed there."] = true
L["Thumb Color"] = true
L["Color and opacity of the draggable block. Used while Solid color thumb is on, and always while Scroll Bar Width is below 16."] = true
L["Thumb Width"] = true
L["How wide the draggable block is. Only used while Solid color thumb is on."] = true
L["Hide scroll bar arrows"] = true
L["Hides the up and down arrow buttons at the ends of the tracker scroll bar. The bar still scrolls by dragging the thumb or using the mouse wheel."] = true
L["Scenario"] = true
L["Show the stage banner"] = true
L["Shows the scenario / delve banner, the artwork with the Stage line and its name. While it is off, the stage is one plain line under the event title instead, and the banner's own text options below are dimmed."] = true
L["Draws a drop-shadow behind the scenario / delve banner text (the Stage and name lines). This is SEPARATE from the Text Shadow above, which affects only the quest and objective text. The banner is styled on its own."] = true
L["Color and opacity of the banner's drop shadow."] = true
L["How far the scenario banner's drop-shadow is cast. Higher values give a larger, more pronounced shadow. Lower values keep it tight. Only applies while the Scenario Text Shadow above is on."] = true
L["Banner Alignment"] = true
L["Positions the scenario / delve banner within the tracker. Left lines it up with the quest text, Center keeps it centered (the default), and Right pushes it to the tracker's right edge."] = true
L["Banner Text Size"] = true
L["Grows or shrinks the scenario / delve banner's Stage and name text. 0 is the default size. The banner artwork is a fixed size, so large values may overflow it."] = true
L["Criteria Text Size"] = true
L["Sizes the scenario / delve objective (criteria) lines shown under the banner, separately from the Banner Text Size above. Raise it if the criteria text looks small next to your quest and World Quest text."] = true
L["Event Title Text Size"] = true
L["Grows or shrinks the event title above the scenario / delve banner, the line naming the scenario itself. This value is added to the Font Size above, and 4 is the default. A long title wraps rather than trailing off, so large values make the panel taller."] = true
L["Event Title Color"] = true
L["Color of the event title above the scenario / delve banner. It is set apart from the Section Header Color, because the scenario panel is not one of the tracker's sections."] = true
L["Scenario Bonus Objectives"] = true
L["Show bonus objectives HUD"] = true
L["Shows a small movable checklist of the extra bonus objectives that appear during some scenarios and delves, so you do not miss their rewards. Drag to move, right-click to lock or reset. Off by default."] = true
L["Test"] = true
L["Draws the HUD with two made-up bonus objectives so you can position and size it without being in a scenario or delve. Click again to clear it."] = true
L["Fills the HUD behind its text."] = true
L["Background color and opacity for the HUD. While this is unset it uses a plain black fill that fades slightly once locked."] = true
L["Draws a border around the HUD."] = true
L["Border color and opacity for the HUD."] = true
L["HUD Scale"] = true
L["Sizes the bonus objectives HUD."] = true
L["Zone Progress Bar"] = true
L["Show zone progress bar"] = true
L["Approximate questline progress. On WoW Forever this needs Everything Quests."] = true
L["Approximate questline progress."] = true
L["Float as a movable bar"] = true
L["Drag to move, right-click to lock or reset. Unticked, the bar becomes an ordinary tracker section instead and only Bar Texture and Bar Color still apply to it."] = true
L["Fills the floating bar behind its text."] = true
L["Background color and opacity for the floating bar. While this is unset the bar uses a plain black fill that fades slightly once locked."] = true
L["Draws a border around the floating bar."] = true
L["Border color and opacity for the floating bar."] = true
L["Zone Bar Scale"] = true
L["Size of the floating bar. The docked section follows the tracker's own scale instead."] = true
L["Font for the floating bar's zone name, count and percentage. The docked section uses the Text card's fonts."] = true
L["Header Color"] = true
L["Color of the zone name on the floating bar. The docked section uses the section header color."] = true
L["Count Color"] = true
L["Color of the completed-of-total count on the floating bar."] = true
L["Sets the fill texture of the zone progress bar. Textures added by other media addons (such as SharedMedia, ElvUI, or Details) appear here too."] = true

-- Options/TabAbout.lua
L["Open this window"] = true
L["Lock moving and resizing"] = true
L["Unlock moving and resizing"] = true
L["Restore the default position and size"] = true
L["Show or hide the tracker"] = true
L["Reopen the What's New window"] = true
L["Import your Everything Quests settings"] = true
L["Print provider status to chat"] = true
L["Toggle entry validation warnings"] = true
L["Special thanks to %s for the many features, fixes, and reports that keep shaping EQ Objective Tracker."] = true
L["Special thanks to %s for the many hours spent translating EQ Objective Tracker into French."] = true
L["Special thanks to %s for the many hours spent translating EQ Objective Tracker into Russian."] = true
L["Special thanks to %s for the many hours spent translating EQ Objective Tracker into Korean."] = true
L["Special thanks to %s for the many hours spent translating EQ Objective Tracker into Simplified Chinese."] = true
L["Special thanks to %s for the many hours spent translating EQ Objective Tracker into Traditional Chinese."] = true
L["Special thanks to %s for the many hours spent translating EQ Objective Tracker into German."] = true
L["About"] = true
L["Version %s"] = true
L["by Wheelbarrel00"] = true
L["A standalone replacement for the default objective tracker. It does not require Everything Quests, and never will."] = true
L["Join our Discord"] = true
L["CurseForge"] = true
L["GitHub"] = true
L["Report a Bug"] = true
L["What's New"] = true
L["Commands"] = true
L["Content providers"] = true
L["Providers are gated at load time by which TOC file your game flavor used. A provider that is not listed was never loaded."] = true
L["Thanks"] = true
L["Changelog"] = true
L["Older versions are on CurseForge"] = true

-- Options/Frame.lua
L["Join our Discord!"] = true
L["Click to copy the invite link."] = true
L["Plays the currently selected sound."] = true
L["Clear"] = true
L["Swaps this color for the class color of the character you are logged in on and keeps its opacity. Click again to turn it off."] = true
L["Search settings"] = true
L["No settings match"] = true
L["Search results"] = true

-- Core/Bindings.lua
L["Follow next quest"] = true
L["Follow previous quest"] = true
L["Follow the closest quest"] = true
L["Use the followed quest's item"] = true
L["Move the gamepad cursor into the tracker"] = true
L["Minimize or expand the tracker"] = true

-- Core/Init.lua
L["Copy the link below (it's pre-selected \226\128\148 just press Ctrl+C):"] = true
L["Join the community for help, feedback, and updates.\nCopy the invite below (it's pre-selected \226\128\148 just press Ctrl+C):"] = true

-- Core/Migrate.lua
L["imported %d settings from Everything Quests."] = true

-- Core/Presets.lua
L["Forever"] = true
L["Modern"] = true
L["Class Color"] = true
L["Minimum"] = true
L["Loaded"] = true
L["Old Default"] = true
L["Looks like WoW Forever's own quest tracker. The default look."] = true
L["Looks like the retail quest tracker."] = true
L["Your class color on headers, titles and counts, with zone headers."] = true
L["The least on screen: the next objective of each quest, short tags, no header bars."] = true
L["Every option on, To-Do Mode included."] = true
L["The default look before 2.27.0."] = true

-- Data/Filter.lua
L["World Quests"] = true
L["Bonus Objectives"] = true
L["Campaign quests"] = true
L["Daily quests"] = true
L["Weekly quests"] = true
L["Scheduled quests"] = true
L["Normal quests"] = true
L["Instance quests"] = true
L["Quests outside instances"] = true
L["Unfinished quests"] = true
L["Finished quests"] = true

-- Data/Providers/Achievements.lua
L["Left-click to open, right-click to untrack."] = true

-- Data/Providers/Professions.lua
L["%s (Recraft)"] = true
L["Left-click to open the recipe, right-click to untrack."] = true

-- Data/Providers/Scenarios.lua
L["Ritual Site"] = true
L["Delves"] = true
L["Mythic+"] = true
L["Warfront"] = true
L["Proving Grounds"] = true
L["Follower Dungeon"] = true
L["Void Incursion"] = true
L["Battleground"] = true
L["Arena"] = true
L["Stage %d of %d"] = true

-- Data/Providers/WorldQuests.lua
L["Ready to turn in"] = true

-- Data/ScenarioBonus.lua
L["Delve Bonus Loot"] = true
L["Nemesis Strongbox: %d/%d packs"] = true
L["Sanctified Banner: Grand Spoils earned"] = true
L["Sanctified Banner: bonus Spoils secured"] = true
L["Sanctified Banner: kill the Voidfused Rager"] = true
L["Sanctified Banner: find it for bonus loot"] = true
L["Deaths:"] = true
L["Lives:"] = true

-- Data/Widgets.lua
L["Tier %d"] = true

-- UI/AutoQuestPopup.lua
L["Click to view quest"] = true
L["Quest Complete!"] = true
L["Quest Discovered!"] = true

-- UI/Commands.lua
L["tracker locked."] = true
L["tracker unlocked."] = true
L["position and size reset."] = true
L["Blizzard's quest tracker is in use - see /eqot, General."] = true
L["No quests to follow."] = true
L["On this version of the game, following the closest quest needs Everything Quests installed."] = true
L["None of your quests has a distance to follow."] = true
L["no Everything Quests configuration found to import."] = true
L["Import from Everything Quests"] = true
L["Reset this profile to defaults and replace it with your Everything Quests tracker settings?\n\nThis cannot be undone. Make a new profile first if you want to keep the current one."] = true
L["commands:"] = true

-- UI/Dialog.lua
L["OK"] = true

-- UI/GamepadNav.lua
L["The Gamepad UI is off."] = true
L["You cannot move the gamepad cursor into the tracker while in combat."] = true
L["The tracker is hidden."] = true
L["The tracker is minimized."] = true

-- UI/GamepadPrompt.lua
L["The Gamepad UI was switched, so the quest tracker should switch too. Reload the interface now?"] = true
L["Reload"] = true
L["Not now"] = true
L["You are using the Gamepad UI. The game's own quest tracker works with a controller. This one can be reached with LB, RB and Up on the D-pad, but has not been tested with a controller yet."] = true
L["Use the game's quest tracker while the Gamepad UI is on? The interface reloads. You can change this later on the General tab."] = true
L["No"] = true

-- UI/Masque.lua
L["Quest Item Buttons"] = true
L["Delve and Scenario Spells"] = true

-- UI/Minimize.lua
L["You cannot expand the tracker in combat while a quest item or spell button is out."] = true

-- UI/QuestDetails.lua
L["%d XP"] = true
L["Choose one:"] = true
L["Track Quest"] = true
L["Show on Map"] = true

-- UI/QuestieCoexist.lua
L["Questie's own quest tracker is on screen alongside this one.\n\nHide Questie's tracker? You can change this later on the General tab. This only hides the frame, and leaves Questie's settings and tracked quests alone."] = true
L["Hide it"] = true
L["Keep both"] = true

-- UI/RewardTooltip.lua
L["Equip \226\128\148 empty slot"] = true
L["Equipped: ilvl %d"] = true
L["+%d ilvl upgrade"] = true
L["%d ilvl lower"] = true
L["Same item level"] = true
L["ilvl %d"] = true
L["Time Left: "] = true
L["Click the icon to focus this quest, or again to clear it."] = true
L["Click the title to open the quest log."] = true
L["This quest cannot be shared."] = true

-- UI/Row.lua
L["Complete"] = true
L["%d yd"] = true
L["Stop the voice-over"] = true
L["Play this quest's voice-over"] = true
L["Find Group"] = true
L["Open the Premade Group Finder for this quest."] = true

-- UI/RowMenu.lua
L["You cannot abandon a quest while in combat."] = true
L["You cannot share a quest while in combat."] = true
L["This game version cannot abandon quests from the tracker."] = true
L["That quest is no longer in your quest log."] = true
L["You cannot open the map from the tracker while in combat."] = true
L["While the Gamepad UI is on, open the map with your controller."] = true
L["Pin to tracker"] = true
L["Unpin from tracker"] = true
L["Focus"] = true
L["Unfocus"] = true
L["Super-track (follow arrow)"] = true
L["Pop Out Quest Details"] = true
L["Search on Wowhead"] = true
L["Search on YouTube"] = true
L["Abandon Quest"] = true
L["Minimize Quest"] = true
L["Maximize Quest"] = true

-- UI/Scenario.lua
L["Final Stage"] = true
L["Stage %d"] = true

-- UI/ScenarioBonusHUD.lua
L["Unlock (allow moving)"] = true
L["Lock position"] = true
L["Reset position"] = true

-- UI/Sections.lua
L["Zone Progress"] = true
L["Quests"] = true
L["Achievements"] = true
L["Endeavors"] = true
L["Profession"] = true

-- UI/TodoCounts.lua
L["These are the quests showing now."] = true
L["Click to show only these quests."] = true

-- UI/Tracker.lua
L["%s (reversed)"] = true
L["Sort Order: %s"] = true
L["Click the current order again to reverse it."] = true
L["All zones"] = true
L["Select all"] = true
L["Deselect all"] = true
L["Zones"] = true
L["Open the options panel"] = true
L["Expand the tracker"] = true
L["Minimize the tracker"] = true
L["Tracker locked"] = true
L["Use /eqot unlock to move it."] = true
L["Drag to move. Open the options to resize."] = true
L["Drag to move, corner grip to resize."] = true
L["/eqot for options"] = true
L["Click a zone to see its quests alone, and Shift-click to add more zones or take one off."] = true
L["a visibility rule is keeping the tracker hidden - see /eqot, General."] = true

-- UI/WhatsNew.lua
L["Prefer quiet updates?"] = true
L["Switch these notices to a clickable chat link, or turn them off, under %1$s > %2$s > %3$s, or tick the %4$s box below."] = true
L["Don't show these again"] = true
L["Go to this setting"] = true
L["Thanks for using %s!"] = true
L["Found a bug or have an idea? Use the Discord button at the top of this window."] = true
L["Type %s anytime to see this again."] = true
L["Stops What's New notices entirely. You can turn them back on under /eqot > General > After an update."] = true
L["Got it"] = true
L["Open Options"] = true
L["[See what's new]"] = true
L["%1$s updated to %2$s - %3$s"] = true

-- Convert the `true` sentinels to their key (the self-keyed English default).
for k, v in pairs(L) do if v == true then L[k] = k end end
