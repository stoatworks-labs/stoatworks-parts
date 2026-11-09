#!/usr/bin/env python3
"""Measure the Digiface Dante's rear panel off RME's render.

    python3 docs/measure_rear.py Digiface-Dante-C.png

The image is RME's own front/rear render, 1000 x 351, the one on
https://rme-audio.de/digiface-dante.html (served from
https://www.rme-usa.com/files/uploads/RME-Products/External/Digiface-Dante-C.png).
It is RME's copyright and is not in this repository - fetch it yourself.

The rear panel is the upper, silver face. The scale comes from the panel's
measured edges and the published chassis width, 170 mm (User's Guide p66).
Every [DERIVED] number in src/params.scad comes out of this script; it prints
them in the drawing frame the model uses (origin on the left screw axis, z on
the screw line), so you can paste straight across.

Needs numpy, pillow, scipy.
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

PUBLISHED_W = 170.0     # mm, User's Guide p66
PUBLISHED_H = 26.0


def blobs(mask, minpx):
    lab, n = ndimage.label(mask)
    out = []
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        if len(xs) >= minpx:
            out.append(dict(x0=xs.min(), x1=xs.max() + 1, y0=ys.min(), y1=ys.max() + 1,
                            cx=xs.mean(), cy=ys.mean(), n=len(xs)))
    return sorted(out, key=lambda b: b["cx"])


def main(path):
    a = np.asarray(Image.open(path).convert("RGB")).astype(int)
    R, G, B = a[..., 0], a[..., 1], a[..., 2]
    lum = a.mean(axis=2)
    sat = a.max(axis=2) - a.min(axis=2)

    # The rear panel: the silver band in the upper half of the image.
    silver = (lum > 200) & (sat < 25)
    band = slice(60, 210)
    cols = np.where(silver[band].mean(axis=0) > 0.35)[0]
    x0, x1 = cols.min(), cols.max() + 1
    rows = np.where(silver[:, x0 + 20:x1 - 20].mean(axis=1) > 0.5)[0]
    rows = rows[(rows > 60) & (rows < 210)]
    y0, y1 = rows.min(), rows.max() + 1
    ppm = (x1 - x0) / PUBLISHED_W
    print(f"panel {x1 - x0} x {y1 - y0} px  ->  {ppm:.4f} px/mm  "
          f"(height {(y1 - y0) / ppm:.2f} mm vs {PUBLISHED_H} published)")

    inside = np.zeros_like(silver)
    inside[y0:y1, x0:x1] = True

    def edge_mm(px):
        return (px - x0) / ppm

    def top_mm(py):
        return (py - y0) / ppm

    # Screws: the dark rings along the bottom of the panel (largest blob each).
    dark = (lum < 90) & inside
    screws = [b for b in blobs(dark, 100)
              if top_mm(b["cy"]) > 18 and (b["x1"] - b["x0"]) / ppm > 5]
    screws = [max(g, key=lambda b: b["n"]) for g in
              [[s for s in screws if abs(s["cx"] - c["cx"]) < 10] for c in screws]]
    uniq = {round(s["cx"]): s for s in screws}
    screws = sorted(uniq.values(), key=lambda b: b["cx"])
    sx = [edge_mm(s["cx"]) for s in screws]
    sz = np.mean([top_mm(s["cy"]) for s in screws])
    head = np.mean([(s["x1"] - s["x0"]) / ppm for s in screws])
    print(f"screws at {', '.join(f'{v:.2f}' for v in sx)} mm from the left edge, "
          f"{sz:.2f} below the top, heads {head:.2f} across")

    # USB: the dark frame round the blue insert. DC: the dark square right of it.
    # Each shows as an outer frame and an inner blob; the outer one is the
    # widest blob on its side of the 41 mm line between them.
    frames = [b for b in blobs(dark, 400) if 8 < (b["x1"] - b["x0"]) / ppm < 15]
    width = lambda b: b["x1"] - b["x0"]
    usb = max([b for b in frames if edge_mm(b["cx"]) < 41], key=width)
    dc = max([b for b in frames if edge_mm(b["cx"]) > 41], key=width)
    led = max(blobs((G > 150) & (R < 120) & (B < 120) & inside, 15), key=lambda b: b["n"])
    # The DC jack's bore sits high in its square frame: take the round bore's centre.
    bore = [b for b in blobs(dark, 30) if dc["x0"] <= b["cx"] <= dc["x1"]
            and 5 < (b["x1"] - b["x0"]) / ppm < 8]

    def at(cx, cy):
        return edge_mm(cx), top_mm(cy)

    ux, uy = at((usb["x0"] + usb["x1"]) / 2, (usb["y0"] + usb["y1"]) / 2)
    dx, dy = at(bore[0]["cx"], bore[0]["cy"]) if bore else at(dc["cx"], dc["cy"])
    lx, ly = at(led["cx"], led["cy"])

    left = sx[0]
    print()
    print("// paste into src/params.scad - drawing frame: origin on the left screw, z up from the screw line")
    print(f"SCREW_EDGE_X   = {left:.2f};")
    print(f"SCREW_PITCH    = {sx[1] - sx[0]:.2f};   // centre to right: {sx[2] - sx[1]:.2f}")
    print(f"SCREW_TOP_Z    = {sz:.2f};")
    print(f"SCREW_BOTTOM_Z = {(y1 - y0) / ppm - sz:.2f};")
    print(f"SCREW_HEAD_D   = {head:.1f};")
    print(f"USB_X = {ux - left:.2f};  USB_Z = {sz - uy:.2f};   // frame "
          f"{(usb['x1'] - usb['x0']) / ppm:.1f} x {(usb['y1'] - usb['y0']) / ppm:.1f}")
    print(f"DC_X  = {dx - left:.2f};  DC_Z  = {sz - dy:.2f};")
    print(f"LED_X = {lx - left:.2f};  LED_Z = {sz - ly:.2f};")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
