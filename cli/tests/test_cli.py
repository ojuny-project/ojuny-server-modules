#!/usr/bin/env python3
from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CLI = ROOT / "server-modules"
PAGE = ROOT / "tests" / "fixtures" / "page.nix"


def run(*args: str, cwd: Path, check: bool = True) -> subprocess.CompletedProcess[str]:
    env = dict(os.environ)
    env["OJUNY_FLAKE"] = str(cwd)
    env["OJUNY_REPO_PATH"] = str(cwd)
    result = subprocess.run(
        [sys.executable, str(CLI), *args],
        cwd=cwd,
        env=env,
        text=True,
        capture_output=True,
        check=False,
    )
    if check and result.returncode != 0:
        raise AssertionError(
            f"command failed: {args}\nstdout:\n{result.stdout}\nstderr:\n{result.stderr}"
        )
    return result


def service(
    name: str,
    *,
    host_name: str | None = None,
    protocol: str = "http",
    port: int = 8080,
    expose: str = "proxy",
    authentication: str = "separate",
) -> dict:
    return {
        "name": name,
        "hostName": host_name,
        "protocol": protocol,
        "port": port,
        "expose": expose,
        "authentication": authentication,
    }


def module(
    module_id: str,
    *,
    kind: str = "service",
    option_path: str | None = None,
    dependencies: list[str | dict] | None = None,
    integration: list[str | dict] | None = None,
    members: list[str] | None = None,
    reusable: bool = False,
    default_instance: str | None = None,
    services: list[dict] | None = None,
) -> dict:
    entry = {
        "repo": "tests_repo",
        "id": module_id,
        "name": module_id.replace("-", " ").title(),
        "description": f"{module_id} test module",
        "version": 1,
        "backendVersion": 1,
        "kind": kind,
        "dependencies": dependencies or [],
        "integration": integration or [],
        "requiresRepositories": ["tests_repo"],
        "reusable": reusable,
        "defaultInstance": default_instance,
    }
    if kind == "meta":
        entry["members"] = members or []
    else:
        entry["optionPath"] = option_path or module_id.replace("-", "_")
        entry["page"] = str(PAGE)
        entry["factory"] = "mk" + "".join(part.title() for part in module_id.split("-"))
        if services is not None:
            entry["services"] = services
    return entry


