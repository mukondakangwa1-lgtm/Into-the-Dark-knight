# Into the Dark Knight

A **co-op survival FPS** built with **Godot 4** — inspired by Call of Duty, but with its own world: a place where a hidden war between angels, fallen angels, giant Nephilim and cosmic travellers shapes everything humanity believes. Zombies of many kinds haunt the night, the most powerful fallen angels lie frozen beneath the Arctic ice, and alien technology is the only thing that can kill them.

> Story is being written together — see [docs/STORY.md]. It grows with every conversation.

## Current status — Build 0.2 (playable prototype + Mission 1)

**Campaign:**
✅ **Mission 1 — "The Night Comes"**: a coastal village on the edge of the
   bottomless sea. Find the machete, grab the old hunting rifle, hold the
   house against the corrupted villagers — and face the fallen-angel agent
   who came for your mother.

**Core systems:**
✅ First-person movement: WASD, sprint, crouch, jump, mouse look, head bob, FOV kick
✅ Weapons: hunting rifle (semi-auto), assault rifle (auto), machete melee (V), switching (1/2)
✅ Flashlight (toggle with **F**) — essential when night falls
✅ Full day/night cycle: sun, moon, sky, fog, real darkness at night
✅ Zombie variants: shamblers (test range) + corrupted villagers (Nephilim-made)
✅ HUD: crosshair, health, ammo, kills, objectives, subtitles, interact prompts
✅ Pause menu (ESC), death & respawn, main menu, mission-complete screen

❌ Co-op (2–4 players) — planned, uses Godot's built-in multiplayer
❌ More campaign missions, horde mode, PvP — planned, see [docs/ROADMAP.md]

## How to run (your Dell with Linux Mint)

1. Install **Godot 4.3+** (Standard build) from <https://godotengine.org> — no SDK or compiler needed.
2. Open the Godot project manager → **Import** → select `project.godot` in this folder.
3. Press **F5** to run.
4. To make a standalone game: **Project → Export → Linux** (requires the Linux export templates).

The project uses the GL Compatibility renderer, so it runs on any GPU, including older integrated graphics.

## Controls

| Key | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| Shift | Sprint |
| Ctrl | Crouch |
| Space | Jump |
| LMB | Fire |
| R | Reload |
| F | Flashlight |
| V | Melee (machete) |
| E | Interact (pick up weapons) |
| 1 / 2 | Switch weapon |
| ESC | Pause / menu |

## Project layout

```
project.godot          Godot project file (open this)
icon.svg
src/
  core/input_manager.gd   registers all input actions (in code, version-proof)
  player/player.gd        FPS controller (camera, movement, health, flashlight)
  player/weapon.gd        hitscan rifle (configurable: auto / semi-auto)
  player/melee_weapon.gd  machete melee attack
  enemies/zombie.gd       enemy base: shambler + corrupted variants
  world/day_night.gd      sun/moon/sky/fog cycle driver
  world/test_range.gd     free-play demo level (town + bush)
  world/mission1.gd       Mission 1 — "The Night Comes" (coastal village)
  ui/hud.gd               crosshair, health, ammo, objectives, subtitles, menus
  ui/main_menu.gd         title screen
scenes/
  main_menu.tscn
  levels/test_range.tscn
  levels/mission1.tscn
assets/                  models / textures / audio / fonts (future)
docs/                    STORY.md, ROADMAP.md
```

Everything is built procedurally in GDScript (no binary assets yet), so the whole game is plain text — easy to review, version, and extend.

## Ideas are welcome

This is a living project: tell me more about the world (see the open questions in [docs/STORY.md]) and I'll keep coding.
