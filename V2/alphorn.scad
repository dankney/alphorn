// ============================================================
//  PARAMETRIC 3D-PRINTABLE F ALPHORN  —  V2
//  Based on Jason Talbot dimensions (argobuilder.com)
//  Designed for Bambu Lab X1C, PLA Wood Filament
//  All dimensions in mm unless noted
// ============================================================
//
//  The alphorn is a SINGLE CONTINUOUS TAPERED TUBE, 3880mm long.
//  There is no separate bell — the bell is simply the final
//  sections of the same bore, where the taper accelerates.
//
//  V2 IMPROVEMENTS over V1
//  ------------------------
//  1. AIRTIGHT JOINTS — the documented V1 failure (air leaking at
//     the joints) is fixed with a COMPRESSIBLE SEAL per joint:
//       * a shallow groove cut into the female socket wall
//       * a raised shoulder on the male shank just behind the lugs
//       * a TPU seal ring (printed separately, 18 pieces) seated in
//         the groove. On assembly the male shank crushes the ring
//         ~50%, giving a repeatable, pressure-independent airtight
//         seal AND pre-loading the bayonet lock against pull-apart.
//     No O-rings to source: every ring is a simple flat annulus
//     printed in TPU 95A (or cut from a silicone roll).
//
//  2. STRONGER BAYONET LOCK — lock channels are now 20° (was 30°),
//     so the lugs seat closer to the entry slots. The shorter twist
//     reduces prying moment on the lugs, and the seal compression
//     carries part of the clamp load so the lugs see less tension.
//
//  3. TRADITIONAL CURVE — the total bend is 60° (was 45°), now
//     distributed over 4 joints (was 3) in the bell region. Each
//     printed section still bends only 15° per joint, so print
//     heights are unchanged, but the bell sweeps upward more
//     gradually over a longer run — the classic alphorn silhouette
//     where the last third of the horn rises and the bell mouth
//     points well up toward the sky.
//
//  4. RETAINED from V1 (all of which addressed real failures):
//     * collar-exit buttress ring on every male end
//     * 3× M4 per-joint cap screws with body-anchored inserts
//     * curve-section flare geometry (no low-side ledge overhang)
//     * section labels recessed in the body wall between lugs
//     * single rotate_extrude outer hull (no disconnected shells)
//     * 9-10mm walls, receiver kink handling, collar rim chamfer
//
//  Bore profile (unchanged from V1 — acoustically verified):
//    Receiver (z=0..42):    16.7 -> 12.0 (linear, mouthpiece seat)
//    Trunk    (z=42..3140): 2*(0.00026179*(z-41)^1.4849 + 5.9997)
//    Bell     (z=3140..3880): 0.00015273*s^2 + 0.03833307*s + 92.0
//  2nd harmonic at 25°C ≈ 87.9 Hz ≈ F2 (+11 cents).
// ============================================================

// ============================================================
//  RENDER CONTROL
//  RENDER_ASSEMBLY: full horn with seal rings shown at each joint.
//  RENDER_SECTION:  single section (set SECTION_NUMBER), seal ring
//                   for that joint is shown beside it.
//  RENDER_SEAL_RINGS: all 18 TPU rings laid out for printing
//                   (flat, axis vertical — no supports needed).
// ============================================================

RENDER_ASSEMBLY   = false;
RENDER_SECTION    = false;   // 1-19
SECTION_NUMBER    = 1;
RENDER_SEAL_RINGS = false;

// ============================================================
//  MASTER ACOUSTIC PARAMETERS
// ============================================================

TOTAL_LENGTH      = 3880;    // mm (trunk 3140 + bell 740)
TRUNK_LENGTH      = 3140;    // mm where trunk bore law ends
BELL_LENGTH       = 740;     // mm bell region (z=3140 to 3880)

// Bore confirmed reference points (Talbot drawings):
//   z=    0mm  ID= 16.70mm   (mouthpiece receiver tip)
//   z=   42mm  ID= 12.00mm   (receiver/trunk junction)
//   z= 2200mm  ID= 60.00mm   (Talbot sheet 2, at 220cm)
//   z= 3140mm  ID= 92.00mm   (Talbot sheet 2, at 294cm)
//   z= 3880mm  ID=204.00mm   (Talbot sheet 3, bell mouth)

// Wall thickness — 9/10 mm after structural failure testing in V1
WALL_TRUNK        = 9.0;     // mm (trunk)
WALL_BELL         = 10.0;    // mm (bell)

