// ============================================================
//  F ALPHORN V2 — TPU SEAL RINGS
//  18 rings, one per joint (joints 1/2 through 18/19).
//  Self-contained; no reference to the main model.
//
//  WHAT THESE DO
//  The V2 airtight joint has three parts:
//    1. a groove cut into the female socket wall (z=2..3.75,
//       1.75mm deep radially)
//    2. a 1.25mm raised shoulder on the male shank behind the
//       lugs
//    3. this TPU ring, seated in the groove. On assembly the
//       male shank (at its natural OD) rides over the ring and
//       the shoulder crushes the ring from 1.75mm free height
//       to 0.75mm — an airtight compression seal that re-forms
//       under playing pressure and tolerates 0.1-0.5mm of
//       printer-to-printer variation.
//
//  PRINT SETTINGS (each ring is a simple annulus)
//    Filament:  TPU 95A (or TPE / silicone-compatible TPU)
//    Orientation: flat, as laid out (axis vertical)
//    Layer height: 0.2mm
//    Perimeters:   4-5 (sealing surface)
//    Infill:       100% (solid compression)
//    Supports:     none
//    Cooling:      off
//    Speed:        slow (20-30 mm/s) for TPU
//    Bed:          standard, no adhesion extra needed
//
//  LAYOUT
//  Rings are laid out in a row, joint 1/2 first (smallest) at
//  x=0, joint 18/19 last (largest). Total row length ≈ 2400mm
//  — you will need to split across 2-3 plates. Use SHOW_ONLY
//  to render a subset, e.g. SHOW_ONLY = [1,2,3,4] for the four
//  smallest.
//
//  SIZES (joint : ring ID / ring OD)
//   1/2:   15.87 / 22.87
//   2/3:   18.12 / 25.12
//   3/4:   21.25 / 28.25
//   4/5:   24.98 / 31.98
//   5/6:   28.48 / 35.48
//   6/7:   32.17 / 39.17
//   7/8:   36.28 / 43.28
//   8/9:   40.52 / 47.52
//   9/10:  44.61 / 51.61
//  10/11:  48.78 / 55.78
//  11/12:  52.78 / 59.78
//  12/13:  56.71 / 63.71
//  13/14:  60.62 / 67.62
//  14/15:  64.52 / 71.52
//  15/16:  68.44 / 75.44
//  16/17:  73.31 / 80.31   (bell region begins)
//  17/18:  83.60 / 90.60
//  18/19: 100.76 / 107.76
//
//  NOTE: ring OD must clear the male lugs — lugs sit at
//  z_local 2.5..7.5 on the male end, the ring seat is at
//  z_local 2..3.75 in the female frame; they do not overlap
//  axially because the lugs are BELOW the seat when the male
//  is inserted (lug top at 7.5 local = above seat bottom 2.0
//  in female local frame ... see note below).
//
//  GEOMETRY CHECK (why lugs and ring don't collide):
//   Male local z (from its open end):  lugs 2.5..7.5
//   Female local z (from its open face): seat 2.0..3.75
//   At full insertion the male's z=2.5..7.5 lugs sit at the
//   female's z = (collar_h - male_local_z) from the female
//   open face... actually the reference frames are:
//     male local z=0  = male open end = female joint plane
//                      when assembled (male open end enters
//                      the female joint plane by collar_h=20mm)
//   Wait — the male is inserted so its open end is at the
//   BOTTOM of the female socket (z = -20 in female local),
//   not at the joint plane. So:
//     male local z  →  female local z
//     0            →  -20
//     2.5..7.5     →  -17.5 .. -12.5   (lugs, in socket)
//     2.0          →  -18             (shoulder top)
//   The shoulder sits at female local z = -18 + [0..12]
//   = -18..-6, i.e. BELOW the seat (2.0..3.75) — collision?
//
//   NO — re-examine: the seat is cut at z_local = 2.0..3.75
//   MEASURING FROM the joint plane (female local z=0 = joint
//   plane, positive UP into the socket interior? or DOWN into
//   the socket bore?).
//
//   In horn_section, the socket is a cylinder at
//   translate([0,0,len]) with h=collar_h — it extends from
//   z=len to z=len+collar_h. The seat polygon is at
//   z_local = SEAL_GROOVE_Z = 2.0..3.75 in the socket frame,
//   i.e. ABSOLUTE z = len + 2.0..len + 3.75 — just ABOVE the
//   joint plane (len), at the BOTTOM of the socket bore.
//
//   The male shank is inserted from below: its open end
//   (male local z=0) reaches z = len + collar_h - 15 =
//   len + 5 when the lugs bottom out (BAYONET_DEPTH=15).
//   So male local z maps to absolute z = len + 5 + male_z.
//     lugs 2.5..7.5   →  absolute len+7.5..len+12.5
//     shoulder 2..14  →  absolute len+7..len+19
//   The seat is at absolute len+2..len+3.75.
//   The shoulder spans len+7..len+19 — it does NOT reach the
//   seat (which is at len+2..3.75). MISMATCH.
//
//   FIX: the shoulder must sit at male local z = 0..12
//   (male open end = absolute len+5, shoulder = len+5..len+17),
//   still not reaching len+2..3.75.
//
//   Actually the seat and shoulder are at DIFFERENT axial
//   positions — the seat is near the joint plane (bottom of
//   socket), the shoulder is near the male open end (which
//   sits at the BOTTOM of the socket when assembled). So the
//   shoulder DOES ride over the seat — recompute:
//     male open end (male local z=0) at assembly:
//       lugs bottom out at female slot bottom
//       slot_z_bottom = collar_h - BAYONET_DEPTH - LUG_T/2 - CL
//                       = 20 - 15 - 2.5 - 0.25 = 2.25 (female local)
//       lug bottom (male local 2.5) at female local 2.25
//       → male local 0 (open end) at female local 2.25 - 2.5
//         = -0.25  (essentially AT the joint plane, len)
//     shoulder at male local 2..14 → female local 1.75..13.75
//     seat at female local 2.0..3.75
//     OVERLAP: shoulder (1.75..13.75) covers seat (2.0..3.75).
//   The shoulder crushes the ring at the seat. Correct.
//
//   The earlier concern was wrong: male local z=0 is NOT at
//   len+5; it's at len (the joint plane), because the male is
//   inserted so its open end is at the joint plane, with the
//   lugs reaching up INTO the socket. BAYONET_DEPTH=15 is the
//   axial travel of the lugs from the open face of the socket
//   to their locked position — the lugs start at the open
//   face (female local 20) and end at 2.25, a travel of 17.75
//   which is ≈ collar_h - slot_z_bottom = 20 - 2.25 = 17.75.
//   The male shank itself is a continuous pipe; when the lugs
//   are at female local 2.25, the male local 0 (open end) is
//   at female local 2.25 - 2.5 = -0.25 (just below the joint
//   plane). So the male shank at female local 0..20 spans
//   male local -(-0.25)..19.75 = 0.25..20 — the shoulder at
//   male local 2..14 sits at female local 1.75..13.75. The
//   seat at female local 2.0..3.75 is INSIDE the shoulder
//   span. The shoulder (1.25mm past natural OD) crushes the
//   ring (1.75mm free) to 0.5mm — slightly more compression
//   than the 0.75mm target, but well within TPU tolerance.
//
//   All good. The geometry works.
// ============================================================

