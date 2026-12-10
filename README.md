# Village Showcase

A low-poly fantasy village built in Unity 6 for the GameDev Final Rendering Showcase.

The scene is set in a forest valley at dusk. It has a central campfire, a pond, and three houses. You can explore the village in first-person view and enter all three houses.

## Features

- **Village Environment:** An 80 × 80 m valley with forest, dirt paths, houses, and a pond.
- **Lighting:** Dusk lighting, warm lanterns, fireplaces, and baked global illumination.
- **Probes:** Light Probes and Reflection Probes for better lighting and reflections.
- **Water Shader:** Custom pond water with animated ripples, depth tint, and reflections.
- **Materials:** Glowing windows, lanterns, wet rocks, wood, stone, and metal.
- **Visual Effects:** Campfire embers, chimney smoke, falling leaves, fireflies, and indoor dust.
- **Post-Processing:** Bloom, color adjustments, ACES tonemapping, vignette, and white balance.

## Technology

| Component | Version or Tool |
|---|---|
| Game Engine | Unity 6.0.6 |
| Render Pipeline | Universal Render Pipeline 17.6.0 |
| Renderer | Forward+ |
| Lighting Bake | Progressive CPU Lightmapper |
| Player Controller | Unity Starter Assets |
| Custom Shader | HLSL URP Lit |

The project uses URP. It does not use HDRP.

## Scene

**Main Scene:** `Assets/Scenes/VillageShowcase.unity`

The village has four main areas:

- South entrance and forest trails
- Central campfire clearing
- Pond and wooden viewing deck
- Three accessible houses

## Controls

| Action | Keyboard |
|---|---|
| Move | W, A, S, D |
| Look | Mouse |
| Jump | Space |
| Sprint | Left Shift |

Gamepad controls are also supported.

## Credits

This project uses two Unity Asset Store packages:

- **Stylized Low Poly Village & Nature** by NinfeaLM — Provides the base houses, props, vegetation, and some visual effects.
- **Starter Assets Character Controllers** by Unity Technologies — Provides the first-person controller and input system.

The village layout, lighting setup, custom water shader, materials, additional particle effects, post-processing, and runtime scripts were independently created or configured for this project.