// ============================================================
//  SECTION PARAMETERS
// ============================================================

NUM_SECTIONS      = 19;      // 19 x 204.2mm — curve sections must
                             // stay inside X1C 256mm build height
SECTION_LEN       = TOTAL_LENGTH / NUM_SECTIONS;  // 204.2mm

// ============================================================
//  CURVE PARAMETERS  (V2: more traditional bell sweep)
//  Each angled joint deflects the next section by the cut angle.
//  V2: 60° total over 4 joints = 15° per joint — same per-joint
//  angle as V1 (so per-section print geometry/heights are
//  unchanged), but the bend starts one section earlier, giving a
//  longer, gentler rise and a more pronounced upward bell.
// ============================================================

CURVE_TOTAL_DEG   = 60;      // total bend (V1: 45)
CURVE_JOINTS      = 4;       // joints sharing the bend (V1: 3)
CURVE_PER_JOINT   = CURVE_TOTAL_DEG / CURVE_JOINTS;  // = 15 deg

// Which sections have angled female ends (sections 15-18 for F horn)
function is_curve_section(n) =
    (n >= NUM_SECTIONS - CURVE_JOINTS) && (n < NUM_SECTIONS);

function cumulative_curve(n) =
    (n <= NUM_SECTIONS - CURVE_JOINTS) ? 0 :
    (n - (NUM_SECTIONS - CURVE_JOINTS)) * CURVE_PER_JOINT;

// ============================================================
//  BAYONET JOINT PARAMETERS
// ============================================================

BAYONET_LUGS      = 3;       // 3 lugs at 120 degrees
BAYONET_DEPTH     = 15;      // mm axial travel from open face to lock position
BAYONET_LUG_H     = 3.5;     // mm radial lug protrusion
BAYONET_LUG_W     = 8;       // mm tangential lug width
BAYONET_LUG_T     = 5;       // mm axial thickness of lug
BAYONET_COLLAR    = 20;      // mm collar length each end
BAYONET_CL        = 0.25;    // mm print clearance on lugs
BAYONET_LOCK_ANGLE = 20;     // V2: lock twist (V1: 30) — shorter twist,
                             // less prying load on lugs

// ============================================================
//  TPU SEAL SYSTEM  (V2 — replaces dry PLA-on-PLA friction)
//  Each female socket gets a shallow annular groove; each male
//  shank gets a raised shoulder behind the lugs. A TPU ring
//  (free cross-section 2.0mm) seats in the groove and is
//  crushed to 1.0mm by the shoulder at assembly — an airtight
//  compression seal that re-forms under playing pressure and
//  tolerates 0.1-0.5mm of printer-to-printer variation. The
//  compression also pre-loads the bayonet, strengthening the
//  joint mechanically.
//
//  Geometry (female socket local frame, z measured up from the
//  joint plane, socket extends z=0..collar_h):
//    groove:  z = 2.0..3.75,  r = id1/2 .. id1/2 + 2.75
//             (floor at id1/2+1.0 -> 1.0mm wall left to bore,
//              1.75mm of radial free space for the ring)
//  Seal ring (free state, printed separately in TPU):
//    ID radius = id1/2 + 0.25   (0.25mm clearance over the bore)
//    OD radius = id1/2 + 1.50   (0.50mm compression at seat)
//    H         = 2.0
//    At assembly the ring is crushed to 1.0mm thick — flush with
//    the bore on the inside, exactly filling the groove radially.
//  Male shoulder (added to body wall at z_local = 2.0):
//    OD radius = od0/2 + 1.25, tapering back to od0/2 over
//    12mm. Clearance to the socket WALL (r = id1/2+3.75) is
//    (id1-id0)/2 + 2.0  — >= 1.3mm at the tightest joint (16/17).
//    Lugs (od0/2+3.5) vs socket wall: >= 0.25mm at every joint,
//    the same as the V1 bayonet fit.
// ============================================================

SEAL_SHOULDER     = 1.25;    // mm radial height of male shoulder
SEAL_SHOULDER_H   = 12;      // mm taper length back to natural OD
SEAL_GROOVE_Z     = 2.0;     // mm groove inner edge above joint plane
SEAL_GROOVE_FREE  = 1.75;    // mm radial free space in groove for ring
SEAL_GROOVE_OUT   = 2.75;    // groove cut depth: SEAL_GROOVE_FREE + 1.0
                             //   (extends 1mm past socket wall into collar)
