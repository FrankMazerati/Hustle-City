# Hustle City Unreal Project Scaffold

**Status:** source scaffold extracted from PR #11 into a focused branch. Static contract checks are provided; no Unreal Editor build has been run.

## Project identity
- Project descriptor: `ENGINE/unreal/HustleCity.uproject`
- Runtime module: `HustleCity`
- Game mode: `AHustleCityGameMode`
- Initial player character: `AHCPlayerCharacter`
- Input mappings: WASD movement, mouse look, Space jump.

## Build gate
The project descriptor's `EngineAssociation` is intentionally blank. Select and install the exact UE5 minor version on the ZBook, then set the association and build the Editor target. The source targets UE5 APIs and currently uses `EngineIncludeOrderVersion.Unreal5_4`; do not claim compatibility with another engine release until the actual build passes.

## Current implementation boundary
- This is a C++ project and greybox-generation scaffold.
- `BuildHustleCityBlockout.py` is an Unreal Editor Python script and must be run inside an Editor session with the Python Editor Script Plugin enabled.
- The greybox script creates placeholder geometry only; it is not the approved city map, final district layout, or production art.
- The scaffold does not yet include the Character Creator UI, production character meshes, animation assets, city streaming, NPC runtime, or complete game loop.
- Static GitHub Actions tests validate JSON, file/module consistency, configured input names, and Python syntax. They do not replace UnrealBuildTool or Editor compilation.

## Next workstation verification
1. Choose the UE5 minor version supported by the workstation.
2. Set `EngineAssociation` and generate project files.
3. Build `HustleCityEditor` and `HustleCity`.
4. Launch the Editor, open the project, and verify the default map path.
5. Run the blockout script in the Editor and confirm the level saves.
6. Record engine version, build logs, and any corrections before marking the scaffold build-verified.
