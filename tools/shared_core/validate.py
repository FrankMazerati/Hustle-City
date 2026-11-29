#!/usr/bin/env python3
"""Validate Hustle City shared-core JSON records using only the Python standard library.

Usage:
  python tools/shared_core/validate.py SHARED_CORE/examples
  python tools/shared_core/validate.py path/to/record.json
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

STABLE_ID = re.compile(r"^[a-z0-9]+([._-][a-z0-9]+)*$")
SPATIAL_TYPES = {"district", "neighborhood", "building", "station", "landmark", "road_segment", "water_body", "public_space"}
ASSET_TYPES = {"mesh", "texture", "material", "audio", "animation", "character", "environment", "code", "document", "other"}
SOURCE_TYPES = {"original", "fab", "marketplace", "licensed_external", "public_domain", "generated", "unknown"}
VALIDATION_STATES = {"unverified", "pending_review", "approved", "rejected"}
REGISTRY_KINDS = {"district", "neighborhood", "building", "station", "landmark", "business", "character", "vehicle", "activity", "mission", "item"}


def _is_number(value: Any) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _required(obj: dict, fields: tuple[str, ...], errors: list[str], where: str) -> None:
    for field in fields:
        if field not in obj:
            errors.append(f"{where}: missing required field '{field}'")


def _stable_id(value: Any) -> bool:
    return isinstance(value, str) and bool(STABLE_ID.fullmatch(value))


def validate_spatial(record: dict) -> list[str]:
    errors: list[str] = []
    _required(record, ("schema_version", "record_type", "id", "entity_type", "coordinate_space", "units", "transform"), errors, "record")
    if record.get("schema_version") != "1.0": errors.append("schema_version must be '1.0'")
    if record.get("record_type") != "spatial_entity": errors.append("record_type must be 'spatial_entity'")
    if not _stable_id(record.get("id")): errors.append("id must be a lowercase stable ID")
    if record.get("entity_type") not in SPATIAL_TYPES: errors.append("entity_type is not supported")
    if record.get("coordinate_space") != "world": errors.append("coordinate_space must be 'world'")
    units = record.get("units")
    if not isinstance(units, dict) or units.get("distance") != "meters" or units.get("angle") != "degrees":
        errors.append("units must declare distance='meters' and angle='degrees'")
    transform = record.get("transform")
    if not isinstance(transform, dict):
        errors.append("transform must be an object")
        return errors
    for group, fields in (("location_m", ("x", "y", "z")), ("rotation_deg", ("pitch", "yaw", "roll")), ("scale", ("x", "y", "z"))):
        value = transform.get(group)
        if not isinstance(value, dict):
            errors.append(f"transform.{group} must be an object")
            continue
        for field in fields:
            if field not in value or not _is_number(value[field]):
                errors.append(f"transform.{group}.{field} must be numeric")
            elif group == "scale" and value[field] <= 0:
                errors.append(f"transform.scale.{field} must be greater than zero")
    return errors


def validate_asset(record: dict) -> list[str]:
    errors: list[str] = []
    _required(record, ("schema_version", "record_type", "asset_id", "asset_type", "owner", "version", "intended_use", "source", "license", "validation_status"), errors, "record")
    if record.get("schema_version") != "1.0": errors.append("schema_version must be '1.0'")
    if record.get("record_type") != "asset_manifest_entry": errors.append("record_type must be 'asset_manifest_entry'")
    if not _stable_id(record.get("asset_id")): errors.append("asset_id must be a lowercase stable ID")
    if record.get("asset_type") not in ASSET_TYPES: errors.append("asset_type is not supported")
    for field in ("owner", "version", "intended_use"):
        if not isinstance(record.get(field), str) or not record[field].strip(): errors.append(f"{field} must be a non-empty string")
    source = record.get("source")
    if not isinstance(source, dict):
        errors.append("source must be an object")
    else:
        _required(source, ("source_type", "source_reference"), errors, "source")
        if source.get("source_type") not in SOURCE_TYPES: errors.append("source.source_type is not supported")
        if not isinstance(source.get("source_reference"), str) or not source["source_reference"].strip(): errors.append("source.source_reference must be non-empty")
    license_info = record.get("license")
    if not isinstance(license_info, dict):
        errors.append("license must be an object")
    else:
        _required(license_info, ("license_id", "attribution_required"), errors, "license")
        if not isinstance(license_info.get("license_id"), str) or not license_info["license_id"].strip(): errors.append("license.license_id must be non-empty")
        if not isinstance(license_info.get("attribution_required"), bool): errors.append("license.attribution_required must be boolean")
    if record.get("validation_status") not in VALIDATION_STATES: errors.append("validation_status is not supported")
    return errors


def validate_registry(record: dict) -> list[str]:
    errors: list[str] = []
    _required(record, ("schema_version", "record_type", "registry_id", "entries"), errors, "record")
    if record.get("schema_version") != "1.0": errors.append("schema_version must be '1.0'")
    if record.get("record_type") != "content_registry": errors.append("record_type must be 'content_registry'")
    if not _stable_id(record.get("registry_id")): errors.append("registry_id must be a lowercase stable ID")
    entries = record.get("entries")
    if not isinstance(entries, list):
        errors.append("entries must be an array")
        return errors
    seen: set[str] = set()
    for index, entry in enumerate(entries):
        where = f"entries[{index}]"
        if not isinstance(entry, dict):
            errors.append(f"{where} must be an object")
            continue
        _required(entry, ("id", "kind", "display_name"), errors, where)
        identifier = entry.get("id")
        if not _stable_id(identifier):
            errors.append(f"{where}.id must be a lowercase stable ID")
        elif identifier in seen:
            errors.append(f"duplicate content ID: {identifier}")
        else:
            seen.add(identifier)
        if entry.get("kind") not in REGISTRY_KINDS: errors.append(f"{where}.kind is not supported")
        if not isinstance(entry.get("display_name"), str) or not entry["display_name"].strip():
            errors.append(f"{where}.display_name must be non-empty")
    return errors


VALIDATORS = {
    "spatial_entity": validate_spatial,
    "asset_manifest_entry": validate_asset,
    "content_registry": validate_registry,
}


def validate_record(record: Any) -> list[str]:
    if not isinstance(record, dict):
        return ["top-level JSON value must be an object"]
    record_type = record.get("record_type")
    validator = VALIDATORS.get(record_type)
    if validator is None:
        return [f"unknown or missing record_type: {record_type!r}"]
    return validator(record)


def validate_path(path: Path) -> list[tuple[Path, list[str]]]:
    files = [path] if path.is_file() else sorted(path.rglob("*.json"))
    results = []
    for file_path in files:
        try:
            record = json.loads(file_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            results.append((file_path, [f"could not read valid JSON: {exc}"]))
            continue
        errors = validate_record(record)
        results.append((file_path, errors))
    return results


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("paths", nargs="+", type=Path, help="JSON files or directories to validate")
    args = parser.parse_args()
    failed = False
    for path in args.paths:
        if not path.exists():
            print(f"ERROR: path does not exist: {path}", file=sys.stderr)
            failed = True
            continue
        for file_path, errors in validate_path(path):
            if errors:
                failed = True
                for error in errors:
                    print(f"FAIL {file_path}: {error}")
            else:
                print(f"PASS {file_path}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