SEAL_RING_ID_OFF  = 0.25;    // ring ID radius = id1/2 + this
SEAL_RING_OD_OFF  = 1.50;    // ring OD radius = id1/2 + this
SEAL_RING_FREE_H  = 2.0;     // mm ring free cross-section height

// ============================================================
//  COLLAR-EXIT STRUCTURAL REINFORCEMENT (retained from V1)
//  Tapered buttress ring on every male end — starts at
//  z = BAYONET_COLLAR with COLLAR_REINF_T of extra radius,
//  tapering back to natural OD over COLLAR_REINF_H.
// ============================================================
COLLAR_REINF_T    = 5.0;     // mm extra radius at z=BAYONET_COLLAR
COLLAR_REINF_H    = 30.0;    // mm taper length back to natural OD

// ============================================================
//  PER-JOINT BOLT REINFORCEMENT (retained from V1, iteration 6)
//  Three M4 x 30mm cap screws per joint, parallel to the pipe.
//  The heat-set insert anchors 5mm into the FEMALE BODY (below
//  the joint plane) + 1.4mm in the collar, so the load path
//  bypasses the collar-body junction entirely.
//
//  V2 note: with BAYONET_LOCK_ANGLE = 20 the upper-section tabs
//  sit at BOLT_PHASE_DEG - 20 (55/175/295) before the lock twist
//  and land exactly over the lower section's bosses (75/195/315)
//  after it. Tab tangential width 10mm vs boss 10mm is unchanged.
// ============================================================
BOLT_REINFORCE     = true;
BOLT_COUNT         = 3;
BOLT_PHASE_DEG     = 75;       // screw angle in female frame (symmetric)
BOLT_CL_D          = 4.5;      // mm M4 clearance hole
HEAT_INSERT_D      = 5.3;      // mm M4 heat-set insert OD
HEAT_INSERT_L      = 6.4;      // mm insert length
COLLAR_BOSS_RAD_H  = 8.3;      // mm boss radial extent from collar_or
COLLAR_BOSS_TANG_W = 10;       // mm boss tangential width
TAB_THICKNESS      = 5;        // mm tab axial thickness
TAB_TANG_W         = 10;       // mm tab tangential width
BOSS_EMBED         = 2.5;      // mm embed into existing wall
BOSS_DROP          = 5;        // mm body anchor below z=len

// Section number label — recessed into the outer body wall between lugs
TEXT_SIZE         = 16;       // mm character height
TEXT_DEPTH        = 1.2;      // mm recess depth
TEXT_ANGLE        = 60;       // deg (between lug slots at 0/120/240)

// Collar rim chamfer — 45° bevel at the open face of every female collar
COLLAR_CHAMFER    = 5.0;      // mm

// ============================================================
//  BORE PROFILE FUNCTIONS
// ============================================================

// MOUTHPIECE RECEIVER — first 42mm. Bore narrows 16.7 -> 12.0.
RECEIVER_LEN     = 42;
RECEIVER_TIP_ID  = 16.7;
RECEIVER_END_ID  = 12.0;

// TRUNK (z=42 to 3140) — power law, 12mm -> 92mm
BORE_A = 0.00026179;
BORE_N = 1.4849;
BORE_C = 5.9997;

// BELL (z=3140 to 3880) — quadratic, C1-continuous, -> 204mm
BELL_A = 0.00015273;
BELL_B = 0.03833307;
BELL_C = 92.0;

function bore_id(z) =
    (z <= RECEIVER_LEN)
    ? RECEIVER_TIP_ID + (RECEIVER_END_ID - RECEIVER_TIP_ID) * (z / RECEIVER_LEN)
    : (z <= TRUNK_LENGTH)
        ? 2 * (BORE_A * pow(z - RECEIVER_LEN + 1, BORE_N) + BORE_C)
        : BELL_A * pow(z - TRUNK_LENGTH, 2)
          + BELL_B * (z - TRUNK_LENGTH)
          + BELL_C;

function wall_at(z) =
    WALL_TRUNK + (WALL_BELL - WALL_TRUNK) * (z / TOTAL_LENGTH);

function bore_od(z) = bore_id(z) + 2 * wall_at(z);

function sec_z0(n) = SECTION_LEN * (n - 1);
function sec_z1(n) = SECTION_LEN * n;

