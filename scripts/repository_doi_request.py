"""Process a single owner-requested repository version in the existing integrity job."""
from __future__ import annotations

import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

from monitor_public_recovery_topology import load_expected_contract
from publish_preservation_capsule_to_zenodo import (
    DEFAULT_API, RIGHTS_ACKNOWLEDGEMENT, seal_public_restore, strict_json,
    verify_local_package, write_json,
)

ROOT = Path(__file__).resolve().parents[1]
OWNER = "thechurchofagi"
REPO = OWNER + "/trinity-accord"
MAIN = "refs/heads/main"
SERIES = "10.5281/zenodo.21739343"
STATE = "preservation/zenodo-state.json"
CATALOG = "preservation/recovery-catalog.json"
REQUESTS = "preservation/repository-doi-requests"


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def git(*args):
    env = os.environ.copy()
    env.pop("ZENODO_ACCESS_TOKEN", None)
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, env=env).strip()


def expected(source, tree, state):
    return {
        "schema": "trinityaccord.repository-doi-request.v1",
        "required_owner": OWNER,
        "source_git_commit_sha": source,
        "source_git_tree_oid": tree,
        "core_concept_doi": SERIES,
        "previous_repository_version_doi": state["latest_doi"],
        "previous_package_identity_sha256": state["latest_package_identity_sha256"],
        "publication_confirmation": "PUBLISH_TRINITY_REPOSITORY_CAPSULE_V1",
        "zenodo_rights_acknowledgement": RIGHTS_ACKNOWLEDGEMENT,
        "publish_new_repository_doi_version": True,
        "public_doi_cold_restore_required": True,
        "publish_new_repository_arweave_capsule": False,
        "non_amending_boundary": True,
        "three_bitcoin_originals_remain_canonical": True,
        "live_main_equivalence_claimed": False,
    }


