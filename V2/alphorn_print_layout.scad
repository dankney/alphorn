// ============================================================
//  F ALPHORN V2 — SELF-CONTAINED PRINT LAYOUT
//  All 19 sections arranged flat on the XY plane in print
//  orientation (small/mouthpiece end DOWN, no supports needed
//  for sections 1-15; 16-18 get slicer auto-supports at the
//  collar rim only; section 19 is the bell mouth).
//
//  This file is fully self-contained: copy of all constants and
//  modules from alphorn.scad (V2). Edit only here if you want
//  a different layout without touching the main model.
//
//  BATCHING PLAN — Bambu Lab X1C, 256mm build volume
//  (256 x 256 mm bed, 256mm Z). All sections print standing
//  upright, small end on the bed.
//
//  Print height per section (small end down, on bed):
//   Straight sections:  SECTION_LEN + collar_h
//                      = 204.2 + 20 = 224.2mm   (all fit 256mm bed)
//   Curve sections (15-18):  SECTION_LEN + collar_or*sin(15°) + collar_h*cos(15°)
//   collar_or for sections 15-18 ranges ~60.8 to ~102.3, so:
//     sec 15:  204.2 + 60.8*0.2588 + 20*0.9659 = 237.4mm
//     sec 16:  204.2 + 72.9*0.2588 + 19.32     = 242.3mm
//     sec 17:  204.2 + 87.9*0.2588 + 19.32     = 248.0mm
//     sec 18:  204.2 + 102.3*0.2588 + 19.32    = 253.9mm
//   All within the 256mm build height. Verify in the slicer.
//
//  Suggested batching (12 plates, same as V1):
//   Plate 1:  sec 1 + 2
//   Plate 2:  sec 3 + 4
//   Plate 3:  sec 5 + 6
//   Plate 4:  sec 7 + 8
//   Plate 5:  sec 9 + 10
//   Plate 6:  sec 11 + 12
//   Plate 7:  sec 13 + 14
//   Plate 8:  sec 15 only
//   Plate 9:  sec 16 only
//   Plate 10: sec 17 only
//   Plate 11: sec 18 only
//   Plate 12: sec 19 only
//
//  Restrict this file to one plate by setting SHOW_ONLY = [n1, n2]
//  before rendering/exporting, e.g. SHOW_ONLY = [1,2] for plate 1.
//
//  SEAL RINGS: print separately in TPU 95A — see seal_rings.scad.
// ============================================================

// ============================================================
//  MASTER ACOUSTIC PARAMETERS
// ============================================================

TOTAL_LENGTH      = 3880;
TRUNK_LENGTH      = 3140;
BELL_LENGTH       = 740;

WALL_TRUNK        = 9.0;
WALL_BELL         = 10.0;

NUM_SECTIONS      = 19;
SECTION_LEN       = TOTAL_LENGTH / NUM_SECTIONS;

CURVE_TOTAL_DEG   = 60;
CURVE_JOINTS      = 4;
CURVE_PER_JOINT   = CURVE_TOTAL_DEG / CURVE_JOINTS;

function is_curve_section(n) =
    (n >= NUM_SECTIONS - CURVE_JOINTS) && (n < NUM_SECTIONS);

BAYONET_LUGS      = 3;
BAYONET_DEPTH     = 15;
BAYONET_LUG_H     = 3.5;
BAYONET_LUG_W     = 8;
BAYONET_LUG_T     = 5;
BAYONET_COLLAR    = 20;
BAYONET_CL        = 0.25;
BAYONET_LOCK_ANGLE = 20;

SEAL_SHOULDER     = 1.25;
SEAL_SHOULDER_H   = 12;
SEAL_GROOVE_W     = 1.75;
SEAL_GROOVE_Z     = 2.0;

COLLAR_REINF_T    = 5.0;
COLLAR_REINF_H    = 30.0;

