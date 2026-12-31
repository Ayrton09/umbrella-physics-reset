# Umbrella Physics Reset 1.0.0

Some maps, mostly minigames, change the server's physics settings and the game never puts them back, so the next maps play with slow, weak or reversed physics until a restart. This plugin restores them.

## Features

- Restores `phys_timescale`, `phys_pushscale`, `sv_turbophysics` and `sv_gravity` on every map change. Your own values in `server.cfg` are kept.
- Does not touch anything during a map, so minigames that need special values keep working.
- `sm_resetphysics` (generic admin flag, `b`) restores the settings without changing the map.
- The SourceMod log names the maps that end with changed values.
- Messages in the 33 SourceMod languages.

## Install

Extract `umbrella-physics-reset-1.0.0.zip` into the `cstrike/` folder and restart the server. There is nothing to configure.

## Notes

- Requires SourceMod 1.12 or newer. Counter-Strike: Source only.
- Built against SourceMod 1.12.0-git7273.
