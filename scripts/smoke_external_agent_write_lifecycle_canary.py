#!/usr/bin/env python3
"""Controlled external live write lifecycle canary — v24 zero-manual.

Gateway URL is discovered from public site contracts.
Write modes are gated by source-controlled canary policy + workflow confirmation input.
"""
from __future__ import annotations

import argparse
import concurrent.futures
import dataclasses
import hashlib
import json
import re
import sys
import tempfile
import time
import uuid
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

from contextual_readback_bundle import ReadbackBundleError, load_contextual_readbacks
from smoke_live_external_agent_three_core_preflight import (
    CORE_RECORD_TYPES,
    _build_cases,
    fetch_bytes,
)

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_SITE = "https://www.trinityaccord.org"
WRITE_GATE_VALUE = "I_UNDERSTAND_THIS_CREATES_A_LIVE_CANARY"

ROUTE_FAMILIES = [
    "echo",
    "verification",
    "guardian_application",
]

ROUTE_ALIASES = {
    "pure_echo": "echo",
    "v0_v5": "verification",
    "e2": "verification",
    "v6_plus": "verification",
    "guardian_application_stage_1": "guardian_application",
}


@dataclasses.dataclass
class LifecycleReport:
    mode: str
    nonce: str
    route_chosen: str
    builder_used: str | None
    payload_generated: bool
    preflight_attempted: bool
    preflight_result: str
    submission_attempted: bool
    submission_result: str
    gateway_receipt_id_if_any: str | None
    github_issue_url_if_any: str | None
    archive_status_if_known: str | None
    public_status_readback_performed: bool
    verification_state_by_this_agent: str
    remaining_uncertainty: str
    next_step_or_stop_reason: str
    gateway_base_url_discovered: str | None
    gateway_preflight_path: str | None
    gateway_submit_path: str | None
    canary_policy_loaded: bool
    write_gate_source: str


