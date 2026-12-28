# Changelog

## Unreleased

- **[New]** See which add-ons don't match your sets: "Show in list" in the reload window opens the AddOn List on just those, and the filter dropdown has a new "Doesn't match sets" entry. In every view, a green or red bar marks the add-ons that should be enabled or disabled.

## v7 - 2026-12-27

- **[New]** Override a set for the character you're playing: always on or always off. Suggested by hadevyserion on CurseForge.
- **[New]** Conditions can be turned around to "All except these". Suggested by nemesis6151 on CurseForge.
- **[New]** Untick "Manage" to pause your sets for a character, for example to test add-ons.
- **[New]** Show only the enabled or only the disabled add-ons, with a new dropdown next to the grouping. Suggested by Nervescraper ([#5](https://github.com/whytspace/AddOnListPlus/pull/5)).
- **[Change]** `/alp on`, `/alp off` and `/alp toggle` are now `/alp all` for all characters and `/alp char` for the one you're playing. Macros need to be updated: `/alp toggle Streaming` becomes `/alp all on,off Streaming`.
- **[Change]** When no set applies to a character, only AddOn List+ loads. Before, its add-ons stayed as they were.

## v6 - 2026-12-17

- **[New]** Sets can be limited to an input device (controller or keyboard & mouse), suggested by randommer on CurseForge ([#3](https://github.com/whytspace/AddOnListPlus/issues/3)).
- **[New]** Simplified Chinese (zhCN) localization.
- **[Fix]** Professions now work properly in sets on Classic Era and TBC Anniversary, reported by fireymerlin on CurseForge ([#4](https://github.com/whytspace/AddOnListPlus/issues/4)).

## v5 - 2026-12-14

- **[New]** A legend at the bottom of the sets panel explains the AddOn List's name colors and checks.
- **[Change]** The first-start choice is confirmed with a "Continue" button right below the options, instead of "Import" at the bottom of the window.

## v4 - 2026-12-07

- **[New]** Sets can be limited to professions.
- **[Fix]** The Guilds count in the conditions menu no longer goes missing when a guild and "No guild" are both ticked.

## v3 - 2026-12-07

- **[New]** Sets can be limited to guilds, as a whole or just some of their ranks, or to characters in no guild.
- **[New]** The conditions menu shows how many values each condition has ticked, and the level range.
- **[Change]** Ticking or unticking an add-on no longer switches its load-on-demand modules too.
- **[Fix]** The right-click menu's group and reset entries no longer bypass your sets: they edit the selected set.

## v2 - 2026-12-05

- **[New]** `/alp on`, `/alp off` and `/alp toggle` switch a set from chat or a macro.
- **[New]** The API can create, rename, delete and switch sets and add or remove their add-ons.
- **[Fix]** WoW Forever character names are no longer cut off in the Characters menu.

## v1 - 2026-11-30

- **[New]** First release.
