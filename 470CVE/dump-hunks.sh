#!/bin/bash
set -euo pipefail
cd ~/NVIDIA-CVE/470CVE/CVE-Diffs || exit 1
OUT=~/NVIDIA-CVE/470CVE/hunks
mkdir -p "$OUT"

# Minden diffhez egy olvasható, teljes dump
for f in *.diff; do
    base="${f%.diff}"
    # Teljes diff másolása olvasható néven
    cp "$f" "$OUT/$base.full.txt"

    # Csak a fájlváltozás-lista (path-ok)
    grep '^diff ' "$f" > "$OUT/$base.files.txt" 2>/dev/null || true

    # Csak a security-gyanús sorok (kontextussal), de NEM szűrünk fájlnévre
    grep -nE '^\+[^+].*(overflow|truncat|copy_from_user|copy_to_user|capable|permission|validat|OOB|out.of.bound|S32_MAX|S64_MAX|INT_MAX|wrap|round_up|round_down|<= *0|>= *[A-Z_]+_MAX|NULL)' "$f" \
        > "$OUT/$base.suspicious.txt" 2>/dev/null || true
done

echo "=== Kész ==="
ls -la "$OUT"
echo ""
echo "=== Fájlváltozás-listák ==="
for f in "$OUT"/*.files.txt; do
    echo ""
    echo "─── $(basename "$f") ───"
    cat "$f"
done
