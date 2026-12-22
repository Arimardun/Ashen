# ECLIPSE

ECLIPSE is a dark-fantasy third-person action RPG prototype targeting Android first, with a separate Three.js browser preview.

## Visual direction

Locked target: Elden Ring-inspired dark fantasy — grounded medieval silhouettes, weathered materials, cold moonlit shadows, restrained crimson effects, atmospheric depth, and readable combat.

## Browser prototype

After the GitHub Pages deployment completes, open:

https://arimardun.github.io/Ashen/

The browser build uses Three.js from a CDN and supports mobile touch controls as well as keyboard play.

### Controls
- Touch joystick or WASD / arrow keys: move
- ATTACK or Space: longsword attack
- VOID or Q: rare area magic (18-second cooldown)
- USE or E: interact with the altar

## Godot project

Open this folder in Godot 4.5. The project uses the Mobile renderer as its high-quality Android path. If the device does not support the required Vulkan features, switch to Compatibility in Project Settings > Rendering > Renderer.

### Imported assets

The assets in assets/ are CC0 1.0 models sourced from vibeassets.io:
- Realistic rigged Gothic plate knight for the player
- Rigged hooded inquisitor with included animation clips for enemies
- PBR longsword, wall torches and stone fireplace

The hero knight is rigged but its source file currently has no published animation clips. Movement and combat remain functional, but a matching walk/run/attack animation set is still a required art milestone. The inquisitor has built-in idle and gesture/attack-like clips.

### Validation

GitHub Actions runs a headless Godot import and startup check on project changes. The target Android phone still needs an on-device test for rendering quality, import time, memory use and frame rate.

## Asset credits

- Medieval character, weapon and prop GLBs: vibeassets.io, CC0 1.0.
- Modular Fort 01: Rico Cilliers / Poly Haven, CC0 1.0. Source: https://polyhaven.com/a/modular_fort_01.
