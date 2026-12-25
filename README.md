# Village Battle — Procedural 3D Android Game

This repository is the **game source and automated world-to-APK pipeline**.

## Engine pipeline
1. GitHub Actions checks out this source.
2. It downloads Blender and the open-source [Game Architect](https://github.com/dottyboy/GameArchitect) procedural content add-on.
3. Blender runs Game Architect's seeded world generator to build terrain, rivers, biomes, roads, settlements, villages and monuments, exporting engine-ready GLB chunks.
4. Generated chunks are copied into this Godot project and imported as 3D game assets.
5. Godot loads the generated world, adds the playable character, mobile touch UI and two autonomous armies.
6. CI validates the project, exports an Android debug APK, verifies the APK archive, and uploads **only the APK** as the download artifact.

## Build
Open **Actions → Procedural Village Battle → Run workflow** or push a commit to `main`.

The resulting artifact is named `VillageBattle-Android-APK` and contains only `VillageBattle.apk`. GitHub wraps downloadable artifacts in a ZIP; unzip it to get the APK.

## Important reality / project status
Game Architect generates procedural environments and architectural assets; it is not a one-click commercial photorealistic game maker. Generated architecture is assembled from procedural geometry/materials. The current gameplay script implements a playable prototype with touch controls and AI combat; advanced skinned soldier models, mocap animations, extensive interiors, sound, save system and device performance certification remain future production tasks. A successful CI build confirms export and package integrity, not that it was play-tested on a physical phone.

## License
Game Architect is downloaded at build time under GPL-3.0-or-later; its source and license remain upstream. This game's authored files are in this repository. Check third-party asset licenses before adding external character/animation packs.
