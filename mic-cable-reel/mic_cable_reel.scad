// Radio-mic cable reel ("bobbin") — parametric, two printed parts that snap together.
//
// Use: push the cable into a LONG slit (keyhole sits next to the core) so the
// capsule end is anchored, wind the cable round the core, then press the last
// bit of cable into a SHORT slit at the rim to lock it off. Connector end hangs
// free, or goes into a second short slit.
//
// Parts (both print outer-face-down, no supports):
//   part="A"  flange + hollow core (socket)
//   part="B"  flange + snap spigot
//   part="assembly" for a look only.
//
// MEASURE YOUR CABLE and set cable_d. Typical: lav 1.6–2.0 mm,
// headset 2.0–2.5 mm, fat lav / instrument lead ~3 mm.

include <stoatworks_mark.scad>   // logo.py scad solid 12 (stoatworks-remixes)

part = "assembly";      // "A" | "B" | "logo" | "assembly" | "section" | "cut"

/* [Cable] */
cable_d     = 2.2;      // measured cable diameter
cable_len   = 1500;     // mm of cable to hold (for the capacity check only)
grip        = 0.78;     // slit neck width as a fraction of cable_d (pinch)
seat        = 1.05;     // keyhole diameter as a fraction of cable_d

/* [Reel] */
flange_od   = 56;       // outer diameter of both flanges
flange_t    = 3.0;      // flange thickness (= slit grip length)
core_od     = 28;       // core the cable winds on
channel_w   = 10;       // gap between flanges (winding width)
bore_d      = 14;       // through hole: finger, lanyard, carabiner

/* [Slits] */
n_short     = 8;        // lock-off slits per flange (at the rim)
short_depth = 7;        // from the rim to the keyhole centre
n_long      = 2;        // anchor slits per flange (down to the core)
long_gap    = 1.6;      // keyhole edge stops this far outside the core
mouth       = 1.6;      // lead-in V: mouth width = this × cable_d

/* [Logo] */
logo        = true;     // Stoatworks mark recessed into B's outer (bed) face
logo_depth  = 0.6;      // 3 layers at 0.2
logo_r      = 14.3;     // mark centre radius, between the bore and the slit keyholes
// Sits between B's two long slits (22.5° and 202.5°) and its short ones at 90° and 135°.
// Built as seen from OUTSIDE (the bed face is looked at from below, so mirror x):
// at outside-view angle 67.5° = B-local 112.5°, top of the mark pointing outward.
module logo2d() mirror([1,0,0]) rotate(67.5 - 90) translate([0, logo_r]) stoatworks_mark();
module logo3d() translate([0,0,-eps]) linear_extrude(logo_depth + eps) logo2d();

/* [Snap fit] */
sock_d      = 22;       // spigot socket in part A
fit_clr     = 0.20;     // radial clearance spigot ↔ socket
spig_wall   = 2.0;      // spigot wall (thin = springy fingers)
n_fingers   = 4;
finger_len  = 8;
slot_w      = 1.4;
lip         = 0.45;     // snap lip proud of the spigot
lip_h       = 1.6;
tip_gap     = 0.3;      // spigot tip stops short of A's flange (core top is the datum)

$fn = 96;
eps = 0.01;

// ---------- derived ----------
R        = flange_od/2;
core_r   = core_od/2;
spig_od  = sock_d - 2*fit_clr;
spig_id  = spig_od - 2*spig_wall;
pocket_d = sock_d + 2*lip + 0.4;
pocket_h = tip_gap + lip_h - lip + 0.15;   // lip catch face meets the pocket roof
long_depth = R - (core_r + long_gap + seat*cable_d/2);

assert(spig_id >= bore_d - eps, "spigot bore narrower than bore_d: raise sock_d or thin spig_wall");
assert(core_od - pocket_d >= 4, "core wall round the snap pocket under 2 mm");
assert(long_depth > short_depth + 2, "flange too small for long slits");

// capacity: square-pack estimate, 85 % of the channel area usable
wind_depth = R - core_r - 2;     // keep 2 mm of flange proud of the full reel
turns_per_layer = floor(channel_w / cable_d);
function cap(layer=0, acc=0) =
    (layer+1)*cable_d > wind_depth ? acc
    : cap(layer+1, acc + turns_per_layer * PI * (core_od + (2*layer+1)*cable_d));
