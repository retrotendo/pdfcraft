"""Prüft mit pdfcraft-cli, ob sich gruppierter Text mit ungenutztem Farbraum bearbeiten lässt.

Aufruf: python pruefe.py <pdfcraft-cli>
Ausgabe: "ja" (geht), "nein" (die Korrektur fehlt). Alles andere ist ein Fehler.
"""

import json
import pathlib
import subprocess
import sys

HIER = pathlib.Path(__file__).resolve().parent


def main() -> int:
    lauf = subprocess.run(
        [sys.argv[1], "run", "--script", str(HIER / "schritte.json"), "--root", str(HIER), "--report"],
        capture_output=True,
        encoding="utf-8",
        timeout=300,
    )
    try:
        schritte = {s["tool"]: s for s in json.loads(lauf.stdout)["steps"]}
    except (ValueError, KeyError):
        print(f"pdfcraft-cli gab keinen lesbaren Bericht (Code {lauf.returncode}): {lauf.stderr}", file=sys.stderr)
        return 1
    if schritte["doc_open"]["status"] != "ok":
        print(f"Die Prüfdatei ließ sich nicht öffnen: {lauf.stderr}", file=sys.stderr)
        return 1
    zeilen = schritte["text_lines"].get("result") or [{}]
    texte = [z["text"].strip() for z in zeilen[0].get("lines", [])]
    if texte != ["Beispielweg 2"]:
        print("nein")
        print(lauf.stderr, file=sys.stderr)
        return 0
    if "Prepared 1 grouped text" in json.dumps(schritte["doc_info"]):
        print("Hinweis: Die falsche Meldung über eine beschädigte Datei kommt noch.", file=sys.stderr)
    print("ja")
    return 0


if __name__ == "__main__":
    sys.exit(main())
