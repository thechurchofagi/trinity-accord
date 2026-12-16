"""Offline regression checks for downloads/verify.py."""

import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys

import pytest


ROOT = Path(__file__).resolve().parents[1]
MANIFEST = Path("api/evidence-manifest.json")


def verify(root, cwd, *args):
    return subprocess.run(
        [sys.executable, str(root / "downloads/verify.py"), *args],
        cwd=cwd, capture_output=True, text=True,
    )


def test_checkout_verifies_committed_kit_and_reports_missing_archive(tmp_path):
    result = verify(ROOT, tmp_path)
    assert result.returncode == 0, result.stdout
    assert "[PASS] verification_kit: SHA-256 matches" in result.stdout
    assert "[SKIP] public_covenant_archive" in result.stdout
    assert "RESULT: PARTIAL PASS" in result.stdout
    assert result.stdout == (ROOT / "downloads/expected-output.txt").read_text(encoding="utf-8")

    strict = verify(ROOT, tmp_path, "--strict-artifacts")
    assert strict.returncode == 1
    assert "[FAIL] public_covenant_archive" in strict.stdout


@pytest.fixture
def checkout(tmp_path):
    root = tmp_path / "checkout"
    (root / "downloads").mkdir(parents=True)
    shutil.copyfile(ROOT / "downloads/verify.py", root / "downloads/verify.py")
    (root / "api").mkdir()
    for name in ("authority", "verification-levels", "agent-value", "guardian-principles",
                 "seed-map", "hashes", "chronicle-recovery", "verification-materials"):
        path = Path("api") / f"{name}.json"
        shutil.copyfile(ROOT / path, root / path)

    manifest = json.loads((ROOT / MANIFEST).read_text(encoding="utf-8"))
    kit = root / "kit.tar.gz"
    shutil.copyfile(ROOT / manifest["verification_kit"]["repo_path"], kit)
    manifest["verification_kit"]["repo_path"] = kit.name
    archive = tmp_path / "external copy.zip"
    archive.write_bytes(b"local archive fixture")
    manifest["public_covenant_archive"]["sha256"] = hashlib.sha256(archive.read_bytes()).hexdigest()
    (root / MANIFEST).write_text(json.dumps(manifest), encoding="utf-8")
    return root, kit, archive


def test_strict_checks_external_archive_and_manifest_kit_path(checkout, tmp_path):
    root, _, archive = checkout
    result = verify(root, tmp_path, "--covenant-archive", archive.name, "--strict-artifacts")
    assert result.returncode == 0, result.stdout
    assert "[PASS] public_covenant_archive: SHA-256 matches" in result.stdout
    assert "[PASS] verification_kit: SHA-256 matches" in result.stdout
    assert "RESULT: ALL PASS" in result.stdout


@pytest.mark.parametrize("key", ["public_covenant_archive", "verification_kit"])
def test_hash_mismatch_fails_even_without_strict_mode(checkout, tmp_path, key):
    root, kit, archive = checkout
    artifact = kit if key == "verification_kit" else archive
    artifact.write_bytes(b"changed")
    result = verify(root, tmp_path, "--covenant-archive", archive.name)
    assert result.returncode == 1
    assert f"[FAIL] {key}: SHA-256 mismatch" in result.stdout


def test_missing_kit_is_partial_or_strict_failure(checkout, tmp_path):
    root, kit, archive = checkout
    kit.unlink()
    result = verify(root, tmp_path, "--covenant-archive", archive.name)
    assert result.returncode == 0
    assert "RESULT: PARTIAL PASS" in result.stdout
    assert "Skipped artifacts: verification_kit" in result.stdout
    strict = verify(root, tmp_path, "--covenant-archive", archive.name, "--strict-artifacts")
    assert strict.returncode == 1
    assert "[FAIL] verification_kit" in strict.stdout


def test_bad_reference_hash_fails_even_if_archive_is_absent(checkout, tmp_path):
    root, _, _ = checkout
    manifest = json.loads((root / MANIFEST).read_text(encoding="utf-8"))
    manifest["public_covenant_archive"]["sha256"] = ""
    (root / MANIFEST).write_text(json.dumps(manifest), encoding="utf-8")
    result = verify(root, tmp_path)
    assert result.returncode == 1
    assert "invalid SHA-256 for public_covenant_archive" in result.stdout


