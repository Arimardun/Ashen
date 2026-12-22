# ECLIPSE

ECLIPSE is a dark-fantasy third-person action RPG prototype targeting Android first, with a separate Three.js browser preview.

## Visual direction

Locked target: Elden Ring-inspired dark fantasy — grounded medieval silhouettes, weathered materials, cold moonlit shadows, restrained crimson effects, atmospheric depth, and readable combat.

## Browser prototype

After the GitHub Pages deployment completes, open:

https://arimardun.github.io/Ashen/

The browser build uses Three.js from a CDN and supports mobile touch controls as well as keyboard play. It now uses a detailed castle courtyard, displaced terrain, 1K PBR surfaces, instanced ruined masonry/vegetation, and the imported hero locomotion/combat clips. Mobile rendering caps device pixel ratio at 1.25 and uses a single 1024px directional shadow map.

### Controls
- Touch joystick or WASD / arrow keys: walk
- Hold RUN or Shift: sprint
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

The hero knight source is rigged without embedded clips. ECLIPSE now loads CC0 walk/run clips from a second 24-joint model with the same Mixamo-style rig signature, then shares the inquisitor's matching-rig idle and slash/attack clip with the hero. The sword also has a timed swing. These bindings are validated in the headless Godot startup job; final animation quality and retarget alignment still need visual testing on-device.

### Validation

GitHub Actions runs a headless Godot import and startup check on project changes. The target Android phone still needs an on-device test for rendering quality, import time, memory use and frame rate.

## Asset credits

- Medieval character, weapon and prop GLBs: vibeassets.io, CC0 1.0.
- Modular Fort 01: Rico Cilliers / Poly Haven, CC0 1.0. Source: https://polyhaven.com/a/modular_fort_01.

## Android rendering profile

- Godot Mobile renderer (Vulkan-capable Android path).
- 0.85 3D render scale and 2x MSAA to balance clarity and fill rate.
- 2048 directional shadow map with a 30 m shadow distance; point lights do not cast shadows.
- Environment and ground PBR maps are 1K; environment geometry uses instancing for repeated rubble and vegetation in the browser build.
- Device-specific FPS, thermal behaviour and memory still need profiling on the target phone.
