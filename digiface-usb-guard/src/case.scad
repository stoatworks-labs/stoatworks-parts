// case.scad — the only file that includes anything. Part router.
//
// A double include is a warning and the build runs with --hardwarnings, so
// the sub-files carry no include lines of their own.
//
//   PART = "gauge"     - PRINT THIS FIRST. See gauge.scad.
//        | "guard"     - backplate + hood + raised mark, one part, one colour
//        | "guard_body" | "logo"
//                      - the same guard split for two colours: load both as
//                        one object and give the logo its own filament
//        | "gate"      - drops into the hood behind the plug
//        | "probe"     - every interference that MUST be empty
//        | "hit_gate" | "hit_hood_x" | "hit_hood_z"
//                      - overlaps that MUST NOT be empty: proof that the
//                        gate stops the plug and the hood surrounds it
//        | "checks"    - renders nothing, echoes the computed geometry
//        | "section"   - preview only: the assembly cut on the hood axis
//        | "assembly"  - preview only, do not print
//
// Every part is drawn in the left-handed drawing frame (see params.scad), so
// world() mirrors x to make it the part that fits the real unit. Printable
// parts are then exported in PRINT orientation: rotate([90,0,0]) takes +y (out
// of the panel) to +z, so the plate's panel face is on the bed and the hood
// stands up. The probes stay in the drawing frame - volumes are mirror-blind.

include <params.scad>
include <lib.scad>
include <stoatworks_mark.scad>
include <digiface.scad>
include <guard.scad>
include <gate.scad>
include <gauge.scad>

PART = "assembly";

module world()     { mirror([1, 0, 0]) children(); }
module for_print() { rotate([90, 0, 0]) world() children(); }

if (PART == "guard")      for_print() guard();
else if (PART == "guard_body") for_print() guard_body();
else if (PART == "logo")  for_print() logo(0);
else if (PART == "gate")  for_print() translate([0, -gate_y(), 0]) gate();
else if (PART == "gauge") for_print() gauge();
else if (PART == "probe") {
    // Contacts that are DELIBERATE and integrate to zero volume:
    //   the plate's panel face on the chassis at y = 0
    //   the screw heads on the pad floors
    //   the gate's bottom edge on the groove floor
    // Everything else must come out empty. docs/check_probe.py reports the
    // volume of each body; a coincident face is a zero-volume shell.
    intersection() { guard(); digiface_solid(); }
    intersection() { guard(); usb_plug(); }
    intersection() { guard(); dc_plug(); }
    intersection() { guard(); screws_fitted(); }
    intersection() { gate();  guard(); }
    intersection() { gate();  usb_plug(); }
    intersection() { gate();  dc_plug(); }
    intersection() { gauge(); digiface_solid(); }
    intersection() { gauge(); usb_plug(); }
    intersection() { gauge(); dc_plug(); }
}
// The opposite question. A probe that comes back empty proves the parts miss
// the hardware - and a gate in the wrong place, or a bore 3 mm too big, would
// pass it. These must come back SOLID.
else if (PART == "hit_gate")
    // pull the plug back 1 mm further than GATE_GAP allows: it must hit the gate
    intersection() { gate(); translate([0, GATE_GAP + 1.0, 0]) usb_plug(); }
else if (PART == "hit_hood_x")
    // push the plug sideways 0.5 mm past its clearance: it must hit the hood
    intersection() { guard(); translate([PLUG_CLR + 0.5, 0, 0]) usb_plug(); }
else if (PART == "hit_hood_z")
    intersection() { guard(); translate([0, 0, PLUG_CLR + 0.5]) usb_plug(); }