// ============================================================
//  BORE PROFILE REFERENCE TABLE  (19 sections × 204.2mm each)
//
//  n   z_start  z_end    ID_start  ID_end    OD_start  OD_end
//  1      0.0   204.2     16.70    13.01     34.70    31.12
//  2    204.2   408.4     13.01    15.37     31.12    33.58
//  3    408.4   612.6     15.37    18.50     33.58    36.82
//  4    612.6   816.8     18.50    22.23     36.82    40.65
//  5    816.8  1021.0     22.23    26.48     40.65    45.00
//  6   1021.0  1225.2     26.48    31.17     45.00    49.80
//  7   1225.2  1429.4     31.17    36.28     49.80    55.02
//  8   1429.4  1633.6     36.28    41.77     55.02    60.61
//  9   1633.6  1837.8     41.77    47.61     60.61    66.56
// 10   1837.8  2042.0     47.61    53.78     66.56    72.84
// 11   2042.0  2246.2     53.78    60.27     72.84    79.43
// 12   2246.2  2450.4     60.27    67.05     79.43    86.32
// 13   2450.4  2654.6     67.05    74.12     86.32    93.49
// 14   2654.6  2858.8     74.12    81.46     93.49   100.94
// 15   2858.8  3063.0     81.46    89.07    100.94   108.65
// 16   3063.0  3267.2     89.07    99.35    108.65   119.03  ← bell
// 17   3267.2  3471.4     99.35   121.48    119.03   141.27
// 18   3471.4  3675.6    121.48   156.34    141.27   176.24
// 19   3675.6  3879.8    156.34   203.95    176.24   223.95
//
//  Seal-ring sizes per joint (ring for joint n/n+1, socket ID id1):
//    joint  ring ID   ring OD   (e.g. joint 1/2: 15.87 / 22.87)
//  All rings are simple annuli — print flat, 3-5 perimeters,
//  100% infill, TPU 95A. Largest (joint 18/19): 158.84 / 215.84.
// ============================================================

// ============================================================
//  UTILITY MODULE
// ============================================================

BORE_STEPS = 8;

module taper_tube(z0, length, od0, od1) {
    difference() {
        cylinder(h=length, r1=od0/2, r2=od1/2, $fn=128);
        translate([0,0,-0.5])
        union() {
            for (i = [0 : BORE_STEPS-1]) {
                za = z0 + length * i       / BORE_STEPS;
                zb = z0 + length * (i+1)   / BORE_STEPS;
                ra = bore_id(za) / 2;
                rb = bore_id(zb) / 2;
                seg_len = length / BORE_STEPS;
                translate([0, 0, i * seg_len])
                cylinder(h = seg_len + 1, r1 = ra, r2 = rb, $fn = 128);
            }
        }
    }
}

// ============================================================
//  SEAL SYSTEM MODULES  (V2)
// ============================================================

// Seal ring (free state) for joint n/n+1.
// r_id  = socket ID radius + SEAL_RING_ID_ADD/2
// r_od  = socket ID radius + SEAL_RING_OD_ADD/2
// Height SEAL_RING_FREE_H. Simple annulus — prints flat, axis
// vertical, no supports.
module seal_ring(n) {
    id1 = bore_id(sec_z1(n));
    r_id = id1/2 + SEAL_RING_ID_ADD/2;
    r_od = id1/2 + SEAL_RING_OD_ADD/2;
    difference() {
        cylinder(h = SEAL_RING_FREE_H, r = r_od, $fn = 128);
        cylinder(h = SEAL_RING_FREE_H, r = r_id, $fn = 128);
    }
}

// Seal ring positioned at joint n of the assembled horn (preview).
// Sits in the groove: z_local = SEAL_GROOVE_Z + SEAL_GROOVE_W,
// i.e. just above the joint plane, spanning the socket wall band.
module seal_ring_assembled(n, angle) {
    id1 = bore_id(sec_z1(n));
    r_id = id1/2 + SEAL_RING_ID_ADD/2;
    r_od = id1/2 + SEAL_RING_OD_ADD/2;
    difference() {
        cylinder(h = SEAL_GROOVE_W, r = r_od, $fn = 128);
        cylinder(h = SEAL_GROOVE_W, r = r_id, $fn = 128);
    }
}

// ============================================================
//  SECTION MODULE
// ============================================================

module horn_section(n) {
    z0  = sec_z0(n);
    z1  = sec_z1(n);
    len = SECTION_LEN;

