#!/bin/bash
# Lets you switch ribbon tabs with the mouse wheel in the ONLYOFFICE Desktop Editors Flatpak (all editors).
# Unofficial; not made or endorsed by ONLYOFFICE. License: AGPL-3.0 (see LICENSE).
#   Install:  sudo bash onlyoffice-ribbon-scroll.sh
#   Remove:   sudo bash onlyoffice-ribbon-scroll.sh remove
set -euo pipefail
APP=org.onlyoffice.desktopeditors
JS=ribbon-wheel.js
TAG="<script src=\"$JS\"></script>"
TAG_RE='<script src="ribbon-wheel\.js"></script>'

ROOT="${ONLYOFFICE_DIR:-$(flatpak info --show-location "$APP")}"
mapfile -t PAGES < <(find "$ROOT" -type f -path '*/web-apps/apps/*editor/main/index.html')
[ "${#PAGES[@]}" -gt 0 ] || { echo "Could not find the editors inside $ROOT. Nothing was changed."; exit 1; }

# Write a new file and swap it in, so Flatpak's stored original is never edited in place.
replace_with() { cp -p "$1" "$1.new"; cat > "$1.new"; mv -f "$1.new" "$1"; }

if [ "${1:-}" = "remove" ]; then
  for page in "${PAGES[@]}"; do
    dir=$(dirname "$page")
    for f in "$dir"/index.html "$dir"/index_loader.html; do
      [ -f "$f" ] || continue
      grep -q "$TAG_RE" "$f" && sed "s#$TAG_RE##g" "$f" | replace_with "$f"
      rm -f "$f.orig"   # backup left by older versions of this script
    done
    rm -f "$dir/$JS"
  done
  echo "Removed. Restart ONLYOFFICE."
  exit 0
fi

write_js() { cat > "$1" <<'JS'
(function () {
  'use strict';
  // Scroll the mouse wheel over the ribbon's tab row to switch tabs, like in Word.
  var STEP = 20, PAUSE = 60, acc = 0, lastEvent = 0, lastStep = 0;

  window.addEventListener('wheel', function (e) {
    if (!e.target.closest || Math.abs(e.deltaX) > Math.abs(e.deltaY)) return;  // sideways: built-in scrolling
    var box = e.target.closest('.tabs');
    var row = box && box.querySelector(':scope > ul');
    if (!row || !row.querySelector(':scope > .ribtab')) return;
    e.preventDefault();
    e.stopPropagation();

    var now = Date.now();
    if (now - lastEvent > 300) acc = 0;
    lastEvent = now;
    if (now - lastStep < PAUSE) { acc = 0; return; }  // ignore touchpad inertia
    acc += e.deltaMode === 0 ? e.deltaY : e.deltaY * STEP;
    if (Math.abs(acc) < STEP) return;

    var tabs = Array.prototype.filter.call(row.children, function (li) {
      return li.classList.contains('ribtab') && !li.classList.contains('x-lone') && li.offsetParent !== null;
    });
    var next = tabs.indexOf(row.querySelector(':scope > .ribtab.active')) + (acc > 0 ? 1 : -1);
    acc = 0;
    if (next < 0 || next >= tabs.length || tabs.indexOf(row.querySelector(':scope > .ribtab.active')) < 0) return;
    lastStep = now;
    tabs[next].click();  // same as clicking the tab, so ONLYOFFICE does the switching
    tabs[next].scrollIntoView({ inline: 'nearest', block: 'nearest' });
  }, { capture: true, passive: false });
})();
JS
}

for page in "${PAGES[@]}"; do
  dir=$(dirname "$page")
  write_js "$dir/$JS"; chmod 644 "$dir/$JS"
  for f in "$dir"/index.html "$dir"/index_loader.html; do
    [ -f "$f" ] || continue
    grep -q '</body>' "$f" || { echo "Unexpected file layout: $f was not changed."; continue; }
    sed "s#$TAG_RE##g" "$f" | sed "s|</body>|$TAG</body>|" | replace_with "$f"
  done
done

for page in "${PAGES[@]}"; do
  grep -q "$TAG_RE" "$page" || { echo "Install failed: $page was not changed."; exit 1; }
done
echo "Installed in ${#PAGES[@]} editors. Close ONLYOFFICE completely, then open it again."