def authorize(env, event):
    """Bind the request to the authenticated owner push and exact first parent."""
    before, after = event.get("before", ""), event.get("after", "")
    require(all(re.fullmatch("[0-9a-f]{40}", v) for v in (before, after)), "Invalid push")
    require(env.get("GITHUB_REPOSITORY") == REPO and env.get("GITHUB_REF") == MAIN
            and env.get("GITHUB_EVENT_NAME") == "push"
            and env.get("GITHUB_WORKFLOW_REF") == f"{REPO}/.github/workflows/repository-integrity.yml@{MAIN}"
            and env.get("TRINITY_PRESERVATION_REFRESH_EXECUTOR") == "1"
            and env.get("GITHUB_ACTOR") == env.get("GITHUB_TRIGGERING_ACTOR") == OWNER
            and event.get("sender", {}).get("login") == OWNER and event.get("ref") == MAIN
            and event.get("repository", {}).get("full_name") == REPO
            and event.get("forced") is False and event.get("deleted") is False
            and env.get("GITHUB_SHA") == after, "Expected a non-forced owner push on main")
    require(git("rev-parse", "HEAD") == after and git("rev-parse", "HEAD^1") == before,
            "Request no longer matches main")
    require(not git("status", "--porcelain", "--untracked-files=no"), "Dirty checkout")
    inspection, renewal = [f"{REQUESTS}/{before}.{action}.json" for action in ("inspect", "resume")]
    inspect = (ROOT / inspection).is_file()
    resume = (ROOT / renewal).is_file()
    require(not (inspect and resume), "Multiple recovery modes requested")
    plan = None
    if inspect or resume:
        # The inspection can accompany code maintenance. It never grants a write.
        if resume:
            only_added(before, after, renewal)
            inspection = f"{REQUESTS}/{git('rev-parse', before + '^1')}.inspect.json"
            require(git("diff", "--name-status", before + "^1", before, "--", inspection)
                    == "A\t" + inspection, "Missing prior inspection")
        else:
            require(git("diff", "--name-status", before, after, "--", inspection)
                    == "A\t" + inspection, "Not a new inspection")
        plan = strict_json(ROOT / inspection)
        request_head = plan["request_commit"]
        require(plan.get("schema") == "trinityaccord.repository-doi-inspection.v1"
                and plan.get("read_only") is True
                and re.fullmatch("[0-9a-f]{40}", request_head)
                and re.fullmatch("[0-9a-f]{64}", plan["package_identity_sha256"]),
                "Invalid inspection plan")
        git("merge-base", "--is-ancestor", request_head, before)
        before, after = git("rev-parse", request_head + "^1"), request_head
        require(plan["source_git_commit_sha"] == before, "Wrong original request")
        if resume:
            grant = strict_json(ROOT / renewal)
            require(set(grant) == {"schema", "inspection_commit", "inspection", "draft_id", "created",
                                   "publication_confirmation", "zenodo_rights_acknowledgement"}
                    and grant["schema"] == "trinityaccord.repository-doi-resume.v1"
                    and grant["inspection_commit"] == event["before"] and grant["inspection"] == plan
                    and type(grant["draft_id"]) is int and grant["draft_id"] > 0
                    and isinstance(grant["created"], str) and grant["created"]
                    and grant["publication_confirmation"] == "RESUME_EXACT_REPOSITORY_DRAFT_V1"
                    and grant["zenodo_rights_acknowledgement"] == RIGHTS_ACKNOWLEDGEMENT,
                    "Unbound draft approval")
            plan = dict(plan, draft_id=grant["draft_id"], created=grant["created"], read_only=False)
    request = f"{REQUESTS}/{before}.json"
    only_added(before, after, request)
    if plan:
        require(not git("diff", "--name-only", after, "HEAD", "--", request, STATE, CATALOG),
                "Original authorization or predecessor changed")
    state = strict_json(ROOT / STATE)
    require(state["concept_doi"] == SERIES and state["latest_git_commit_sha"] != before
            and state["latest_git_tree_oid"] != git("rev-parse", before + "^{tree}"),
            "Unexpected series or already published source")
    spec = expected(before, git("rev-parse", before + "^{tree}"), state)
    # Match the exact canonical request, including booleans and absence of extra keys.
    require((ROOT / request).read_bytes() == (json.dumps(spec, indent=2) + "\n").encode(),
            "Request does not bind the exact source, rights and predecessor")
    # As in the dedicated v4 executor, the committed rights acknowledgement
    # is mandatory. An environment override can veto it, never supply it.
    require(env.get("PRESERVATION_CAPSULE_ZENODO_RIGHTS_ACK") in (None, "", RIGHTS_ACKNOWLEDGEMENT)
            and env.get("ZENODO_API_BASE") == DEFAULT_API,
            "Rights conflict or unexpected endpoint")
    load_expected_contract(ROOT)
    if plan:
        spec["recovery"] = plan
    return spec


def only_added(before, after, request):
    require(git("diff", "--no-renames", "--name-status", before, after) == "A\t" + request
            and git("ls-tree", after, "--", request).startswith("100644 blob "),
            "Only the addition of one regular request file is allowed")


def run(*args, publish=False):
    env = os.environ.copy()
    if not publish:
        env.pop("ZENODO_ACCESS_TOKEN", None)
    subprocess.run([sys.executable, *map(str, args)], cwd=ROOT, check=True, env=env)


