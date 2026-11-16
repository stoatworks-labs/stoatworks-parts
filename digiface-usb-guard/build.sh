#!/usr/bin/env bash
# Render every printable part, then check the shapes.
#
#   ./build.sh              everything
#   ./build.sh gauge        one part
#
# OpenSCAD exits 0 on an empty result, so every output is size-checked, and
# manifold is not enough either - see docs/check_stl.py.
set -euo pipefail

cd "$(dirname "$0")"
SRC=src/case.scad
OUT=build

PARTS=()
if [ $# -ge 1 ]; then PARTS=("$@"); fi

mkdir -p "$OUT"
fail=0

chk=$(openscad --hardwarnings -D 'PART="checks"' \
               -o "$OUT/_checks.stl" "$SRC" 2>&1 || true)
# `set -o pipefail` plus `set -e`: a grep that matches nothing returns 1 and
# kills the script, which looks exactly like a silent build failure. Every
# grep in this file is guarded.
echo "$chk" | { grep -E '^ECHO' || true; } | sed 's/^ECHO: /    /;s/"//g'

if [ ${#PARTS[@]} -eq 0 ]; then
    read -r -a PARTS <<< "$(echo "$chk" \
        | { grep -E '^ECHO: "PARTS' || true; } \
        | sed 's/.*PARTS *//;s/"//g')"
fi

if echo "$chk" | grep -qE '^(ERROR|WARNING)'; then
    echo "$chk" | { grep -E '^(ERROR|WARNING)' || true; } | head -5 | sed 's/^/    !! /'
    rm -f "$OUT/_checks.stl"
    echo "CHECKS FAILED - nothing rendered"; exit 1
fi

echo
made=()
for p in "${PARTS[@]}"; do
    printf '    %-10s ' "$p"
    if out=$(openscad --hardwarnings -D "PART=\"$p\"" \
                      -o "$OUT/$p.stl" "$SRC" 2>&1); then
        sz=$(wc -c < "$OUT/$p.stl" | tr -d ' ')
        if [ "$sz" -lt 1000 ]; then echo "EMPTY (${sz}B)"; fail=1
        else echo "ok ($((sz/1024)) KiB)"; made+=("$p"); fi
    else
        echo "FAILED"
        echo "$out" | { grep -iE 'error|warning' || true; } | head -6 | sed 's/^/        /'
        fail=1
    fi
done

# The geometry checks. "checks" tests numbers somebody thought to test; these
# test the shapes. The probe must come back empty (parts miss the chassis, the
# plugs, the screws and each other); the hits must come back solid (the collar
# really surrounds the plug, the saddle floor is right under it, and the tie
# really lies on it). Each hit has its own floor: the floor and tie overlaps
# are thin by design, a few tenths of a millimetre deep.
echo
printf '    %-10s ' "probe"
if openscad -D 'PART="probe"' -o "$OUT/_probe.stl" "$SRC" >/dev/null 2>&1; then
    echo "rendered"
else
    echo "FAILED"; fail=1
fi
python3 docs/check_probe.py "$OUT/_probe.stl" | sed 's/^/    /' || fail=1
rm -f "$OUT/_probe.stl"

for hv in hit_collar_x:50 hit_collar_z:15 hit_floor:10 hit_tie:5; do
    h=${hv%%:*}; v=${hv##*:}
    openscad -D "PART=\"$h\"" -o "$OUT/_$h.stl" "$SRC" >/dev/null 2>&1 || true
    python3 docs/check_probe.py --hit "$v" "$OUT/_$h.stl" | sed 's/^/    /' || fail=1
    rm -f "$OUT/_$h.stl"
done

# Every part here should be exactly one connected body, except the logo: that
# is the mark on its own, the stoat and the two halves of its bowtie. In the
# guard all three must weld to the plate, so the guard is still one.
args=()
for p in "${made[@]}"; do
    n=1
    if [ "$p" = logo ]; then n=3; fi
    args+=("$OUT/$p.stl=$n")
done
if [ ${#args[@]} -gt 0 ]; then
    echo
    python3 docs/check_stl.py "${args[@]}" || fail=1
fi

rm -f "$OUT/_checks.stl"

# A clean full build also refreshes the committed, versioned STLs beside this
# script. They are what the repo ships and what the website's
# scripts/sync_part_models.py copies: <stem>.stl, -body, -logo, and the gauge
# by name. A partial build (./build.sh gauge) leaves them alone.
if [ "$fail" -eq 0 ] && [ $# -eq 0 ]; then
    STEM=digiface_usb_guard_v0.2
    cp "$OUT/guard.stl"      "$STEM.stl"
    cp "$OUT/guard_body.stl" "$STEM-body.stl"
    cp "$OUT/logo.stl"       "$STEM-logo.stl"
    cp "$OUT/gauge.stl"      "$STEM-gauge.stl"
    echo "    wrote $STEM.stl, -body, -logo, -gauge"
fi

[ "$fail" -eq 0 ] && echo "all ok" || { echo "BUILD HAD FAILURES"; exit 1; }
