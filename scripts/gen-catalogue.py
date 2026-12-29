#!/usr/bin/env python3
"""Generate CATALOGUE.md from modules/*/metadata.json.

The catalogue is the author-facing module inventory. The committed file must
match the generated output. Use --check from a CI gate.
"""

from __future__ import annotations

import argparse
import difflib
import json
import re
import sys
from pathlib import Path

SCHEMA_VERSION = 1
KINDS = ("service", "reusable", "meta")
OPTION_PATH = re.compile(r"^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)*$")
MODULE_ID = re.compile(r"^[a-z][a-z0-9-]*$")
REFERENCE = re.compile(r"^([a-z][a-z0-9_-]*:)?[a-z][a-z0-9-]*$")

COMMON_FIELDS = (
    "schemaVersion",
    "id",
    "name",
    "description",
    "version",
    "backendVersion",
    "kind",
    "dependencies",
    "requiresRepositories",
)


class CatalogueError(Exception):
    pass


def fail(message: str) -> None:
    raise CatalogueError(message)


def require(condition: bool, message: str) -> None:
    if not condition:
        fail(message)


def validate_reference_entries(
    metadata: dict, field: str, source: str, required: bool
) -> list:
    if field not in metadata:
        require(not required, f"{source}: missing field {field}")
        return []
    entries = metadata[field]
    require(isinstance(entries, list), f"{source}: {field} must be a list")
    for index, entry in enumerate(entries):
        if isinstance(entry, str):
            require(
                REFERENCE.match(entry) is not None,
                f"{source}: invalid {field} entry {entry}",
            )
            continue
        require(
            isinstance(entry, dict),
            f"{source}: {field}[{index}] must be a module reference or an object with anyOf",
        )
        require(
            set(entry) == {"anyOf"},
            f"{source}: {field}[{index}] must contain only anyOf",
        )
        any_of = entry.get("anyOf")
        require(
            isinstance(any_of, list) and len(any_of) > 0,
            f"{source}: {field}[{index}] anyOf must be a non-empty list",
        )
        for reference in any_of:
            require(
                isinstance(reference, str) and REFERENCE.match(reference) is not None,
                f"{source}: {field}[{index}] anyOf entry {reference} is not a module reference",
            )
        require(
            len(set(any_of)) == len(any_of),
            f"{source}: {field}[{index}] anyOf must not contain duplicates",
        )
    return entries


def format_reference_entries(entries: list) -> str:
    parts: list[str] = []
    for entry in entries:
        if isinstance(entry, str):
            parts.append(entry)
        else:
            parts.append("any-of(" + ", ".join(entry["anyOf"]) + ")")
    return ", ".join(parts) or "-"


def load_module(root: Path, directory: str) -> dict:
    path = root / "modules" / directory / "metadata.json"
    source = f"modules/{directory}/metadata.json"
    require(path.is_file(), f"{source}: file does not exist")
    try:
        metadata = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as error:
        fail(f"{source}: invalid JSON: {error}")
    require(isinstance(metadata, dict), f"{source}: metadata must be a JSON object")

    for field in COMMON_FIELDS:
        require(field in metadata, f"{source}: missing field {field}")

    require(
        metadata["schemaVersion"] == SCHEMA_VERSION,
        f"{source}: schemaVersion must be {SCHEMA_VERSION}",
    )
    require(isinstance(metadata["id"], str), f"{source}: id must be a string")
    require(MODULE_ID.match(metadata["id"]) is not None, f"{source}: id must match [a-z][a-z0-9-]*")
    require(metadata["id"] == directory, f"{source}: id must equal the directory name")
    require(
        isinstance(metadata["name"], str) and metadata["name"].strip() != "",
        f"{source}: name must be a non-empty string",
    )
    require(
        isinstance(metadata["description"], str)
        and len(metadata["description"].split()) > 1,
        f"{source}: description must be more than one word",
    )
    for field in ("version", "backendVersion"):
        require(
            isinstance(metadata[field], int) and metadata[field] >= 1,
            f"{source}: {field} must be a positive integer",
        )
    require(metadata["kind"] in KINDS, f"{source}: kind must be one of {', '.join(KINDS)}")
    validate_reference_entries(metadata, "dependencies", source, required=True)
    validate_reference_entries(metadata, "integration", source, required=False)
    require(
        isinstance(metadata["requiresRepositories"], list)
        and all(isinstance(entry, str) for entry in metadata["requiresRepositories"]),
        f"{source}: requiresRepositories must be a list of strings",
    )

    if metadata["kind"] == "meta":
        require(
            isinstance(metadata.get("members"), list) and len(metadata["members"]) > 0,
            f"{source}: a meta-module needs at least one member",
        )
        for entry in metadata["members"]:
            require(REFERENCE.match(entry) is not None, f"{source}: invalid member {entry}")
    else:
        require(
            isinstance(metadata.get("factory"), str) and metadata["factory"] != "",
            f"{source}: a service module needs a factory",
        )
        require(
            isinstance(metadata.get("optionPath"), str)
            and OPTION_PATH.match(metadata["optionPath"]) is not None,
            f"{source}: optionPath must match [a-z][a-z0-9_]*(.[a-z][a-z0-9_]*)*",
        )
        page = metadata.get("page")
        require(isinstance(page, str) and page != "", f"{source}: a service module needs a page")
        require(not page.startswith("/"), f"{source}: page must be relative")
        require(".." not in Path(page).parts, f"{source}: page must stay inside the repository")
        require(page == f"modules/{directory}/page.nix", f"{source}: page must be modules/{directory}/page.nix")
        require((root / page).is_file(), f"{source}: page file {page} does not exist")
        require(
            isinstance(metadata.get("reusable"), bool),
            f"{source}: reusable must be a boolean",
        )
        require(
            metadata["reusable"] == (metadata["kind"] == "reusable"),
            f"{source}: reusable must be {'true' if metadata['kind'] == 'reusable' else 'false'}",
        )
        if metadata["kind"] == "reusable":
            require(
                isinstance(metadata.get("defaultInstance"), str),
                f"{source}: a reusable module needs a defaultInstance",
            )

    return metadata


