# Mic Cable Reel

A small two-piece reel for the cable of a radio mic's lavalier or headset. You wind
the cable onto it and lock the end in a slit at the rim, so it goes into the case
without a tangle and comes out without one. Original design.

![Wound and locked off](preview_wound.png)

| | |
|---|---|
| Size | 56 mm across, 16 mm tall, with a 14 mm hole through the middle for a finger, lanyard or carabiner |
| Core | 28 mm, with 10 mm of winding width between the flanges |
| Holds | about 2.1 m of 2.2 mm cable (`cable_d`; the model prints an estimate) |
| Slits | each flange has 2 long ones that reach the core, to anchor the start, and 8 short ones at the rim, to lock the end |
| Pieces | two, which snap together: the front flange (with the mark) and the core |
| Branding | the Stoatworks mark, recessed 0.6 mm into the front face |
| Weight | about 17 g in PETG for the pair (measured by the slicer) |

Status: v0.1, modelled, sliced and checked in software, **not yet printed**. The
slits are drawn for a 2.2 mm cable, which is a typical lav or headset lead but
not a measurement of yours. Measure yours and set `cable_d` before you print.

## How it works

![The two pieces](preview_parts.png)

1. Push the cable, just behind the capsule, into one of the **long slits**. It
   seats in the round keyhole beside the core, so the start can't pull out while
   you wind.
2. Wind the cable round the core.
3. Press the last bit of cable into whichever **short slit** at the rim is
   nearest. The connector end can hang loose or go into a second short slit.

Each slit has a V lead-in at the mouth, then a neck at 78 % of the cable's width,
which grips it, and a round seat at 105 %, where the cable rests once it's
through the neck. All three scale from `cable_d`. The two flanges' slits are offset
from each other, so there's always a short slit close to wherever the winding ends.

## The snap

![Cut through the middle](preview_section.png)

A one-piece reel can't print without support under its top flange, so it comes
in two pieces. The front piece carries a split spigot: four fingers, each with a
0.45 mm lip that has a lead-in chamfer on the way in and a 45° catch behind it.
The core piece has a socket with an undercut at its foot. Push the front piece
home and the lip clicks into the undercut. Once it's in, the front flange sits
on the top of the core, and the spigot's tip stops 0.3 mm short of the core
piece's flange.

The fingers bend about 2 % at their roots as the lip goes in. That's fine for
PETG; PLA may crack. Taking it apart again isn't designed for.

## Branding

![The front face](preview_face.png)

The solid Stoatworks mark, 11.9 × 9.2 mm, is recessed 0.6 mm (three layers)
into the front face. That face prints on the bed, where a raised mark can't
print, so it's sunk instead. It's mirrored in the model, so it reads correctly
from outside, upright between the two long slits. The artwork is traced at
print size by `~/Projects/3d-print/stoatworks-remixes/logo.py scad solid 12`.

For two colours, print `-body` and `-logo` together as one object with two parts.
The logo part is just the first three layers, so that's three layers of swaps.

## Files

| File | What it is |
|---|---|
| `mic_cable_reel_v0.1.stl` | The front flange and snap spigot, with the mark. Print this… |
| `mic_cable_reel_v0.1-core.stl` | …and this: the back flange and core |
| `mic_cable_reel_v0.1-body.stl` + `-logo.stl` | The front piece as two bodies, for the mark in a second filament |
| `mic_cable_reel.scad` | The model (OpenSCAD 2021+) |
| `stoatworks_mark.scad` | Generated artwork. Don't edit it. |
| `export.sh` | Writes the four STLs from the model |
| `preview.scad`, `previews.sh` | The pictures, rendered from the STLs |

## Printing (PETG)

- Both pieces print outer face down, as exported. No supports.
- 0.2 mm layers, 3 walls, 25 % infill. Turn off the slicer's XY hole and
  contour compensation: the slit and snap clearances are drawn into the model.
- On a Bambu H2C with PETG Matte, one pair takes about 37 minutes and 17 g.

## Tuning (top of `mic_cable_reel.scad`)

| Parameter | Default | Effect |
|---|---|---|
| `cable_d` | 2.2 | your cable's diameter. Measure it: every slit scales from it |
| `grip` | 0.78 | slit neck as a fraction of `cable_d`: 0.7 holds harder, 0.85 is easier to press in |
| `flange_od` | 56 | reel diameter: about 62 for 1.5 m of 3 mm cable |
| `channel_w` | 10 | winding width between the flanges |
| `fit_clr`, `lip` | 0.20, 0.45 | snap clearance and lip: loosen or tighten the click |
| `logo` | true | false for a plain face |

Then run `./export.sh`.
