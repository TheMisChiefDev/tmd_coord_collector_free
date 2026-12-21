# TMD Coord Collector (Free) v1.0.0

A lightweight in-game tool for collecting `vector3` coords quickly. You walk around, press E to drop points, check them in a live list, and they're saved to a text file grouped by session label. It's handy for job points, spawn spots, patrol routes and prop placement.

## Features
- Live on-screen list of every coord as you add it
- Delete bad points by clicking **X** or with the arrow keys
- Session labels (e.g. `Roofer`, `House1`), each saved as its own timestamped block
- Ignores points less than 0.3m from the last one
- Z is set to feet level (player Z - 1.0)
- Rounded to 2 decimals in `vector3(x, y, z)` format

## Commands & keys
| Input | Action |
|---|---|
| `/pointdev` | Start a session (enter a label), or stop and save |
| **E** | Add your current position |
| **Arrow Up / Down** | Move the highlight through the list |
| **Enter** or **Arrow Left / Right** | Delete the highlighted coord |
| **Left ALT** | Show/hide the mouse cursor (ESC also hides it) |
| **X** button (in the list, cursor showing) | Delete that coord |
| **Backspace** | Stop and save (ESC is blocked so the pause menu won't open) |
| **ESC** (label box) | Cancel |

Backspace and ALT can be rebound in Settings > Key Bindings > FiveM, and the defaults are in `config.lua`.

## Output
Saved to `collected_coords.txt` in the resource folder, with each new session added to the end:
```
===== SESSION: Roofer - 2026-10-13 18:45:12 (18 coords) =====
vector3(123.45, 678.90, 45.67)
```

## Install
1. Extract to `resources/tmd_coord_collector`
2. Add `ensure tmd_coord_collector` to your `server.cfg`
3. Restart the server (or run `refresh` then `ensure tmd_coord_collector`)

## Dependencies
None. It's standalone and works with Qbox, QBCore, ESX or no framework. The chat messages use the default `chat` resource.

## Permissions
By default only admins can use `/pointdev` (`Config.AdminOnly = true`). Allowed: anyone with the ace `command.pointdev` (e.g. `add_ace group.admin command.pointdev allow`) or a qbx_core group in `Config.QbxGroups`. Set `Config.AdminOnly = false` to let everyone use it.

## Want more?
The paid **TMD Coord Collector v1.1.0** adds a resizable radius zone mode and a poly field mode that outputs `lib.zones.poly`, with inside checks and mode cycling. You can get it on the TMD Tebex store.

## License
MIT. See `LICENSE`.
