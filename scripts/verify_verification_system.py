#!/usr/bin/env python3
"""
verify_verification_system.py
Verifies the internal consistency of the verification system files.

Checks:
  - All required new files exist
  - JSON files are valid
  - Required target IDs present in verification-targets.json
  - Required recipes present in verification-recipes.json
  - Quick-map and recipe coverage matches current digital profiles
  - Compatibility labels follow the public procedures
  - Component levels have required sub-levels
  - GitHub fallback points to the published release and reference hashes

Outputs PASS/FAIL with details.
"""

import json
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(SCRIPT_DIR)


def load_json(path):
    full = os.path.join(REPO_ROOT, path)
    with open(full, "r", encoding="utf-8") as f:
        return json.load(f)


def check_file_exists(path):
    full = os.path.join(REPO_ROOT, path)
    return os.path.isfile(full)


def main():
    errors = []

    # 1. Check required files exist
    required_files = [
        "api/component-verification-levels.json",
        "api/protocol-verification-profiles.json",
        "api/verification-targets.json",
        "api/verification-recipes.json",
        "api/verification-quick-map.json",
        "api/verification-report-schema.v2.json",
        "api/verification-procedures.v1.json",
        "api/evidence-manifest.json",
        "api/hashes.json",
        "scripts/build_verification_targets.py",
    ]

    for f in required_files:
        if not check_file_exists(f):
            errors.append(f"Missing required file: {f}")

    if errors:
        for e in errors:
            print(f"FAIL: {e}")
        sys.exit(1)

    # 2. Validate JSON files
    json_files = [path for path in required_files if path.endswith(".json")]

    for jf in json_files:
        try:
            load_json(jf)
        except Exception as ex:
            errors.append(f"Invalid JSON in {jf}: {ex}")

    # 3. Check component-verification-levels.json
    try:
        cvl = load_json("api/component-verification-levels.json")
        if cvl.get("schema") != "trinityaccord.component-verification-levels.v1":
            errors.append("component-verification-levels.json: unexpected schema")
        if cvl.get("authority_boundary", {}).get("bitcoin_originals_prevail") is not True:
            errors.append("component-verification-levels.json: missing Bitcoin authority boundary")

        # Protocol levels
        pl = {p["level"]: p for p in cvl.get("protocol_levels", [])}
        for lvl in ["V0", "V1", "V2", "V3", "V4", "V4+", "V5", "V6", "V7", "V8"]:
            if lvl not in pl:
                errors.append(f"component-verification-levels.json: missing protocol level {lvl}")

        # Component levels
        cl = cvl.get("component_levels", {})
        required_components = ["bitcoin_originals", "digital_mirrors", "time_anchors", "chronicle_recovery", "nft_evidence", "physical_anchor", "echo_attestation"]
        for comp in required_components:
            if comp not in cl:
                errors.append(f"component-verification-levels.json: missing component {comp}")

        # B-levels
        bl = {b["level"] for b in cl.get("bitcoin_originals", [])}
        for b in ["B0", "B1", "B2", "B3", "B4", "B5", "B6", "B7"]:
            if b not in bl:
                errors.append(f"component-verification-levels.json: missing B-level {b}")

        # D-levels
        dl = {d["level"] for d in cl.get("digital_mirrors", [])}
        for d in ["D0", "D1", "D2", "D3", "D4", "D5", "D6", "D7"]:
            if d not in dl:
                errors.append(f"component-verification-levels.json: missing D-level {d}")

        # T-levels
        tl = {t["level"] for t in cl.get("time_anchors", [])}
        for t in ["T0", "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8"]:
            if t not in tl:
                errors.append(f"component-verification-levels.json: missing T-level {t}")

        # C-levels
        ccl = {c["level"] for c in cl.get("chronicle_recovery", [])}
        for c in ["C0", "C1", "C2", "C3", "C3R", "C4", "C5", "C6", "C7"]:
            if c not in ccl:
                errors.append(f"component-verification-levels.json: missing C-level {c}")

        # N-levels
        nl = {n["level"] for n in cl.get("nft_evidence", [])}
        for n in ["N0", "N1", "N2", "N3", "N4", "N5", "N6", "N7"]:
            if n not in nl:
                errors.append(f"component-verification-levels.json: missing N-level {n}")

        # P-levels
        plvl = {p["level"] for p in cl.get("physical_anchor", [])}
        for p in ["P0", "P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "P9"]:
            if p not in plvl:
                errors.append(f"component-verification-levels.json: missing P-level {p}")

        # E-levels
        el = {e["level"] for e in cl.get("echo_attestation", [])}
        for e in ["E0", "E1", "E2", "E3", "E4", "E5"]:
            if e not in el:
                errors.append(f"component-verification-levels.json: missing E-level {e}")

        # D2 must have required notes
        d2 = next((d for d in cl.get("digital_mirrors", []) if d["level"] == "D2"), None)
        if d2:
            forb = d2.get("forbidden_claims", [])
            if not any("direct Arweave" in f for f in forb):
                errors.append("D2 missing 'direct Arweave verification forbidden'")

        # T8 must have required notes
        t8 = next((t for t in cl.get("time_anchors", []) if t["level"] == "T8"), None)
        if t8:
            if "Star-Moon Witness" not in t8.get("name", ""):
                errors.append("T8 name must contain 'Star-Moon Witness'")
            forb = t8.get("forbidden_claims", [])
            if not any("public disclosure" in f.lower() for f in forb):
                errors.append("T8 missing 'public disclosure' forbidden claim")

    except Exception as ex:
        errors.append(f"Error validating component-verification-levels.json: {ex}")

    # Current profiles, recipes and quick map use v2. V labels are compatibility values.
    profiles = {}
    procedures_path = "/api/verification-procedures.v1.json"
    try:
        procedures = load_json(procedures_path.lstrip("/"))
        expected = set(procedures["digital_profile_procedures"])
        policy = procedures["legacy_boundary"]
        allowed = set(policy["allowed_builder_values"])
        historical = set(policy["forbidden_for_new_public_submissions"])
        if (procedures["schema"] != "trinityaccord.verification-procedures.v1"
                or allowed != {"V0", "V1", "V2", "V3", "V4", "V5"}
                or historical != {"V4+", "V6", "V7", "V8"} or not expected):
            errors.append("verification-procedures.v1.json: invalid schema, profiles or legacy boundary")

        def navigation(name):
            doc = load_json(f"api/{name}.json")
            if doc["schema"] != f"trinityaccord.{name}.v2":
                errors.append(f"{name}.json: expected v2 schema")
            legacy = doc["legacy_policy"]
            if (set(legacy["allowed_new_builder_values"]) != allowed
                    or set(legacy["historical_only"]) != historical):
                errors.append(f"{name}.json: legacy policy differs from procedures")
            return doc

        pvp = navigation("protocol-verification-profiles")
        profiles = {p["id"]: p for p in pvp["profiles"]}
        if (pvp["source_of_truth"] != procedures_path or set(profiles) != expected
                or len(profiles) != len(pvp["profiles"])):
            errors.append("protocol-verification-profiles.json: profile IDs or source differ from procedures")
        for key, profile in profiles.items():
            labels = set(profile["legacy_builder_values"])
            if not profile["hard_gates"] or not labels or not labels <= allowed:
                errors.append(f"protocol-verification-profiles.json: invalid gates or labels for {key}")
    except Exception as ex:
        errors.append(f"Error validating current profiles: {ex}")
        profiles = {}

    # 5. Check verification-targets.json
    try:
        vt = load_json("api/verification-targets.json")
        required_ids = [
            "bitcoin_original_1_protocol_axioms",
            "bitcoin_original_2_covenant_flaw",
            "bitcoin_original_3_meta_record",
            "bitcoin_authority_address",
            "bitcoin_block_time_anchors",
            "time_celestial_public_evidence",
            "time_star_moon_witness_nonpublic",
            "celestial_ephemeris_reference",
            "evidence_manifest",
            "hash_manifest",
            "github_mirror_public_covenant_archive",
            "github_mirror_verification_kit",
            "github_archive_mirror",
            "arweave_public_covenant_archive",
            "arweave_verification_kit",
            "arweave_bundle_parent",
            "ethereum_guardian_witness",
            "ipfs_mirror_roots",
            "chronicle_recovery_package",
            "chronicle_verification_kit",
            "chronicle_sample_recovery",
            "chronicle_full_recovery",
            "nft_token_path_sample",
            "core_object_alpha_public_evidence",
            "core_object_alpha_live_remote_witness",
            "core_object_alpha_onsite_witness",
            "core_object_alpha_forensic_flaw_match",
            "core_object_alpha_confidential_challenge",
            "echo_records_index",
            "echo_record_schema_v3",
            "hash_source_semantics"
        ]
        target_ids = {t["id"] for t in vt.get("targets", [])}
        for rid in required_ids:
            if rid not in target_ids:
                errors.append(f"verification-targets.json: missing required target {rid}")
        archive = next(t for t in vt["targets"] if t["id"] == "github_mirror_public_covenant_archive")
        manifest = load_json("api/evidence-manifest.json")
        package = manifest["public_covenant_archive"]
        asset = package["github_release_mirror"]
        url = (f"{manifest['github_mirror']}/releases/download/"
               f"{asset['release_tag']}/{asset['asset_name']}")
        ref = next(h for h in load_json("api/hashes.json")["reference_hashes"]
                   if h["name"] == "public_covenant_archive_sha256")
        sources = {url, "/api/hashes.json", "/api/evidence-manifest.json"}
        if (not sources.issubset(archive["github_data_sources"]) or ref["github_path"] != url
                or not (ref["value"] == package["sha256"] == asset["sha256"])
                or not any(h["github_path"] == url and h["expected"] == ref["value"]
                           and h["algorithm"] == "SHA-256" for h in archive["hash_sources"])):
            errors.append("verification-targets.json: inconsistent GitHub release or SHA-256")
    except Exception as ex:
        errors.append(f"Error validating verification-targets.json: {ex}")

    # 6. Check verification-recipes.json
    try:
        vr = navigation("verification-recipes")
        required_recipes = [
            "read_authority_boundary_v1",
            "bitcoin_explorer_check_b1",
            "bitcoin_multi_explorer_check_b2",
            "bitcoin_spv_check_b3",
            "bitcoin_local_node_check_b4",
            "bitcoin_witness_extraction_b5_b6",
            "github_hash_fallback_d2",
            "arweave_transaction_existence_d3",
            "arweave_data_hash_extraction_d4",
            "ethereum_witness_check_d3_d4",
            "official_script_audit",
            "independent_result_reproduction",
            "notarial_process_scope_check",
            "remote_live_observation",
            "onsite_physical_observation",
            "forensic_physical_examination",
        ]
        recipes = {r["id"]: r for r in vr["recipes"]}
        if vr["source_of_truth"] != procedures_path or len(recipes) != len(vr["recipes"]):
            errors.append("verification-recipes.json: duplicate IDs or incorrect source")
        for rid in required_recipes:
            if rid not in recipes:
                errors.append(f"verification-recipes.json: missing required recipe {rid}")
        for rid, recipe in recipes.items():
            profile = profiles.get(recipe["digital_profile"])
            labels = set(recipe.get("legacy_builder_values", []))
            if (not profile or not recipe["steps"]
                    or not labels.issubset(profile["legacy_builder_values"])):
                errors.append(f"verification-recipes.json: invalid profile, labels or steps for {rid}")
    except Exception as ex:
        errors.append(f"Error validating verification-recipes.json: {ex}")

    # The v2 quick map is keyed by profile, not by translated question wording.
    try:
        qm = navigation("verification-quick-map")
        entries = {item["profile"]: item for item in qm["digital_profile_map"]}
        if (qm["current_sources"]["procedures"] != procedures_path or set(entries) != expected
                or len(entries) != len(qm["digital_profile_map"])):
            errors.append("verification-quick-map.json: profile IDs or source differ from procedures")
        for key, entry in entries.items():
            if (not entry["question"] or not entry["minimum"]
                    or set(entry["legacy_builder_values"]) != set(profiles[key]["legacy_builder_values"])):
                errors.append(f"verification-quick-map.json: invalid navigation for {key}")
    except Exception as ex:
        errors.append(f"Error validating verification-quick-map.json: {ex}")

    # Report
    if errors:
        for e in errors:
            print(f"FAIL: {e}")
        sys.exit(1)

    print(f"FINAL: PASS — verification system validated ({len(json_files)} JSON files, {len(required_files)} files checked)")


if __name__ == "__main__":
    main()
