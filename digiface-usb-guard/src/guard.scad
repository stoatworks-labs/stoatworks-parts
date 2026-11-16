// guard.scad — the backplate and the collar round the USB plug, one part, with
// the Stoatworks mark on the plate.
//
// The plate sits flat on the rear panel and hangs on the left and centre
// screws. The collar is short: a closed ring round the front of the USB
// overmould, then an open-topped saddle with a recessed band that a cable tie
// goes round. Along the plug, from the panel:
//
//   0 .. RING_L          ring: the full rounded tube, bore 0.4 mm round the overmould
//   RING_L .. band_y1    band: floor and side walls only, recessed BAND_D outside
//   band_y1 .. collar_l  lip: floor and side walls, back to full thickness by a 45 degree ramp
//
// The saddle (band + lip) has no top wall, and its side walls stop below the
// overmould's top corner radius, so a tie wrapped round the band lies on the
// overmould's top face. Cinched, it clamps the overmould onto the saddle
// floor, which sits only SADDLE_CLR under it.

module plate_2d() {
    rrect_box(plate_x0(), plate_z0(), plate_x1(), plate_z1(), PLATE_R);
}

module collar_2d() { translate([USB_X, USB_Z]) rrect(collar_w(), collar_h(), collar_r()); }
module bore_2d()   { translate([USB_X, USB_Z]) rrect(bore_w(), bore_h(), bore_r()); }

// Everything at or below the saddle walls' top edge.
module below_saddle_top_2d() {
    translate([USB_X - collar_w(), collar_bot() - 1])
        square([2 * collar_w(), saddle_top() - collar_bot() + 1]);
}

// The saddle's inside: open to the sky, its floor flat SADDLE_CLR under the
// overmould, its sides SADDLE_SIDE_CLR off it - a little wider than the ring's
// bore, so the ring's rear face has a real 0.1 mm step there. With the two
// sides in one plane, rounding in the 2D maths left them 0.0001 mm apart:
// zero-area triangles on that face, and an STL CGAL could not read back.
module saddle_cut_2d() {
    intersection() {
        hull() {
            translate([USB_X, USB_Z])
                rrect(saddle_w(), PLUG_H + 2 * SADDLE_SIDE_CLR, PLUG_R + SADDLE_SIDE_CLR);
            translate([USB_X - saddle_w() / 2, USB_Z]) square([saddle_w(), collar_h()]);
        }
        translate([USB_X - collar_w(), saddle_floor()]) square([2 * collar_w(), collar_h()]);
    }
}

// The band's section: the saddle recessed BAND_D all round its outside.
module band_2d() {
    difference() {
        intersection() { offset(delta = -BAND_D) collar_2d(); below_saddle_top_2d(); }
        saddle_cut_2d();
    }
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

module collar() {
    // ring
    difference() {
        along_y(RING_L) collar_2d();
        translate([0, -1, 0]) along_y(RING_L + 2) bore_2d();
    }
    // saddle: band and lip, one solid from the ring's rear face. Its outside is
    // the band's recessed outline the whole way back, plus one convex hull that
    // is the lip: a 45 degree ramp up from the band (no overhang in print), then
    // flat. The hull is of the convex outer outline only - a hull of the
    // U-shaped section would fill the bore - and the saddle is cut out after.
    // Nothing here overlaps by a hair: slivers like that made an STL CGAL could
    // not read back.
    difference() {
        intersection() {
            union() {
                translate([0, band_y0(), 0]) along_y(collar_l() - band_y0())
                    offset(delta = -BAND_D) collar_2d();
                hull() {
                    // ends at band_y1, so the ramp runs band_y1 .. + BAND_D: 45 degrees
                    translate([0, band_y1() - BAND_D / 2, 0]) along_y(BAND_D / 2)
                        offset(delta = -BAND_D) collar_2d();
                    translate([0, band_y1() + BAND_D, 0]) along_y(LIP_L - BAND_D)
                        collar_2d();
                }
            }
            translate([0, band_y0(), 0]) along_y(collar_l() - band_y0())
                below_saddle_top_2d();
        }
        translate([0, band_y0() - 1, 0]) along_y(collar_l() - band_y0() + 2)
            saddle_cut_2d();
    }
}

module guard_body() {
    difference() {
        union() {
            along_y(PLATE_T) plate_2d();
            collar();
        }
        translate([0, -1, 0]) along_y(PLATE_T + 2) bore_2d();
        screw_cuts();
        translate([0, -1, 0]) along_y(PLATE_T + 2)
            translate([LED_X, LED_Z]) circle(d = LED_WIN_D);
        translate([0, -1, 0]) along_y(PLATE_T + 2)
            translate([DC_X, DC_Z]) circle(d = DC_PLUG_D + 2 * DC_CLR);
    }
}
