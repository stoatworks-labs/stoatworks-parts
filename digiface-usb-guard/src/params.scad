// params.scad — every dimension in the design. Nothing else holds a number.
//
// Coordinate frame is the DRAWING frame: the Digiface Dante's rear panel seen
// from behind, the way RME's rear render shows it, so every number below reads
// straight off that picture.
//   x = 0 is the axis of the LEFT rear-panel screw, +x toward the centre screw
//   y = 0 is the rear panel's outer face, +y rearward, away from the unit
//   z = 0 is the line through the three rear-panel screws, +z up
//
// THAT FRAME IS LEFT-HANDED. With y out of the panel and z up, OpenSCAD's +x
// runs to the LEFT of someone standing behind the unit, not the right. Built
// as drawn, every part is the mirror image of what fits - the first preview
// showed the hood on the wrong side of its screws. case.scad therefore passes
// every exported part and the assembly through world() = mirror([1,0,0]).
// The probes need no mirror: they intersect parts with hardware drawn in the
// same frame, and a volume does not care about handedness. Anything you add
// that is not symmetric (text, a key) must go through world() too.
//
// The guard hangs off two of those screws, so every feature is placed from a
// screw, not from the chassis edge. The parts are rotated into their print
// orientation only at export, in case.scad.
//
// ===========================================================================
// READ THIS BEFORE YOU PRINT ANYTHING
// ===========================================================================
//
// RME publish the chassis size and nothing else about the rear panel. Every
// position below is [DERIVED] from RME's own product render, scaled by the
// published 170 mm width - see docs/reference-digiface-dante.md and
// docs/measure_rear.py, which reproduces each number. A render is not a
// drawing: expect +/-0.5 mm.
//
// The USB plug is worse: it is whatever cable you use, and nothing about it is
// published at all. PLUG_* are [ASSUMED] placeholders and the two tagged
// [MEASURE ME] are the ones the fit depends on. Measure your cable, change
// them, and print PART="gauge" before the guard.

PART_QUALITY = 1;        // 0 = fast preview, 1 = final render

$fs = (PART_QUALITY == 1) ? 0.3 : 1.5;
$fa = (PART_QUALITY == 1) ? 4   : 12;

// ===========================================================================
// 1. THE DIGIFACE DANTE - published
// ===========================================================================
//
// Source: Digiface Dante User's Guide (dface_dante_e.pdf), ch. 24 Technical
// Specifications, p66: "Dimensions (WxHxD): 170 x 26 x 84 mm". Read out of
// the PDF's own text layer.

DD_W = 170.0;            // [PUBLISHED] width
DD_H = 26.0;             // [PUBLISHED] height
DD_D = 84.0;             // [PUBLISHED] depth

// ===========================================================================
// 2. THE REAR PANEL - derived from RME's render
// ===========================================================================
//
// Source: Digiface-Dante-C.png (1000 x 351), RME's front/rear render, the
// image on rme-audio.de/digiface-dante.html. Panel 762 px = 170 mm ->
// 4.482 px/mm. The same render measures the panel 25.66 mm tall against the
// published 26, so the scale holds to about 1.3 %. docs/measure_rear.py
// prints this block. A second RME render (800 x 800 rear view) agreed with
// every number to within 0.6 mm by eye.

SCREW_EDGE_X   = 7.12;   // [DERIVED] left screw axis in from the chassis left edge (right screw: 7.39)
SCREW_PITCH    = 77.78;  // [DERIVED] left screw to centre screw (centre to right: 77.72)
SCREW_TOP_Z    = 21.13;  // [DERIVED] panel top edge above the screw line
SCREW_BOTTOM_Z = 4.53;   // [DERIVED] screw line above the panel bottom edge
SCREW_HEAD_D   = 5.7;    // [DERIVED] head diameter - the dark ring round each cross
SCREW_HEAD_H   = 2.0;    // [ASSUMED] pan head height - probe only
SCREW_SHANK_D  = 3.0;    // [ASSUMED] M3: a 5.7 mm pan head is M3, M2.5 heads are 4.5-5.0

USB_X = 25.46;           // [DERIVED] USB 3 socket centre - centre of its 12.9 x 13.4 frame
USB_Z = 8.86;            // [DERIVED]
USB_FRAME_W = 12.9;      // [DERIVED] socket frame on the panel - preview only
USB_FRAME_H = 13.4;      // [DERIVED]

DC_X = 43.45;            // [DERIVED] DC socket axis - centre of the round bore, which sits
DC_Z = 9.01;             // [DERIVED]   high in its square frame

