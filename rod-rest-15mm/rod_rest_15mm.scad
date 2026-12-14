// Rod Rest 15 - a bench stand for 15 mm LWS camera rod rigs,
// with a snap-in retaining clip over each rod. Stoatworks.
//
// Original design. The only inputs taken from elsewhere are the industry
// standard rod size and spacing (15 mm rods on 60 mm centres).
//
// Printed lying flat: the 2D side profile below is extruded by `depth`, so the
// clip finger bends in the plane of the layers (strongest orientation) and the
// part needs no supports. Material: PETG.
//
// How the clip works: each seat is a cup that carries the rig's weight. On the
// inner side (towards the other rod) a rigid post rises straight up past the
// top of the rod; on the outer side a slender finger rooted in the deck carries
// a hook that overlaps the rod by `clip_grip`. Push the rig down: the rod rides
// down the post and cams the outer finger aside on its lead-in chamfer, which
// clicks back over it. The post stops the rod moving inwards, the hook stops it
// lifting. Pull up firmly (or ease the outer lip outward with a thumb) to lift
// it out.
//
// Why the inner side has no hook: the rig holds both rods 60 mm apart, so a
// rod can't step sideways round a rigid hook - both would have to move out at
// once. So the post is a straight wall, and only the outer fingers flex.
//
// Branding: the Stoatworks mark under each rod on the face that is on top in
// print, and the website lockup (mark, STOATWORKS / LABS) on the flat underside
// of the arch. Both raised `logo_raise`, their feet sunk `logo_sink` so the
// part stays one body. The artwork is stoatworks_logo.scad, written by
// make_logo.py at its print size: re-run that to change the logo sizes.
//
// All dimensions in mm.

include <stoatworks_logo.scad>

/* [Rods] */
rod_d       = 15;    // rod diameter
rod_spacing = 60;    // rod centre to centre (15 mm LWS standard)
rod_height  = 60;    // floor to rod centre
clearance   = 0.2;   // radial clearance between rod and seat

/* [Clip] */
clip_grip   = 2.0;   // outer hook overlap on the rod = finger deflection when it clicks in
finger_t    = 2.4;   // finger thickness: thicker = firmer click
finger_len  = 21;    // free length of each finger, deck to hook head
seat_wall   = 3.2;   // wall of the cup under the rod
finger_gap  = 3.0;   // slot between cup and finger (keep >= 2 * void_round)
lead_in     = 30;    // lead-in chamfer angle from vertical, hook and post
head_top    = 12.5;  // top of the finger heads and posts above the rod centre
neck_out    = 8.5;   // outer face of the neck under the cup (room for the mark)

/* [Frame] */
depth       = 18;    // print height = length along the rods
deck_t      = 10;    // deck under the seats
leg_w       = 10;    // leg width
foot_x      = 97;    // centre of each foot from the middle
foot_len    = 26;
foot_h      = 7;

/* [Branding] */
branding    = true;
logo_raise  = 0.5;   // how far the logos stand proud
logo_sink   = 0.3;   // how far their feet go into the part
clip_mark_y = -14.6; // centre of each clip mark, relative to the rod centre

/* [Finish] */
fillet      = 2;     // fillet in inside corners of the frame
round_out   = 0.8;   // rounding on outside corners
void_round  = 1.4;   // fillet at the roots of the fingers
edge_soft   = 0.3;   // final softening of every corner (hook tips included)

/* [Output] */
part = "stand";  // [stand, body, logo, profile]

/* [Hidden] */
$fn = 128;

// ---- derived ---------------------------------------------------------------
rb        = rod_d / 2 + clearance;          // seat bore radius
ring_r    = rb + seat_wall;                 // cup outer radius
bar_in    = ring_r + finger_gap;            // finger inner face (from rod axis)
bar_out   = bar_in + finger_t;              // finger outer face, and post width
lip_x     = bar_out + 1.2;                  // thumb lip on the finger head
lip_y     = head_top - 5.5;
tip_x     = rod_d / 2 - clip_grip;          // hook tip, from rod axis
tip_y     = sqrt(rb * rb - tip_x * tip_x) + 0.8;  // top of the tip's vertical land
head_x    = tip_x + (head_top - tip_y) * tan(lead_in);
wall_top  = tip_y + 1.5;                    // post face is vertical up to here
post_x    = rb + (head_top - wall_top) * tan(lead_in);
head_bot  = 1.0;                            // underside of the finger head
ring_top  = head_bot - finger_gap - 0.2;    // where the cup ends, below the equator
deck_loc  = head_bot - finger_len;          // deck top, relative to the rod axis
deck_top  = rod_height + deck_loc;
deck_bot  = deck_top - deck_t;
deck_half = rod_spacing / 2 + 2;
xs        = [-1, 1];                        // cradle sides; outer is away from 0

