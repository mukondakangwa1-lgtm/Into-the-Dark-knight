# ROADMAP.md

## ✅ M0 — Foundation (Build 0.1, done)
- Godot 4 project, GL Compatibility renderer (runs anywhere on Linux)
- Input system registered in code
- FPS player controller (move / sprint / crouch / jump / look / bob / FOV)
- Hitscan assault rifle (auto fire, recoil, spread, reload, ammo)
- Flashlight
- Day/night cycle (sun, moon, sky, fog, ambient light)
- Demo level: town + bush, lamps, buildings, trees, boundary
- Zombies that spawn at night, hunt, attack, die (headshots ×2)
- HUD (crosshair, health, ammo, kills, phase, damage flash, death overlay)
- Pause menu + main menu

## ✅ M1 — Mission 1: "The Night Comes" (Build 0.2, done)
- Mission framework: objectives, interact prompts, subtitles, wave flow,
  mission-complete screen
- Coastal village on the edge of the bottomless sea (house interior,
  village huts, dock, sea, strange light over the water)
- **Corrupted villagers** — Nephilim-made zombies (blood-ritual brand,
  faster/tougher variant)
- **Fallen-angel agent** — boss-like figure: invulnerable, staggers,
  takes the mother into the dark (scripted scene)
- Loadout quest: find the machete, then the old hunting rifle
  (semi-auto, 6 rounds, high damage)
- Machete melee weapon (V), weapon switching (1 / 2)
- Mother NPC with dialogue; subtitles; night-only mission

## 🔜 M2 — Story beats & mission framework expansion
- Intro cinematic / briefing screens per mission
- Mission 2 (next story chapter — needs story answers)
- Objective waypoints / markers

## 🔜 M2 — Arsenal
- Pistol, shotgun, sniper, melee; weapon switching (1/2 keys)
- Weapon feel: sounds, tracers, impact effects, better recoil
- Pickups: ammo, health, weapons

## 🔜 M3 — Enemies & AI
- Zombie variants (fast, armored, boss)
- Nephilim soldiers (shoot back, take cover)
- Navigation (NavMesh) so enemies move around obstacles

## 🔜 M4 — Co-op multiplayer (2–4 players)
- Godot high-level multiplayer (ENet): host / join lobby
- Player sync, enemy sync, hit registration, respawns
- Server authority + lag handling basics

## 🔜 M5 — Horde mode
- Endless night waves, scoreboard, round rewards

## 🔜 M6 — PvP
- Deathmatch arena; later capture-the-point modes

## 🔜 M7 — The wider world
- Rainforest biome, bottomless sea (water + boats), Arctic (the ice prisons…)
- Towns, roads, day/night driven world events

## 🔜 M8 — Polish & release
- Audio (weapons, ambience, music)
- VFX (blood, impacts, fire), animations, models
- Main menu art, settings, save system
- Linux export builds
