# Eigene PdfCraft-Version

Dieser Zweig baut [PdfCraft](https://github.com/storytold/pdfcraft) für Windows mit ein paar eigenen Korrekturen. Er ist inoffiziell und gehört nicht zum PdfCraft-Team.

## Herunterladen

Fertige Dateien liegen unter [Releases](../../releases/latest). Dort steht auch, wie man sie über das installierte PdfCraft kopiert.

## Wenn ein neues PdfCraft erscheint

Jede Nacht wird geprüft, ob es eine neue offizielle Version gibt.

- **Fehlt die Korrektur dort noch**, entsteht hier automatisch eine neue eigene Version.
- **Ist die Korrektur schon enthalten**, erscheint hier nur ein Hinweis, das Original zu nehmen.

Von Hand geht es unter [Actions](../../actions/workflows/eigene-version.yml) mit **Run workflow**.

GitHub schaltet die nächtliche Prüfung ab, wenn sich hier 60 Tage nichts ändert. Unter Actions lässt sie sich wieder einschalten.

## Was geändert ist

| Datei in `patches/` | Wirkung |
|---|---|
| `10-gruppierter-text.patch` | Gruppierter Text lässt sich bearbeiten, auch wenn die Gruppe einen ungenutzten Farbraum mitbringt ([PR 10844](https://github.com/storytold/pdfcraft/pull/10844)) |
| `30-falsche-reparaturmeldung.patch` | Beim Bearbeiten kommt nicht mehr fälschlich „Diese Datei war beschädigt“ (aus [PR 10263](https://github.com/storytold/pdfcraft/pull/10263)) |
| `craft-libs-….patch` | Scharfe Seiten in 0.23.2 ([Issue 8820](https://github.com/storytold/pdfcraft/issues/8820)); gilt nur für diesen Stand |

Außerdem sucht die eigene Version hier nach Updates statt beim Original.

PdfCraft steht unter der MIT- und der Apache-2.0-Lizenz.