LED_X = 13.01;           // [DERIVED] status LED centre
LED_Z = 7.17;            // [DERIVED]
LED_D = 3.0;             // [ASSUMED] a 3 mm LED; the render's green dot is 3.6 with its halo

// The manual (p7) also lists "a hook to remove strain from the connectors" on
// the rear. Neither RME render shows one. If your unit has one, it is not in
// this model and the probe cannot see it.

// ===========================================================================
// 3. THE PLUGS - assumed. Measure your own cable.
// ===========================================================================

PLUG_W      = 15.0;      // [ASSUMED][MEASURE ME] USB-B overmould width, side to side
PLUG_H      = 17.0;      // [ASSUMED][MEASURE ME] overmould height
PLUG_R      = 2.0;       // [ASSUMED] overmould corner radius
PLUG_L      = 30.0;      // [ASSUMED] rigid overmould length, front face to where the boot starts.
                         // Only has to reach past the tie band - see the checks
PLUG_FACE_Y = 0.5;       // [ASSUMED] panel to overmould front face with the plug fully home
BOOT_D      = 8.0;       // [ASSUMED] boot diameter just behind the overmould - probe only
BOOT_L      = 15.0;      // [ASSUMED] probe only
CABLE_D     = 5.5;       // [ASSUMED] probe only

DC_PLUG_D   = 11.0;      // [ASSUMED] largest diameter of the locking DC plug - its collar
DC_PLUG_L   = 25.0;      // [ASSUMED] probe only

// The cable tie the collar is drawn with, for the probe, the checks and the
// pictures. Any tie from 2.5 to 4.8 mm wide fits the band; these are a
// standard 3.6 mm one.
TIE_W       = 3.6;       // [ASSUMED] strap width
TIE_T       = 1.2;       // [ASSUMED] strap thickness
TIE_HEAD    = [6.0, 6.5, 4.5];   // [ASSUMED] head: along the plug, across it, height

// ===========================================================================
// 4. THE GUARD - design choices
// ===========================================================================

PLUG_CLR    = 0.4;       // per side, overmould in the collar
COLLAR_WALL = 2.0;
COLLAR_R_OUT = 2.0;      // collar outside corner radius
PLATE_T     = 3.0;       // backplate thickness
PLATE_R     = 2.0;       // backplate corner radius
PAD_T       = 1.6;       // plate left under each screw head - the screws come out this far
EDGE_MARGIN = 1.5;       // plate end inset from the chassis end (the corner is radiused)
TOP_MARGIN  = 1.0;       // plate top below the panel top edge
BOT_MARGIN  = 0.8;       // plate bottom above the panel bottom edge

SCREW_SLOT_W = 3.4;      // M3 clearance
HEAD_CLR    = 0.6;       // per side round the head in its counterbore channel
SLOTS_OPEN  = 1;         // 1 = slots open at the bottom edge: loosen the screws, slide the plate up
                         // 0 = closed holes: take the screws out

LED_WIN_D   = 4.0;       // window over the status LED
DC_CLR      = 0.5;       // per side round the DC plug where it passes the plate

// The collar: a closed ring round the front of the overmould, then an
// open-topped saddle that a cable tie goes round. The ring and the saddle's
// walls stop the plug being levered; the tie, cinched over the overmould's top
// face, clamps it onto the saddle floor so a pull goes into the guard.
RING_L      = 6.0;       // closed ring, panel face to its rear edge (the plate is its first PLATE_T)
BAND_W      = 5.0;       // tie band, along the plug: a 2.5 to 4.8 mm tie
BAND_D      = 0.8;       // band recessed into the saddle's side walls and floor
LIP_L       = 2.0;       // saddle behind the band, its front edge a 45 degree ramp: keeps the tie on
SADDLE_CLR  = 0.1;       // overmould to saddle floor. Small on purpose: whatever gap is here, the
                         // cinched tie pulls the plug down through it and levers the socket
SADDLE_SIDE_CLR = 0.5;   // per side, overmould between the saddle walls. Not PLUG_CLR: see saddle_cut_2d()
SADDLE_DROP = 0.5;       // saddle walls stop this far below the overmould's top corner radius,
                         // so the tie bears on the overmould's top face, not on the walls

GAUGE_T      = 1.2;      // gauge plate
GAUGE_RING_L = 6.0;      // gauge's stub of collar

