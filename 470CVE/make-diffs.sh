#!/bin/bash
set -euo pipefail

BASE="$HOME/NVIDIA-CVE/470CVE"
OUT="$BASE/CVE-Diffs"
mkdir -p "$OUT"

# Párok: "régi_verzió új_verzió kimeneti_fájl"
PAIRS=(
  "470.42.01   470.57.02   cve-2021-1093-1095-r470.diff"
  "470.94      470.103.01  cve-2022-21813-21814-r470.diff"
  "470.103.01  470.129.06  cve-2022-28181-28192-r470.diff"
  "470.129.06  470.141.03  cve-2022-31607-31615-r470.diff"
  "470.141.03  470.161.03  cve-2022-34670-42264-r470.diff"
  "470.161.03  470.182.03  cve-2023-0180-0199-r470.diff"
  "470.182.03  470.199.02  cve-2023-25515-25516-r470.diff"
  "470.199.02  470.223.02  cve-2023-31022-r470.diff"
  "470.223.02  470.239.06  cve-2024-0074-42265-r470.diff"
  "470.239.06  470.256.02  cve-2024-0090-0092-r470.diff"
)

for entry in "${PAIRS[@]}"; do
    read -r old new out <<< "$entry"
    olddir="$BASE/NVIDIA-Linux-x86_64-${old}-no-compat32/kernel"
    newdir="$BASE/NVIDIA-Linux-x86_64-${new}-no-compat32/kernel"

    if [[ ! -d "$olddir" ]]; then
        echo "HIBA: hiányzik: $olddir"
        continue
    fi
    if [[ ! -d "$newdir" ]]; then
        echo "HIBA: hiányzik: $newdir"
        continue
    fi

    echo "=== $old → $new  →  $out"
    diff -ruN "$olddir" "$newdir" > "$OUT/$out" 2>/dev/null || true
    lines=$(wc -l < "$OUT/$out")
    size=$(du -h "$OUT/$out" | cut -f1)
    echo "    kész: $lines sor, $size"
done

echo ""
echo "=== Összefoglaló: CVE-Diffs tartalma ==="
ls -lh "$OUT"

echo ""
echo "=== Fájlváltozások diffenként (bináris blob nélkül) ==="
for f in "$OUT"/*.diff; do
    echo ""
    echo "--- $(basename "$f") ---"
    grep '^diff ' "$f" 2>/dev/null \
      | grep -v 'nv-kernel.o_binary\|nv-modeset-kernel.o_binary' \
      | sed 's|.*/kernel/||'
done
