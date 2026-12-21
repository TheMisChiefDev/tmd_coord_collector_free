# Changelog

## v1.0.2
- Stop + save moved from ESC to **Backspace** (rebindable); ESC no longer opens the pause menu during a session
- **Left ALT** toggles the mouse cursor so the X delete buttons can be clicked (ALT/ESC hides it again)
- **Enter** now deletes the highlighted coord (as do Left/Right)
- Fixed wrong number in the "Deleted #" message
- Stopping with no coords now tells you and writes nothing
- /pointdev permission check (ace `command.pointdev` and/or qbx_core groups) via `config.lua`
- Server validates saves (permission, max points, label length); renamed events to `tmd_coord_collector:*`
- ESC in the label box cancels

## v1.0.1
- TMD branding: header block + console banner. Old startup banner removed. No logic changes.

## v1.0.0 (Free) - 2026-10-13
Initial free release.
- `/pointdev` sessions with labels, E to add, arrow keys or the X button to delete, ESC to stop and save
- Saves sessions to `collected_coords.txt` with a timestamped header for each one
- Tidy-up for release: consistent indentation and comments, repeated code moved into small helpers, local functions, duplicate CSS merged, debug/banner prints shortened, clean fxmanifest, new README and LICENSE. Behaviour is unchanged.

## Upcoming / paid version: v1.1.0
Available on the TMD Tebex store.
- **Radius mode:** place a zone centre and resize the radius live
- **Poly field mode:** drop corner points to outline an area, saved in `lib.zones.poly` format for ox_lib
- **Inside check:** test whether you're standing inside the zone you've built
- **Mode cycling:** switch between point, radius and poly modes in one session