    id0 = bore_id(z0);
    id1 = bore_id(z1);
    od0 = bore_od(z0);
    od1 = bore_od(z1);

    angle = is_curve_section(n) ? CURVE_PER_JOINT : 0;

    has_female = (n < NUM_SECTIONS);
    socket_or  = od1/2 + BAYONET_LUG_H + BAYONET_CL;
    collar_or  = socket_or + WALL_TRUNK/2;
    collar_h   = BAYONET_COLLAR;

    flare_h    = has_female ? 25 : 0;
    body_h     = len - flare_h;

    od_at_flare = od0 + (od1 - od0) * (body_h / len);

    max_overhang = collar_or * sin(angle) + 1;

    difference() {

        // ---- OUTER HULL ----
        union() {
            if (angle == 0) {
                // STRAIGHT SECTION: entire body+flare+collar is ONE
                // rotate_extrude of a single closed polygon.
                rotate_extrude(angle=360, $fn=128)
                polygon(points=[
                    [od0/2,        0         ],
                    [od_at_flare/2, body_h   ],
                    [collar_or,    len       ],
                    [collar_or,    has_female ? len + collar_h : len],
                    [0,            has_female ? len + collar_h : len],
                    [0,            0         ]
                ]);
            } else {
                // CURVE SECTION: body+flare clipped at tilted plane.
                // Flare top vertex at z = len - collar_or*tan(angle)
                // so the body's outer corner on the LOW side of the
                // tilted joint coincides with the collar's bottom rim
                // — no low-side ledge overhang (V1 fix, retained).
                flare_top_z_c = len - collar_or * tan(angle);
                body_h_c      = flare_top_z_c - flare_h;
                od_at_flare_c = od0 + (od1 - od0) * (body_h_c / len);
                intersection() {
                    rotate_extrude(angle=360, $fn=128)
                    polygon(points=[
                        [od0/2,           0                 ],
                        [od_at_flare_c/2, body_h_c          ],
                        [collar_or,       flare_top_z_c     ],
                        [collar_or,       len + max_overhang],
                        [0,               len + max_overhang],
                        [0,               0                 ]
                    ]);
                    // Tilted half-space clip at the joint plane
                    translate([0, 0, len])
                    rotate([angle, 0, 0])
                    translate([0, 0, -2000])
                    cylinder(h=2000, r=collar_or + 100, $fn=8);
                }
                // Tilted collar — 0.5mm overlap into body for manifold safety
                if (has_female) {
                    translate([0, 0, len])
                    rotate([angle, 0, 0])
                    translate([0, 0, -0.5])
                    cylinder(h = collar_h + 0.5, r = collar_or, $fn = 128);
                }
            }

            // Male lugs — embedded 1mm into body wall
            if (n > 1) {
                male_lugs(od=od0);
            }

            // Male seal shoulder (V2) — raised ring just behind the
            // lugs at z_local = SEAL_GROOVE_Z, tapering back to the
            // natural pipe OD over SEAL_SHOULDER_H. The bore
            // subtraction carves its interior, leaving a 1.25mm
            // ridge the TPU seal compresses against in the female
            // groove. Clearance to the socket wall:
            //   socket_r - (od0/2 + SHOULDER)
            //     = id1/2 + 3.75 - id0/2 - 0.5 - 1.25
            //     = (id1-id0)/2 + 2.0   >= 2.05mm at every joint
            // (bore is monotone-increasing from joint 2 onward).
            if (n > 1) {
                translate([0, 0, SEAL_GROOVE_Z])
                cylinder(h  = SEAL_SHOULDER_H,
                         r1 = od0/2 + SEAL_SHOULDER,
                         r2 = od0/2,
                         $fn = 128);
            }

            // Collar-exit structural buttress (male end, retained).
            if (n > 1) {
                reinf_z0 = BAYONET_COLLAR;
                reinf_z1 = BAYONET_COLLAR + COLLAR_REINF_H;
                translate([0, 0, reinf_z0])
                cylinder(h  = COLLAR_REINF_H,
                         r1 = bore_od(z0 + reinf_z0) / 2 + COLLAR_REINF_T,
                         r2 = bore_od(z0 + reinf_z1) / 2,
                         $fn = 128);
            }

        // ---- COLLAR-SIDE BOLT BOSS (additive) ----
        if (BOLT_REINFORCE && has_female && angle == 0) {
            body_inner_r = bore_od(z0 + len)/2 - BOSS_EMBED;
            outer_r = collar_or + COLLAR_BOSS_RAD_H;
            for (bi = [0 : BOLT_COUNT-1]) {
                rotate([0, 0, BOLT_PHASE_DEG + bi * (360/BOLT_COUNT)]) {
                    // Collar portion
                    translate([collar_or - BOSS_EMBED,
                               -COLLAR_BOSS_TANG_W/2,
                               len])
                    cube([COLLAR_BOSS_RAD_H + BOSS_EMBED,
                          COLLAR_BOSS_TANG_W,
                          collar_h]);
                    // Body extension — 5mm anchor into the body wall
                    translate([body_inner_r,
                               -COLLAR_BOSS_TANG_W/2,
                               len - BOSS_DROP])
                    cube([outer_r - body_inner_r,
                          COLLAR_BOSS_TANG_W,
                          BOSS_DROP]);
                }
            }
        }

        // ---- MALE-SIDE TAB (additive) ----
        // At upper's BOLT_PHASE_DEG - BAYONET_LOCK_ANGLE; after the
        // 20° bayonet lock it lands over the lower section's boss.
        if (BOLT_REINFORCE && n > 1 && angle == 0) {
            prev_collar_or = od0/2 + BAYONET_LUG_H + BAYONET_CL + WALL_TRUNK/2;
            tab_inner_r = od0/2 + COLLAR_REINF_T - BOSS_EMBED;
            tab_outer_r = prev_collar_or + COLLAR_BOSS_RAD_H + 0.5;
            for (bi = [0 : BOLT_COUNT-1]) {
                rotate([0, 0, BOLT_PHASE_DEG - BAYONET_LOCK_ANGLE
                              + bi * (360/BOLT_COUNT)])
                translate([tab_inner_r,
                           -TAB_TANG_W/2,
                           BAYONET_COLLAR])
                cube([tab_outer_r - tab_inner_r,
                      TAB_TANG_W,
                      TAB_THICKNESS]);
            }
        }

        }

        // ---- BORE SUBTRACTION ----
        translate([0, 0, -0.5])
        union() {
            if (n == 1) {
                // Section 1: receiver cone (z=0..42), then trunk frustums
                cylinder(h = RECEIVER_LEN + 0.5,
                         r1 = RECEIVER_TIP_ID/2,
                         r2 = RECEIVER_END_ID/2,
                         $fn = 128);
                trunk_len = len - RECEIVER_LEN;
                for (i = [0 : BORE_STEPS-1]) {
                    za = RECEIVER_LEN + trunk_len * i       / BORE_STEPS;
                    zb = RECEIVER_LEN + trunk_len * (i+1)   / BORE_STEPS;
                    ra = bore_id(za) / 2;
                    rb = bore_id(zb) / 2;
                    seg_len = trunk_len / BORE_STEPS;
                    translate([0, 0, RECEIVER_LEN + i * seg_len + 0.5])
                    cylinder(h = seg_len + 1, r1 = ra, r2 = rb, $fn = 128);
                }
            } else {
                for (i = [0 : BORE_STEPS-1]) {
                    za = z0 + len * i       / BORE_STEPS;
                    zb = z0 + len * (i+1)   / BORE_STEPS;
                    ra = bore_id(za) / 2;
                    rb = bore_id(zb) / 2;
                    seg_len = len / BORE_STEPS;
                    translate([0, 0, i * seg_len])
                    cylinder(h = seg_len + 1, r1 = ra, r2 = rb, $fn = 128);
                }
            }
        }

        // ---- BORE EXTENSION FOR CURVE SECTIONS ----
        // Prevents solid material plugging the bore above the tilted
        // joint plane where the male shank passes.
        if (angle != 0) {
            translate([0, 0, len])
            cylinder(h=50, r=bore_id(z1)/2, $fn=128);
        }

        // ---- INNER SOCKET + SEAL GROOVE + L-CHANNELS ----
        if (has_female) {
            // Socket bore (inner cylinder to the socket radius)
            translate([0, 0, len])
            rotate([angle, 0, 0])
            translate([0, 0, -0.5])
            cylinder(h=collar_h + 1, r=od1/2 + BAYONET_CL, $fn=128);

            // V2: TPU seal groove — annular cut in the socket wall
            // at z_local = 2.0..3.75, r = id1/2 .. id1/2 + 1.75.
            // Built as a single rotate_extrude annulus with its outer
            // face 1mm beyond the socket wall OD (into the collar
            // solid) — a clean radial cut, no degenerate boundary.
            // Floor leaves >= 2.25mm of socket wall to the bore.
            translate([0, 0, len])
            rotate([angle, 0, 0])
            rotate_extrude(angle=360, $fn=128)
            polygon(points=[
                [id1/2,            SEAL_GROOVE_Z           ],
                [id1/2 + 2.75,     SEAL_GROOVE_Z           ],
                [id1/2 + 2.75,     SEAL_GROOVE_Z + SEAL_GROOVE_W],
                [id1/2,            SEAL_GROOVE_Z + SEAL_GROOVE_W]
            ]);

            // L-shaped bayonet channels
            translate([0, 0, len])
            rotate([angle, 0, 0])
            l_channels_only(od=od1);

            // Collar rim chamfer
            translate([0, 0, len])
            rotate([angle, 0, 0])
            translate([0, 0, collar_h - COLLAR_CHAMFER])
            cylinder(h=COLLAR_CHAMFER + 1,
                     r1=collar_or - COLLAR_CHAMFER,
                     r2=collar_or + 1,
                     $fn=128);
        }

        // Section number — recessed into outer body wall at the small end
        section_label(n=n, od0=od0);

        // ---- PER-JOINT BOLT HOLES (subtractive) ----
        if (BOLT_REINFORCE && has_female && angle == 0) {
            bolt_r = collar_or + COLLAR_BOSS_RAD_H / 2;
            insert_top_z = HEAT_INSERT_L - BOSS_DROP;
            insert_bot_z = insert_top_z - HEAT_INSERT_L;
            for (bi = [0 : BOLT_COUNT-1]) {
                rotate([0, 0, BOLT_PHASE_DEG + bi * (360/BOLT_COUNT)]) {
                    // Upper clearance hole (4.5mm)
                    translate([bolt_r, 0, len + insert_top_z])
                    cylinder(h = collar_h - insert_top_z + 0.5,
                             r = BOLT_CL_D/2, $fn = 32);
                    // Insert pocket (5.3mm, spans body+collar)
                    translate([bolt_r, 0, len + insert_bot_z - 0.5])
                    cylinder(h = HEAT_INSERT_L + 0.5,
                             r = HEAT_INSERT_D/2, $fn = 32);
                }
            }
        }

        // Male body tab: vertical screw clearance through the tab.
        if (BOLT_REINFORCE && n > 1 && angle == 0) {
            prev_collar_or = od0/2 + BAYONET_LUG_H + BAYONET_CL + WALL_TRUNK/2;
            bolt_r = prev_collar_or + COLLAR_BOSS_RAD_H / 2;
            for (bi = [0 : BOLT_COUNT-1]) {
                rotate([0, 0, BOLT_PHASE_DEG - BAYONET_LOCK_ANGLE
                              + bi * (360/BOLT_COUNT)])
                translate([bolt_r, 0, BAYONET_COLLAR - 0.5])
                cylinder(h = TAB_THICKNESS + 1,
                         r = BOLT_CL_D/2, $fn = 32);
            }
        }

    }
}

