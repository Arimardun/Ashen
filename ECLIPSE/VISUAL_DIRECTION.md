# ECLIPSE — Visual Direction

## Locked reference
Elden Ring-inspired dark fantasy: grounded medieval realism, oppressive scale, restrained colour, atmospheric depth, and readable combat silhouettes. This is a visual target, not a claim that the current prototype already matches AAA production quality.

## Art direction
- Palette: cold slate, weathered iron, charcoal stone, muted bone; crimson reserved for the altar, wounds, and rare void magic.
- Lighting: overcast moonlight as the broad key, cool ambient fill, small motivated warm/red practical lights, deep but readable shadows.
- Environments: large ruined fortifications, layered silhouettes, broken masonry, worn paths, sparse dead vegetation, distant landmarks, fog that creates depth rather than hiding the scene.
- Materials: physically based stone, oxidized metal, worn leather, rough cloth; varied roughness and believable scale. Avoid flat single-colour primitives.
- Characters: human proportions, layered royal plate, cloth underlayers, proper gauntlets/greaves/helmet, believable longsword proportions and weight.
- Camera: third-person, slightly elevated over-shoulder framing; stable follow; preserve forward-focused exploration.
- Effects: restrained bloom, subtle particles, grounded impact sparks and dark-red hit response. No oversized neon effects.

## Quality strategy
Target Android first. Use Godot's Mobile renderer on Vulkan-capable devices, then profile on the actual phone. Keep scalable settings for shadow map size, internal render scale, foliage density, effects, and view distance. Never enable every expensive effect by default.

## Current project reality
The current Godot scene is a procedural greybox with primitive character/enemy meshes. Renderer selection improves the available 3D pipeline but does not create high-detail assets. Reaching the target requires replacing those placeholders with authored/licensed character, animation, environment, and material assets, then profiling and tuning them on-device.

## Build order
1. Establish stable Mobile-renderer baseline and verify startup on the target Android device.
2. Replace hero placeholder with a rigged, animated humanoid and layered royal armour.
3. Replace wraith placeholders with rigged enemy assets and readable hit/death animation.
4. Replace arena boxes with modular ruined-castle environment, terrain, rocks, dead trees, decals, and distant silhouettes.
5. Add PBR material sets, baked/efficient lighting where practical, controlled fog, and tuned shadows.
6. Rework combat presentation: animation-driven sword arcs, impact timing, dark-red hit feedback, and restrained particles.
7. Profile GPU/CPU/memory on device; ship Low/Medium/High presets.

## Acceptance bar
Do not call the graphics upgrade complete until the Android build runs without import freezes/crashes, camera and controls remain responsive, the hero/enemies use real rigged assets, and the environment reads as a coherent dark-fantasy location rather than a primitive arena.
