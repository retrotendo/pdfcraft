#!/usr/bin/env bash
# Spielt die Korrekturen in den PdfCraft-Quelltext im aktuellen Ordner ein.
# Aufruf: anwenden.sh <Ordner mit den Patches>
set -euo pipefail
patches=$1

einspielen() { # <Patch> <Ordner>: 0 eingespielt oder schon enthalten, 1 passt nicht
  if git -C "$2" apply --check "$1" 2>/dev/null; then
    git -C "$2" apply "$1"
    echo "eingespielt: ${1##*/}"
  elif git -C "$2" apply --check --reverse "$1" 2>/dev/null; then
    echo "schon enthalten: ${1##*/}"
  else
    return 1
  fi
}

einspielen "$patches/10-gruppierter-text.patch" . || {
  echo "::error::Die Korrektur für gruppierten Text passt nicht mehr zu dieser PdfCraft-Version und muss angepasst werden."
  exit 1
}
einspielen "$patches/30-falsche-reparaturmeldung.patch" . ||
  echo "::warning::Die Korrektur der falschen Reparaturmeldung passt nicht und fehlt in diesem Bau."

# Die Suche nach Updates fragt diesen Fork statt des Originals.
sed -i 's|^    \.\.craft::update::suite::PDFCRAFT$|    repo: "'"$FORK"'",\n&|' crates/ui-egui/src/lib.rs
sed -i 's|github\.com/storytold/pdfcraft/releases"|github.com/'"$FORK"'/releases"|' crates/ui-egui/src/platform/updates.rs
if ! grep -q "repo: \"$FORK\"" crates/ui-egui/src/lib.rs || ! grep -q "$FORK/releases" crates/ui-egui/src/platform/updates.rs; then
  echo "::warning::Die Update-Suche ließ sich nicht umstellen. Dieser Bau meldet Updates des Originals."
fi

# Korrekturen an craft-libs gelten nur für genau den Stand, für den sie geschrieben sind.
rev=$(sed -n 's|.*storytold/craft-libs".*rev = "\([0-9a-f]\{40\}\)".*|\1|p' Cargo.toml | head -1)
libs="$patches/craft-libs-$rev.patch"
if [ -n "$rev" ] && [ -f "$libs" ]; then
  cargo fetch --locked
  ordner=$(ls -d "${CARGO_HOME:-$HOME/.cargo}"/git/checkouts/craft-libs-*/"${rev:0:7}")
  einspielen "$libs" "$ordner" || { echo "::error::${libs##*/} passt nicht."; exit 1; }
fi