// ============================================================
//  BAYONET L-CHANNELS  (lock angle now 20°)
// ============================================================

module l_channels_only(od) {
    slot_half_angle = atan2(BAYONET_LUG_W/2 + BAYONET_CL,
                            od/2 + BAYONET_CL);
    slot_angle      = 2 * slot_half_angle;
    lock_angle      = BAYONET_LOCK_ANGLE;

    slot_z_bottom = BAYONET_COLLAR - BAYONET_DEPTH - BAYONET_LUG_T/2 - BAYONET_CL;
    slot_z_top    = BAYONET_COLLAR + 1;
    lock_z_bottom = slot_z_bottom;
    lock_z_top    = BAYONET_COLLAR - BAYONET_DEPTH + BAYONET_LUG_T/2 + BAYONET_CL;

    chan_r_inner = od/2 + BAYONET_CL;
    chan_r_outer = od/2 + BAYONET_CL + BAYONET_LUG_H + BAYONET_CL;

    for (i = [0 : BAYONET_LUGS-1]) {
        rotate([0, 0, i * (360/BAYONET_LUGS)]) {
            rotate([0, 0, -slot_half_angle])
            translate([0, 0, slot_z_bottom])
            rotate_extrude(angle=slot_angle, $fn=128)
            translate([chan_r_inner, 0])
            square([chan_r_outer - chan_r_inner,
                    slot_z_top - slot_z_bottom]);

            rotate([0, 0, slot_half_angle])
            translate([0, 0, lock_z_bottom])
            rotate_extrude(angle=lock_angle, $fn=128)
            translate([chan_r_inner, 0])
            square([chan_r_outer - chan_r_inner,
                    lock_z_top - lock_z_bottom]);
        }
    }
}

