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
// published at all. PLUG_* are [ASSUMED] placeholders and the four tagged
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
PLUG_L      = 30.0;      // [ASSUMED][MEASURE ME] rigid overmould length, front face to where the boot starts
PLUG_FACE_Y = 0.5;       // [ASSUMED] panel to overmould front face with the plug fully home
BOOT_D      = 8.0;       // [ASSUMED][MEASURE ME] boot diameter just behind the overmould
BOOT_L      = 15.0;      // [ASSUMED] probe only
CABLE_D     = 5.5;       // [ASSUMED] probe only

DC_PLUG_D   = 11.0;      // [ASSUMED] largest diameter of the locking DC plug - its collar
DC_PLUG_L   = 25.0;      // [ASSUMED] probe only

// ===========================================================================
// 4. THE GUARD - design choices
// ===========================================================================

PLUG_CLR    = 0.4;       // per side, overmould in the hood bore
HOOD_WALL   = 2.0;
HOOD_R_OUT  = 2.0;       // hood outside corner radius. NOT bore radius + wall: at 4.4 the
                         // rounded corner fell inside the gate slot's floor groove and the
                         // slot broke through the hood bottom - see groove_corner_wall()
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

EXIT_CHAMFER = 1.0;      // bore mouth chamfer, so the cable does not bend over a sharp edge

// The gate: a plate that drops into a slot behind the overmould, with a notch
// the boot sits in. The overmould cannot back out past it.
GATE_T      = 2.5;       // gate thickness
GATE_CLR    = 0.2;       // per side, gate in its slot and grooves
GATE_GAP    = 0.5;       // overmould back face to gate - how far the plug can back out
GATE_BACK   = 3.0;       // hood left behind the slot
GROOVE_D    = 0.8;       // the slot's grooves into the side walls and floor
NOTCH_CLR   = 0.4;       // per side round the boot
TAB_GAP     = 0.6;       // tab underside above the hood top
TAB_H       = 5.0;       // finger tab above the hood
TAB_R       = 2.0;
DETENT_H    = 0.3;       // detent bump interference per side - the click
DETENT_R    = 1.0;
DETENT_UP   = 2.0;       // bump centre above the gate's bottom edge
DETENT_CLR  = 0.1;       // dimple oversize

GAUGE_T      = 1.2;      // gauge plate
GAUGE_RING_L = 6.0;      // gauge's stub of hood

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
function hood_w()       = bore_w() + 2 * HOOD_WALL;
function hood_h()       = bore_h() + 2 * HOOD_WALL;
function hood_r()       = HOOD_R_OUT;
function hood_top()     = USB_Z + hood_h() / 2;
function hood_bot()     = USB_Z - hood_h() / 2;

function gate_y()       = PLUG_FACE_Y + PLUG_L + GATE_GAP;      // gate front face
function slot_y0()      = gate_y() - GATE_CLR;
function slot_y1()      = gate_y() + GATE_T + GATE_CLR;
function hood_l()       = slot_y1() + GATE_BACK;

function plate_x0()     = -SCREW_EDGE_X + EDGE_MARGIN;
function plate_x1()     = SCREW_PITCH + SCREW_EDGE_X - EDGE_MARGIN; // mirror of x0 about the centre screw
function plate_z0()     = -SCREW_BOTTOM_Z + BOT_MARGIN;
function plate_z1()     = SCREW_TOP_Z - TOP_MARGIN;

function groove_hw()    = bore_w() / 2 + GROOVE_D;               // half-width across the grooves
function groove_floor() = USB_Z - bore_h() / 2 - GROOVE_D;
function gate_hw()      = groove_hw() - GATE_CLR;
function gate_z0()      = groove_floor();                        // gate stands on the groove floor
function tab_z0()       = hood_top() + TAB_GAP;
function gate_z1()      = tab_z0() + TAB_H;
function notch_w()      = BOOT_D + 2 * NOTCH_CLR;
function detent_x()     = groove_hw() + DETENT_H - DETENT_R;     // bump centre, from the hood axis
function detent_z()     = gate_z0() + DETENT_UP;

// Each gate leg is a cantilever from the notch crown down to its bump, and it
// bends sideways into the notch to let the bump past. Root strain for a tip
// deflection d on a beam of depth b and length L is 1.5 b d / L^2.
function leg_w()        = gate_hw() - notch_w() / 2;
function leg_l()        = (USB_Z + notch_w() / 2) - detent_z();
function detent_strain() = 1.5 * leg_w() * DETENT_H / pow(leg_l(), 2);

// Hood material left under the bottom corner of the gate slot's floor groove.
// The groove corner sits at (groove_hw, groove_floor) from the axis; if that is
// out in the hood's rounded outside corner, the outside surface there is lower
// than at the flat bottom. Negative = the slot breaks through.
function _corner_cx()   = hood_w() / 2 - hood_r();                  // corner centre, from axis
function _outer_z_at(dx) = (dx <= _corner_cx()) ? hood_bot()
    : (hood_bot() + hood_r()) - sqrt(pow(hood_r(), 2) - pow(dx - _corner_cx(), 2));
function groove_corner_wall() = groove_floor() - _outer_z_at(groove_hw());

// Clearances the checks report and assert on.
function dc_gap()       = (DC_X - DC_PLUG_D / 2) - (USB_X + hood_w() / 2);
function dc_web()       = (DC_X - DC_PLUG_D / 2 - DC_CLR) - (USB_X + hood_w() / 2);
function led_margin()   = (USB_X - hood_w() / 2) - (LED_X + LED_WIN_D / 2);
function bearing_ledge() = (PLUG_W - notch_w()) / 2;
function backout()      = PAD_T + 0.5;                           // loosen each screw at least this far

// The mark is centred in the bay of plain plate face between the DC hole and
// the centre screw's head channel, and on the plate's height.
function logo_bay_x0()  = DC_X + DC_PLUG_D / 2 + DC_CLR;                 // DC hole edge
function logo_bay_x1()  = SCREW_PITCH - (SCREW_HEAD_D / 2 + HEAD_CLR);   // head channel edge
function logo_cx()      = (logo_bay_x0() + logo_bay_x1()) / 2;
function logo_cz()      = (plate_z0() + plate_z1()) / 2;
function logo_room_x()  = (logo_bay_x1() - logo_bay_x0() - LOGO_W) / 2;  // each side
function logo_room_z()  = (plate_z1() - plate_z0() - LOGO_H) / 2;        // above and below
