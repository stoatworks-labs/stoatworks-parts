# AGENTS.md — bringing an LLM up to speed on digiface-usb-guard

Orientation for an AI assistant (or a new human) picking this project up cold.

---

## 1. What this is

A guard for the USB 3 socket on the rear panel of an **RME Digiface Dante**:
a backplate held by the unit's own left and centre rear screws, a hood round
the USB-B overmould, and a drop-in gate that stops the plug being pulled out.
Three parts: `gauge`, `guard`, `gate`. The guard carries the Stoatworks mark
raised on its plate, and also exports as `guard_body` + `logo` for a
two-colour print.

**Design phase. Nothing has been printed. No part has been on a Digiface.**

It lives in the public `stoatworks-parts` repo (CC BY-NC-SA 4.0, the repo's
LICENSE) and has a page at stoatworks-labs.com/parts/digiface-usb-guard/,
built from `src/data/parts.json` in the website repo. That page's numbers,
checks and status come from this folder's README, so change the README first.
It moved here from the private enclosures repo on 2026-11-09, which is why it
keeps its own `src/` + `build.sh` layout where the other parts are flat.

## 2. The decisions that define the design

**Every position comes from a render.** RME publish 170 x 26 x 84 and
nothing else about the rear panel. The screws, sockets and LED are blobs
measured off RME's product render by `docs/measure_rear.py`, scaled by the
published width. They are `[DERIVED]`, good to about 0.5 mm, and the gauge
exists to correct them. Do not promote them to `[PUBLISHED]`.

**The plug is the user's cable.** USB-B overmoulds are not standardised.
`PLUG_W/H/L` and `BOOT_D` are `[ASSUMED]` placeholders and the fit depends on
them. A change that "fixes" the hood without a measured cable is guessing.

**It hangs on the screws, so it is placed from a screw.** The drawing frame's
origin is the left screw axis and z = 0 is the screw line. Chassis edges are
only a keep-in.

**The drawing frame is left-handed, and `world()` mirrors it.** Numbers read
off the render with y out of the panel make OpenSCAD's +x the viewer's left.
Built as drawn, every part is a mirror image; the first preview showed it.
Every exported part and the assembly go through `world()`. Anything
asymmetric you add must too. The probes stay in the drawing frame, because
volumes do not care about handedness.

**Retention is a gate, not a clip on the overmould.** The overmould's shape
is unknown, so nothing grips it. The gate bears on its back face around the
boot, and only `PLUG_L` has to be right.

## 3. Load-bearing invariants

- The plate stays inside the panel outline, and the hood stays below the
  panel top. Only the gate's tab stands above.
- The hood clears the DC plug by at least 1 mm and the LED window by at least
  0.2 mm. These are the tightest margins in the design.
- `GATE_GAP` stays at or under 1 mm, or the SuperSpeed contacts can open.
- At least 0.6 mm of hood stays under the gate slot's floor-groove corners.
  This is why the hood's outside radius is 2 mm and not bore radius + wall.
- The mark keeps 2 mm of plain plate face round it (`LOGO_CLR`), and it is
  drawn as seen from behind, unmirrored: `world()` does the rest. The rear
  close-up must show the stoat facing right with its tail bottom-left, as on
  the brand master. `src/stoatworks_mark.scad` is generated, not edited; the
  command is beside `LOGO_W` in `params.scad`.

## 4. Running it

`./build.sh`. It runs `PART="checks"` first and refuses to render if an
assertion fails. Then it renders the three parts, checks each is one body,
renders `PART="probe"` (must be empty by volume) and the three `hit_*` probes
(must be solid by volume). Every part is one body except `logo`, which is
three.

`PART="section"` and `PART="assembly"` are previews. Render them and look:
both real bugs found so far (the mirror, and the slot breaking through) were
found that way and by nothing else.

A clean full build also writes the committed `digiface_usb_guard_v0.1*.stl`
files (guard, `-body`, `-logo`, `-gate`, `-gauge`). The website's
`scripts/sync_part_models.py` copies exactly those names from this repo's
origin/HEAD, so commit them after any change that moves geometry. A new
version means a new stem here and in parts.json `model`.

`./previews.sh` renders the README and website pictures from those STLs. Its
comments say why the cameras look from behind-right and why the section is
cut with CGAL: both are OpenSCAD preview quirks that made wrong pictures.

## 5. State

| | |
|---|---|
| printed | no |
| fitted | no |
| published | on the website as "Modelled, not yet fitted", 2026-11-09 |
| positions | derived from RME's render, cross-checked against a second render |
| plug | placeholder |
| strain-relief hook | in the manual, not in either render, not modelled |