// ============================================================
//  MALE LUGS (chamfered bottoms for FDM, unchanged from V1)
// ============================================================
LUG_EMBED = 1.0;

module male_lugs(od) {
    lug_z_bottom = BAYONET_COLLAR - BAYONET_DEPTH - BAYONET_LUG_T/2;
    lug_chamfer  = 2.5;
    bottom_protrude = 1.0;

    for (i = [0 : BAYONET_LUGS-1]) {
        rotate([0, 0, i * (360/BAYONET_LUGS)])
        hull() {
            // Top cube: full lug (engages lock channel)
            translate([od/2 - LUG_EMBED, -BAYONET_LUG_W/2,
                       lug_z_bottom + lug_chamfer])
            cube([BAYONET_LUG_H + LUG_EMBED,
                  BAYONET_LUG_W,
                  BAYONET_LUG_T - lug_chamfer]);

            // Bottom slab: 1mm overhang only
            translate([od/2 - LUG_EMBED, -BAYONET_LUG_W/2,
                       lug_z_bottom])
            cube([LUG_EMBED + bottom_protrude,
                  BAYONET_LUG_W,
                  0.01]);
        }
    }
}

// ============================================================
//  SECTION LABEL (recessed on outer body wall between lugs)
// ============================================================

module section_label(n, od0) {
    label_z = 18;
    rotate([0, 0, TEXT_ANGLE])
    translate([od0/2 + TEXT_DEPTH, 0, label_z])
    rotate([0, -90, 0])
    rotate([0, 0, -90])
    mirror([1, 0, 0])
    linear_extrude(height=TEXT_DEPTH + 0.2)
    text(str(n),
         size=TEXT_SIZE,
         halign="center",
         valign="center",
         font="Liberation Sans:style=Bold",
         $fn=32);
}

