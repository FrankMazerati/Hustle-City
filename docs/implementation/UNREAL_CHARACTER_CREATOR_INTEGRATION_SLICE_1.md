# Unreal Engine Character Creator — Integration Slice 1

**Status:** implementation contract; not yet an Unreal runtime implementation.
**Branch:** `feature/character-creator-studio-v1`
**Primary engine:** Unreal Engine 5
**Inputs:** `SHARED_CORE/content/character_creator_v1.json` and `SHARED_CORE/schemas/character-save.schema.json`

## Repository integration gate

The existing Unreal project scaffold has now been extracted from PR #11 into the focused PR #30 branch `feature/unreal-project-scaffold-salvage`:
- Project: `ENGINE/unreal/HustleCity.uproject`
- Runtime module: `HustleCity`
- Module rules: `ENGINE/unreal/Source/HustleCity/HustleCity.Build.cs`
- Existing character base: `AHCPlayerCharacter`
- Existing game mode: `AHustleCityGameMode`

This is a focused source-branch scaffold, not proof that the project is already present on `main`: PR #30 must be reviewed and integrated before this feature can build on the default branch. The `.uproject` currently has an empty `EngineAssociation`, so the exact UE5 minor version remains unpinned. The inspected scaffold does not yet establish a production UMG/CommonUI creator screen or verified character asset conventions.

Do not create a second Unreal project or a disconnected sample. Once PR #11 is salvaged and the selected UE5 installation is available, integrate this feature into the existing `HustleCity` module and verify it with an Editor build.

## Runtime ownership

| Unreal responsibility | Proposed type | Contract |
|---|---|---|
| Creator screen | `UHCCharacterCreatorWidget` (UUserWidget) | Owns navigation, selection state, theme switching and control events; no hard-coded character data |
| Preview scene | `AHCCharacterPreviewActor` | Owns preview mesh component, spring arm, camera and preview-only animation instance |
| Character appearance | `UHCCharacterAppearanceComponent` | Applies body/face/hair/material parameters and equipped item IDs to a compatible character |
| Catalog/config | `UHCCharacterCreatorData` (UPrimaryDataAsset or validated JSON loader) | Loads approved creator config, preset metadata, option catalogs and asset IDs |
| Persistence | `UHCCharacterSaveGame` (USaveGame) | Serializes the versioned save contract; migrates older versions explicitly |
| Animation preview | `UHCCharacterPreviewAnimInstance` | Blends idle/walk/run/swagger/pose/dance only when compatible clips and rig are registered |

Names are proposed until reconciled with existing modules and naming conventions.

## UI composition contract

- Keep the approved side-by-side male/female studio identity: men's dark navy/black with electric blue/silver; women's deep purple/black with violet/lavender/metallic accents.
- Use the original approved male and female starter presets. Do not invent substitute starter meshes.
- Center: large full-body 3D viewport. Left: searchable customization categories. Right: live values, style/confidence/movement controls and preview actions.
- Controls use the established dimensional beveled neon treatment, not stock flat buttons.
- Male/female selection changes the studio theme and loads the corresponding editable preset; it does not lock the user's available appearance options.
- Heritage search is optional and multi-select. It never automatically forces skin tone, face, hair, clothing, behavior or movement.
- Minimum age is 14. Ages 14–17 must use the age-appropriate, nonsexualized wardrobe/content profile.

## Event/data flow

1. Widget requests creator config and starter preset metadata from the catalog.
2. User edits a draft character state; the appearance component applies valid changes to the preview actor.
3. Camera controls operate on the preview actor only (orbit, zoom, pan, front/side/back).
4. Animation controls request a registered preview clip; unavailable clips show a clear unavailable state rather than pretending to animate.
5. Save validates age and the versioned save contract, then writes through SaveGame.
6. Load restores identity/appearance/wardrobe/preview values and resolves IDs through the asset registry.
7. Gameplay Swagger score remains independent from creator confidence and movement intensity.

## First runnable milestone

- Screen opens in the actual game project.
- Both preset cards are selectable; until the exact meshes arrive, the viewport reports the missing mesh asset and uses a neutral placeholder only for layout testing (never label it as the approved character).
- Theme switching, tab navigation, heritage multi-select, numeric appearance controls, style selection, confidence and movement sliders update a draft state.
- Save/load round-trip works for the data fields that are implemented.
- Missing meshes, rigs, garments or animations are reported explicitly.
- Automated tests cover age validation, independent heritage/appearance fields, confidence vs gameplay Swagger separation, and save migration/version handling.

## Asset handoff for tomorrow

The original reference images will be staged as reference-only inputs. Each starter preset will resolve to a real mesh, skeleton/rig, material set and animation compatibility record only after those assets are generated/imported and reviewed. The source images are not themselves production skeletal meshes.
