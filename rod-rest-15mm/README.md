# Rod Rest 15

A Stoatworks bench stand for 15 mm LWS camera rod rigs, with a snap-in
retaining clip over each rod. Original design: the only outside inputs are the
standard rod size and spacing (15 mm rods on 60 mm centres).

![On a pair of rods](preview_rig.png)

![The stand](preview_stand.png)

| | |
|---|---|
| Rod centres | 60 mm apart, 60 mm above the floor |
| Footprint | 220 mm wide, 18 mm deep (along the rods), 72.5 mm tall |
| Seat bore | 15.4 mm (0.2 mm radial clearance) |
| Clip | rigid inner post, outer hook overlaps the rod by 2.0 mm |
| Branding | mark under each rod; mark + STOATWORKS / LABS under the arch |
| Weight | about 53 g in PETG (69.4 cm³ solid) |

Status: v0.1, printed and test-fitted on a real 15 mm rod rig: the rods click in
and seat as designed, the click feels firm, and the rig doesn't rock on a pair. The
click and pull-off forces below are still estimates, not measurements.
Page: <https://stoatworks-labs.com/parts/rod-rest-15mm/>

## How the clip works

![clip](preview_clip.png)

Each rod sits in a cup that carries the rig's weight. On the inner side, the
side facing the other rod, a rigid post rises straight up past the top of the
rod. On the outer side a slender finger rises from the deck, its hook
overlapping the rod by 2 mm. Push the rig down and each rod slides down its
post and pushes the outer finger aside on its 30° chamfer; the finger then
clicks back over the rod. Blue shows a rod coming in, red shows it seated. The
post stops the rod moving inwards and the hook stops it lifting. To take the
rig off, pull up firmly, or ease the outer lips outward with your thumbs.

The inner side has no hook on purpose. The rig holds both rods 60 mm apart, so
a rod can't step sideways round a rigid hook: both rods would have to move
outwards at once. The build checks this by lowering both rods straight in
together. Nothing touches the inner posts, and each outer hook moves 2.0 mm.

The part prints lying flat, so the fingers bend in the plane of the layers,
which is their strongest direction. Beam-theory estimates for PETG (not
measurements):

| | |
|---|---|
| Finger force at full deflection | 13–20 N |
| Strain at the finger root | up to 1.5 % (about 26 MPa), well inside PETG's elastic range |
| To click one stand on | about 3–4 kgf |
| To pull one stand off | about 4–5.5 kgf |

## Branding

![underside](preview_under.png)

- **On each clip:** the solid Stoatworks mark, 14.9 × 11.5 mm, under each rod
  on the face that is on top when printing.
- **Under the arch:** the website lockup (mark, then STOATWORKS over LABS),
  64.2 × 13.9 mm with 3.9 mm capitals. It sits on the flat middle of the
  underside and reads the right way up when you tip the stand back to look at
  it.

Both are raised 0.5 mm, with their feet sunk 0.3 mm so the part stays one
body. The artwork is traced at print size by
`~/Projects/3d-print/stoatworks-remixes/logo.py`, from the website's
`mark-navy.png`, in Montserrat ExtraBold.

## Files

| File | What it is |
|---|---|
| `rod_rest_15mm_v0.1.stl` | One colour. Print this. |
| `rod_rest_15mm_v0.1-body.stl` + `-logo.stl` | The same part as two bodies, for the logos in a second filament |
| `rod_rest_15mm.scad` | The model (OpenSCAD 2021+) |
| `stoatworks_logo.scad` | Generated artwork. Don't edit; re-run `make_logo.py` |
| `make_logo.py` | Writes `stoatworks_logo.scad` at the sizes it sets |
| `preview.scad`, `previews.sh` | The pictures, rendered from the STLs |

For two colours in Bambu Studio, import the body and logo STLs together. When
it offers to load them as one object with several parts, say yes, then give
the logo part its own filament. The clip marks only add a few filament swaps
at the very top of the print. The underside lockup is raised off a vertical
wall, though, so every layer from 2 to 16 mm swaps filament (about 70–90
swaps). Single colour is the quick option. On a single-colour print the logos
still show as a crisp 0.5 mm relief.

## Printing (PETG)

- Print as exported: it is already lying flat. No supports, no brim.
- 3 walls (the 2.4 mm fingers come out as solid perimeters), 15–25 % infill,
  0.2 mm layers.
- Print two: one near the front of the rods and one near the back.
- To test the fit cheaply first, set `depth = 6` and `branding = false` and
  print a thin slice. It checks the bore and the hook in about a third of the
  time. The click will feel about a third as firm.

## Tuning (top of `rod_rest_15mm.scad`)

| Parameter | Default | Effect |
|---|---|---|
| `clip_grip` | 2.0 | hook overlap: 1.5 gives a lighter click, 2.5 holds harder (check the strain) |
| `finger_t` | 2.4 | finger thickness: 2.0 is softer, 2.8 is firmer (stiffness goes with the cube) |
| `clearance` | 0.2 | radial gap in the seat: raise it if rods bind, lower it if they rattle |
| `rod_spacing` | 60 | rod centre to centre |
| `rod_height` | 60 | floor to rod centre |
| `depth` | 18 | thickness along the rods (keep ≥ 17 for the underside lockup) |
| `branding` | true | false for a plain part |
| `foot_x`, `foot_len` | 97, 26 | stance width |

Re-export after editing:

```bash
openscad -o rod_rest_15mm_v0.1.stl rod_rest_15mm.scad
```

```bash
openscad -D 'part="body"' -o rod_rest_15mm_v0.1-body.stl rod_rest_15mm.scad
```

```bash
openscad -D 'part="logo"' -o rod_rest_15mm_v0.1-logo.stl rod_rest_15mm.scad
```

To change the logo sizes, edit `CLIP_MARK_W` / `LOCKUP_MARK_H` in
`make_logo.py` and run it with Python that has numpy, pillow, scipy and
shapely, plus potrace on the PATH. Keep the lockup within the 64 mm flat of
the underside.
