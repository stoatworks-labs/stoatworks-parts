// gate.scad — the plate that drops into the hood behind the USB overmould.
//
// Modelled seated, in the device frame. Its notch straddles the boot; the
// overmould's back face meets the gate either side of the notch and cannot
// back out more than GATE_GAP. Lift the tab to unplug.
//
// The two legs either side of the notch flex inward to let a bump on each
// outer edge past the groove walls, and spring out into the dimples at the
// bottom: that is the click that keeps it from rattling up.

module gate_2d() {
    difference() {
        union() {
            // body: groove floor up through the top-wall slot
            translate([USB_X - gate_hw(), gate_z0()])
                square([2 * gate_hw(), tab_z0() - gate_z0() + 0.01]);
            // finger tab, as wide as the hood, standing clear above it
            hull() {
                translate([USB_X - hood_w() / 2, tab_z0()]) square([hood_w(), 0.01]);
                for (s = [-1, 1])
                    translate([USB_X + s * (hood_w() / 2 - TAB_R), gate_z1() - TAB_R])
                        circle(r = TAB_R);
            }
            // detent bumps
            for (s = [-1, 1])
                translate([USB_X + s * detent_x(), detent_z()]) circle(r = DETENT_R);
        }
        // the notch the boot sits in, open at the bottom
        hull() {
            translate([USB_X, USB_Z]) circle(d = notch_w());
            translate([USB_X - notch_w() / 2, gate_z0() - 1]) square([notch_w(), 1]);
        }
    }
}

module gate() {
    translate([0, gate_y(), 0]) along_y(GATE_T) gate_2d();
}
