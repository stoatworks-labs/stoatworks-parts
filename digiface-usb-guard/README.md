# Digiface Dante USB guard

A guard for the USB 3 socket on the rear panel of an **RME Digiface Dante**. The
Digiface is powered over that one USB-B socket, so a lead that gets snagged or
stepped on takes the audio and the power with it, or levers the socket on its
solder joints. A hood round the plug stops it being levered, and a gate that
drops in behind the plug stops it being pulled out. It hangs on two of the
unit's own rear-panel screws, and the Stoatworks mark is raised on the plate.

| | |
|---|---|
| Fits | RME Digiface Dante, rear panel |
| Fixing | the unit's left and centre rear-panel screws (loosen, slide on, tighten) |
| Size | 89 × 23.9 mm plate, the hood 36.7 mm off the panel |
| Mass, solid PETG | about 12.5 g (guard) + 1.1 g (gate) |

![Fitted, on a stand-in Digiface](preview_fitted.png)
![The guard and gate on their own](preview_guard.png)
![Cut down the hood's axis: the gate behind the plug's overmould](preview_section.png)
![The mark on the plate](preview_logo.png)

Status: **v0.1, modelled and checked in software, never printed and never on a
Digiface.** RME publish the chassis size and nothing else about the rear panel,
so every position is read off RME's product render, and the plug dimensions are
a typical cable's, not yours. **Measure your cable, then print the gauge before
the guard.** Published at <https://stoatworks-labs.com/parts/digiface-usb-guard/>.
See [What has been checked](#what-has-been-checked).

---

## The pieces

| Piece | What | Print |
|---|---|---|
| gauge | a 1.2 mm copy of the plate with the screw slots, LED window, DC hole and a 6 mm stub of hood | **first**, to check the fit |
| guard | the plate and hood in one piece, with the mark raised 0.5 mm on the plate | panel face down |
| guard body + logo | the same guard split for a two-colour print | panel face down |
| gate | the drop-in retainer | flat |

## Before you print: measure your cable

The fit depends on four numbers nobody publishes. They are at the top of
section 3 in [`src/params.scad`](src/params.scad):

| param | what to measure | placeholder |
|---|---|---|
| `PLUG_W` | USB-B overmould width, side to side | 15.0 |
| `PLUG_H` | overmould height | 17.0 |
| `PLUG_L` | rigid overmould length, from its front face to where the flexible boot starts | 30.0 |
| `BOOT_D` | boot diameter just behind the overmould | 8.0 |

`PLUG_L` sets where the gate sits. Too short and the gate will not go in; too
long and the plug can back out by the difference. Change them, run
`./build.sh`, and print what it writes.

## Fitting

1. Unplug the USB cable.
2. Loosen the **left and centre** rear screws (seen from behind, the left one
   is next to the LED) by about four turns: at least 2.1 mm.
3. Slide the plate up from below so both slots go round the shanks and under
   the heads, and the heads drop into their counterbore channels.
4. Tighten the screws snug, not hard: PETG creeps.
5. Check each screw still bites at least three turns. If not, fit M3 screws
   2 mm longer.
6. Plug the USB cable in through the hood until it seats.
7. Drop the gate into the slot, notch down over the boot, and press until it
   clicks.

To unplug, lift the gate by its tab, then pull the plug. The status LED shows
through a window in the plate, and the locking DC plug goes through its own
hole.

## How it holds

- **The hood** surrounds the USB-B overmould with 0.4 mm clearance, so a knock
  or a sideways yank pivots the plug against the hood, not against the socket.
- **The gate** sits 0.5 mm behind the overmould's back face, with a notch that
  straddles the cable boot. The overmould cannot back out more than that 0.5 mm,
  so the short SuperSpeed contacts stay made. A pull on the cable goes into the
  gate, the hood and the two screws, never the socket.
- **The detent:** the legs either side of the notch flex in as the gate goes
  down and spring out into a dimple each side at the bottom. That is the click.

## Where the numbers came from

- **The chassis**, 170 × 26 × 84 mm, from RME's Digiface Dante User's Guide.
  That is all RME publish about its shape.
- **The rear panel**: the three screws, the USB socket, the DC socket and the
  LED were measured off RME's product render by
  [`docs/measure_rear.py`](docs/measure_rear.py), scaled by the published
  170 mm width, and cross-checked against RME's second render. Good to about
  0.5 mm. The render is RME's and is not in this repo.
- **The plugs** are assumed: a typical USB-B cable and an 11 mm collar on the
  locking DC plug.

[`docs/reference-digiface-dante.md`](docs/reference-digiface-dante.md) has every
number and how it was got. [`docs/design.md`](docs/design.md) says why it is
shaped like this.

## Printing

- **PETG.** It takes the detent's flexing and doesn't soften behind a warm
  rack. Not PLA: it creeps under the screw heads and sets in the detent legs.
- 0.4 mm nozzle, 0.2 mm layers (0.16 if the gate is stiff in its slot), 4
  walls so the 2 mm hood walls are solid, 40 %+ infill, no supports.
- The STLs are in print orientation. The guard prints panel face down, with the
  hood standing up and the mark as the plate's top layers. The gate prints flat.
- **Two colours:** `-body.stl` plus `-logo.stl` (same coordinates). Load both
  as one object with two parts and give the logo its own filament. On the bed
  the mark reads upside down; from behind the unit it reads the right way round.

[`docs/print.md`](docs/print.md) has the rest.

## What has been checked

**On a real Digiface:** nothing. No part has been printed.

In software, by `./build.sh` (it refuses to render if a check fails):

- The plate stays inside the panel outline, and the hood stays below the
  chassis top. Only the gate's tab stands above it, by 4.2 mm.
- The hood clears the DC plug by 2.6 mm and the LED window by 0.55 mm, at the
  placeholder plug size.
- No part intersects the chassis, either plug, the screws or another part.
- Pulled back 1 mm further than the gate allows, the plug hits the gate; pushed
  0.5 mm past its clearance sideways or up, it hits the hood.
- Each piece is one body (the logo on its own is three: the stoat and the two
  halves of its bowtie, all on the plate face).
- The detent legs bend to about 1.3 % strain, inside what PETG takes.
- The mark keeps 2 mm of plain plate round it, and reads the right way round
  from behind.

**Not recorded yet:**

- every position on the rear panel, which came from RME's render, not a
  measurement. The gauge is there to check them;
- whether your cable fits. The plug numbers are placeholders;
- the strain-relief hook RME's guide says the rear panel has. Neither render
  shows one, so it isn't modelled, and it may sit where the plate goes;
- what the screws thread into, and whether they keep enough thread once the
  plate is under their heads;
- whether the DC plug's lock is a screw collar or a twist lock, and whether it
  turns freely in its 12 mm hole.

## Files and rebuilding

| File | |
|---|---|
| `digiface_usb_guard_v0.1.stl` | the guard, one colour |
| `digiface_usb_guard_v0.1-body.stl`, `-logo.stl` | the guard as a two-colour pair |
| `digiface_usb_guard_v0.1-gate.stl` | the gate |
| `digiface_usb_guard_v0.1-gauge.stl` | the gauge |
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
versioned STLs above; `./build.sh gate` builds one piece and leaves those
alone.

[`AGENTS.md`](AGENTS.md) is for picking this up cold.

Designed with Claude.