// The Stoatworks mark, raised on the plate's rear face in the bay between the
// DC hole and the centre screw's head channel. src/stoatworks_mark.scad is
// generated at this width by ~/Projects/3d-print/stoatworks-remixes/logo.py:
//   python -I logo.py scad solid 18 <this dir>/stoatworks_mark.scad
// The solid style reads down to about 8 mm; the line style needs 45 mm. If you
// change the size, regenerate it and copy its header's size into LOGO_W/H.
LOGO_W      = 17.91;     // the generated mark's size, from its header line
LOGO_H      = 13.81;
LOGO_RAISE  = 0.5;       // proud of the plate face: two or three layers
LOGO_SINK   = 0.3;       // buried in the plate, so mark and plate are one body
LOGO_CLR    = 2.0;       // least plate face kept round the mark

// ===========================================================================
// 5. DERIVED - functions only, no new numbers
// ===========================================================================

function screw_xs()     = [0, SCREW_PITCH];

function bore_w()       = PLUG_W + 2 * PLUG_CLR;
function bore_h()       = PLUG_H + 2 * PLUG_CLR;
function bore_r()       = PLUG_R + PLUG_CLR;
function collar_w()     = bore_w() + 2 * COLLAR_WALL;
function collar_h()     = bore_h() + 2 * COLLAR_WALL;
function collar_r()     = COLLAR_R_OUT;
function collar_top()   = USB_Z + collar_h() / 2;
function collar_bot()   = USB_Z - collar_h() / 2;

function plug_top()     = USB_Z + PLUG_H / 2;
function plug_bot()     = USB_Z - PLUG_H / 2;

// Along the plug: ring, then band, then lip.
function band_y0()      = RING_L;
function band_y1()      = RING_L + BAND_W;
function collar_l()     = band_y1() + LIP_L;
function tie_y()        = band_y0() + (BAND_W - TIE_W) / 2;    // the drawn tie, centred in the band

// The saddle, across the plug.
function saddle_top()   = plug_top() - PLUG_R - SADDLE_DROP;     // walls' top edge
function saddle_floor() = plug_bot() - SADDLE_CLR;               // floor's top face
function band_floor_t() = saddle_floor() - collar_bot() - BAND_D; // floor left under the band
function saddle_w()     = PLUG_W + 2 * SADDLE_SIDE_CLR;          // between the saddle walls
function band_wall_t()  = (collar_w() - saddle_w()) / 2 - BAND_D; // side wall left under the band
function wall_reach()   = saddle_top() - USB_Z;                   // saddle walls above the plug's axis

function plate_x0()     = -SCREW_EDGE_X + EDGE_MARGIN;
function plate_x1()     = SCREW_PITCH + SCREW_EDGE_X - EDGE_MARGIN; // mirror of x0 about the centre screw
function plate_z0()     = -SCREW_BOTTOM_Z + BOT_MARGIN;
function plate_z1()     = SCREW_TOP_Z - TOP_MARGIN;

// Where the drawn tie ends up. Its strap lies in the band on the walls and
// under the floor; its head is drawn on top, over the overmould.
function tie_x_out()    = collar_w() / 2 - BAND_D + TIE_T;       // strap's outside, from the axis
function tie_bot()      = collar_bot() + BAND_D - TIE_T;          // strap's underside
function tie_head_top() = plug_top() + TIE_T + TIE_HEAD[2];

// Clearances the checks report and assert on.
function dc_gap()       = (DC_X - DC_PLUG_D / 2) - (USB_X + collar_w() / 2);
function dc_tie_gap()   = (DC_X - DC_PLUG_D / 2) - (USB_X + tie_x_out());
function dc_web()       = (DC_X - DC_PLUG_D / 2 - DC_CLR) - (USB_X + collar_w() / 2);
function led_margin()   = (USB_X - collar_w() / 2) - (LED_X + LED_WIN_D / 2);
function plug_past_band() = PLUG_FACE_Y + PLUG_L - band_y1();      // overmould behind the band
function backout()      = PAD_T + 0.5;                           // loosen each screw at least this far

// The mark is centred in the bay of plain plate face between the DC hole and
// the centre screw's head channel, and on the plate's height.
function logo_bay_x0()  = DC_X + DC_PLUG_D / 2 + DC_CLR;                 // DC hole edge
function logo_bay_x1()  = SCREW_PITCH - (SCREW_HEAD_D / 2 + HEAD_CLR);   // head channel edge
function logo_cx()      = (logo_bay_x0() + logo_bay_x1()) / 2;
function logo_cz()      = (plate_z0() + plate_z1()) / 2;
function logo_room_x()  = (logo_bay_x1() - logo_bay_x0() - LOGO_W) / 2;  // each side
function logo_room_z()  = (plate_z1() - plate_z0() - LOGO_H) / 2;        // above and below