assert(deck_bot > 15, "rod_height too low for the deck");
assert(finger_gap >= 2 * void_round, "finger_gap must survive the root fillet");
assert(tip_x < rod_d / 2, "clip_grip must be positive");
assert(neck_out <= bar_in - 2 * void_round, "neck_out leaves no slot");

echo(str("outer hook overlaps the rod by ", clip_grip, " mm; bore ", 2 * rb,
         " mm; deck ", deck_bot, "-", deck_top, " mm; overall width ",
         2 * (foot_x + foot_len / 2), " mm; height ", rod_height + head_top, " mm"));

// ---- 2D helpers ------------------------------------------------------------
module round_convex(r) { offset(r = r) offset(delta = -r) children(); }
module fillet_concave(r) { offset(r = -r) offset(delta = r) children(); }

function bz(p, t)  = pow(1 - t, 3) * p[0] + 3 * pow(1 - t, 2) * t * p[1]
                   + 3 * (1 - t) * t * t * p[2] + pow(t, 3) * p[3];
function bzd(p, t) = 3 * pow(1 - t, 2) * (p[1] - p[0]) + 6 * (1 - t) * t * (p[2] - p[1])
                   + 3 * t * t * (p[3] - p[2]);
function bzn(p, t) = let(d = bzd(p, t)) [-d[1], d[0]] / norm(d);

module thick_bezier(p, w, n = 48) {
    polygon(concat(
        [for (i = [0:n])     bz(p, i / n) + bzn(p, i / n) * w / 2],
        [for (i = [n:-1:0])  bz(p, i / n) - bzn(p, i / n) * w / 2]));
}

// ---- cradle (local coordinates: origin on the rod axis, outer side is +x) --
module cradle_envelope() {
    // outer: flexing finger with hook and thumb lip
    polygon([[0, deck_loc - 5], [bar_out, deck_loc - 5],
             [bar_out, lip_y], [lip_x, lip_y + 1.2], [lip_x, head_top],
             [head_x, head_top], [tip_x, tip_y], [tip_x, 0], [0, 0]]);
    // inner: rigid post, a straight wall up past the top of the rod
    polygon([[0, deck_loc - 5], [-bar_out, deck_loc - 5], [-bar_out, head_top],
             [-post_x, head_top], [-rb, wall_top], [-rb, 0], [0, 0]]);
}

// The cup and its neck: what stays solid between the bore and the outer slot.
module seat() {
    intersection() {
        circle(r = ring_r);
        translate([-50, -50]) square([100, 50 + ring_top]);
    }
    translate([-1, deck_loc - 1]) square([neck_out + 1, -deck_loc - 4]);
}

// The slot that frees the outer finger from the cup, with filleted roots.
module finger_slot() {
    round_convex(void_round) difference() {
        translate([0, deck_loc]) square([bar_in, head_bot - deck_loc]);
        seat();
    }
}

// ---- frame (global coordinates: y up from the floor) ------------------------
module frame() {
    // The deck runs between the leg roots; each leg leaves it tangentially.
    translate([-deck_half, deck_bot]) square([2 * deck_half, deck_t]);
    mid = deck_top - deck_t / 2;
    for (s = [-1, 1]) scale([s, 1]) {
        leg = [[deck_half, mid], [foot_x - 30, mid],
               [foot_x - 6, mid * 0.6], [foot_x, foot_h]];
        thick_bezier(leg, leg_w);
        // foot: flat sole blended into the end of the leg
        hull() {
            translate([foot_x - foot_len / 2, 0]) square([foot_len, 2]);
            translate([foot_x, 0]) square([foot_len / 2, foot_h]);
            translate(leg[3]) circle(r = leg_w / 2);
        }
    }
}

module at_cradles() {
    for (s = xs) translate([s * rod_spacing / 2, rod_height]) scale([s, 1]) children();
}

module profile() {
    round_convex(edge_soft) difference() {
        round_convex(round_out) fillet_concave(fillet) union() {
            frame();
            at_cradles() cradle_envelope();
        }
        at_cradles() { circle(r = rb); finger_slot(); }
    }
}

// ---- branding ----------------------------------------------------------------
// Drawn unmirrored, so both read correctly: the clip marks from the side that is
// on top in print, the lockup when the stand is tipped back to show its underside.
module clip_marks_2d() {
    for (s = xs) translate([s * rod_spacing / 2, rod_height + clip_mark_y]) sw_clip_mark();
}

module logos(sink) {
    translate([0, 0, depth - sink]) linear_extrude(logo_raise + sink) clip_marks_2d();
    translate([0, deck_bot + sink, depth / 2]) rotate([90, 0, 0])
        linear_extrude(logo_raise + sink) sw_lockup();
}

module body() linear_extrude(height = depth) profile();

// ---- output ----------------------------------------------------------------
if (part == "profile") profile();
else if (part == "body") body();
else if (part == "logo") logos(0);
else if (branding) union() { body(); logos(logo_sink); }
else body();