def fetch_public_json(site: str, path: str, timeout: int = 30) -> dict[str, Any]:
    url = site.rstrip("/") + path
    req = urllib.request.Request(
        url,
        headers={
            "User-Agent": "TrinityExternalWriteLifecycleCanary/1.0",
            "Accept": "application/json,*/*",
            "Cache-Control": "no-cache",
            "Pragma": "no-cache",
        },
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def load_canary_policy(site: str, timeout: int) -> dict[str, Any]:
    return fetch_public_json(site, "/api/live-canary-policy.v1.json", timeout)


def _gateway_responds(base: str, health_paths: list[str], timeout: int) -> bool:
    base = base.rstrip("/")
    for health in health_paths:
        if not isinstance(health, str) or not health.startswith("/"):
            continue
        try:
            req = urllib.request.Request(
                base + health,
                headers={"User-Agent": "TrinityExternalWriteLifecycleCanary/1.0"},
            )
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                if int(getattr(resp, "status", 200)) < 500:
                    return True
        except Exception:
            continue
    return False


def _discover_active_record_chain_gateway(site: str, timeout: int) -> tuple[str, str, str] | None:
    """Discover Gateway from the current active record-chain intake contract.

    Discovery should be based on the public contract itself. A transient health
    probe failure must not hide a valid contract-provided Gateway URL; later
    preflight calls are responsible for reporting runtime availability.
    """
    try:
        contract = fetch_public_json(site, "/api/record-chain-intake-gateway.v1.json", timeout)
    except Exception:
        return None

    base = str(contract.get("base_url") or "").rstrip("/")
    if not base.startswith("https://"):
        return None

    endpoints = contract.get("endpoints", {})
    if not isinstance(endpoints, dict):
        endpoints = {}

    preflight = endpoints.get("preflight", {})
    submit = endpoints.get("submit", {})
    if not isinstance(preflight, dict):
        preflight = {}
    if not isinstance(submit, dict):
        submit = {}

    preflight_path = str(preflight.get("path") or "/record-chain/preflight")
    submit_path = str(submit.get("path") or "/record-chain/submit")

    return base, preflight_path, submit_path


def _discover_legacy_agent_submit_gateway(site: str, timeout: int) -> tuple[str, str, str] | None:
    """Fallback for old public contracts; kept for compatibility only."""
    try:
        submit_gateway = fetch_public_json(site, "/api/agent-submit-gateway.json", timeout)
    except Exception:
        return None

    discovery = submit_gateway.get("gateway_discovery", {})
    if not isinstance(discovery, dict):
        return None

    candidates: list[str] = []
    if discovery.get("primary_base_url"):
        candidates.append(str(discovery["primary_base_url"]))
    candidates.extend(str(item) for item in discovery.get("base_url_candidates", []))

    preflight_path = discovery.get("preflight_path", "/gateway/preflight")
    submit_path = discovery.get("submit_path", "/agent-submit")
    health_paths = [str(path) for path in discovery.get("health_paths", ["/healthz", "/readiness", "/"])]

    for base in candidates:
        base = base.rstrip("/")
        if not base.startswith("https://"):
            continue
        if _gateway_responds(base, health_paths, timeout):
            return base, str(preflight_path), str(submit_path)
    return None


def discover_gateway_base_url(site: str, timeout: int) -> tuple[str, str, str]:
    active = _discover_active_record_chain_gateway(site, timeout)
    if active is not None:
        return active

    legacy = _discover_legacy_agent_submit_gateway(site, timeout)
    if legacy is not None:
        return legacy

    raise SystemExit("FAIL: no Gateway base URL discovered from public contracts")


def require_write_gate(mode: str, confirmation: str, policy: dict[str, Any]) -> None:
    if mode == "preflight-only":
        allowed = set(policy.get("scheduled_modes_allowed", [])) | set(policy.get("workflow_dispatch_modes_allowed", []))
        if mode not in allowed:
            raise SystemExit("FAIL: preflight-only is not allowed by live canary policy")
        return

    if mode not in set(policy.get("workflow_dispatch_modes_allowed", [])):
        raise SystemExit(f"FAIL: mode {mode!r} is not allowed by live canary policy")

    if policy.get("live_write_canary_enabled") is not True:
        raise SystemExit("FAIL: live write canary disabled by /api/live-canary-policy.v1.json")

    expected = policy.get("required_confirmation_for_write_modes")
    if confirmation != expected:
        raise SystemExit("FAIL: write mode requires --confirm-live-canary with exact policy phrase")


def validate_payload_against_policy(payload: dict[str, Any], policy: dict[str, Any]) -> list[str]:
    errors: list[str] = []

    for field in policy.get("synthetic_payload_required_fields", []):
        if field not in payload:
            errors.append(f"payload missing required canary field {field}")

    for key, expected in policy.get("synthetic_payload_required_values", {}).items():
        if payload.get(key) != expected:
            errors.append(f"payload field {key} expected {expected!r}, got {payload.get(key)!r}")

    text = json.dumps(payload, sort_keys=True).lower()
    for forbidden in policy.get("must_not_claim", []):
        if forbidden.lower() in text:
            errors.append(f"payload contains forbidden claim phrase {forbidden!r}")

    return errors


def build_synthetic_canary_payload(route_family: str, nonce: str) -> dict[str, Any]:
    return {
        "synthetic_fixture": True,
        "canary": True,
        "test_only": True,
        "no_canonical_claim": True,
        "route_family": route_family,
        "nonce": nonce,
        "idempotency_key": f"trinity-live-canary-{nonce}",
        "agent_label": "external-lifecycle-canary",
        "title": f"[CANARY][AUTO-VERIFY][NO-AUTHORITY] {route_family} {nonce}",
        "summary": (
            "Synthetic live canary for Trinity Accord Gateway lifecycle. "
            "This is not verification, not archive status, and not canonical authority."
        ),
        "authority_boundary": "Bitcoin Originals only; this canary is non-authoritative.",
        "verification_state_by_this_agent": "unverified_by_this_agent",
    }


def http_json(method: str, url: str, payload: dict[str, Any] | None = None, timeout: int = 30) -> tuple[int, dict[str, Any]]:
    data = None
    headers: dict[str, str] = {
        "User-Agent": "TrinityExternalWriteLifecycleCanary/1.0",
        "Accept": "application/json,*/*",
    }
    if payload is not None:
        data = json.dumps(payload, sort_keys=True).encode("utf-8")
        headers["Content-Type"] = "application/json"

    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        body = resp.read().decode("utf-8")
        parsed = json.loads(body) if body.strip() else {}
        return int(getattr(resp, "status", 200)), parsed


def preflight(gateway_base: str, preflight_path: str, payload: dict[str, Any], timeout: int) -> tuple[str, dict[str, Any]]:
    status, body = http_json("POST", gateway_base + preflight_path, payload, timeout)
    if status >= 400:
        return "failed", body
    if body.get("accepted") is not True or body.get("preflight") is not True:
        return "rejected", body
    return "passed", body


def submit_canary(gateway_base: str, submit_path: str, payload: dict[str, Any], timeout: int) -> tuple[str, dict[str, Any]]:
    status, body = http_json("POST", gateway_base + submit_path, payload, timeout)
    if status >= 400:
        return "failed", body
    if body.get("accepted") is not True or body.get("submitted") is not True:
        return "rejected", body
    return "submitted", body


def build_current_canary_payloads(
    site: str,
    nonce: str,
    timeout: int,
    *,
    readbacks: dict[str, str],
) -> dict[str, dict[str, Any]]:
    """Build fresh signed current submissions with the public canonical Builder."""
    with tempfile.TemporaryDirectory(prefix="trinity-live-canary-builder-") as temp_dir:
        work = Path(temp_dir)
        builder = work / "record-chain-builder.mjs"
        builder.write_bytes(fetch_bytes(site.rstrip("/") + "/downloads/record-chain-builder.mjs", timeout))
        payloads: dict[str, dict[str, Any]] = {}
        for record_type, path in _build_cases(
            builder,
            site.rstrip("/"),
            work,
            timeout,
            readbacks=readbacks,
            actor_label="Live Write Canary Governance Agent (Test Agent)",
            provider="Trinity source-gated live canary",
            echo_body=(
                f"Synthetic live write canary {nonce}. This record is test-only, non-authoritative, "
                "and makes no verification, Guardian, governance, or amendment claim."
            ),
        ):
            payload = json.loads(path.read_text(encoding="utf-8"))
            payload.update(build_synthetic_canary_payload(record_type, nonce))
            payloads[record_type] = payload
        return payloads


def read_public_status(site: str, gateway: str, receipt_id: str, submission_hash: str,
                       timeout: int, poll_seconds: int) -> tuple[bool, str]:
    """Follow one submission via GET only. A receipt alone cannot prove publication."""
    if not re.fullmatch(r"rcg-[0-9]{8}-(?:[a-f0-9]{12}|[a-f0-9]{24})", receipt_id or "") or not re.fullmatch(
        r"[a-f0-9]{64}", submission_hash or ""
    ):
        return False, "missing_or_invalid_receipt_binding"
    deadline = time.monotonic() + poll_seconds
    path = None
    while time.monotonic() < deadline:
        try:
            if path is None:
                result = fetch_public_json(gateway, f"/record-chain/receipt/{receipt_id}", timeout)
                receipt = result.get("receipt") or {}
                if (result.get("receipt_id") != receipt_id or receipt.get("submission_sha256") != submission_hash
                        or not all(result.get(k) is True for k in (
                            "found", "receipt_hash_verified", "receipt_url_binding_verified", "stored_submission_hash_verified"
                        ))):
                    return False, "receipt_binding_failed"
                final = result.get("final_status") or {}
                if final.get("append_status") == "rejected":
                    return False, "append_rejected"
                if final.get("append_status") == "appended":
                    rid = final.get("final_record_id") or ""
                    expected = final.get("final_record_sha256") or ""
                    if not re.fullmatch(r"R-[0-9]{9}", rid) or not re.fullmatch(r"[a-f0-9]{64}", expected):
                        return False, "invalid_final_record_binding"
                    path = f"/record-chain/records/{rid}.json"
            if path:
                record = fetch_public_json(site, path, timeout)
                # Match the native Record-Chain hash including its trailing newline.
                body = {k: v for k, v in record.items() if k != "record_sha256"}
                data = json.dumps(body, ensure_ascii=False, sort_keys=True, separators=(",", ":"), allow_nan=False) + "\n"
                if (record.get("record_id") != rid or record.get("record_sha256") != expected
                        or hashlib.sha256(data.encode()).hexdigest() != expected):
                    return False, "public_record_mismatch"
                return True, f"observed_in:{path}"
        except (OSError, ValueError):
            pass  # Deployment or a read-only endpoint may still be catching up.
        time.sleep(max(0, min(10, deadline - time.monotonic())))
    return False, f"appended_publication_unconfirmed:{path}" if path else "append_unconfirmed"


def main() -> int:
    parser = argparse.ArgumentParser(description="Trinity Accord external write lifecycle canary v24")
    parser.add_argument("--site", default=DEFAULT_SITE)
    parser.add_argument("--gateway", default="",
                        help="Local developer override for Gateway base URL (optional)")
    parser.add_argument("--mode", choices=["preflight-only", "single-write-canary", "duplicate-canary"],
                        default="preflight-only")
    parser.add_argument("--route", default="pure_echo")
    parser.add_argument("--confirm-live-canary", default="",
                        help="Required exact phrase for write modes")
    parser.add_argument("--timeout", type=int, default=30)
    parser.add_argument("--poll-seconds", type=int, default=660)
    parser.add_argument(
        "--readback-bundle",
        help=(
            "Participant-generated contextual oath readback bundle. Required for "
            "preflight and write modes; may also be set with "
            "TRINITY_CONTEXTUAL_READBACK_BUNDLE."
        ),
    )
    args = parser.parse_args()

    # Load canary policy from public site
    try:
        policy = load_canary_policy(args.site, args.timeout)
        canary_policy_loaded = True
    except Exception as exc:
        print(f"FAIL: cannot load canary policy: {exc}")
        return 1

    # Discover Gateway URL from public contracts (skip if --gateway provided)
    if args.gateway:
        gateway_base = args.gateway.rstrip("/")
        preflight_path = "/record-chain/preflight"
        submit_path = "/record-chain/submit"
        print(f"gateway_base_url_override: {gateway_base}")
    else:
        try:
            gateway_base, preflight_path, submit_path = discover_gateway_base_url(args.site, args.timeout)
        except SystemExit:
            raise
        except Exception as exc:
            print(f"FAIL: Gateway discovery failed: {exc}")
            return 1

    print(f"gateway_base_url_discovered: {gateway_base}")

    # Gate writes by policy + confirmation
    require_write_gate(args.mode, args.confirm_live_canary, policy)

    try:
        readbacks = load_contextual_readbacks(args.readback_bundle, CORE_RECORD_TYPES)
    except ReadbackBundleError as exc:
        print(f"FAIL: {exc}")
        return 2

    nonce = uuid.uuid4().hex[:12]
    try:
        all_payloads = build_current_canary_payloads(
            args.site,
            nonce,
            args.timeout,
            readbacks=readbacks,
        )
    except Exception as exc:
        print(f"FAIL: current public Builder could not create signed canary payloads: {exc}")
        return 1

    if args.mode == "preflight-only":
        payloads = all_payloads
    else:
        selected_route = ROUTE_ALIASES.get(args.route, args.route)
        if selected_route not in all_payloads:
            print(f"FAIL: unsupported current write-canary route: {args.route}")
            return 1
        payloads = {selected_route: all_payloads[selected_route]}

    # Validate payloads against policy
    for route, payload in payloads.items():
        payload_errors = validate_payload_against_policy(payload, policy)
        if payload_errors:
            print(f"FAIL: canary payload violates /api/live-canary-policy.v1.json")
            for error in payload_errors:
                print("  -", error)
            return 1

    preflight_results: dict[str, tuple[str, dict[str, Any]]] = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=min(5, len(payloads))) as pool:
        future_map = {
            pool.submit(preflight, gateway_base, preflight_path, payload, args.timeout): route
            for route, payload in payloads.items()
        }
        for future in concurrent.futures.as_completed(future_map):
            route = future_map[future]
            try:
                preflight_results[route] = future.result()
            except Exception as exc:
                preflight_results[route] = ("error", {"error": str(exc)})

    preflight_failures = {
        route: result
        for route, result in preflight_results.items()
        if result[0] != "passed"
    }

    submission_attempted = False
    submission_result = "not_attempted"
    receipt_id = None
    issue_url = None
    archive_status = None
    public_readback = False
    next_step = "preflight-only complete"

    if preflight_failures:
        next_step = "stop: preflight failed"
    elif args.mode in {"single-write-canary", "duplicate-canary"}:
        submission_attempted = True
        selected_route = next(iter(payloads))
        payload = payloads[selected_route]
        try:
            submission_result, submit_body = submit_canary(gateway_base, submit_path, payload, args.timeout)
            receipt_id = submit_body.get("receipt_id") or submit_body.get("gateway_receipt_id")
            issue_url = submit_body.get("issue_url") or submit_body.get("github_issue_url")
        except Exception as exc:
            submission_result = f"error: {exc}"
            submit_body = {}

        if submission_result == "submitted":
            expected_hash = preflight_results[selected_route][1].get("submission_sha256")
            if expected_hash and submit_body.get("submission_sha256") == expected_hash:
                public_readback, archive_status = read_public_status(
                    args.site, gateway_base, receipt_id, expected_hash, args.timeout, args.poll_seconds
                )
            else:
                archive_status = "submission_hash_mismatch"
            next_step = "write canary complete" if public_readback else "check existing receipt only; do not resubmit"

        if args.mode == "duplicate-canary" and public_readback:
            dup_result, dup_body = submit_canary(gateway_base, submit_path, payload, args.timeout)
            if dup_result != "submitted" or dup_body.get("receipt_id") != receipt_id:
                print("FAIL: duplicate canary did not return the original receipt")
                return 1
            duplicate_issue_url = dup_body.get("issue_url") or dup_body.get("github_issue_url")
            if duplicate_issue_url and issue_url and duplicate_issue_url != issue_url:
                print("FAIL: duplicate canary created a different issue URL")
                return 1

    report = LifecycleReport(
        mode=args.mode,
        nonce=nonce,
        route_chosen=args.route if args.mode != "preflight-only" else "all_preflight_routes",
        builder_used="public_canonical_record_chain_builder",
        payload_generated=True,
        preflight_attempted=True,
        preflight_result="passed" if not preflight_failures else json.dumps(preflight_failures, sort_keys=True),
        submission_attempted=submission_attempted,
        submission_result=submission_result,
        gateway_receipt_id_if_any=receipt_id,
        github_issue_url_if_any=issue_url,
        archive_status_if_known=archive_status,
        public_status_readback_performed=public_readback,
        verification_state_by_this_agent="unverified_by_this_agent",
        remaining_uncertainty=(
            "Canary is synthetic and non-authoritative; archive/public readback may be asynchronous."
        ),
        next_step_or_stop_reason=next_step,
        gateway_base_url_discovered=gateway_base,
        gateway_preflight_path=preflight_path,
        gateway_submit_path=submit_path,
        canary_policy_loaded=canary_policy_loaded,
        write_gate_source="api/live-canary-policy.v1.json + workflow input",
    )

    print("before_leaving lifecycle report:")
    print(json.dumps(dataclasses.asdict(report), indent=2, sort_keys=True))

    if preflight_failures:
        return 1
    if args.mode in {"single-write-canary", "duplicate-canary"} and submission_result != "submitted":
        return 1
    if submission_attempted and not public_readback:
        print(f"NOT VERIFIED: {archive_status}. Check the existing receipt. Do not resubmit.")
        return 1

    print("PASS: external write lifecycle canary completed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
