# Umbrella Physics Reset

![SourceMod](https://img.shields.io/badge/SourceMod-1.12%2B-orange)
![Game](https://img.shields.io/badge/game-CS%3AS-orange)
[![License](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

Some maps, mostly minigames, change the server's physics settings, and Counter-Strike: Source never puts them back: the next maps play with slow, weak or reversed physics until the server restarts. This plugin restores those settings on every map change, or right away with a command.

## What it restores

| Setting | What it does | Game default |
| --- | --- | --- |
| `phys_timescale` | Speed of the physics | `1` |
| `phys_pushscale` | How hard objects are pushed | `1` |
| `sv_turbophysics` | Simplified physics | `0` |
| `sv_gravity` | Gravity | `800` |

When a map ends, the four go back to the game default, and then your `server.cfg` sets your own values as usual. During a map nothing is touched, so minigames that need special values keep working.

If a map ended with changed values, the SourceMod log says which map and which values:

```text
Map mg_50arenas_v1 ended with changed physics settings: phys_timescale 0.65 (server: 1)
```

## Command

| Command | Access | Description |
| --- | --- | --- |
| `sm_resetphysics` | Generic (`b`) | Restores the settings now, without changing the map, and says what changed. |

Using it in the middle of a minigame that needs its own values can affect that round.

## Your own values

Put them in `server.cfg`, which runs on every map. A value typed in the console, or set only at startup (command line, `autoexec.cfg`), is lost on the next map change.

If you load the plugin in the middle of a map, the command uses the game defaults until the next map.

## Installation

Requires SourceMod 1.12 or newer.

1. Copy the `addons` folder into `cstrike/`.
2. Restart the server, so it starts from clean values.

There is nothing to configure.

## Translations

The messages are in the 33 languages of SourceMod. The languages other than English and Spanish have not been reviewed by native speakers yet: corrections are welcome.

## License

[GPLv3](LICENSE)
