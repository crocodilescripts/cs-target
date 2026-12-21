# CS Target

Targeting (hold Alt, click) for QBCore, made by Crocodile Scripts. Free.

## Install

1. Put the `cs-target` folder in your resources.
2. In server.cfg add `ensure cs-target` before the scripts that use it, and remove `ensure qb-target` / `ensure ox_target`.

## Settings

- `config.lua`: language (en / ro), key, distance, colours and sizes (`Config.Theme`).
- `config_targets.lua`: your own target options, without editing other scripts.

## Exports

Scripts that call `exports['qb-target']` or `exports.ox_target` work without changes (not included: AddComboZone, AddEntityZone).
`exports['cs-target']:SetTheme({ Color = '#ef4b36' })` changes the colours while the server runs.

## Credit

Made by Crocodile Scripts (byCrocodile), https://cs-script-s.tebex.store. Free to use and modify under CC BY-NC 4.0 (see LICENSE): keep the credit, do not sell it or any copy of it.
