# Design

## 1. What it is for

The Digiface Dante is bus powered over a USB 3 Standard-B socket on its rear
panel. A USB-B plug holds by friction alone. On a desk or in a rack, a cable
snagged or stepped on either pulls the plug out (audio and power gone
together) or levers it sideways and loads the socket's solder joints. The
guard answers both: a hood that the plug pivots against instead of the
socket, and a gate that the plug cannot back out past.

## 2. Mounting: the screws, not the chassis

The rear panel carries three screws on one line, 4.5 mm above its bottom
edge: one 7.1 mm in from each end and one in the middle. The USB socket, the
LED and the DC socket all sit between the left and centre screws. So the
plate spans exactly that pair and is placed from the left screw. The drawing
frame's origin is on that screw axis for this reason: the chassis edges are
only a keep-in.

The slots are **open at the bottom edge** (`SLOTS_OPEN = 1`). Loosen the two
screws by at least `backout()` = 2.1 mm, about four turns of M3, and slide the
plate up until the slots bottom on the shanks. Nothing has to come fully out,
so nothing gets dropped behind a rack. Set `SLOTS_OPEN = 0` for closed holes
if you would rather take the screws out.

Each screw head sits in a counterbore channel on a **1.6 mm pad**
(`PAD_T`), not on the full 3 mm plate, so the screws give up only 1.6 mm of
thread engagement. **What the screws thread into is unknown.** If they bite
fewer than three full turns once the plate is on, fit M3 screws 2 mm longer.
Do not crank them: PETG creeps under a screw head.

## 3. The hood

A rounded tube round the overmould, `PLUG_CLR` = 0.4 mm per side, 2 mm walls.
It passes straight through the plate so the overmould can seat against the
socket. Its mouth is chamfered so the cable does not bend over a sharp edge.

The outside corner radius is **2 mm, not bore radius + wall**. At 4.4 mm the
outside corner curved in far enough that the gate slot's floor groove broke
through the hood's bottom corners. That was seen in a section render, not
caught by anything else, and `groove_corner_wall()` now asserts at least
0.6 mm of material there.

The hood fits between the LED and the DC socket with little to spare: 0.55 mm
from the LED window and 2.5 mm from the DC plug at the placeholder plug size.
A wider overmould than about 16.5 mm eats the LED margin first; the checks
fail it rather than cut into the window.

## 4. The gate

A 2.5 mm plate in a slot through the hood's top wall, guided by grooves in
the side walls and standing on a pocket in the floor. Its face is
`GATE_GAP` = 0.5 mm behind the overmould's back face. A U-notch from its
bottom edge straddles the boot, leaving 3.1 mm of overmould face each side to
push on. So:

- the plug can back out 0.5 mm at most. USB 3 SuperSpeed contacts are the
  short ones, which is why the checks refuse a gap over 1 mm
- a pull on the cable loads the gate, then the hood, then the two screws,
  and never the socket

**Detent.** The legs either side of the notch are cantilevers. A bump on each
leg's outer edge rides 0.3 mm proud of the groove wall, so the legs flex into
the notch on the way down and spring out into dimples at the bottom. Root
strain at that deflection is about 1.3 %, comfortably elastic for PETG. The
assertion stops it at 2 %.

The tab stands 4.2 mm above the chassis top line. If something stacked on the
Digiface overhangs its rear, it will meet the tab.

## 5. The drawing frame is left-handed

Every number reads straight off RME's render: x to the right as seen from
behind, y out of the panel, z up. That is a left-handed frame, so OpenSCAD's
+x runs to the viewer's left. The first preview showed the hood on the wrong
side of its screws: the whole part was a mirror image. `case.scad` passes
every exported part and the assembly through `world()` = `mirror([1,0,0])`.
The probes need no mirror, because they compare parts with hardware drawn in
the same frame. Anything asymmetric added later (text, a key) must also go
through `world()`.

The Stoatworks mark is the first such addition. It is drawn the way it should
look from behind (x right, z up, exactly as in the brand master) and goes out
through `world()` with the rest of the guard. Drawn pre-mirrored to
"compensate", it would come out mirrored. The rear-view preview is the check:
the stoat faces right, tail bottom-left.

## 6. The mark

The Stoatworks mark sits in the one stretch of plain plate face big enough
for it: the bay between the DC hole and the centre screw's head channel,
about 25 mm wide. It is the solid rendering from
`stoatworks-remixes/logo.py` (filled stoat, bowtie stopped short of it by a
printable gap), generated at 18 mm wide; the line rendering needs about
45 mm before its outline prints. It is raised 0.5 mm on the rear face, which
is the top face in print, and buried 0.3 mm into the plate so the stoat and
both bowtie halves weld to it and the guard stays one body. The checks keep
2 mm of plate face round it, and the probe sees it with the rest of the
guard, so it cannot reach the DC plug or a screw head.

## 7. What the checks do and do not catch

| check | catches |
|---|---|
| `PART="checks"` assertions | a hood into the DC plug or the LED window, a notch wider than the overmould, a gate too far back, a thin pad, over-strained detent legs, the slot breaking through. Each was broken deliberately and seen to fire |
| `PART="probe"` | any part inside the chassis, the plugs, the screws or another part. Volume, not facets: the plate's face on the panel is a zero-volume shell |
| `PART="hit_*"` | a gate that does not stop the plug, a bore too loose to shield it. These must come back solid; an empty probe cannot tell you either |
| `check_stl.py` | a part in more than one piece |

None of them can tell you whether the render-derived positions are right on
your unit. Only the gauge can.