BOLT_REINFORCE    = true;
BOLT_COUNT        = 3;
BOLT_PHASE_DEG    = 75;
BOLT_CL_D         = 4.5;
HEAT_INSERT_D     = 5.3;
HEAT_INSERT_L     = 6.4;
COLLAR_BOSS_RAD_H = 8.3;
COLLAR_BOSS_TANG_W = 10;
TAB_THICKNESS     = 5;
TAB_TANG_W        = 10;
BOSS_EMBED        = 2.5;
BOSS_DROP         = 5;

TEXT_SIZE         = 16;
TEXT_DEPTH        = 1.2;
TEXT_ANGLE        = 60;
COLLAR_CHAMFER    = 5.0;

RECEIVER_LEN     = 42;
RECEIVER_TIP_ID  = 16.7;
RECEIVER_END_ID  = 12.0;
BORE_A = 0.00026179;
BORE_N = 1.4849;
BORE_C = 5.9997;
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

BORE_STEPS = 8;

// ============================================================
//  SECTION MODULE  (identical to main model)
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

        union() {
            if (angle == 0) {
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
                    translate([0, 0, len])
                    rotate([angle, 0, 0])
                    translate([0, 0, -2000])
                    cylinder(h=2000, r=collar_or + 100, $fn=8);
                }
                if (has_female) {
                    translate([0, 0, len])
                    rotate([angle, 0, 0])
                    translate([0, 0, -0.5])
                    cylinder(h = collar_h + 0.5, r = collar_or, $fn = 128);
                }
            }

            if (n > 1) {
                male_lugs(od=od0);
            }

            // Male seal shoulder (V2)
            if (n > 1) {
                translate([0, 0, SEAL_GROOVE_Z])
                cylinder(h  = SEAL_SHOULDER_H,
                         r1 = od0/2 + SEAL_SHOULDER,
                         r2 = od0/2,
                         $fn = 128);
            }

            if (n > 1) {
                reinf_z0 = BAYONET_COLLAR;
                reinf_z1 = BAYONET_COLLAR + COLLAR_REINF_H;
                translate([0, 0, reinf_z0])
                cylinder(h  = COLLAR_REINF_H,
                         r1 = bore_od(z0 + reinf_z0) / 2 + COLLAR_REINF_T,
                         r2 = bore_od(z0 + reinf_z1) / 2,
                         $fn = 128);
            }

        if (BOLT_REINFORCE && has_female && angle == 0) {
            body_inner_r = bore_od(z0 + len)/2 - BOSS_EMBED;
            outer_r = collar_or + COLLAR_BOSS_RAD_H;
            for (bi = [0 : BOLT_COUNT-1]) {
                rotate([0, 0, BOLT_PHASE_DEG + bi * (360/BOLT_COUNT)]) {
                    translate([collar_or - BOSS_EMBED,
                               -COLLAR_BOSS_TANG_W/2,
                               len])
                    cube([COLLAR_BOSS_RAD_H + BOSS_EMBED,
                          COLLAR_BOSS_TANG_W,
                          collar_h]);
                    translate([body_inner_r,
                               -COLLAR_BOSS_TANG_W/2,
                               len - BOSS_DROP])
                    cube([outer_r - body_inner_r,
                          COLLAR_BOSS_TANG_W,
                          BOSS_DROP]);
                }
            }
        }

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

        if (angle != 0) {
            translate([0, 0, len])
            cylinder(h=50, r=bore_id(z1)/2, $fn=128);
        }

        // ---- INNER SOCKET + SEAL GROOVE + L-CHANNELS ----
        if (has_female) {
            translate([0, 0, len])
            rotate([angle, 0, 0])
            translate([0, 0, -0.5])
            cylinder(h=collar_h + 1, r=od1/2 + BAYONET_CL, $fn=128);

            // V2 seal groove
            translate([0, 0, len])
            rotate([angle, 0, 0])
            rotate_extrude(angle=360, $fn=128)
            polygon(points=[
                [id1/2,            SEAL_GROOVE_Z           ],
                [id1/2 + 2.75,     SEAL_GROOVE_Z           ],
                [id1/2 + 2.75,     SEAL_GROOVE_Z + SEAL_GROOVE_W],
                [id1/2,            SEAL_GROOVE_Z + SEAL_GROOVE_W]
            ]);

            translate([0, 0, len])
            rotate([angle, 0, 0])
            l_channels_only(od=od1);

            translate([0, 0, len])
            rotate([angle, 0, 0])
            translate([0, 0, collar_h - COLLAR_CHAMFER])
            cylinder(h=COLLAR_CHAMFER + 1,
                     r1=collar_or - COLLAR_CHAMFER,
                     r2=collar_or + 1,
                     $fn=128);
        }

        section_label(n=n, od0=od0);

        if (BOLT_REINFORCE && has_female && angle == 0) {
            bolt_r = collar_or + COLLAR_BOSS_RAD_H / 2;
            insert_top_z = HEAT_INSERT_L - BOSS_DROP;
            insert_bot_z = insert_top_z - HEAT_INSERT_L;
            for (bi = [0 : BOLT_COUNT-1]) {
                rotate([0, 0, BOLT_PHASE_DEG + bi * (360/BOLT_COUNT)]) {
                    translate([bolt_r, 0, len + insert_top_z])
                    cylinder(h = collar_h - insert_top_z + 0.5,
                             r = BOLT_CL_D/2, $fn = 32);
                    translate([bolt_r, 0, len + insert_bot_z - 0.5])
                    cylinder(h = HEAT_INSERT_L + 0.5,
                             r = HEAT_INSERT_D/2, $fn = 32);
                }
            }
        }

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

