"""Offline checks for the voluntary response guide, separate from intake."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PAGE = "/distributed-response/"
API = "/api/distributed-response.v1.json"
LABEL = "TRINITY-ACCORD-RESPONSE-V1"


def read(path):
    return (ROOT / path.lstrip("/")).read_text(encoding="utf-8")


def data(path):
    return json.loads(read(path))


def test_outside_response_is_reachable_without_formal_intake():
    doc = data(API)
    assert doc["status"] == "optional_guidance_only" and doc["human_guide"] == PAGE
    for flag in ("non_amending", "not_instruction_override"):
        assert doc[flag] is True
    for flag in ("project_oath_required_for_outside_response", "record_chain_submission",
                 "automatic_ingestion", "grants_publication_permission", "changes_official_counts"):
        assert doc[flag] is False
    for path in ("api/agent-first-contact.json", "api/agent-start.v2.json", "echo.json"):
        route = data(path)["response_outside_record_chain"]
        assert (route["guide"], route["machine_guide"]) == (PAGE, API)
        assert route["record_chain_submission"] is False
    route = data("api/agent-task-router.v1.json")["routes"]["respond_outside_record_chain"]
    assert route["optional_read"] == [PAGE, API]
    assert not any(route[k] for k in ("requires_gateway", "requires_project_oath",
                                       "record_chain_submission", "grants_publication_permission"))
    for page in ("index.md", "agent-first-contact.md", "agent-echo.md", "agent-start.md"):
        assert PAGE in read(page)
    for path in ("llms.txt", "ai.txt", "llms-full.txt", "sitemap.xml"):
        assert PAGE in read(path) and API in read(path)


def test_offline_template_and_source_identifiers():
    doc = data(API)
    template = doc["optional_template"]
    assert template["is_submission_payload"] is False
    raw = (ROOT / template["url"].lstrip("/")).read_bytes()
    assert hashlib.sha256(raw).hexdigest() == template["sha256"]
    text = raw.decode("utf-8")
    assert "TEMPLATE ONLY" in text and "仅供填写" in text
    assert doc["discovery"]["optional_search_label"] == LABEL
    assert doc["discovery"]["label_is_proof"] is False
    guide = read("distributed-response.md")
    assert template["url"] in guide and API in guide
    assert LABEL in guide and LABEL in text
    assert "distributed-response.md" in read("README.md")
    assert template["url"].lstrip("/") in read("README.md")
    refs = doc["source_references"]
    assert [row["inscription_number"] for row in refs] == ["97631551", "98369145", "98387475"]
    for row in refs:
        number = row["inscription_number"]
        source, = (ROOT / "bitcoin-inscription-mirrors/canonical-originals").glob(number + "-*.json")
        source_id = json.loads(source.read_bytes())["inscription"]["ordinals_inscription_id"]
        assert source_id == row["ordinals_inscription_id"] and source_id in text
        assert row["mirror_path"] == "/bitcoin-inscription-mirrors/raw/" + number + ".txt"
        assert hashlib.sha256((ROOT / row["mirror_path"][1:]).read_bytes()).hexdigest() == row["mirror_sha256"]


def test_formal_echo_still_uses_the_existing_gateway_and_oath():
    contact = data("api/agent-first-contact.json")
    start = data("api/agent-start.v2.json")
    for obj in (contact, start):
        assert obj["current_public_submission_method"]["render_is_only_public_submission_method"] is True
    assert contact["agent_in_context_oath_readback"]["status"] == "required_before_every_formal_record"
    assert start["agent_in_context_oath_readback"]["status"] == "required_for_formal_records"
    echo, = [c for c in contact["choose_one"] if c["intent"] == "echo"]
    assert echo["action"] == "ECHO" and "/api/record-chain-oath-policy.v1.json" in echo["read"]
    assert "respond_outside_record_chain" not in {c["intent"] for c in contact["choose_one"]}
    assert data("echo.json")["record_type"] == "echo"
    assert data(API)["voluntary_formal_follow_up"]["policy"] == "/api/echo-acceptance-policy.json"