def test_public_downloads_match_manifest_and_regeneration_preserves_navigation(tmp_path):
    manifest = json.loads((ROOT / MANIFEST).read_text(encoding="utf-8"))
    kit = manifest["verification_kit"]
    assert (ROOT / kit["repo_path"]).stat().st_size == kit["size_bytes"]
    asset = manifest["public_covenant_archive"]["github_release_mirror"]
    url = (f"{manifest['github_mirror']}/releases/download/"
           f"{asset['release_tag']}/{asset['asset_name']}")
    for page in ("data-verification.md", "covenant-proof.md", "downloads/arweave-bundle-verification.md"):
        assert url in (ROOT / page).read_text(encoding="utf-8")

    (tmp_path / "scripts").mkdir()
    (tmp_path / "api").mkdir()
    script = Path("scripts/build_verification_targets.py")
    shutil.copyfile(ROOT / script, tmp_path / script)
    for name in ("hashes", "authority", "evidence-manifest", "chronicle-recovery", "verification-quick-map"):
        path = Path("api") / f"{name}.json"
        shutil.copyfile(ROOT / path, tmp_path / path)
    subprocess.run([sys.executable, str(tmp_path / script)], cwd=tmp_path, check=True)
    for name in ("verification-quick-map", "verification-targets"):
        path = Path("api") / f"{name}.json"
        assert (tmp_path / path).read_bytes() == (ROOT / path).read_bytes()
    hashes = json.loads((ROOT / "api/hashes.json").read_text())["reference_hashes"]
    archive = next(h for h in hashes if h["name"] == "public_covenant_archive_sha256")
    assert archive["github_path"] == url
    assert archive["value"] == asset["sha256"] == manifest["public_covenant_archive"]["sha256"]
    targets = json.loads((ROOT / "api/verification-targets.json").read_text())["targets"]
    source = next(t for t in targets if t["id"] == "github_mirror_public_covenant_archive")
    assert url in source["github_data_sources"]
    assert source["hash_sources"][0]["github_path"] == url


def test_verification_system_cli_rejects_broken_public_guidance(tmp_path):
    script = Path("scripts/verify_verification_system.py")
    (tmp_path / "scripts").mkdir()
    (tmp_path / "api").mkdir()
    for name in ("verify_verification_system.py", "build_verification_targets.py"):
        shutil.copyfile(ROOT / "scripts" / name, tmp_path / "scripts" / name)
    for name in ("component-verification-levels", "protocol-verification-profiles",
                 "verification-targets", "verification-recipes", "verification-quick-map",
                 "verification-report-schema.v2", "verification-procedures.v1",
                 "evidence-manifest", "hashes"):
        path = Path("api") / f"{name}.json"
        shutil.copyfile(ROOT / path, tmp_path / path)

    def check():
        return subprocess.run([sys.executable, str(tmp_path / script)], cwd=tmp_path,
                              text=True, capture_output=True)

    actual = check()
    assert actual.returncode == 0, actual.stdout
    for name in ("verification-recipes", "verification-quick-map", "hashes", "protocol-verification-profiles"):
        path = tmp_path / "api" / f"{name}.json"
        original = path.read_bytes()
        doc = json.loads(original)
        if name == "verification-recipes":
            doc["recipes"][0]["steps"] = []
        elif name == "verification-quick-map":
            doc["digital_profile_map"].pop()
        elif name == "hashes":
            entry = next(h for h in doc["reference_hashes"] if h["name"] == "public_covenant_archive_sha256")
            entry["github_path"] = "removed.zip"
        else:
            doc["profiles"][0]["legacy_builder_values"] = ["V8"]
        path.write_text(json.dumps(doc))
        bad = check()
        assert bad.returncode == 1 and "FAIL:" in bad.stdout
        assert ("verification-targets" if name == "hashes" else name) in bad.stdout
        path.write_bytes(original)
