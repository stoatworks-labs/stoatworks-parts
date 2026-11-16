# Reference: what RME publish about the Digiface Dante, and what was inferred

## Published

From the **Digiface Dante User's Guide** (`dface_dante_e.pdf`, rme-audio.de
downloads), read out of the PDF's text layer with `pdftotext`:

| fact | where |
|---|---|
| Dimensions (WxHxD): **170 x 26 x 84 mm**, 500 g | ch. 24 Technical Specifications, p66 |
| Rear: "the USB 3 port, a status LED, a power supply connector, and a hook to remove strain from the connectors" | ch. 5.1, p7 |
| USB 3.0: "Standard USB socket" | ch. 5.1, p7 |
| Supplied: USB 3.0 cable 1.8 m; "Switched power supply, lockable connector, DC 12 V 24 W" | ch. 2, p6 |

That is all. There is **no drawing of the rear panel** anywhere in the
guide, on the product page, or in the dealer listings checked (Thomann-style
spec tables, B&H, Sound On Sound's review). Dealers repeat the same
170 x 84 x 26 triplet in varying axis orders.

The 26 mm height is the chassis without its feet: the render's panel, scaled
by the 170 mm width, comes out 25.66 mm tall with the feet below it.

### The strain-relief hook

The guide says the rear has one. **Neither RME render shows it** (the rear
view and the isometric both show a flat panel with three screws, the LED, the
USB socket and the DC socket). Either it was added after the renders were
made or it is somewhere the renders do not show. The model does not include
it and the probe cannot see it. If your unit has one, it may sit where the
plate goes.

## Derived from RME's render

Source image: **`Digiface-Dante-C.png`**, 1000 x 351, RME's front/rear render
on https://rme-audio.de/digiface-dante.html (served from
`www.rme-usa.com/files/uploads/RME-Products/External/`). Not in this
repository: it is RME's copyright.

[`measure_rear.py`](measure_rear.py) finds the panel edges, takes the scale
from the published width (762 px = 170 mm, 4.482 px/mm), finds the screws,
sockets and LED as colour blobs, and prints the `params.scad` block. Results:

| feature | from the left edge | below the top edge | size |
|---|---|---|---|
| left screw | 7.12 | 21.13 | head 5.7 |
| centre screw | 84.89 | 21.13 | head 5.7 |
| right screw | 162.61 (7.39 from the right edge) | 21.13 | head 5.7 |
| status LED | 20.13 | 13.96 | 3.6 incl. halo |
| USB 3 socket frame centre | 32.58 | 12.27 | frame 12.9 x 13.4 |
| DC socket bore centre | 50.57 | 12.12 | square frame 10.0 x 12.0 |

Screw pitch left to centre 77.78, centre to right 77.72: the three are
evenly spaced to 0.06 mm, which is a fair sign the render is orthographic
and undistorted. The 5.7 mm heads are M3 pans (M2.5 pan heads are 4.5-5.0),
which is why the slots are cut for M3.

### Cross-checks

- **A second RME render**, the 800 x 800 rear view on the same page, read by
  eye: every feature within 0.6 mm of the table above.
- **A third-party SketchUp model** (`RME+DIgiface+Dante.skp`, SketchUp 2024,
  author "Steeve M."): it is textured with this same render, scaled to the
  same 170 mm width (its material `xScale` is 6.6929 in), so it is **not an
  independent source**. Its geometry is in SketchUp's tagged binary format and
  could not be decoded without SketchUp; a scan of its float64 values did not
  show 170 mm as a repeated extent. Not used.

### Error budget

A render is not a drawing. The blob edges are good to about 1 px = 0.22 mm,
the scale to about 1 % (the height disagrees with the spec by 1.3 %), so a
feature 45 mm from its screw can be out by about 0.5 mm. The plate is
registered on the screws, so what matters is each feature's distance from the
left screw. The gauge tests exactly that.

## Assumed

Everything about the plugs, in `params.scad` section 3. A USB 3.0 Standard-B
plug's metal shell is standardised; its **overmould is not**, and that is
what the collar fits. The placeholders (15 x 17 x 30, boot 8) are a typical
cable, not RME's. Measure yours.

The DC plug's collar is taken as 11 mm. The plate's hole for it is 12. RME's
supply has a "lockable connector"; whether that is a screw collar or a twist
lock was not established.
