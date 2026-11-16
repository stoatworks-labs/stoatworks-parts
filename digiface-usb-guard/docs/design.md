# Design

## 1. What it is for

The Digiface Dante is bus powered over a USB 3 Standard-B socket on its rear
panel. A USB-B plug holds by friction alone. On a desk or in a rack, a cable
snagged or stepped on either pulls the plug out (audio and power gone
together) or levers it sideways and loads the socket's solder joints. The
guard answers both: a short collar that the plug pivots against instead of
the socket, and a cable tie round the collar that clamps the plug so a pull
goes into the guard.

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

## 3. The collar

v0.1 had a hood the whole length of the overmould, so that a gate could drop
in behind it: 36.7 mm off the panel, and the gate's tab 4.2 mm above the
unit. It was too big for the job. v0.2 keeps the plate and swaps the hood
for a collar 13 mm long, in three sections along the plug:

| | from the panel | section |
|---|---|---|
| ring | 0 to 6 mm | the full rounded tube, `PLUG_CLR` = 0.4 mm round the overmould, 2 mm walls |
| band | 6 to 11 mm | floor and side walls only, recessed 0.8 mm outside for the tie |
| lip | 11 to 13 mm | floor and side walls, back to full thickness up a 45 degree ramp |

The ring passes straight through the plate, so the overmould can seat against
the socket. Its outside corner radius is 2 mm, as v0.1's hood was.

**The saddle** (band and lip) has no top wall, and its side walls stop
`SADDLE_DROP` = 0.5 mm below where the overmould's top corner radius starts.
That is what lets the tie lie on the overmould: a strap takes the shortest way
round what it encloses, and with the walls any higher that would be the wall
tops, not the plug. The checks assert it, and `hit_tie` proves it in the shape.

**The saddle floor sits `SADDLE_CLR` = 0.1 mm under the overmould**, not the
ring's 0.4. The cinched tie pulls the overmould down onto that floor, so
whatever gap is there, the plug's tail drops through it while its nose is held
in the socket: the socket gets levered by the very part meant to protect it.
That makes `PLUG_H` the measurement the fit depends on. The checks refuse more
than 0.2 mm.

**The saddle walls are 0.5 mm off the overmould, not 0.4.** The first build
cut the saddle with the ring's own bore, so the two sets of walls were one
plane. OpenSCAD's 2D maths left them 0.0001 mm apart, the STL came out with
zero-area triangles on the ring's rear face, and CGAL refused to read it back.
A real 0.1 mm step fixed it; the walls are not what locates the plug, and the
tie pulls them in anyway. The checks hold the step at 0.1 mm or more.

The collar fits between the LED and the DC socket with little to spare: 0.55 mm
from the LED window and 2.6 mm from the DC plug at the placeholder plug size,
2.2 mm from the DC plug to the tie. A wider overmould than about 16.5 mm eats
the LED margin first; the checks fail it rather than cut into the window.

## 4. The tie

Any cable tie 2.5 to 4.8 mm wide. It wraps the saddle in the band: under the
floor, up the outside of both walls, and over the top of the overmould where
the saddle is open. Cinched, it clamps the overmould between itself and the
floor. The ring's rear face and the lip's ramp keep it in the band. A pull on
the cable drags the overmould back through the cinched tie, which would have
to ride up the ramp to follow, and that only tightens it.

What it holds by is **friction**, and that is the cost of making it short.
v0.1's gate was a wall behind the overmould: the plug could not come out
without breaking something. A tie holds as hard as it is cinched, on whatever
the overmould is made of, and nobody has pulled on one yet. A crude estimate
(a 50 N cinch, friction 0.4 at the strap and at the floor) puts it near 80 N.
Every input to that is a guess: it is a number to test, not a rating.

**The head.** It goes on top, over the overmould and behind the ring. With the
17 mm placeholder plug and a 3.6 mm tie it stands 1.9 mm above the unit's top;
a shorter plug or a 2.5 mm tie (about a 3.5 mm head) brings it down. On a side
it would face the DC plug or stand in front of the LED. Under the floor it
hangs about 2.4 mm below the unit's base, which only works on feet taller than
that.

Retention that does not depend on the overmould's shape was the reason for
v0.1's gate. It is still the reason the tie goes over the top face and the
floor, the two flat faces every USB-B overmould has, and not round its
tapering sides.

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
| `PART="checks"` assertions | a collar into the DC plug or the LED window, a tie into the DC plug or below the unit, saddle walls tall enough for the tie to ride on, a floor too far under the plug, thin walls under the band, a band the tie lands behind the overmould in, a thin pad |
| `PART="probe"` | any part inside the chassis, the plugs, the screws or another part, and the drawn tie touching anything but the band and the overmould's top. Volume, not facets: the plate's face on the panel is a zero-volume shell |
| `PART="hit_*"` | a bore too loose to shield the plug (`hit_collar_x`, `hit_collar_z`), a saddle floor not right under it (`hit_floor`), a tie that rides on the walls (`hit_tie`). These must come back solid; an empty probe cannot tell you any of them |
| `check_stl.py` | a part in more than one piece |

None of them can tell you whether the render-derived positions are right on
your unit, or how hard a pull the tie holds. Only the gauge can tell you the
first, and only a pull test the second.
