// README and website pictures. Run ./previews.sh (after ./build.sh).
//   view = "fitted":  on a stand-in Digiface rear, plugs in, tie cinched
//   view = "guard":   the guard on its own, as fitted
//   view = "logo":    the mark on the plate
//   view = "section": cut down the collar's axis: ring, saddle floor, tie
//   view = "cut_<piece>": one piece of the section, cut; previews.sh renders
//                    these to build/ with CGAL, because the preview's own
//                    difference() fell back to drawing the cutter, uncut
//
// Three things about OpenSCAD's preview shape this file:
// - The printed parts come from the committed STLs, turned back from their
//   print orientation by rotation alone. Drawing them from the sources needs
//   world()'s mirror, and a mirrored face can come out unlit.
// - The unit's hardware is symmetric about each feature's own axis, so it is
//   shifted into the real frame (at()), not mirrored, for the same reason.
// - Its key light moves with the camera and comes from the picture's lower
//   left, so a face that points to the right in the picture comes out dark
//   grey. previews.sh looks at the plate from behind and to its right.
// Colours as the other parts' renders: a pale body and a navy mark.

include <src/params.scad>
include <src/lib.scad>
include <src/guard.scad>
include <src/digiface.scad>

view = "fitted";

pale  = [0.86, 0.86, 0.84];
navy  = [14, 41, 66] / 255;
unit  = [0.42, 0.43, 0.45];   // a stand-in: the chassis box only, not RME's styling
plug  = [0.08, 0.08, 0.08];
metal = [0.78, 0.78, 0.80];
nylon = [0.93, 0.91, 0.84];   // a natural nylon tie, so it reads against the black plug

STEM = "digiface_usb_guard_v0.2";

// print orientation = rotate([90,0,0]) mirror([1,0,0]) drawing; the mirror is
// already in the STLs, so only the rotation is undone here
module from_print() rotate([-90, 0, 0]) children();

module body_p() from_print() import(str(STEM, "-body.stl"), convexity = 10);
module logo_p() from_print() import(str(STEM, "-logo.stl"), convexity = 10);

// Drawing frame -> real frame for a part symmetric about x = c: a shift by -2c.
module at(c) translate([-2 * c, 0, 0]) children();

module unit_p() translate([-(DD_W - SCREW_EDGE_X), -DD_D, -SCREW_BOTTOM_Z])
    cube([DD_W, DD_D, SCREW_BOTTOM_Z + SCREW_TOP_Z]);
module led_p()  at(LED_X) translate([0, -0.01, 0]) along_y(0.2) translate([LED_X, LED_Z]) circle(d = LED_D);
module usb_p()  at(USB_X) usb_plug();
module dc_p()   at(DC_X) dc_plug();
// the tie needs guard.scad's band section; it is symmetric about the plug's axis
module tie_p()  at(USB_X) { tie(); tie_head(); }
module screws_p() for (x = screw_xs()) at(x)
    translate([x, PAD_T, 0]) rotate([-90, 0, 0]) cylinder(d = SCREW_HEAD_D, h = SCREW_HEAD_H);

module printed() { color(pale) body_p(); color(navy) logo_p(); }

// keeps the real frame's x > -USB_X: the LED side of the collar's axis
module cut() difference() {
    children();
    translate([-USB_X - 300, -DD_D - 1, -50]) cube([300, 300, 100]);
}
module cut_stl(name) import(str("build/_cut_", name, ".stl"), convexity = 10);

if (view == "fitted") {
    color(unit) unit_p(); color("Lime") led_p(); printed();
    color(plug) usb_p(); color([0.2, 0.2, 0.21]) dc_p(); color(metal) screws_p();
    color(nylon) tie_p();
}
else if (view == "guard" || view == "logo") printed();
else if (view == "section") {
    // the mark is on the far side of the cut, so it is not in the section
    color(unit) cut_stl("unit"); color(pale) cut_stl("body");
    color(nylon) cut_stl("tie"); color(plug) cut_stl("plug");
}
else if (view == "cut_unit") cut() unit_p();
else if (view == "cut_body") cut() body_p();
else if (view == "cut_tie")  cut() tie_p();
else if (view == "cut_plug") cut() usb_p();
