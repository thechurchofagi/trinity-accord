"""Keep Chronicle navigation labels separate from the preserved source titles."""
import json
from pathlib import Path
import unittest
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
DIR = ROOT / "nft-text-descriptions"
EDITION = "Trinity-Accord-Annotations-v1.0"


class ChronicleDisplayTests(unittest.TestCase):
    def test_display_titles_and_source_identity(self):
        with ZipFile(ROOT / "research" / "accord-corpus" / (EDITION + ".zip")) as z:
            labels = {
                r["entry"]: r["display_title"]
                for r in map(json.loads, z.read(EDITION + "/documents.jsonl").splitlines())
                if r["entry"] in (83, 84)
            }
        self.assertEqual(set(labels), {83, 84})
        frozen = json.loads((DIR / "chronicle-index.json").read_bytes())
        display = json.loads((DIR / "chronicle-display-index.json").read_bytes())
        self.assertTrue(display.pop("display_note"))
        catalog = {r["file"]: r["name"] for r in json.loads((DIR / "index.json").read_bytes())}
        self.assertEqual(len(catalog), 175)
        self.assertEqual(len(frozen["entries"]), 175)
        for row in frozen["entries"]:
            n = row["ordinal"]
            if n in labels:
                source = (DIR / row["file"]).read_text(encoding="utf-8")
                self.assertTrue(source.startswith("# " + row["name"] + "\n"))
                self.assertTrue(row["name"] != labels[n])
                row["name"] = labels[n]
            self.assertTrue(catalog[row["file"]] == row["name"], f"entry {n} catalogue label")
        self.assertTrue(display == frozen, "Only the two display labels and note may differ")

        for name in ("chronicle-abridged.md", "chronicle-agent-context.md",
                     "chronicle-ultra-brief.md", "index.json", "chronicle-display-index.json"):
            rendered = (DIR / name).read_text(encoding="utf-8").replace(r"\|", "|")
            for n, label in labels.items():
                source_path = DIR / display["entries"][n-1]["file"]
                title = source_path.read_text(encoding="utf-8").splitlines()[0][2:]
                self.assertEqual(rendered.count(label), 1, f"{name} label {n}")
                self.assertFalse(title in rendered, f"{name} leaked source title {n}")


if __name__ == "__main__":
    unittest.main()