class CliTest(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.flake = Path(self.temp.name)
        (self.flake / "flake.nix").write_text("{ }\n", encoding="utf-8")
        (self.flake / "modules" / "00-modules").mkdir(parents=True)
        subprocess.run(["git", "init"], cwd=self.flake, check=True, capture_output=True)
        subprocess.run(["git", "add", "."], cwd=self.flake, check=True, capture_output=True)
        subprocess.run(
            ["git", "-c", "user.name=test", "-c", "user.email=test@example.invalid", "commit", "-m", "init"],
            cwd=self.flake,
            check=True,
            capture_output=True,
        )
        self.manifest = self.flake / "manifest.json"
        self.write_manifest(
            repositories=[
                {
                    "name": "tests_repo",
                    "input": "ojuny-server-modules",
                    "declaredUrl": "github:tests/repo",
                    "lockedUrl": "github:tests/repo",
                    "rev": "abc123",
                    "path": str(ROOT),
                    "enabled": True,
                    "prio": 0,
                }
            ],
            modules=[
                module("databases", option_path="databases"),
                module(
                    "nextcloud",
                    option_path="nextcloud",
                    dependencies=["databases"],
                    services=[service("Nextcloud", host_name="cloud", port=8085, authentication="integrated")],
                ),
                module(
                    "nginx",
                    kind="reusable",
                    option_path="nginx",
                    reusable=True,
                    default_instance="proxy1",
                    services=[
                        service(
                            "Nginx",
                            host_name="{instance}",
                            port=8080,
                            expose="proxy",
                            authentication="none",
                        )
                    ],
                ),
                module("media-stack", option_path="media", services=[]),
                module(
                    "media",
                    kind="meta",
                    members=["media-stack"],
                ),
            ],
        )

    def tearDown(self) -> None:
        self.temp.cleanup()

    def write_manifest(
        self,
        repositories: list[dict],
        modules: list[dict],
        policy: str = "priority",
        server_host: str | None = "ojuny.lan",
    ) -> None:
        payload = {
            "schemaVersion": 1,
            "apiVersion": 1,
            "baseContractVersion": 1,
            "duplicatePolicy": policy,
            "repositories": repositories,
            "modules": modules,
        }
        if server_host is not None:
            payload["serverHost"] = server_host
        self.manifest.write_text(
            json.dumps(payload, indent=2),
            encoding="utf-8",
        )

    def cli(self, *args: str, check: bool = True) -> subprocess.CompletedProcess[str]:
        return run(
            "--flake",
            str(self.flake),
            "--manifest",
            str(self.manifest),
            *args,
            cwd=self.flake,
            check=check,
        )

    def installed(self, name: str) -> Path:
        return self.flake / "modules" / "00-modules" / f"{name}.nix"

    def test_list_and_render(self) -> None:
        listed = json.loads(self.cli("--json", "list").stdout)
        self.assertEqual(listed["serverHost"], "ojuny.lan")
        ids = {entry["id"] for entry in listed["modules"]}
        self.assertEqual(ids, {"databases", "nextcloud", "nginx", "media-stack", "media"})
        by_id = {entry["id"]: entry for entry in listed["modules"]}
        self.assertEqual(by_id["databases"]["services"], [])
        self.assertEqual(by_id["nextcloud"]["services"][0]["port"], 8085)
        self.assertEqual(by_id["nextcloud"]["services"][0]["authentication"], "integrated")
        self.assertEqual(by_id["nextcloud"]["integration"], [])
        self.assertEqual(by_id["nginx"]["services"][0]["hostName"], "{instance}")
        self.assertEqual(by_id["media-stack"]["services"], [])
        self.assertEqual(by_id["media"]["services"], [])
        rendered = json.loads(self.cli("--json", "render", "tests_repo:nextcloud").stdout)
        content = rendered["content"]
        self.assertIn("ojuny.nextcloud.enable = false;", content)
        self.assertIn('optionPath = "nextcloud";', content)
        self.assertIn("inputs.ojuny-server-modules.lib.mkNextcloud", content)
        self.assertIn("# @server-module repo=tests_repo", content)

    def test_show_includes_services_and_server_host(self) -> None:
        shown = json.loads(self.cli("--json", "show", "tests_repo:nextcloud").stdout)
        self.assertEqual(shown["serverHost"], "ojuny.lan")
        self.assertEqual(
            shown["services"],
            [
                {
                    "name": "Nextcloud",
                    "hostName": "cloud",
                    "protocol": "http",
                    "port": 8085,
                    "expose": "proxy",
                    "authentication": "integrated",
                }
            ],
        )
        meta = json.loads(self.cli("--json", "show", "tests_repo:media").stdout)
        self.assertEqual(meta["services"], [])
        self.assertEqual(meta["serverHost"], "ojuny.lan")

    def test_manifest_without_server_host_and_services(self) -> None:
        self.write_manifest(
            repositories=[
                {
                    "name": "tests_repo",
                    "input": "ojuny-server-modules",
                    "declaredUrl": "github:tests/repo",
                    "lockedUrl": "github:tests/repo",
                    "rev": "abc123",
                    "path": str(ROOT),
                    "enabled": True,
                    "prio": 0,
                }
            ],
            modules=[module("databases", option_path="databases")],
            server_host=None,
        )
        listed = json.loads(self.cli("--json", "list").stdout)
        self.assertIsNone(listed["serverHost"])
        self.assertEqual(listed["modules"][0]["services"], [])

    def test_rejects_invalid_service_metadata(self) -> None:
        payload = json.loads(self.manifest.read_text(encoding="utf-8"))
        for entry in payload["modules"]:
            if entry["id"] == "nextcloud":
                entry["services"][0]["port"] = -1
        self.manifest.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        result = self.cli("list", check=False)
        self.assertEqual(result.returncode, 10)
        self.assertIn("port must be an integer >= 0", result.stderr)
        payload = json.loads(self.manifest.read_text(encoding="utf-8"))
        for entry in payload["modules"]:
            if entry["id"] == "nextcloud":
                entry["services"][0]["port"] = 8085
                entry["services"][0]["protocol"] = "ftp"
        self.manifest.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        result = self.cli("list", check=False)
        self.assertEqual(result.returncode, 10)
        self.assertIn("protocol must be one of", result.stderr)

    def test_install_dependency_and_check(self) -> None:
        self.cli("--yes", "install", "tests_repo:nextcloud")
        self.assertTrue(self.installed("databases").is_file())
        self.assertTrue(self.installed("nextcloud").is_file())
        self.cli("check")
        blocked = self.cli("--yes", "remove", "tests_repo:databases", check=False)
        self.assertEqual(blocked.returncode, 4)
        self.cli("--yes", "remove", "tests_repo:nextcloud")
        self.assertFalse(self.installed("nextcloud").is_file())
        self.cli("--yes", "remove", "tests_repo:databases")
        self.assertFalse(self.installed("databases").is_file())

    def test_any_of_dependency_install_and_check(self) -> None:
        self.write_manifest(
            repositories=[
                {
                    "name": "tests_repo",
                    "input": "ojuny-server-modules",
                    "declaredUrl": "github:tests/repo",
                    "lockedUrl": "github:tests/repo",
                    "rev": "abc123",
                    "path": str(ROOT),
                    "enabled": True,
                    "prio": 0,
                }
            ],
            modules=[
                module("databases", option_path="databases"),
                module("garage", option_path="garage"),
                module("rustfs", option_path="rustfs"),
                module(
                    "app",
                    option_path="app",
                    dependencies=[{"anyOf": ["garage", "rustfs"]}, "databases"],
                    integration=[{"anyOf": ["garage", "rustfs"]}],
                ),
            ],
        )
        self.cli("--yes", "install", "tests_repo:app")
        self.assertTrue(self.installed("garage").is_file())
        self.assertTrue(self.installed("databases").is_file())
        self.assertFalse(self.installed("rustfs").is_file())
        self.cli("check")
        shown = json.loads(self.cli("--json", "show", "tests_repo:app").stdout)
        self.assertEqual(shown["dependencies"][0], {"anyOf": ["garage", "rustfs"]})
        self.assertEqual(shown["integration"], [{"anyOf": ["garage", "rustfs"]}])
        self.cli("--yes", "install", "tests_repo:rustfs")
        self.cli("--yes", "remove", "tests_repo:garage")
        self.assertFalse(self.installed("garage").is_file())
        blocked = self.cli("--yes", "remove", "tests_repo:rustfs", check=False)
        self.assertEqual(blocked.returncode, 4)
        self.installed("rustfs").unlink()
        missing = self.cli("check", check=False)
        self.assertNotEqual(missing.returncode, 0)
        self.assertIn("missing-dependency", missing.stdout)
        self.assertIn("any of", missing.stdout)

    def test_any_of_prefers_existing_provider(self) -> None:
        self.write_manifest(
            repositories=[
                {
                    "name": "tests_repo",
                    "input": "ojuny-server-modules",
                    "declaredUrl": "github:tests/repo",
                    "lockedUrl": "github:tests/repo",
                    "rev": "abc123",
                    "path": str(ROOT),
                    "enabled": True,
                    "prio": 0,
                }
            ],
            modules=[
                module("garage", option_path="garage"),
                module("rustfs", option_path="rustfs"),
                module("app", option_path="app", dependencies=[{"anyOf": ["garage", "rustfs"]}]),
            ],
        )
        self.cli("--yes", "install", "tests_repo:rustfs")
        self.cli("--yes", "install", "tests_repo:app")
        self.assertFalse(self.installed("garage").is_file())
        self.assertTrue(self.installed("rustfs").is_file())

    def test_rejects_invalid_any_of(self) -> None:
        payload = json.loads(self.manifest.read_text(encoding="utf-8"))
        for entry in payload["modules"]:
            if entry["id"] == "nextcloud":
                entry["dependencies"] = [{"anyOf": []}]
        self.manifest.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        result = self.cli("list", check=False)
        self.assertEqual(result.returncode, 10)
        self.assertIn("anyOf must be a non-empty list", result.stderr)

    def test_check_ignores_page_without_marker(self) -> None:
        page = self.flake / "modules" / "00-modules" / "00-page.nix"
        page.write_text(
            "/* page without a module provenance marker */\n{ ... }:\n{ config = { }; }\n",
            encoding="utf-8",
        )
        result = self.cli("--json", "check")
        payload = json.loads(result.stdout)
        self.assertEqual(payload["errors"], 0)
        self.assertNotIn(str(page), {report["path"] for report in payload["reports"]})

    def test_check_reports_marked_page_with_malformed_header(self) -> None:
        page = self.flake / "modules" / "00-modules" / "broken-page.nix"
        page.write_text(
            "# @server-module repo=tests_repo input=ojuny-server-modules id=broken\n"
            "{ ... }:\n{ config = { }; }\n",
            encoding="utf-8",
        )
        result = self.cli("--json", "check", check=False)
        self.assertEqual(result.returncode, 1)
        payload = json.loads(result.stdout)
        self.assertEqual(payload["errors"], 1)
        reports = {report["code"]: report for report in payload["reports"]}
        self.assertIn("malformed-header", reports)
        self.assertEqual(reports["malformed-header"]["path"], str(page))

    def test_reusable_instances(self) -> None:
        rendered = json.loads(
            self.cli("--json", "render", "tests_repo:nginx", "--instance", "proxy1").stdout
        )
        self.assertIn("# instance=proxy1", rendered["content"])
        self.cli("--yes", "install", "tests_repo:nginx", "--instance", "proxy1")
        self.cli("--yes", "install", "tests_repo:nginx", "--instance", "proxy2")
        self.assertIn("ojuny.nginx.proxy1.enable", self.installed("nginx_proxy1").read_text())
        self.assertIn("ojuny.nginx.proxy2.enable", self.installed("nginx_proxy2").read_text())
        missing = self.cli("install", "tests_repo:nginx", check=False)
        self.assertNotEqual(missing.returncode, 0)

    def test_meta_ensure_and_refusals(self) -> None:
        self.cli("--yes", "ensure", "tests_repo:media")
        self.assertTrue(self.installed("media-stack").is_file())
        refused_reinstall = self.cli("reinstall", "tests_repo:media", check=False)
        self.assertNotEqual(refused_reinstall.returncode, 0)
        refused_remove = self.cli("remove", "tests_repo:media", check=False)
        self.assertNotEqual(refused_remove.returncode, 0)

    def test_global_options_after_subcommand(self) -> None:
        listed = run(
            "list",
            "--json",
            "--manifest",
            str(self.manifest),
            cwd=self.flake,
        )
        payload = json.loads(listed.stdout)
        self.assertIn("modules", payload)
        rendered = run(
            "render",
            "tests_repo:databases",
            "--json",
            "--manifest",
            str(self.manifest),
            cwd=self.flake,
        )
        self.assertIn("ojuny.databases.enable", json.loads(rendered.stdout)["content"])
        run(
            "install",
            "tests_repo:databases",
            "--yes",
            "--manifest",
            str(self.manifest),
            cwd=self.flake,
        )
        self.assertTrue(self.installed("databases").is_file())

    def test_rejects_page_outside_repository(self) -> None:
        outside = Path(self.temp.name) / "outside.nix"
        outside.write_text("# outside\n", encoding="utf-8")
        payload = json.loads(self.manifest.read_text(encoding="utf-8"))
        payload["modules"][0]["page"] = str(outside)
        self.manifest.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        result = self.cli("render", "tests_repo:databases", check=False)
        self.assertEqual(result.returncode, 6)

    def test_check_missing_dependency_and_drift(self) -> None:
        self.cli("--yes", "install", "tests_repo:nextcloud")
        self.installed("databases").unlink()
        missing = self.cli("check", check=False)
        self.assertNotEqual(missing.returncode, 0)
        self.assertIn("missing-dependency", missing.stdout)
        payload = json.loads(self.manifest.read_text(encoding="utf-8"))
        for entry in payload["modules"]:
            if entry["id"] == "nextcloud":
                entry["backendVersion"] = 2
        self.manifest.write_text(json.dumps(payload, indent=2), encoding="utf-8")
        drift = self.cli("check", check=False)
        self.assertNotEqual(drift.returncode, 0)
        self.assertIn("backend-drift", drift.stdout)

    def test_remove_refuses_enabled_page(self) -> None:
        self.cli("--yes", "install", "tests_repo:databases")
        page = self.installed("databases")
        page.write_text(page.read_text().replace("enable = false;", "enable = true;"), encoding="utf-8")
        result = self.cli("--yes", "remove", "tests_repo:databases", check=False)
        self.assertEqual(result.returncode, 4)

    def test_hyphenated_repository_prefix_is_normalized_for_options(self) -> None:
        canonical = {
            "name": "ojuny-server-modules",
            "input": "ojuny-server-modules",
            "declaredUrl": "github:tests/canonical",
            "lockedUrl": "github:tests/canonical",
            "rev": "abc123",
            "path": str(ROOT),
            "enabled": True,
            "prio": 0,
        }
        other = {
            "name": "other-repo",
            "input": "other-repo",
            "declaredUrl": "github:tests/other",
            "lockedUrl": "github:tests/other",
            "rev": "def456",
            "path": str(ROOT),
            "enabled": True,
            "prio": 0,
        }
        first = module("databases", option_path="databases")
        first["repo"] = "ojuny-server-modules"
        first["requiresRepositories"] = ["ojuny-server-modules"]
        second = module("databases", option_path="databases")
        second["repo"] = "other-repo"
        second["requiresRepositories"] = ["other-repo"]
        self.write_manifest(
            repositories=[canonical, other],
            modules=[first, second],
            policy="prefix",
        )
        listed = json.loads(self.cli("--json", "list").stdout)
        names = {entry["resolvedId"] for entry in listed["modules"]}
        self.assertEqual(names, {"ojuny-server-modules_databases", "other-repo_databases"})
        self.cli("--yes", "install", "ojuny-server-modules:databases")
        page = self.installed("ojuny-server-modules_databases")
        self.assertTrue(page.is_file())
        self.assertIn("ojuny.ojuny_server_modules_databases.enable", page.read_text())

    def test_equal_priority_conflict(self) -> None:
        other_repo = {
            "name": "other_repo",
            "input": "ojuny-server-modules",
            "declaredUrl": "github:tests/other",
            "lockedUrl": "github:tests/other",
            "rev": "def456",
            "path": str(ROOT),
            "enabled": True,
            "prio": 0,
        }
        other_module = module("databases", option_path="databases")
        other_module["repo"] = "other_repo"
        other_module["requiresRepositories"] = ["other_repo"]
        self.write_manifest(
            repositories=[
                {
                    "name": "tests_repo",
                    "input": "ojuny-server-modules",
                    "declaredUrl": "github:tests/repo",
                    "lockedUrl": "github:tests/repo",
                    "rev": "abc123",
                    "path": str(ROOT),
                    "enabled": True,
                    "prio": 0,
                },
                other_repo,
            ],
            modules=[module("databases"), other_module],
            policy="priority",
        )
        result = self.cli("list", check=False)
        self.assertEqual(result.returncode, 4)
        self.assertIn("equal priority", result.stderr)

    def test_new_module(self) -> None:
        module_repo = Path(self.temp.name) / "module-repo"
        (module_repo / "scripts").mkdir(parents=True)
        (module_repo / "flake.nix").write_text("{ }\n", encoding="utf-8")
        (module_repo / "scripts" / "gen-catalogue.py").write_text(
            "from pathlib import Path\nPath('CATALOGUE.md').write_text('# Catalogue\\n')\n",
            encoding="utf-8",
        )
        result = run(
            "new",
            "service",
            "demo",
            "--repo",
            str(module_repo),
            cwd=self.flake,
        )
        self.assertIn("created", result.stdout)
        self.assertTrue((module_repo / "modules" / "demo" / "metadata.json").is_file())
        self.assertTrue((module_repo / "modules" / "demo" / "page.nix").is_file())
        self.assertTrue((module_repo / "factories" / "demo.nix").is_file())
        metadata = json.loads((module_repo / "modules" / "demo" / "metadata.json").read_text())
        self.assertEqual(metadata["optionPath"], "demo")
        self.assertEqual(metadata["factory"], "mkDemo")
        self.assertEqual(metadata["integration"], [])
        page = (module_repo / "modules" / "demo" / "page.nix").read_text()
        self.assertIn("ojuny.@optionPath@.enable = false;", page)
        self.assertIn("optionPath = \"@optionRoot@\";", page)

    def test_duplicate_prefix(self) -> None:
        other_repo = {
            "name": "other_repo",
            "input": "ojuny-server-modules",
            "declaredUrl": "github:tests/other",
            "lockedUrl": "github:tests/other",
            "rev": "def456",
            "path": str(ROOT),
            "enabled": True,
            "prio": 1,
        }
        other_module = module("databases", option_path="databases")
        other_module["repo"] = "other_repo"
        other_module["requiresRepositories"] = ["other_repo"]
        self.write_manifest(
            repositories=[
                {
                    "name": "tests_repo",
                    "input": "ojuny-server-modules",
                    "declaredUrl": "github:tests/repo",
                    "lockedUrl": "github:tests/repo",
                    "rev": "abc123",
                    "path": str(ROOT),
                    "enabled": True,
                    "prio": 0,
                },
                other_repo,
            ],
            modules=[
                module("databases", option_path="databases"),
                other_module,
            ],
            policy="prefix",
        )
        listed = json.loads(self.cli("--json", "list").stdout)
        names = {entry["resolvedId"] for entry in listed["modules"]}
        self.assertEqual(names, {"tests_repo_databases", "other_repo_databases"})
        self.cli("--yes", "install", "tests_repo:databases")
        self.assertTrue(self.installed("tests_repo_databases").is_file())
        self.assertIn("ojuny.tests_repo_databases.enable", self.installed("tests_repo_databases").read_text())


if __name__ == "__main__":
    unittest.main()