capacity = cap() * 0.85;
echo(str("CAPACITY ≈ ", round(capacity), " mm of ", cable_d, " mm cable (asked ", cable_len, ")",
         capacity >= cable_len ? "  OK" : "  TOO SMALL: raise flange_od or channel_w"));

// ---------- 2D: one slit pointing along +x, mouth at the rim ----------
module slit2d(depth) {
    kr  = seat*cable_d/2;
    nw  = grip*cable_d;
    mw  = mouth*cable_d;
    kx  = R - depth;                  // keyhole centre
    vl  = min(2.2, depth*0.4);        // lead-in length
    union() {
        translate([kx, 0]) circle(r=kr, $fn=40);
        translate([kx, -nw/2]) square([R - vl - kx + eps, nw]);
        polygon([[R - vl, -nw/2], [R + 1, -mw/2 - 0.6], [R + 1, mw/2 + 0.6], [R - vl, nw/2]]);
    }
}

module flange(phase=0) {
    linear_extrude(flange_t)
    difference() {
        circle(r=R, $fn=180);
        circle(d=bore_d);
        // long slits evenly spaced; short slits fill the gaps between them
        for (i=[0:n_long-1]) rotate(phase + i*360/n_long) slit2d(long_depth);
        for (i=[0:n_short-1]) rotate(phase + (i+0.5)*360/n_short) slit2d(short_depth);
    }
}

// ---------- part A: flange + core with snap socket ----------
module partA() {
    difference() {
        union() {
            flange(0);
            translate([0,0,flange_t-eps]) cylinder(d=core_od, h=channel_w+eps);
        }
        // through bore
        translate([0,0,-1]) cylinder(d=bore_d, h=flange_t+channel_w+2);
        // socket
        translate([0,0,flange_t]) cylinder(d=sock_d, h=channel_w+1);
        // undercut pocket at the socket foot, 45° roof so it prints
        translate([0,0,flange_t]) cylinder(d=pocket_d, h=pocket_h);
        translate([0,0,flange_t+pocket_h-eps])
            cylinder(d1=pocket_d, d2=sock_d-0.01, h=(pocket_d-sock_d)/2);
        // entry chamfer
        translate([0,0,flange_t+channel_w-0.8]) cylinder(d1=sock_d, d2=sock_d+1.6, h=0.8+eps);
    }
}

// ---------- part B: flange + split spigot with snap lips ----------
module partB() {
    L = channel_w - tip_gap;
    difference() {
        union() {
            flange(180/n_short);      // offset so A and B slits interleave
            translate([0,0,flange_t-eps]) cylinder(d=spig_od, h=L+eps);
            // lip ring near the tip, chamfered both sides (lead-in + 45° catch)
            translate([0,0,flange_t+L-lip_h])
            rotate_extrude() polygon([
                [spig_od/2 - eps, 0],
                [spig_od/2 + lip, lip],
                [spig_od/2 + lip, lip_h - lip*1.6],
                [spig_od/2 - eps, lip_h]]);
        }
        translate([0,0,-1]) cylinder(d=spig_id, h=flange_t+L+2);
        // finger slots
        for (i=[0:n_fingers-1]) rotate(45 + i*360/n_fingers)
            translate([0, -slot_w/2, flange_t+L-finger_len]) cube([spig_od, slot_w, finger_len+1]);
        if (logo) logo3d();
    }
}

// ---------- views ----------
total_h = 2*flange_t + channel_w;

if (part == "A") partA();
else if (part == "B") partB();
else if (part == "logo") intersection() { logo3d(); cylinder(r=R, h=logo_depth); }   // two-colour inlay
else if (part == "cut") {   // flat X-Z cut through the axis, for checking the snap
    color("SteelBlue") projection(cut=true) rotate([-90,0,0]) partA();
    color("Orange") projection(cut=true) rotate([-90,0,0]) translate([0,0,total_h]) mirror([0,0,1]) partB();
}
else if (part == "assembly" || part == "section") {
    intersection() {
        union() {
            color("SteelBlue") partA();
            color("Orange") translate([0,0,total_h]) mirror([0,0,1]) partB();
        }
        if (part == "section") translate([-R-1, 0, -1]) cube([2*R+2, R+1, total_h+2]);
        else cylinder(r=R+1, h=total_h+2);
    }
}
