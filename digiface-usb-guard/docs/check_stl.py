#!/usr/bin/env python3
"""Report connected components and bounding boxes of an STL, and refuse
zero-area triangles.

OpenSCAD's "Volumes: N" counts enclosed voids as well as separate solids, so it
cannot tell "the part is one piece with a sealed cavity" from "a latch head is
floating in space". This can: it welds vertices and walks the face graph.

Zero-area triangles are what two faces 0.0001 mm apart leave behind once the
STL is written in floats. Slicers shrug them off; CGAL does not, so the
previews (which cut the STLs with CGAL) die on an assertion, and they are a
sign of near-coincident geometry worth removing at source. v0.2's first build
had four, on the ring's rear face.

    python3 docs/check_stl.py build/x_dante/shell_base.stl

Handles both ASCII and binary STL. OpenSCAD 2021.01 writes ASCII.
"""
import struct
import sys
from collections import defaultdict


def read_stl(path):
    with open(path, "rb") as fh:
        head = fh.read(5)
        fh.seek(0)
        if head == b"solid":
            return read_ascii(fh)
        return read_binary(fh)


def read_ascii(fh):
    tris, cur = [], []
    for line in fh:
        parts = line.split()
        if parts and parts[0] == b"vertex":
            cur.append(tuple(float(v) for v in parts[1:4]))
            if len(cur) == 3:
                tris.append(tuple(cur))
                cur = []
    return tris


def read_binary(fh):
    fh.seek(80)
    (n,) = struct.unpack("<I", fh.read(4))
    tris = []
    for _ in range(n):
        d = struct.unpack("<12fH", fh.read(50))
        tris.append((d[3:6], d[6:9], d[9:12]))
    return tris


def components(tris, tol=1e-4):
    """Union-find over faces sharing a welded vertex."""
    key = lambda v: tuple(round(c / tol) for c in v)
    parent = list(range(len(tris)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[rb] = ra

    at_vertex = defaultdict(list)
    for i, t in enumerate(tris):
        for v in t:
            at_vertex[key(v)].append(i)
    for faces in at_vertex.values():
        for f in faces[1:]:
            union(faces[0], f)

    groups = defaultdict(list)
    for i in range(len(tris)):
        groups[find(i)].append(i)
    return list(groups.values())


def bbox(tris, idx):
    lo = [float("inf")] * 3
    hi = [float("-inf")] * 3
    for i in idx:
        for v in tris[i]:
            for k in range(3):
                lo[k] = min(lo[k], v[k])
                hi[k] = max(hi[k], v[k])
    return lo, hi


def zero_area(tris, eps=1e-9):
    """Triangles whose cross product is (numerically) zero: collinear or
    repeated corners."""
    n = 0
    for a, b, c in tris:
        u = [b[k] - a[k] for k in range(3)]
        w = [c[k] - a[k] for k in range(3)]
        x = (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])
        if (x[0] * x[0] + x[1] * x[1] + x[2] * x[2]) ** 0.5 < eps:
            n += 1
    return n


def main(argv):
    """argv entries are PATH or PATH=EXPECTED_COMPONENTS (default 1)."""
    bad = 0
    for arg in argv:
        path, _, want = arg.partition("=")
        want = int(want) if want else 1
        tris = read_stl(path)
        comps = sorted(components(tris), key=len, reverse=True)
        degen = zero_area(tris)
        ok = len(comps) == want and degen == 0
        print(f"{'ok ' if ok else 'BAD'} {path}: {len(tris)} facets, "
              f"{len(comps)} component(s), expected {want}"
              + (f", {degen} ZERO-AREA triangle(s)" if degen else ""))
        for n, idx in enumerate(comps):
            lo, hi = bbox(tris, idx)
            size = [hi[k] - lo[k] for k in range(3)]
            tag = "  <-- UNEXPECTED" if n >= want else ""
            print(f"      [{n}] {len(idx):6d} facets  "
                  f"size {size[0]:7.2f} x {size[1]:7.2f} x {size[2]:7.2f}  "
                  f"z {lo[2]:7.2f}..{hi[2]:7.2f}{tag}")
        if not ok:
            bad = 1
    return bad


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sys.exit(main(sys.argv[1:]))

# Expected component counts: every part in this design is ONE body, except
# the logo on its own (stoat + two bowtie halves).
#   guard 1   gauge 1   guard_body 1   logo 3
# A saddle cut clean off the ring by a slip in the band would still be manifold.
