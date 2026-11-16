# Digiface Dante USB guard

A guard for the USB 3 socket on the rear panel of an **RME Digiface Dante**. The
Digiface is powered over that one USB-B socket, so a lead that gets snagged or
stepped on takes the audio and the power with it, or levers the socket on its
solder joints. A short collar round the front of the plug stops it being
levered, and a cable tie round the collar clamps the plug so a pull goes into
the guard, not the socket. It hangs on two of the unit's own rear-panel screws,
and the Stoatworks mark is raised on the plate.

| | |
|---|---|
| Fits | RME Digiface Dante, rear panel |
| Fixing | the unit's left and centre rear-panel screws (loosen, slide on, tighten) |
| Size | 89 × 23.9 mm plate, the collar 13 mm off the panel |
| Also needs | one cable tie, 2.5 to 4.8 mm wide (3.6 mm is what it is drawn with) |
| Mass, solid PETG | about 7.6 g |

![Fitted, on a stand-in Digiface, tie cinched](preview_fitted.png)
![The guard on its own](preview_guard.png)
![Cut down the collar's axis: the ring, the saddle floor under the plug's overmould, the tie across its top](preview_section.png)
![The mark on the plate](preview_logo.png)

Status: **v0.2, modelled and checked in software, never printed and never on a
Digiface.** RME publish the chassis size and nothing else about the rear panel,
so every position is read off RME's product render, and the plug dimensions are
a typical cable's, not yours. **Measure your cable, then print the gauge before
the guard.** Published at <https://stoatworks-labs.com/parts/digiface-usb-guard/>.
See [What has been checked](#what-has-been-checked).

v0.1 had a hood the whole length of the plug's overmould, with a gate dropped
in behind it. That stood 36.7 mm off the panel and 4.2 mm above the unit. v0.2
swaps it for the short collar and a cable tie. See [Changes](#changes).

---

## The pieces

| Piece | What | Print |
|---|---|---|
| gauge | a 1.2 mm copy of the plate with the screw slots, LED window, DC hole and a 6 mm stub of collar | **first**, to check the fit |
| guard | the plate and collar in one piece, with the mark raised 0.5 mm on the plate | panel face down |
| guard body + logo | the same guard split for a two-colour print | panel face down |

Plus a cable tie of your own.

## Before you print: measure your cable

The fit depends on two numbers nobody publishes. They are at the top of
section 3 in [`src/params.scad`](src/params.scad):

| param | what to measure | placeholder |
|---|---|---|
| `PLUG_W` | USB-B overmould width, side to side | 15.0 |
| `PLUG_H` | overmould height | 17.0 |

`PLUG_H` matters most. The saddle floor sits 0.1 mm under the overmould and the
saddle walls stop just below its top, so the tie lands on the overmould and not
on the walls. If the overmould is shorter than 13 mm, check `PLUG_L` too: the
tie has to land on the overmould, not on the flexible boot behind it. The build
refuses one that doesn't. Change them, run `./build.sh`, and print what it
writes.

## Fitting

1. Unplug the USB cable.
2. Loosen the **left and centre** rear screws (seen from behind, the left one
   is next to the LED) by about four turns: at least 2.1 mm.
3. Slide the plate up from below so both slots go round the shanks and under
   the heads, and the heads drop into their counterbore channels.
4. Tighten the screws snug, not hard: PETG creeps.
5. Check each screw still bites at least three turns. If not, fit M3 screws
   2 mm longer.
6. Plug the USB cable in through the collar until it seats.
7. With the plug pushed fully home, wrap a cable tie round the collar in the
   recessed band: under the floor, up both side walls, and over the top of the
   plug where the collar is open. Put the head on top, cinch it tight, and trim
   the tail. Cinched with the plug part-way out, it holds it there, and USB 3's
   short SuperSpeed contacts may not make.

To unplug, cut the tie, then pull the plug. The status LED shows through a
window in the plate, and the locking DC plug goes through its own hole.

## How it holds

- **The ring**, the first 6 mm of the collar, surrounds the overmould with
  0.4 mm clearance. Behind it, the **saddle**'s floor and side walls carry on
  another 7 mm. A knock or a sideways yank pivots the plug against the collar,
  not against the socket.
- **The tie** goes round the saddle in a band recessed 0.8 mm into its walls
  and floor. The saddle has no top, and its walls stop below the overmould's
  top corners, so across the top the tie lies on the overmould itself. Cinched,
  it clamps the overmould onto the saddle floor, and the band stops it sliding
  along. A pull on the cable goes into the tie, the collar and the two screws.
- **The floor sits 0.1 mm under the overmould**, not the ring's 0.4. Whatever
  gap is there, the cinched tie pulls the plug down through it, and that levers
  the socket. That is why `PLUG_H` has to be measured.
- What the tie holds by is **friction**: the strap on the top of the overmould
  and the floor under it. How hard a pull that takes depends on your tie, how
  tight you cinch it and what your overmould is made of. It has not been tried.

## Where the numbers came from

- **The chassis**, 170 × 26 × 84 mm, from RME's Digiface Dante User's Guide.
  That is all RME publish about its shape.
- **The rear panel**: the three screws, the USB socket, the DC socket and the
  LED were measured off RME's product render by
  [`docs/measure_rear.py`](docs/measure_rear.py), scaled by the published
  170 mm width, and cross-checked against RME's second render. Good to about
  0.5 mm. The render is RME's and is not in this repo.
- **The plugs** are assumed: a typical USB-B cable and an 11 mm collar on the
  locking DC plug. The tie is a standard 3.6 mm one: 1.2 mm strap, and a head
  about 6 × 6.5 × 4.5 mm.

[`docs/reference-digiface-dante.md`](docs/reference-digiface-dante.md) has every
number and how it was got. [`docs/design.md`](docs/design.md) says why it is
shaped like this.

## Printing

- **PETG.** It doesn't soften behind a warm rack. Not PLA: it creeps under the
  screw heads, and under the cinched tie.
- 0.4 mm nozzle, 0.2 mm layers, 4 walls so the 2 mm collar walls are solid,
  40 %+ infill, no supports.
- The STLs are in print orientation. The guard prints panel face down, with the
  collar standing up and the mark as the plate's top layers. The band's back
  edge is a 45° ramp, so nothing overhangs.
- **Two colours:** `-body.stl` plus `-logo.stl` (same coordinates). Load both
  as one object with two parts and give the logo its own filament. On the bed
  the mark reads upside down; from behind the unit it reads the right way round.

[`docs/print.md`](docs/print.md) has the rest.

## What has been checked

**On a real Digiface:** nothing. No part has been printed.

In software, by `./build.sh` (it refuses to render if a check fails):

- The plate stays inside the panel outline, and the collar stays below the
  chassis top. Nothing of the guard stands above the unit.
- The collar clears the DC plug by 2.6 mm and the LED window by 0.55 mm, and
  the tie clears the DC plug by 2.2 mm, at the placeholder plug size.
- No part intersects the chassis, either plug, the screws or another part. The
  drawn tie touches the band and the overmould's top and nothing else.
- Pushed 0.5 mm past its clearance sideways or up, the plug hits the collar.
  Pushed down by just under the ring's clearance, it hits the saddle floor.
  Pushed 0.3 mm down onto the plug, the tie bites into it, so it really lies on
  the overmould and not on the saddle walls.
- Each piece is one body (the logo on its own is three: the stoat and the two
  halves of its bowtie, all on the plate face), with no zero-area triangles.
- The mark keeps 2 mm of plain plate round it, and reads the right way round
  from behind.

**Not recorded yet:**

- every position on the rear panel, which came from RME's render, not a
  measurement. The gauge is there to check them;
- whether your cable fits. The plug numbers are placeholders;
- how hard a pull the tie holds. It grips by friction, and that has not been
  tried;
- the tie's head. On top it stands 1.9 mm above the unit's top with the 17 mm
  placeholder plug (less with a shorter plug or a 2.5 mm tie). If something
  stacked on the Digiface overhangs its rear, put the head under the floor
  instead. There it hangs about 2.4 mm below the unit's base, so it needs feet
  taller than that;
- the strain-relief hook RME's guide says the rear panel has. Neither render
  shows one, so it isn't modelled, and it may sit where the plate goes;
- what the screws thread into, and whether they keep enough thread once the
  plate is under their heads;
- whether the DC plug's lock is a screw collar or a twist lock, and whether it
  turns freely in its 12 mm hole.

## Changes

- **v0.2** (2026-11-16): the hood the length of the overmould and its drop-in
  gate are gone. In their place are a 6 mm ring, a 7 mm open-topped saddle and
  a band for a cable tie. 13 mm off the panel instead of 36.7, nothing above
  the unit (the gate's tab stood 4.2 mm above it), 7.6 g instead of 13.6.
  `PLUG_L` and `BOOT_D` no longer set the fit.
- **v0.1** (2026-11-09): first published. Hood and gate.

## Files and rebuilding

| File | |
|---|---|
| `digiface_usb_guard_v0.2.stl` | the guard, one colour |
| `digiface_usb_guard_v0.2-body.stl`, `-logo.stl` | the guard as a two-colour pair |
| `digiface_usb_guard_v0.2-gauge.stl` | the gauge |
| `src/params.scad` | every dimension, tagged with where it came from |
| `src/case.scad` | the part router, checks and probes |
| `src/stoatworks_mark.scad` | the mark as one polygon, generated, do not edit |
| `build.sh`, `docs/check_*.py` | the build and its checks |
| `preview.scad`, `previews.sh` | the pictures |

```bash
./build.sh
```

```bash
./previews.sh
```

Unlike the other parts here, this one keeps its sources in `src/` and builds
with `build.sh`. It needs OpenSCAD (2021.01 is fine) and Python 3. A full build
runs the checks, renders every piece into `build/` and copies them to the
versioned STLs above; `./build.sh gauge` builds one piece and leaves those
alone.

[`AGENTS.md`](AGENTS.md) is for picking this up cold.

Designed with Claude.
