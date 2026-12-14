#!/usr/bin/env python3
"""Write stoatworks_logo.scad for rod_rest_15mm.scad.

Two OpenSCAD 2D modules, traced at their print size by
~/Projects/3d-print/stoatworks-remixes/logo.py (the mark from
stoatworks-website/brand/mark-navy.png, potrace):

  sw_clip_mark()  the solid mark, one under each rod on the front face
  sw_lockup()     the website lockup: mark, then STOATWORKS over LABS,
                  laid out as stoatworks-website/scripts/brand_lib.lockup()
                  (text at 0.40 of the mark height, leading 1.06, gap 34/150)

Generate at the final size rather than scaling in OpenSCAD: the minimum stroke
and gap are baked in for that size.

Needs numpy, pillow, scipy and shapely (a throwaway venv is fine) and potrace.
    python make_logo.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path.home() / "Projects/3d-print/stoatworks-remixes"))
import logo  # noqa: E402
from PIL import ImageFont  # noqa: E402
from shapely import affinity  # noqa: E402
from shapely.ops import unary_union  # noqa: E402

# logo.py expects the Montserrat variable font, which is no longer installed.
# The static ExtraBold cut is the same weight (800) the brand uses.
STATIC_FONT = Path.home() / "dev/stoatworks-lockscreens/src/Montserrat-ExtraBold.ttf"
logo.FONT = STATIC_FONT
ImageFont.FreeTypeFont.set_variation_by_axes = lambda self, axes: None

CLIP_MARK_W = 15.0     # mm, mark on the front face under each rod
LOCKUP_MARK_H = 14.0   # mm, mark height in the underside lockup
OUT = Path(__file__).resolve().parent / "stoatworks_logo.scad"


def lockup(mark_h: float):
    """Mark + STOATWORKS / LABS, centred on the origin."""
    mark_w = mark_h * logo.mark_aspect()
    # mark_solid centres the source canvas on the origin; put it at [0,w] x [0,h]
    mark = affinity.translate(logo.mark_solid(mark_w), mark_w / 2, mark_h / 2)

    size = 0.40 * mark_h                      # em, as brand_lib
    leading = 1.06 * size
    gap = mark_h * 34 / 150
    f = ImageFont.truetype(str(STATIC_FONT), 1000)
    cap = -f.getbbox("H", anchor="ls")[1] / 1000 * size
    ascent = f.getmetrics()[0] / 1000 * size
    top1 = (mark_h - 2 * leading) / 2 - 0.16 * size   # PIL y of line 1, from the top
    base1 = mark_h - (top1 + ascent)                 # y-up baseline
    pen = mark_w + gap

    parts = [mark]
    for text, base in (("STOATWORKS", base1), ("LABS", base1 - leading)):
        g = logo.wordmark(text, cap)
        lsb = f.getbbox(text, anchor="ls")[0] / 1000 * size
        g = affinity.translate(g, pen + lsb - g.bounds[0], base)
        parts.append(g)
    g = unary_union(parts)
    minx, miny, maxx, maxy = g.bounds
    return logo._mp(affinity.translate(g, -(minx + maxx) / 2, -(miny + maxy) / 2)), cap


def main():
    clip = logo.mark_solid(CLIP_MARK_W)
    full, cap = lockup(LOCKUP_MARK_H)
    for name, g in (("clip mark", clip), ("lockup", full)):
        b = g.bounds
        print(f"{name}: {b[2]-b[0]:.2f} x {b[3]-b[1]:.2f} mm, {len(g.geoms)} islands, "
              f"{100*logo.thinner_than(g, 0.4):.2f}% of area thinner than 0.4 mm")
    print(f"lockup cap height {cap:.2f} mm")
    OUT.write_text(
        logo.to_scad(clip, "sw_clip_mark", "Stoatworks mark (solid), ")
        + logo.to_scad(full, "sw_lockup", f"mark + STOATWORKS / LABS, caps {cap:.2f} mm, "))
    print("wrote", OUT)


if __name__ == "__main__":
    main()
