// digiface.scad — models of somebody else's hardware, for the probe and the
// preview. Nothing here is printed.

// The chassis, as a solid behind the panel face (y < 0).
module digiface_solid() {
    translate([-SCREW_EDGE_X, -DD_D, -SCREW_BOTTOM_Z])
        cube([DD_W, DD_D, SCREW_BOTTOM_Z + SCREW_TOP_Z]);
}

// The two screws the guard uses, as they sit once the guard is on: heads on
// the pad face, shanks down the slots.
module screws_fitted() {
    for (x = screw_xs()) {
        translate([x, PAD_T, 0]) rotate([-90, 0, 0])
            cylinder(d = SCREW_HEAD_D, h = SCREW_HEAD_H);
        translate([x, -4, 0]) rotate([-90, 0, 0])
            cylinder(d = SCREW_SHANK_D, h = 4 + PAD_T);
    }
}

// The USB plug as it sits fully home: overmould, boot, cable. The metal shell
// inside the socket is left out on purpose - it is meant to be inside the
// chassis.
module plug_2d() { translate([USB_X, USB_Z]) rrect(PLUG_W, PLUG_H, PLUG_R); }

module usb_plug() {
    translate([0, PLUG_FACE_Y, 0]) along_y(PLUG_L) plug_2d();
    translate([0, PLUG_FACE_Y + PLUG_L, 0]) along_y(BOOT_L)
        translate([USB_X, USB_Z]) circle(d = BOOT_D);
    translate([0, PLUG_FACE_Y + PLUG_L + BOOT_L, 0]) along_y(40)
        translate([USB_X, USB_Z]) circle(d = CABLE_D);
}

// The cable tie, cinched round the band. A cinched strap takes the shortest
// way round what it encloses, which is the convex hull of the band's section
// and the overmould's: on the walls and under the floor it lies in the band,
// and across the top it lies on the overmould. It touches both exactly, so in
// the probe those contacts are zero-volume shells.
module tie_hull_2d() { hull() { band_2d(); plug_2d(); } }

module tie() {
    translate([0, tie_y(), 0]) along_y(TIE_W)
        difference() { offset(r = TIE_T) tie_hull_2d(); tie_hull_2d(); }
}

// Its head, drawn on top over the overmould and just clear of the ring's rear
// face. Real heads are rounder; this is the box they fit in.
module tie_head() {
    translate([USB_X - TIE_HEAD[1] / 2, band_y0() + 0.2, plug_top() + TIE_T])
        cube([TIE_HEAD[1], TIE_HEAD[0], TIE_HEAD[2]]);
}

module dc_plug() {
    along_y(DC_PLUG_L) translate([DC_X, DC_Z]) circle(d = DC_PLUG_D);
    translate([0, DC_PLUG_L, 0]) along_y(30) translate([DC_X, DC_Z]) circle(d = 4);
}

// Preview dressing: the panel features, drawn just proud of the face.
module panel_features() {
    color("RoyalBlue") translate([0, -0.01, 0]) along_y(0.2)
        translate([USB_X, USB_Z]) square([USB_FRAME_W, USB_FRAME_H], center = true);
    color("Lime") translate([0, -0.01, 0]) along_y(0.2)
        translate([LED_X, LED_Z]) circle(d = LED_D);
    color("DimGray") translate([0, -0.01, 0]) along_y(0.2)
        translate([DC_X, DC_Z]) circle(d = 6.5);
}
