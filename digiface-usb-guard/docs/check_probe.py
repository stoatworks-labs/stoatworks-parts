#!/usr/bin/env python3
"""Report the VOLUME of each body in a probe STL.

    python3 docs/check_probe.py build/_probe.stl            must be empty
    python3 docs/check_probe.py --hit 15 build/_hit_collar_z.stl  must be solid

Why volume and not facets. PART="probe" intersects every part with a model of
the Digiface Dante, its plugs and its screws, and with each other. Some of
what comes back is real but harmless: the plate's face sits exactly on the
rear panel, the screw heads sit exactly on the pads, the tie's strap lies
exactly on the band and on the overmould's top. Those intersections are
COINCIDENT FACES - closed shells of zero thickness. They carry facets and occupy no space, so counting facets
or bytes says "interference" when nothing is interfering. A coincident face
integrates to zero; a part inside the chassis or the plug does not.

--hit asks the opposite question. PART="hit_*" intersects a part with a plug
(or the tie) moved where it must NOT be able to go - pushed sideways or up past
the bore clearance, down onto the saddle floor, the tie pushed down into the
overmould. Those must come back with real volume, or the collar and tie are not
doing their job, however clean the empty probe looks. The floor and tie
overlaps are a few tenths of a millimetre deep by design, so build.sh gives
each hit its own floor.

Adapted from sq5-laptop-shelf, which introduced the volume probe.
"""
import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from check_stl import bbox, components, read_stl


def volume(tris, idx):
    """Signed volume by the divergence theorem, summed over the faces."""
    total = 0.0
    for i in idx:
        a, b, c = tris[i]
        total += (
            a[0] * (b[1] * c[2] - b[2] * c[1])
            - a[1] * (b[0] * c[2] - b[2] * c[0])
            + a[2] * (b[0] * c[1] - b[1] * c[0])
        ) / 6.0
    return abs(total)


def load(path):
    try:
        return read_stl(path)
    except FileNotFoundError:
        return []


def must_be_empty(path, limit):
    tris = load(path)
    if not tris:
        print(f"ok  {path}: empty - no interference at all")
        return 0
    bad = 0
    for n, idx in enumerate(sorted(components(tris), key=len, reverse=True)):
        v = volume(tris, idx)
        lo, hi = bbox(tris, idx)
        thin = min(hi[k] - lo[k] for k in range(3)) < 1e-6
        ok = v <= limit
        bad = bad or not ok
        print(
            f"{'ok ' if ok else 'BAD'} [{n}] volume {v:10.4f} mm3  "
            f"{'(coincident face)' if thin else '(SOLID OVERLAP)' if not ok else '(touching)':17s}  "
            f"x {lo[0]:7.2f}..{hi[0]:7.2f}  y {lo[1]:7.2f}..{hi[1]:7.2f}  "
            f"z {lo[2]:7.2f}..{hi[2]:7.2f}"
        )
    if bad:
        print(f"BAD {path}: a part is inside the hardware or inside another part")
    return 1 if bad else 0


def must_hit(path, least):
    tris = load(path)
    v = sum(volume(tris, idx) for idx in components(tris)) if tris else 0.0
    ok = v >= least
    print(f"{'ok ' if ok else 'BAD'} {path}: overlap {v:.1f} mm3, need >= {least:g}")
    return 0 if ok else 1


def main(argv):
    if argv and argv[0] == "--hit":
        least = float(argv[1])
        return max(must_hit(p, least) for p in argv[2:])
    limit = 0.5
    paths = []
    for a in argv:
        try:
            limit = float(a)
        except ValueError:
            paths.append(a)
    return max(must_be_empty(p, limit) for p in paths)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sys.exit(main(sys.argv[1:]))
