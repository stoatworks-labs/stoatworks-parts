// README and website pictures, from the STLs. Run ./previews.sh.
//   view = "wound":   the reel with a cable wound on and locked off
//   view = "parts":   the two pieces as they print, side by side
//   view = "face":    the front face, with the mark
//   view = "section": cut through the middle, to show the snap
// Both STLs are in print pose, outer face down. Assembled, the core piece
// stays put and the front piece turns over onto it: its outer face is at z 16.

view = "wound";
pale  = [0.86, 0.86, 0.84];
navy  = [14, 41, 66] / 255;
cable = [0.13, 0.13, 0.14];
V = "mic_cable_reel_v0.1";
H = 16;              // overall height, assembled
cd = 2.2;            // cable

module core()  color(pale) import(str(V, "-core.stl"), convexity = 10);
module front() { color(pale) import(str(V, "-body.stl"), convexity = 10);
                 color(navy) import(str(V, "-logo.stl"), convexity = 10); }
module reel()  { core(); translate([0, 0, H]) mirror([0, 0, 1]) front(); }

// four layers of four turns, then out through the short slit at 90 degrees
module wound() color(cable) {
    for (layer = [0:3], turn = [0:3])
        translate([0, 0, 3 + cd/2 + 0.1 + turn*cd])
            rotate_extrude($fn = 96) translate([14 + cd/2 + layer*cd, 0]) circle(d = cd, $fn = 16);
    pts = [[22.6, 60, 11.9], [22.3, 80, 13.5], [21, 90, 14.5], [27, 90, 14.5],
           [33, 92, 14.0], [40, 100, 12], [46, 112, 9]];
    for (i = [0:len(pts) - 2]) hull() for (p = [pts[i], pts[i + 1]])
        translate([p[0]*cos(p[1]), p[0]*sin(p[1]), p[2]]) sphere(d = cd, $fn = 16);
}

if (view == "wound")   { reel(); wound(); }
if (view == "parts")   { translate([-32, 0, 0]) core(); translate([32, 0, 0]) front(); }
if (view == "face")    rotate([0, 0, 202.5]) rotate([180, 0, 0]) front();   // as seen from outside
if (view == "section") intersection() { reel(); translate([-40, 0, -1]) cube([80, 40, 20]); }
