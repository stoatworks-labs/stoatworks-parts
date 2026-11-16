// case.scad — the only file that includes anything. Part router.
//
// A double include is a warning and the build runs with --hardwarnings, so
// the sub-files carry no include lines of their own.
//
//   PART = "gauge"     - PRINT THIS FIRST. See gauge.scad.
//        | "guard"     - backplate + collar + raised mark, one part, one colour
//        | "guard_body" | "logo"
//                      - the same guard split for two colours: load both as
//                        one object and give the logo its own filament
//        | "probe"     - every interference that MUST be empty
//        | "hit_collar_x" | "hit_collar_z" | "hit_floor" | "hit_tie"
//                      - overlaps that MUST NOT be empty: proof that the
//                        collar surrounds the plug, the saddle floor is right
//                        under it, and the tie really lies on it
//        | "checks"    - renders nothing, echoes the computed geometry
//        | "section"   - preview only: the assembly cut on the collar axis
//        | "assembly"  - preview only, do not print
//
// Every part is drawn in the left-handed drawing frame (see params.scad), so
// world() mirrors x to make it the part that fits the real unit. Printable
// parts are then exported in PRINT orientation: rotate([90,0,0]) takes +y (out
// of the panel) to +z, so the plate's panel face is on the bed and the collar
// stands up. The probes stay in the drawing frame - volumes are mirror-blind.

include <params.scad>
include <lib.scad>
include <stoatworks_mark.scad>
include <guard.scad>
include <digiface.scad>
include <gauge.scad>

PART = "assembly";

module world()     { mirror([1, 0, 0]) children(); }
module for_print() { rotate([90, 0, 0]) world() children(); }

if (PART == "guard")      for_print() guard();
else if (PART == "guard_body") for_print() guard_body();
else if (PART == "logo")  for_print() logo(0);
else if (PART == "gauge") for_print() gauge();
else if (PART == "probe") {
    // Contacts that are DELIBERATE and integrate to zero volume:
    //   the plate's panel face on the chassis at y = 0
    //   the screw heads on the pad floors
    //   the tie's strap on the band and on the overmould's top face
    // Everything else must come out empty. docs/check_probe.py reports the
    // volume of each body; a coincident face is a zero-volume shell.
    intersection() { guard(); digiface_solid(); }
    intersection() { guard(); usb_plug(); }
    intersection() { guard(); dc_plug(); }
    intersection() { guard(); screws_fitted(); }
    intersection() { tie();   guard(); }
    intersection() { tie();   usb_plug(); }
    intersection() { tie();   dc_plug(); }
    intersection() { tie();   digiface_solid(); }
    intersection() { tie_head(); guard(); }
    intersection() { tie_head(); dc_plug(); }
    intersection() { gauge(); digiface_solid(); }
    intersection() { gauge(); usb_plug(); }
    intersection() { gauge(); dc_plug(); }
}
// The opposite question. A probe that comes back empty proves the parts miss
// the hardware - and a bore 3 mm too big, a floor 2 mm too low or a tie that
// rides on the saddle walls instead of the plug would pass it. These must come
// back SOLID.
else if (PART == "hit_collar_x")
    // push the plug sideways 0.5 mm past its clearance: it must hit the collar
    intersection() { guard(); translate([PLUG_CLR + 0.5, 0, 0]) usb_plug(); }
else if (PART == "hit_collar_z")
    // and up: it must hit the ring's top wall
    intersection() { guard(); translate([0, 0, PLUG_CLR + 0.5]) usb_plug(); }
else if (PART == "hit_floor")
    // down by just under the ring's clearance: only the saddle floor can stop it
    intersection() { guard(); translate([0, 0, -(PLUG_CLR - 0.05)]) usb_plug(); }
else if (PART == "hit_tie")
    // the strap pushed 0.3 mm down must bite into the overmould: it lies on it
    intersection() { usb_plug(); translate([0, 0, -0.3]) tie(); }
