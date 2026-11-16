// gauge.scad — PRINT THIS FIRST. A thin copy of the guard's plate with a stub
// of collar, in a few grams and a few minutes.
//
// Loosen the left and centre rear screws, slide it on, nip them up, and look:
//   - do both slots land on their screws without forcing? (SCREW_PITCH)
//   - is the stub of collar centred on the USB socket, and does your plug go
//     through it with an even gap all round? (USB_X, USB_Z, PLUG_W, PLUG_H)
//   - does the DC plug go through its hole and lock? (DC_X, DC_Z, DC_PLUG_D)
//   - can you see the LED? (LED_X, LED_Z)
//   - does the plate stay inside the panel edges? (SCREW_EDGE_X, SCREW_*_Z)
// It does not test the tie band or the saddle floor: those need the guard.

module gauge() {
    difference() {
        union() {
            along_y(GAUGE_T) plate_2d();
            along_y(GAUGE_RING_L) collar_2d();
        }
        translate([0, -1, 0]) along_y(GAUGE_RING_L + 2) bore_2d();
        for (x = screw_xs())
            translate([0, -1, 0]) along_y(GAUGE_T + 2)
                u_slot(x, SCREW_SLOT_W, plate_z0(), SLOTS_OPEN);
        translate([0, -1, 0]) along_y(GAUGE_T + 2)
            translate([LED_X, LED_Z]) circle(d = LED_WIN_D);
        translate([0, -1, 0]) along_y(GAUGE_T + 2)
            translate([DC_X, DC_Z]) circle(d = DC_PLUG_D + 2 * DC_CLR);
    }
}
