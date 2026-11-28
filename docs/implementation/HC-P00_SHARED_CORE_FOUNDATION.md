# HC-P00 — Shared Core Foundation (first implementation slice)

**Status:** Authored; automated tests are included. Unreal Editor validation has not been performed.

## Purpose

Create the first executable, engine-neutral contract layer so later city, character, vehicle, NPC, mission and economy work can share stable data without coupling the canonical rules to Unreal or Unity.

## Delivered in this slice

- Versioned JSON Schemas for spatial entities, asset provenance records and content registries.
- Standard-library Python validator for those three record types.
- Example records and unit tests, including negative cases.
- A CI workflow that runs the validator and test suite on pushes and pull requests.

## Contracts

### Spatial entities
- Distances are meters; angles are degrees.
- Position, rotation and scale are explicit.
- Scale components must be greater than zero.
- No world-axis, forward-vector or handedness choice is invented here. Engine adapters must convert explicitly after the shared world coordinate convention is approved.

### Asset provenance
- Every tracked asset declares owner, version, intended use, source reference, license identifier and validation state.
- An example marked `unverified` is not proof of an asset download, license review or import.

### Content registry
- Content uses stable lowercase IDs independent of display names.
- IDs are unique within each registry.
- The registry is metadata only; it does not claim the listed world locations are built or playable.

## Run locally

```bash
python tools/shared_core/validate.py SHARED_CORE/examples
python -m unittest discover -s tests -p 'test_shared_core_validator.py' -v
```

## Deliberately not decided in this slice

- Exact UE5 minor version and workstation toolchain.
- World origin, forward axis, handedness and final block/grid dimensions.
- Unreal C++ module names, plugin boundaries and target hardware budgets.
- Live backend, database deployment, network authority implementation and binary asset import.

These remain governed by existing project decisions and require creator review where unresolved.