else if (PART == "checks") {
    echo("=== DIGIFACE DANTE USB GUARD ===");
    echo(str("UNIT      ", DD_W, " x ", DD_H, " x ", DD_D,
             "   [PUBLISHED, User's Guide p66]"));
    echo(str("SCREWS    left at 0, centre at ", SCREW_PITCH, ", line ",
             SCREW_TOP_Z, " below the top edge   [DERIVED from render]"));
    echo(str("SOCKETS   USB (", USB_X, ", ", USB_Z, ")  DC (", DC_X, ", ", DC_Z,
             ")  LED (", LED_X, ", ", LED_Z, ")   [DERIVED from render]"));
    echo(str("MEASURE   PLUG_W PLUG_H PLUG_L BOOT_D = ", PLUG_W, " / ", PLUG_H,
             " / ", PLUG_L, " / ", BOOT_D, "   [ASSUMED] - measure your cable"));
    echo(str("PLATE     x ", plate_x0(), " .. ", plate_x1(), "   z ", plate_z0(),
             " .. ", plate_z1(), "   ", PLATE_T, " thick, ", PAD_T, " under the heads"));
    echo(str("HOOD      outer ", hood_w(), " x ", hood_h(), "   bore ", bore_w(),
             " x ", bore_h(), "   ", hood_l(), " long"));
    echo(str("HOOD      top ", hood_top(), " (panel top ", SCREW_TOP_Z,
             ")   bottom ", hood_bot(), " (panel bottom ", -SCREW_BOTTOM_Z, ")"));
    echo(str("GATE      face at y ", gate_y(), "   slot ", slot_y0(), " .. ",
             slot_y1(), "   notch ", notch_w(), "   tab top z ", gate_z1(),
             " = ", gate_z1() - SCREW_TOP_Z, " above the chassis top"));
    echo(str("GATE      plug can back out ", GATE_GAP, " mm; overmould ledge each side of the notch ",
             bearing_ledge()));
    echo(str("DETENT    legs ", leg_w(), " x ", leg_l(), ", bump ", DETENT_H,
             " -> root strain ", round(detent_strain() * 1000) / 10, " %"));
    echo(str("CLEAR     hood wall to DC plug ", dc_gap(), "   plate web at DC hole ",
             dc_web(), "   LED window to hood ", led_margin(),
             "   under slot corner ", round(groove_corner_wall() * 100) / 100));
    echo(str("FIT       loosen the left and centre screws by >= ", backout(),
             " mm, slide the plate up onto them, retighten. Heads end ", PAD_T,
             " mm further out than before."));
    echo(str("LOGO      Stoatworks mark ", LOGO_W, " x ", LOGO_H, " at (",
             logo_cx(), ", ", logo_cz(), "), ", LOGO_RAISE, " proud;  plate face round it ",
             logo_room_x(), " each side, ", logo_room_z(), " above and below"));
    echo("PARTS guard gate gauge guard_body logo");

    assert(plate_x0() > -SCREW_EDGE_X, "plate overhangs the chassis left end");
    assert(plate_z1() < SCREW_TOP_Z, "plate stands above the panel top");
    assert(plate_z0() > -SCREW_BOTTOM_Z, "plate hangs below the panel bottom");
    assert(hood_top() < plate_z1(), "hood stands above the plate - and the chassis top");
    assert(hood_bot() > plate_z0(), "hood hangs below the plate");
    assert(plate_x0() < -(SCREW_HEAD_D / 2 + HEAD_CLR) - 1,
           "less than 1 mm of plate outboard of the left screw head");
    assert(plate_x1() > SCREW_PITCH + SCREW_HEAD_D / 2 + HEAD_CLR + 1,
           "less than 1 mm of plate outboard of the centre screw head");
    assert(dc_gap() >= 1.0, "hood wall within 1 mm of the DC plug");
    assert(dc_web() >= 1.0, "DC hole cuts into the hood wall");
    assert(led_margin() >= 0.2, "LED window runs into the hood wall");
    assert(bearing_ledge() >= 2.0, "notch leaves under 2 mm of overmould face to push on");
    assert(notch_w() > BOOT_D, "notch narrower than the boot");
    assert(gate_hw() > bore_w() / 2 + 0.4, "gate barely reaches into its grooves");
    assert(groove_corner_wall() >= 0.6,
           "gate slot's floor groove breaks through (or nearly) the hood's rounded bottom corners");
    assert(HOOD_WALL - GROOVE_D - DETENT_H - DETENT_CLR >= 0.5,
           "under 0.5 mm of side wall left behind a detent dimple");
    assert(detent_strain() < 0.02, "detent legs strained past 2 % - PETG will crack or set");
    assert(PAD_T >= 1.2, "pad under the screw heads too thin to clamp");
    assert(PAD_T < PLATE_T, "counterbore has no depth");
    assert(GATE_GAP <= 1.0, "plug can back out over 1 mm - SuperSpeed contacts may open");
    assert(logo_room_x() >= LOGO_CLR, "mark crowds the DC hole or the centre screw's head channel");
    assert(logo_room_z() >= LOGO_CLR, "mark runs off the plate's top or bottom edge");
    assert(LOGO_SINK > 0 && LOGO_SINK < PLATE_T,
           "mark's foot not buried in the plate (a loose part), or through it");
}
else if (PART == "section") world() difference() {
    // preview only: the assembly cut on the hood axis, to see the gate meet
    // the overmould and the boot sit in the notch
    union() {
        color("Silver", 0.9) digiface_solid();
        color("SteelBlue") guard();
        color("Orange") gate();
        color("Black") usb_plug();
    }
    translate([USB_X, -DD_D - 1, -50]) cube([200, 300, 100]);
}
else world() {
    // assembly preview, in the real unit's handedness
    color("Silver", 0.9) digiface_solid();
    panel_features();
    color("SteelBlue") guard_body();
    color("WhiteSmoke") logo();
    color("Orange") gate();
    color("Black", 0.5) usb_plug();
    color("DimGray", 0.5) dc_plug();
    color("Gold") screws_fitted();
}