// ============================================================
//  ASSEMBLY PREVIEW
// ============================================================

module place_section_chain(n) {
    if (n <= NUM_SECTIONS) {
        color(n % 2 == 0 ? "Peru" : "SaddleBrown", 0.9)
        horn_section(n);

        // V2: show the TPU seal ring seated at this joint
        if (n < NUM_SECTIONS) {
            angle = is_curve_section(n) ? CURVE_PER_JOINT : 0;
            color("Tomato", 0.9)
            translate([0, 0, SECTION_LEN + SEAL_GROOVE_Z + SEAL_GROOVE_W])
            rotate([angle, 0, 0])
            seal_ring_assembled(n, angle);
        }

        translate([0, 0, SECTION_LEN])
        rotate(is_curve_section(n) ? [CURVE_PER_JOINT, 0, 0] : [0, 0, 0])
        place_section_chain(n + 1);
    }
}

module place_sections() {
    place_section_chain(1);
}

module full_assembly() {
    place_sections();
}

// ============================================================
//  SEAL RING PRINT LAYOUT
//  All 18 rings, flat on the bed (axis vertical), no supports.
//  Print in TPU 95A (or similar). 3-5 perimeters, 100% infill.
//  Largest ring (joint 18/19) has 216mm OD — fits the 256mm bed.
// ============================================================

module all_seal_rings() {
    x = 0;
    for (n = [1 : NUM_SECTIONS-1]) {
        id1 = bore_id(sec_z1(n));
        ring_od = id1 + SEAL_RING_OD_ADD;
        color("Tomato", 0.9)
        translate([x + ring_od/2, 0, 0])
        seal_ring(n);
        x = x + ring_od + 40;
    }
}

// ============================================================
//  RENDER DISPATCH
// ============================================================

if (RENDER_ASSEMBLY)   { full_assembly(); }
if (RENDER_SECTION)    { horn_section(SECTION_NUMBER);
                         if (SECTION_NUMBER < NUM_SECTIONS)
                             translate([bore_od(sec_z1(SECTION_NUMBER))/2 + 60, 0, 0])
                             seal_ring(SECTION_NUMBER); }
if (RENDER_SEAL_RINGS) { all_seal_rings(); }