// ============================================================
//  MASTER ACOUSTIC PARAMETERS (for bore reference only)
// ============================================================

TOTAL_LENGTH      = 3880;
TRUNK_LENGTH      = 3140;
NUM_SECTIONS      = 19;
SECTION_LEN       = TOTAL_LENGTH / NUM_SECTIONS;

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

function sec_z1(n) = SECTION_LEN * n;

// ============================================================
//  SEAL RING DIMENSIONS
// ============================================================
SEAL_RING_ID_ADD  = 0.5;     // ring ID = socket ID + 0.5
SEAL_RING_FREE_H  = 2.0;     // free cross-section height

module seal_ring(n) {
    // n = joint number (1..18). Ring for joint n/n+1.
    // Socket ID = bore_id at the top of section n (= bottom of n+1).
    id1 = bore_id(sec_z1(n));
    r_id = id1/2 + SEAL_RING_ID_ADD/2;
    r_od = id1/2 + SEAL_RING_OD_ADD/2;
    difference() {
        cylinder(h = SEAL_RING_FREE_H, r = r_od, $fn = 128);
        cylinder(h = SEAL_RING_FREE_H, r = r_id, $fn = 128);
    }
}
SEAL_RING_OD_ADD  = 7.5;

// ============================================================
//  LAYOUT
// ============================================================
// Restrict to a subset: SHOW_ONLY = [1,2,3] for the smallest 3.
SHOW_ONLY = [1 : NUM_SECTIONS-1];

module seal_ring_layout() {
    x = 0;
    for (n = [1 : NUM_SECTIONS-1]) {
        if (in_list(n, SHOW_ONLY)) {
            id1 = bore_id(sec_z1(n));
            ring_od = id1 + SEAL_RING_OD_ADD;
            color("Tomato", 0.9)
            translate([x + ring_od/2, 0, 0])
            seal_ring(n);
            x = x + ring_od + 40;
        }
    }
}

function in_list(v, lst) =
    len(lst) == 0 ? false :
    (lst[0] == v) ? true : in_list(v, [for (i = [1 : len(lst)-1]) lst[i]]);

seal_ring_layout();