else if (PART == "checks") {
    echo("=== DIGIFACE DANTE USB GUARD ===");
    echo(str("UNIT      ", DD_W, " x ", DD_H, " x ", DD_D,
             "   [PUBLISHED, User's Guide p66]"));
    echo(str("SCREWS    left at 0, centre at ", SCREW_PITCH, ", line ",
             SCREW_TOP_Z, " below the top edge   [DERIVED from render]"));
    echo(str("SOCKETS   USB (", USB_X, ", ", USB_Z, ")  DC (", DC_X, ", ", DC_Z,
             ")  LED (", LED_X, ", ", LED_Z, ")   [DERIVED from render]"));
    echo(str("MEASURE   PLUG_W PLUG_H = ", PLUG_W, " / ", PLUG_H,
             "   [ASSUMED] - measure your cable"));
    echo(str("PLATE     x ", plate_x0(), " .. ", plate_x1(), "   z ", plate_z0(),
             " .. ", plate_z1(), "   ", PLATE_T, " thick, ", PAD_T, " under the heads"));
    echo(str("COLLAR    outer ", collar_w(), " x ", collar_h(), "   bore ", bore_w(),
             " x ", bore_h(), "   ", collar_l(), " off the panel"));
    echo(str("COLLAR    ring 0 .. ", RING_L, "   band ", band_y0(), " .. ", band_y1(),
             "   lip .. ", collar_l()));
    echo(str("COLLAR    top ", collar_top(), " (panel top ", SCREW_TOP_Z,
             ")   bottom ", collar_bot(), " (panel bottom ", -SCREW_BOTTOM_Z, ")"));
    echo(str("SADDLE    walls up to ", saddle_top(), " (", wall_reach(),
             " above the plug axis, overmould top ", plug_top(), ")   floor ",
             SADDLE_CLR, " under the overmould"));
    echo(str("SADDLE    under the band: walls ", band_wall_t(), "   floor ", band_floor_t(),
             "   overmould behind the band ", plug_past_band()));
    echo(str("TIE       ", TIE_W, " mm strap: outside ", USB_X + tie_x_out(),
             ", underside ", tie_bot(), "   head top ", tie_head_top(), " = ",
             tie_head_top() - SCREW_TOP_Z, " above the chassis top"));
    echo(str("CLEAR     collar wall to DC plug ", dc_gap(), "   tie to DC plug ",
             dc_tie_gap(), "   plate web at DC hole ", dc_web(),
             "   LED window to collar ", led_margin()));
    echo(str("FIT       loosen the left and centre screws by >= ", backout(),
             " mm, slide the plate up onto them, retighten. Heads end ", PAD_T,
             " mm further out than before."));
    echo(str("LOGO      Stoatworks mark ", LOGO_W, " x ", LOGO_H, " at (",
             logo_cx(), ", ", logo_cz(), "), ", LOGO_RAISE, " proud;  plate face round it ",
             logo_room_x(), " each side, ", logo_room_z(), " above and below"));
    echo("PARTS guard gauge guard_body logo");

    assert(plate_x0() > -SCREW_EDGE_X, "plate overhangs the chassis left end");
    assert(plate_z1() < SCREW_TOP_Z, "plate stands above the panel top");
    assert(plate_z0() > -SCREW_BOTTOM_Z, "plate hangs below the panel bottom");
    assert(collar_top() < plate_z1(), "collar stands above the plate - and the chassis top");
    assert(collar_bot() > plate_z0(), "collar hangs below the plate");
    assert(plate_x0() < -(SCREW_HEAD_D / 2 + HEAD_CLR) - 1,
           "less than 1 mm of plate outboard of the left screw head");
    assert(plate_x1() > SCREW_PITCH + SCREW_HEAD_D / 2 + HEAD_CLR + 1,
           "less than 1 mm of plate outboard of the centre screw head");
    assert(dc_gap() >= 1.0, "collar wall within 1 mm of the DC plug");
    assert(dc_tie_gap() >= 1.0, "tie strap within 1 mm of the DC plug");
    assert(dc_web() >= 1.0, "DC hole cuts into the collar wall");
    assert(led_margin() >= 0.2, "LED window runs into the collar wall");
    assert(RING_L >= PLATE_T + 2, "ring ends less than 2 mm past the plate");
    assert(saddle_top() < plug_top() - PLUG_R,
           "saddle walls reach the overmould's top corners: the tie rides on them, not the plug");
    assert(wall_reach() >= 2, "saddle walls end near the plug's axis: little sideways hold");
    assert(SADDLE_CLR <= 0.2, "saddle floor far under the overmould: the tie will lever the socket");
    assert(SADDLE_SIDE_CLR >= PLUG_CLR + 0.1,
           "saddle walls within 0.1 mm of the ring's bore plane: CGAL leaves zero-area slivers");
    assert(band_wall_t() >= 1.0, "under 1 mm of wall left under the band");
    assert(band_floor_t() >= 1.0, "under 1 mm of floor left under the band");
    assert(TIE_W <= BAND_W - 0.6, "drawn tie barely fits its band");
    assert(LIP_L >= BAND_D + 1.0, "under 1 mm of flat lip behind the band's ramp");
    assert(plug_past_band() >= 2,
           "overmould ends within 2 mm of the band: the tie lands on the boot");
    assert(tie_bot() > -SCREW_BOTTOM_Z, "tie strap hangs below the panel bottom");
    assert(PAD_T >= 1.2, "pad under the screw heads too thin to clamp");
    assert(PAD_T < PLATE_T, "counterbore has no depth");
    assert(logo_room_x() >= LOGO_CLR, "mark crowds the DC hole or the centre screw's head channel");
    assert(logo_room_z() >= LOGO_CLR, "mark runs off the plate's top or bottom edge");
    assert(LOGO_SINK > 0 && LOGO_SINK < PLATE_T,
           "mark's foot not buried in the plate (a loose part), or through it");
}
else if (PART == "section") world() difference() {
    // preview only: the assembly cut on the collar axis, to see the ring, the
    // saddle floor under the overmould and the tie across its top
    union() {
        color("Silver", 0.9) digiface_solid();
        color("SteelBlue") guard();
        color("Orange") { tie(); tie_head(); }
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
    color("Orange") { tie(); tie_head(); }
    color("Black", 0.5) usb_plug();
    color("DimGray", 0.5) dc_plug();
    color("Gold") screws_fitted();
}