def main():
    env = os.environ
    spec = authorize(env, strict_json(Path(env["GITHUB_EVENT_PATH"])))
    source, head = spec["source_git_commit_sha"], env["GITHUB_SHA"]
    receipt = f"{REQUESTS}/{source}.receipt.json"
    require(not (ROOT / receipt).exists(), "Receipt already exists")
    temp = Path(env["RUNNER_TEMP"])
    capsule = temp / "repository-capsule"
    local = temp / "local-restored-repository"
    public = temp / "public-restored-repository"
    require(bool(env.get("ZENODO_ACCESS_TOKEN")), "Publication credential not configured")
    run("scripts/audit_recovery_readiness.py")
    run("scripts/build_final_evidence_inventory.py", "--check")
    run("scripts/build_preservation_capsule.py", "--repository-root", ROOT,
        "--commit", source, "--output-dir", capsule)
    package = verify_local_package(capsule)
    restore = capsule / "restore-trinity-accord.py"
    run(restore, "--deposit-dir", capsule, "--output-dir", local)
    proof = strict_json(local / "recovery-report.json")
    require(proof["result"] == "pass" and proof["source_git_commit_sha"] == source
            and package["git_commit_sha"] == source
            and proof["git_tree_oid"] == package["git_tree_oid"] == spec["source_git_tree_oid"]
            and proof["package_identity_sha256"] == package["package_identity_sha256"],
            "Local recovery failed to reproduce requested source")
    require(git("ls-remote", "origin", MAIN).split()[0] == head, "Main advanced before deposit")
    plan = spec.get("recovery")
    if plan:
        import repository_doi_resume as recovery
        require(package["package_identity_sha256"] == plan["package_identity_sha256"],
                "Rebuild differs from the interrupted run")
        client = recovery.Client(env["ZENODO_ACCESS_TOKEN"], DEFAULT_API)
        state = strict_json(ROOT / STATE)
        if plan["read_only"]:
            recovery.inspect(client, state, plan, package)
            return
        result = recovery.finish(client, capsule, state, plan, package)
        write_json(ROOT / STATE, result)
    else:
        run("scripts/publish_preservation_capsule_to_zenodo_v3.py", "--capsule-dir", capsule,
            "--api-base", DEFAULT_API, "--rights-boundary-ack",
            spec["zenodo_rights_acknowledgement"], publish=True)
    published = strict_json(ROOT / STATE)
    require(published["latest_doi"] != spec["previous_repository_version_doi"]
            and published["latest_git_commit_sha"] == source
            and published["latest_package_identity_sha256"] == package["package_identity_sha256"],
            "Published state differs from the request")
    print("Public verification required for", published["latest_doi"], flush=True)
    for attempt in range(3):
        target = temp / f"public-check-{attempt}"
        try:
            run("scripts/repository_preservation_refresh.py", "verify-public",
                "--record-id", published["latest_record_id"], "--capsule-dir", capsule,
                "--output", temp / "public-metadata-report.json")
            run(restore, "--zenodo-record-id", published["latest_record_id"], "--output-dir", target)
        except subprocess.CalledProcessError:
            if attempt == 2:
                raise
            time.sleep(30 * (attempt + 1))
        else:
            target.rename(public)
            break
    seal_public_restore(public, ROOT)
    load_expected_contract(ROOT)
    run("scripts/current_baseline_publication_v4.py", "validate")
    write_json(ROOT / receipt, dict(
        schema="trinityaccord.repository-doi-receipt.v1", request_commit=plan["request_commit"] if plan else head,
        **({"resume_commit": head, "draft_id": plan["draft_id"]} if plan else {}),
        source_git_commit_sha=source, git_tree_oid=package["git_tree_oid"],
        repository_doi=published["latest_doi"], record_id=published["latest_record_id"],
        package_identity_sha256=package["package_identity_sha256"],
        github_run_id=env["GITHUB_RUN_ID"], actor=env["GITHUB_ACTOR"],
        local_and_public_restore_verified=True, non_amending_boundary=True))
    git("add", "--", STATE, CATALOG, receipt)
    git("diff", "--cached", "--check")
    require(set(git("diff", "--cached", "--name-only").splitlines()) == {STATE, CATALOG, receipt},
            "Unexpected staged state")
    git("-c", "user.name=github-actions[bot]", "-c",
        "user.email=41898282+github-actions[bot]@users.noreply.github.com",
        "commit", "-m", "archive: verify repository capsule " + published["latest_doi"])
    # A concurrent change must not cause a force push, re-publication or
    # automatic reinterpretation of a different source as the approved tree.
    git("push", "origin", "HEAD:refs/heads/main")


if __name__ == "__main__":
    main()
