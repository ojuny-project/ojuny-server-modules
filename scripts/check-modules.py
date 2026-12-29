#!/usr/bin/env python3
"""Static contract checks for a server-modules repository.

Each check is a gate in `nix flake check`. Run one or more checks against a
repository root:

    python3 scripts/check-modules.py --root . annotations tokens
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

REQUIRED_PAGE_TOKENS = (
    "@input@",
    "@repo@",
    "@id@",
    "@rev@",
    "@backendVersion@",
    "@factory@",
    "@moduleName@",
    "@name@",
    "@optionRoot@",
    "@optionPath@",
    "@instance@",
)

PAGE_TOKENS = REQUIRED_PAGE_TOKENS + ("@instanceName@",)

TOKEN_PATTERN = re.compile(r"@[A-Za-z][A-Za-z0-9]*@")
HEADER_PATTERN = re.compile(
    r"^# @server-module repo=(\S+) input=(\S+) id=(\S+) rev=(\S+) backendVersion=(\S+)$"
)
SIGNATURE_PATTERN = re.compile(
    r"^\{\s*instance\s*\?\s*null\s*,\s*name\s*\?\s*null\s*,\s*optionPath\s*\?\s*null\s*,?\s*\}\s*:",
    re.S,
)
ANNOTATION_MARKER = re.compile(r"@option(?!Path@|Root@)")
ANNOTATION_TARGET = re.compile(
    r"^\s*ojuny\.(?:@optionPath@(?:\.[a-z][a-z0-9_]*)*|[a-z][a-z0-9_]*(?:\.[a-z][a-z0-9_]*)*)\s*=\s*\S"
)
OPTION_SEGMENT = re.compile(r"^[a-z][a-z0-9_]*$")
OPTION_PATH = re.compile(r"^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)*$")
BACKUP_PATTERN = re.compile(r"ojuny\.backup|backupPath|backup_path|backupPaths|\"backup\"\s*:")
DOCKER_PATTERN = re.compile(r"ojuny\.docker|dockerPage|docker-page")


class ContractError(Exception):
    pass


def fail(message: str) -> None:
    raise ContractError(message)


def module_directories(root: Path) -> list[Path]:
    directory = root / "modules"
    if not directory.is_dir():
        return []
    return sorted(entry for entry in directory.iterdir() if entry.is_dir())


def nix_files(root: Path, directories: list[str]) -> list[Path]:
    files: list[Path] = []
    for name in directories:
        directory = root / name
        if directory.is_dir():
            files.extend(sorted(directory.rglob("*.nix")))
    return files


def line_contexts(text: str) -> list[dict]:
    """Return the bracket context at the start of every source line."""
    contexts: list[dict] = []
    stack: list[tuple[str, bool]] = []
    state = "code"
    recent = ""
    index = 0
    line_start = True

    def snapshot() -> dict:
        return {
            "list": any(kind == "[" for kind, _ in stack),
            "apply": any(kind == "(" for kind, _ in stack),
            "forbidden": any(kind == "{" and forbidden for kind, forbidden in stack),
        }

    while index < len(text):
        if line_start:
            contexts.append(snapshot())
            line_start = False
        character = text[index]
        if character == "\n":
            if state == "line_comment":
                state = "code"
            line_start = True
            index += 1
            continue
        if state == "line_comment":
            index += 1
            continue
        if state == "block_comment":
            if text.startswith("*/", index):
                state = "code"
                index += 2
            else:
                index += 1
            continue
        if state == "string":
            if character == "\\":
                index += 2
                continue
            if character == '"':
                state = "code"
            index += 1
            continue
        if state == "indented":
            if text.startswith("''", index):
                state = "code"
                index += 2
            else:
                index += 1
            continue
        if character == "#":
            state = "line_comment"
            index += 1
            continue
        if text.startswith("/*", index):
            state = "block_comment"
            index += 2
            continue
        if text.startswith("''", index):
            state = "indented"
            index += 2
            continue
        if character == '"':
            state = "string"
            index += 1
            continue
        if character == "{":
            forbidden = bool(
                re.search(
                    r"(?:^|[^A-Za-z0-9_.])(mkMerge|map|forEach|optionalAttrs|genAttrs)\s*$",
                    recent[-40:],
                )
            )
            if recent[-40:].endswith(":") and any(kind == "{" for kind, _ in stack):
                forbidden = True
            stack.append(("{", forbidden))
            recent = ""
        elif character == "[":
            stack.append(("[", False))
            recent = ""
        elif character == "(":
            stack.append(("(", False))
            recent = ""
        elif character in "])}":
            if stack:
                stack.pop()
            recent = ""
        elif not character.isspace():
            recent += character
        index += 1
    return contexts


def check_annotations(root: Path) -> list[str]:
    errors: list[str] = []
    files = nix_files(root, ["modules", "templates"])
    for path in files:
        if path.name != "page.nix":
            continue
        text = path.read_text(encoding="utf-8")
        lines = text.splitlines()
        contexts = line_contexts(text)
        for number, line in enumerate(lines):
            if ANNOTATION_MARKER.search(line) is None:
                continue
            target = None
            for candidate in range(number + 1, len(lines)):
                stripped = lines[candidate].strip()
                if stripped == "" or stripped.startswith("#"):
                    continue
                target = candidate
                break
            relative = path.relative_to(root)
            if target is None:
                errors.append(f"{relative}:{number + 1}: @option has no following assignment")
                continue
            if not ANNOTATION_TARGET.match(lines[target]):
                errors.append(
                    f"{relative}:{target + 1}: @option must annotate a direct ojuny.<path> = assignment"
                )
                continue
            context = contexts[target] if target < len(contexts) else contexts[-1]
            if context["list"]:
                errors.append(f"{relative}:{target + 1}: @option assignment is inside a list literal")
            if context["apply"]:
                errors.append(f"{relative}:{target + 1}: @option assignment is inside an apply node")
            if context["forbidden"]:
                errors.append(
                    f"{relative}:{target + 1}: @option assignment is inside lib.mkMerge, map, forEach, lib.optionalAttrs or a function body"
                )
    return errors


def page_files(root: Path) -> list[Path]:
    files = [path for path in nix_files(root, ["modules", "templates"]) if path.name == "page.nix"]
    return files


def check_tokens(root: Path) -> list[str]:
    errors: list[str] = []
    for path in page_files(root):
        text = path.read_text(encoding="utf-8")
        relative = path.relative_to(root)
        for token in REQUIRED_PAGE_TOKENS:
            if token not in text:
                errors.append(f"{relative}: missing page token {token}")
        for token in TOKEN_PATTERN.findall(text):
            if token not in PAGE_TOKENS:
                errors.append(f"{relative}: unknown page token {token}")
        if "@template" in text or "@snippet" in text:
            errors.append(f"{relative}: @template and @snippet markers are not scanner controls")
    return errors


def check_header(root: Path) -> list[str]:
    errors: list[str] = []
    for path in page_files(root):
        relative = path.relative_to(root)
        first_line = path.read_text(encoding="utf-8").splitlines()[0] if path.stat().st_size else ""
        match = HEADER_PATTERN.match(first_line)
        if match is None:
            errors.append(
                f"{relative}:1: page header must be '# @server-module repo=... input=... id=... rev=... backendVersion=...'"
            )
            continue
        if match.group(3) != "@id@":
            errors.append(f"{relative}:1: page header id must be the @id@ token")
    return errors


def strip_leading_comments(text: str) -> str:
    lines = text.splitlines()
    while lines and (lines[0].strip() == "" or lines[0].lstrip().startswith("#")):
        lines.pop(0)
    return "\n".join(lines)


def check_option_paths_in_source(path: Path, text: str) -> list[str]:
    errors: list[str] = []
    if re.search(r"(?:options|config)\.\"ojuny", text) or re.search(r"ojuny\.[A-Za-z0-9_]*\"", text):
        errors.append("module option paths must be literal attribute paths, never quoted paths")
    if re.search(r"setAttrByPath\s+\"ojuny\.", text):
        errors.append("module option paths must declare attributes explicitly, not through a dotted string")

    for match in re.finditer(r"options\.ojuny\.([A-Za-z0-9_'.]+)", text):
        for segment in match.group(1).split("."):
            if not OPTION_SEGMENT.match(segment):
                errors.append(f"invalid option path segment {segment}")
                break

    for number, line in enumerate(text.splitlines(), start=1):
        stripped = line.strip()
        if stripped.startswith("#"):
            continue
        match = re.match(r"^(?:config\.)?ojuny\.([a-z][a-z0-9_.]*)\s*=\s*(.+);$", stripped)
        if match is None or match.group(1).startswith("services"):
            continue
        value = match.group(2)
        if not re.match(r"(?:lib\.mkDefault|lib\.mkIf|lib\.mkMerge|lib\.mkForce)\b", value):
            errors.append(
                f"{relative}:{number}: user-facing default must use lib.mkDefault"
            )
    return errors


def check_factories(root: Path) -> list[str]:
    errors: list[str] = []
    paths: list[Path] = []
    factories = root / "factories"
    if factories.is_dir():
        paths.extend(sorted(factories.glob("*.nix")))
    templates = root / "templates"
    if templates.is_dir():
        paths.extend(sorted(templates.glob("*/factory.nix")))

    for path in paths:
        text = path.read_text(encoding="utf-8")
        relative = path.relative_to(root)
        body = strip_leading_comments(text)
        if SIGNATURE_PATTERN.match(body) is None:
            errors.append(
                f"{relative}: factory signature must be {{ instance ? null, name ? null, optionPath ? null }}"
            )
        if "ojuny.services." not in text:
            errors.append(f"{relative}: factory must register ojuny.services.<name>")
        if BACKUP_PATTERN.search(text):
            errors.append(f"{relative}: factory must not reference ojuny.backup or a backup path")
        if DOCKER_PATTERN.search(text):
            errors.append(f"{relative}: factory must not depend on a Docker page or widget")
        for error in check_option_paths_in_source(path, text):
            errors.append(f"{relative}: {error}")
    return errors


def check_backup(root: Path) -> list[str]:
    errors: list[str] = []
    for path in nix_files(root, ["modules", "factories", "templates", "lib", "engine"]):
        text = path.read_text(encoding="utf-8")
        if BACKUP_PATTERN.search(text):
            errors.append(f"{path.relative_to(root)}: backup field or backup path is not allowed")
    for path in (
        sorted((root / "modules").glob("*/metadata.json"))
        if (root / "modules").is_dir()
        else []
    ):
        text = path.read_text(encoding="utf-8")
        if BACKUP_PATTERN.search(text):
            errors.append(f"{path.relative_to(root)}: backup field is not allowed")
    return errors


def check_page_paths(root: Path) -> list[str]:
    errors: list[str] = []
    for directory in module_directories(root):
        metadata_path = directory / "metadata.json"
        relative = metadata_path.relative_to(root)
        if not metadata_path.is_file():
            continue
        try:
            metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            errors.append(f"{relative}: invalid JSON")
            continue
        if metadata.get("id") != directory.name:
            errors.append(f"{relative}: id must equal the directory name")
        if metadata.get("kind") == "meta":
            continue
        page = metadata.get("page")
        if not isinstance(page, str):
            errors.append(f"{relative}: page must be a string")
            continue
        if page.startswith("/") or ".." in Path(page).parts:
            errors.append(f"{relative}: page must stay inside the repository")
        if page != f"modules/{directory.name}/page.nix":
            errors.append(f"{relative}: page must be modules/{directory.name}/page.nix")
        if not (root / page).is_file():
            errors.append(f"{relative}: page file {page} does not exist")
        option_path = metadata.get("optionPath")
        if not isinstance(option_path, str) or OPTION_PATH.match(option_path) is None:
            errors.append(f"{relative}: optionPath must match [a-z][a-z0-9_]*(.[a-z][a-z0-9_]*)*")
    return errors


def reference_entries(entries: object, identifier: str, field: str) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    references: list[str] = []
    if not isinstance(entries, list):
        return references, [f"modules/{identifier}/metadata.json: {field} must be a list"]
    for index, entry in enumerate(entries):
        prefix = f"modules/{identifier}/metadata.json: {field}[{index}]"
        if isinstance(entry, str):
            if not isinstance(entry, str) or not entry:
                errors.append(f"{prefix} must be a module reference")
                continue
            references.append(entry)
            continue
        if not isinstance(entry, dict):
            errors.append(f"{prefix} must be a module reference or an object with anyOf")
            continue
        unknown = sorted(set(entry) - {"anyOf"})
        if unknown:
            errors.append(f"{prefix} has unknown field {unknown[0]}")
        any_of = entry.get("anyOf")
        if not isinstance(any_of, list) or not any_of:
            errors.append(f"{prefix} anyOf must be a non-empty list")
            continue
        for reference in any_of:
            if not isinstance(reference, str) or not reference:
                errors.append(f"{prefix} anyOf entry must be a module reference")
                continue
            references.append(reference)
    return references, errors


def check_dependencies(root: Path) -> list[str]:
    errors: list[str] = []
    modules: dict[str, dict] = {}
    for directory in module_directories(root):
        metadata_path = directory / "metadata.json"
        if not metadata_path.is_file():
            continue
        try:
            metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            continue
        if isinstance(metadata.get("id"), str):
            modules[metadata["id"]] = metadata
    identifiers = set(modules)
    for identifier, metadata in modules.items():
        dependency_refs, dependency_errors = reference_entries(
            metadata.get("dependencies", []), identifier, "dependencies"
        )
        integration_refs, integration_errors = reference_entries(
            metadata.get("integration", []), identifier, "integration"
        )
        errors.extend(dependency_errors)
        errors.extend(integration_errors)
        references = dependency_refs + integration_refs
        references.extend(
            member for member in metadata.get("members", []) if isinstance(member, str)
        )
        for reference in references:
            if ":" in reference:
                continue
            if reference not in identifiers:
                errors.append(
                    f"modules/{identifier}/metadata.json: reference {reference} does not resolve in this repository"
                )
    return errors


def check_readme(root: Path) -> list[str]:
    errors: list[str] = []
    for directory in module_directories(root):
        if not (directory / "README.md").is_file():
            errors.append(f"modules/{directory.name}/README.md: file does not exist")
    return errors


CHECKS = {
    "annotations": check_annotations,
    "tokens": check_tokens,
    "header": check_header,
    "factories": check_factories,
    "backup": check_backup,
    "page-paths": check_page_paths,
    "dependencies": check_dependencies,
    "readme": check_readme,
}


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("checks", nargs="*", default=[])
    arguments = parser.parse_args(argv)
    root = arguments.root.resolve()
    selected = arguments.checks or sorted(CHECKS)
    failures: list[str] = []
    unknown = [name for name in selected if name not in CHECKS]
    if unknown:
        for name in unknown:
            print(f"check-modules: unknown check {name}", file=sys.stderr)
        return 2
    for name in selected:
        try:
            for error in CHECKS[name](root):
                failures.append(f"{name}: {error}")
        except ContractError as error:
            failures.append(f"{name}: {error}")
    if failures:
        for failure in failures:
            print(f"check-modules: {failure}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
