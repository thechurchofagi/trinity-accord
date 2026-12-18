"""The public source directory and sitemaps must work without JavaScript."""

import json
from html.parser import HTMLParser
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
BASE = "https://www.trinityaccord.org"


class Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.urls = []

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            self.urls.append(dict(attrs)["href"])


def sitemap(name):
    tree = ET.parse(ROOT / name)
    return {node.text for node in tree.findall(".//{*}loc")}


def test_static_source_directory():
    entries = json.loads((ROOT / "nft-text-descriptions/chronicle-index.json").read_bytes())["entries"]
    assert [row["ordinal"] for row in entries] == list(range(1, 176))
    sources = ["/nft-text-descriptions/" + row["file"] for row in entries]
    parser = Links()
    parser.feed((ROOT / "chronicle/sources/index.html").read_text(encoding="utf-8"))
    assert "/chronicle/sources/" in (ROOT / "chronicle.md").read_text(encoding="utf-8")
    paths = [url for url in parser.urls if url.startswith("/nft-text-descriptions/0x")]
    assert paths[::2] == [source[:-3] + "/" for source in sources]
    assert paths[1::2] == sources
    complete = sitemap("sitemap.xml")
    core = sitemap("sitemap-core.xml")
    assert all(BASE + source in complete for source in sources)
    for path in [
        "/inscriptions/",
        "/nft-text-descriptions/chronicle-full/",
        "/nft-text-descriptions/chronicle-full.md",
        "/bitcoin-inscription-mirrors/raw/97631551.txt",
        "/bitcoin-inscription-mirrors/raw/98369145.txt",
        "/bitcoin-inscription-mirrors/raw/98387475.txt",
    ]:
        assert path in parser.urls
        assert BASE + path in core & complete
    assert BASE + "/chronicle/sources/" in core & complete