def load_all(root: Path) -> list[dict]:
    modules_directory = root / "modules"
    if not modules_directory.is_dir():
        return []
    directories = sorted(
        entry.name for entry in modules_directory.iterdir() if entry.is_dir()
    )
    modules = [load_module(root, directory) for directory in directories]
    identifiers = [module["id"] for module in modules]
    duplicates = sorted({identifier for identifier in identifiers if identifiers.count(identifier) > 1})
    require(not duplicates, f"duplicate module ID: {', '.join(duplicates)}")
    return modules


def cell(value: str) -> str:
    return value.replace("|", "\\|")


def render(modules: list[dict]) -> str:
    lines = [
        "# Catalogue",
        "",
        "Generated by `scripts/gen-catalogue.py`. Do not edit by hand.",
        "",
        "Run `python3 scripts/gen-catalogue.py` after changing module metadata.",
        "",
    ]
    if not modules:
        lines += ["No modules are published yet.", ""]
        return "\n".join(lines)

    lines += [
        "| ID | Name | Kind | Version | Backend version | Dependencies | Integration | Required repositories |",
        "| --- | --- | --- | --- | --- | --- | --- | --- |",
    ]
    for module in sorted(modules, key=lambda entry: entry["id"]):
        dependencies = format_reference_entries(module["dependencies"])
        integration = format_reference_entries(module.get("integration", []))
        repositories = ", ".join(module["requiresRepositories"]) or "-"
        lines.append(
            "| `{id}` | {name} | {kind} | {version} | {backend} | {dependencies} | {integration} | {repositories} |".format(
                id=module["id"],
                name=cell(module["name"]),
                kind=module["kind"],
                version=module["version"],
                backend=module["backendVersion"],
                dependencies=cell(dependencies),
                integration=cell(integration),
                repositories=cell(repositories),
            )
        )
    lines.append("")
    return "\n".join(lines)


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--output", type=Path)
    parser.add_argument(
        "--check",
        action="store_true",
        help="Fail when the committed catalogue differs from the generated output.",
    )
    arguments = parser.parse_args(argv)
    root = arguments.root.resolve()
    output = arguments.output or root / "CATALOGUE.md"

    try:
        modules = load_all(root)
    except CatalogueError as error:
        print(f"gen-catalogue: {error}", file=sys.stderr)
        return 1

    generated = render(modules)
    if arguments.check:
        committed = output.read_text(encoding="utf-8") if output.is_file() else ""
        if committed != generated:
            diff = difflib.unified_diff(
                committed.splitlines(keepends=True),
                generated.splitlines(keepends=True),
                fromfile=str(output),
                tofile="generated",
            )
            sys.stderr.write("".join(diff))
            print("gen-catalogue: CATALOGUE.md is stale; run python3 scripts/gen-catalogue.py", file=sys.stderr)
            return 1
        return 0

    output.write_text(generated, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
