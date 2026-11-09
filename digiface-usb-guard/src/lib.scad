// lib.scad — primitives. No project dimensions.

// Rounded rectangle centred on the origin.
module rrect(w, h, r) {
    rr = min(r, w / 2 - 0.01, h / 2 - 0.01);
    if (rr <= 0) square([w, h], center = true);
    else offset(r = rr) square([w - 2 * rr, h - 2 * rr], center = true);
}

// Rounded rectangle by its corners.
module rrect_box(x0, z0, x1, z1, r) {
    translate([(x0 + x1) / 2, (z0 + z1) / 2]) rrect(x1 - x0, z1 - z0, r);
}

// Extrude a 2D shape drawn in (x, z) along device +y, from y = 0 to y = h.
// 2D point (px, pz) at extrusion height e lands at (px, -e, pz) after the
// rotation, so extruding over e = -h..0 gives y = 0..h.
module along_y(h) {
    rotate([90, 0, 0]) translate([0, 0, -h]) linear_extrude(h) children();
}

// A slot from a hole centre straight down past z_bottom - the U-slot that lets
// a part slide onto loosened screws. open = 0 gives a plain hole.
module u_slot(cx, d, z_bottom, open) {
    if (open == 1)
        hull() {
            translate([cx, 0]) circle(d = d);
            translate([cx - d / 2, z_bottom - 1]) square([d, 1]);
        }
    else
        translate([cx, 0]) circle(d = d);
}
