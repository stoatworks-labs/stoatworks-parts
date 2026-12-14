// README and website pictures, from the STLs. Run ./previews.sh.
//   view = "stand":  the stand standing up, logo in navy
//   view = "rig":    two stands holding a pair of 15 mm rods
//   view = "under":  tipped back to show the lockup under the arch
// The STLs are in their print pose: the side profile in XY (+Y up when
// standing) extruded along +Z, so rotate([90, 0, 0]) stands it up with the
// rods running along Y.

view = "stand";
pale = [0.86, 0.86, 0.84];
navy = [14, 41, 66] / 255;

module stand() rotate([90, 0, 0]) {
    color(pale) import("rod_rest_15mm_v0.1-body.stl", convexity = 10);
    color(navy) import("rod_rest_15mm_v0.1-logo.stl", convexity = 10);
}
module rods(len = 300) color([0.62, 0.63, 0.66])
    for (x = [-30, 30]) translate([x, 40, 60]) rotate([90, 0, 0]) cylinder(d = 15, h = len, $fn = 64);

if (view == "stand") stand();
if (view == "rig") { stand(); translate([0, -200, 0]) stand(); rods(); }
if (view == "under") rotate([-100, 0, 0]) stand();
