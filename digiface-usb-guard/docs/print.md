# Printing and fitting

## Material

**PETG.** It is tough and does not soften behind a warm rack. The house
default PETG-CF is fine too: nothing here touches a live contact (the USB
shell and the panel are ground). Avoid PLA: it creeps under the screw heads
and under the cinched tie, and the tie slackens.

## Orientation

`build.sh` exports in print orientation. Use the STLs as they come:

- **guard**: panel face down, collar standing up. The plate's contact face is
  the bed face, so it comes out flat. The ring ends and the saddle walls step
  down, which is material stopping, not starting. The tie band's back edge is
  a 45 degree ramp out to the lip, so nothing overhangs. No supports.
- **gauge**: as the guard.

## The mark

The guard carries the Stoatworks mark, 17.9 x 13.8 mm, raised 0.5 mm on the
plate's rear face between the DC socket and the centre screw. That face is the
top of the plate on the bed, so the mark prints as the last few layers of the
plate with nothing under it to support.

- **One colour:** print `guard`.
- **Two colours:** print `guard_body` and `logo` instead. Load both STLs
  together and let the slicer treat them as one object (Bambu Studio asks:
  yes), then give the logo its own filament. They were exported with the same
  transform, so they line up as they come. The logo's three islands (the
  stoat and the two halves of its bowtie) sit on the plate face; nothing
  floats.

On the bed the mark reads upside down. That is the print orientation, not a
mirror: from behind the unit it reads the right way round.

## Settings

| | |
|---|---|
| nozzle | 0.4 |
| layer | 0.2 |
| walls | 4, so the 2 mm collar walls are solid perimeter |
| infill | 40 %+ |
| supports | none |

## Order

1. **Measure your cable** and set `PLUG_W` and `PLUG_H` in `src/params.scad`
   (and `PLUG_L` if the overmould is under about 13 mm long). Rebuild.
2. **Print the gauge** (a few minutes). Fit it as below and check what
   `src/gauge.scad` lists: slots on the screws, stub of collar centred on the
   socket with an even gap round your plug, DC plug through and locking, LED
   visible, plate inside the panel edges.
3. Correct whatever the gauge shows and rebuild. The `[DERIVED]` numbers are
   meant to be overwritten.
4. Print the **guard**. Have a cable tie ready, 2.5 to 4.8 mm wide.

## Fitting

1. Unplug the USB cable.
2. Loosen the **left and centre** rear screws (as seen from behind, the left
   one is next to the LED) by about four turns: at least 2.1 mm.
3. Slide the plate up from below so both slots go round the shanks, under the
   heads, and the heads drop into their counterbore channels.
4. Tighten the screws snug. Not hard: PETG creeps.
5. Check each screw still bites at least three turns. If not, fit M3 screws
   2 mm longer.
6. Plug the USB cable in through the collar until it seats.
7. With the plug pushed fully home, wrap the tie round the collar in the
   recessed band: under the floor, up both side walls, and over the top of the
   plug where the collar is open. Head on top. Cinch it tight and trim the tail
   flush.

To unplug: cut the tie, then pull the plug.