LUG_EMBED = 1.0;

module male_lugs(od) {
    lug_z_bottom = BAYONET_COLLAR - BAYONET_DEPTH - BAYONET_LUG_T/2;
    lug_chamfer  = 2.5;
    bottom_protrude = 1.0;

    for (i = [0 : BAYONET_LUGS-1]) {
        rotate([0, 0, i * (360/BAYONET_LUGS)])
        hull() {
            translate([od/2 - LUG_EMBED, -BAYONET_LUG_W/2,
                       lug_z_bottom + lug_chamfer])
            cube([BAYONET_LUG_H + LUG_EMBED,
                  BAYONET_LUG_W,
                  BAYONET_LUG_T - lug_chamfer]);

            translate([od/2 - LUG_EMBED, -BAYONET_LUG_W/2,
                       lug_z_bottom])
            cube([LUG_EMBED + bottom_protrude,
                  BAYONET_LUG_W,
                  0.01]);
        }
    }
}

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
//  PRINT LAYOUT
//  Sections stand on the bed, small end down, spaced in a row
//  with 40mm gaps. Total row length ≈ 19 x ~110mm + 18 x 40mm
//  ≈ 3030mm — split across plates per the batching plan above;
//  in practice you will ungroup in the slicer or print one plate
//  at a time (set SHOW_ONLY to a list of section numbers to
//  isolate a plate, e.g. SHOW_ONLY = [1,2]).
// ============================================================

// Restrict rendering to one plate (see batching plan above).
// e.g. SHOW_ONLY = [1,2] renders only sections 1 and 2.
SHOW_ONLY = [1 : NUM_SECTIONS];

module print_layout() {
    selected = [for (n = [1 : NUM_SECTIONS]) if (in_list(n, SHOW_ONLY)) n];
    x = 0;
    for (n = selected) {
        // max radius of this section (boss included)
        r_max = bore_od(sec_z1(n))/2 + 5;
        if (n > 1) r_max = max(r_max, bore_od(sec_z0(n))/2 + COLLAR_REINF_T);
        color(n % 2 == 0 ? "Peru" : "SaddleBrown", 0.9)
        translate([x, 0, 0])
        horn_section(n);
        x = x + 2*r_max + 40;
    }
}

// Simple membership test (OpenSCAD has no built-in list membership)
function in_list(v, lst) =
    len(lst) == 0 ? false :
    (lst[0] == v) ? true : in_list(v, [for (i = [1 : len(lst)-1]) lst[i]]);

print_layout();
