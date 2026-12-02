#!/usr/bin/env bash
# Make nvim (in kitty, nvim-kitty.desktop) the default app for every text-based MIME type:
# text/* plus everything that is a sub-class of text/plain (scripts, json, xml, source code, ...).
# Aliases get an entry too. HTML stays with the browser. Re-run after installing packages that add MIME types.
set -euo pipefail

mapfile -t types < <(python3 - <<'PY'
import glob, xml.etree.ElementTree as ET
ns = "{http://www.freedesktop.org/standards/shared-mime-info}"
parents, aliases = {}, {}
for f in glob.glob("/usr/share/mime/packages/*.xml"):
    for mt in ET.parse(f).getroot().iter(ns + "mime-type"):
        t = mt.get("type")
        parents.setdefault(t, set()).update(s.get("type") for s in mt.iter(ns + "sub-class-of"))
        aliases.setdefault(t, set()).update(a.get("type") for a in mt.iter(ns + "alias"))
def is_text(t, seen=()):
    if t.startswith("text/") or t == "text/plain":
        return True
    return any(p not in seen and is_text(p, seen + (t,)) for p in parents.get(t, ()))
skip = {"text/html", "application/xhtml+xml"}
for t in sorted(parents):
    if is_text(t) and t not in skip:
        print(t)
        for a in sorted(aliases.get(t, ())):  # apps and xdg-mime may ask by alias (application/x-shellscript)
            print(a)
PY
)

xdg-mime default nvim-kitty.desktop "${types[@]}"
command -v kbuildsycoca6 > /dev/null && kbuildsycoca6 > /dev/null 2>&1 || true # Dolphin's service cache
echo "nvim is now the default for ${#types[@]} MIME types"
