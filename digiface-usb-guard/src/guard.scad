// guard.scad — the backplate and the hood round the USB plug, one part, with
// the Stoatworks mark on the plate.
//
// The plate sits flat on the rear panel and hangs on the left and centre
// screws. The hood is a rounded tube round the USB overmould: it stops the
// plug being levered sideways or knocked, and its slot takes the gate that
// stops the plug being pulled out.

module plate_2d() {
    rrect_box(plate_x0(), plate_z0(), plate_x1(), plate_z1(), PLATE_R);
}

module hood_2d() { translate([USB_X, USB_Z]) rrect(hood_w(), hood_h(), hood_r()); }
module bore_2d() { translate([USB_X, USB_Z]) rrect(bore_w(), bore_h(), bore_r()); }

// The slot the gate drops into: through the top wall, grooved into the side
// walls and the floor, with a dimple each side for the gate's detent bumps.
module gate_slot_2d() {
    translate([USB_X - groove_hw(), groove_floor()])
        square([2 * groove_hw(), hood_top() + 1 - groove_floor()]);
    for (s = [-1, 1])
        translate([USB_X + s * detent_x(), detent_z()])
            circle(r = DETENT_R + DETENT_CLR);
}

module screw_cuts() {
    for (x = screw_xs()) {
        translate([0, -1, 0]) along_y(PLATE_T + 2)
            u_slot(x, SCREW_SLOT_W, plate_z0(), SLOTS_OPEN);
        // counterbore channel, so the head sits PAD_T off the panel, not PLATE_T
        translate([0, PAD_T, 0]) along_y(PLATE_T)
            u_slot(x, SCREW_HEAD_D + 2 * HEAD_CLR, plate_z0(), SLOTS_OPEN);
    }
}

// The Stoatworks mark, raised on the plate's rear face: the face you see from
// behind, and the top face in print, so it prints with no overhang. It is drawn
// as read in the picture (x right, z up as seen from behind), like every other
// number here, and world() makes the real part; drawn mirrored it would come
// out mirrored. sink buries its foot in the plate so the two weld into one
// body; the "logo" part uses 0, so it sits on the face for a second colour.
module logo(sink = LOGO_SINK) {
    translate([0, PLATE_T - sink, 0]) along_y(LOGO_RAISE + sink)
        translate([logo_cx(), logo_cz()]) stoatworks_mark();
}

module guard() { union() { guard_body(); logo(); } }

module guard_body() {
    difference() {
        union() {
            along_y(PLATE_T) plate_2d();
            along_y(hood_l()) hood_2d();
        }
        translate([0, -1, 0]) along_y(hood_l() + 2) bore_2d();
        // bore mouth chamfer
        hull() {
            translate([0, hood_l() - EXIT_CHAMFER, 0]) along_y(0.01) bore_2d();
            translate([0, hood_l(), 0]) along_y(0.01)
                translate([USB_X, USB_Z])
                    rrect(bore_w() + 2 * EXIT_CHAMFER, bore_h() + 2 * EXIT_CHAMFER,
                          bore_r() + EXIT_CHAMFER);
        }
        translate([0, slot_y0(), 0]) along_y(slot_y1() - slot_y0()) gate_slot_2d();
        screw_cuts();
        translate([0, -1, 0]) along_y(PLATE_T + 2)
            translate([LED_X, LED_Z]) circle(d = LED_WIN_D);
        translate([0, -1, 0]) along_y(PLATE_T + 2)
            translate([DC_X, DC_Z]) circle(d = DC_PLUG_D + 2 * DC_CLR);
    }
}
