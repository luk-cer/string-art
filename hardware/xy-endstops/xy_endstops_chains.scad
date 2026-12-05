/*  X/Y endstops + cable chains for the ExtruH plotter (MKS DLC32, homing to the top-left corner)
    -----------------------------------------------------------------------------------------
    Parts (all print flat, no supports; two K1C plates: part = print / print2):
      junction_a    - base on the LEFT gantry hex plate (3x M3x10 into ExtruH's free cable-clip pilots):
                      X switch (lever -> X flag on the idler), Y switch (lever -> pusher on the carriage arm)
      junction_c    - X chain moving end: arm out over the belts (2x M3x10 down into junction_a, heads sunk)
      right_a       - base on the RIGHT hex plate (3x M3x10)
      tray_left / tray_middle / tray_right - printed Y-chain tray (U channel, replaces the 2040):
                      end segments carry risers onto junction_a / right_a (2x M3x20 each, heads sunk flush);
                      segments joined by 2 pins of 4 mm rod x 26 mm per joint (print 4.0, drill 4.1, epoxy);
                      Y chain fixed end on the channel floor at the left end
      carriage_arm  - on the carriage back plate (2x M3x10 into the free ends of the cross-screw pilots):
                      Y chain moving end + the finger bar; prints on its back face. The Y pusher (M3x16 +
                      lock nut) screws straight into the bar's end; adjust so it clicks ~1-2 mm before the stop
      x_flag        - on the home-end idler block top (2 of its screws, M3 +5 mm longer): X striker, slots 8..36 mm
      x_anchor      - X chain fixed end at the motor end, outside the home rail (beyond the gantry's travel):
                      anc_mount = 2020_end: x_spacer + ear on the end of the 2020 cross rail between the motors,
                      M5x30 into its tapped end bore (default); side_slot: M5x25 + drop-in T-nut in the 2040's side slot
      x_spacer      - between the rail and x_anchor (spacer_t, default 16)
    Chains: X ~1 m (needs >= ~70 cm + slack), Y ~45 cm. End pieces: 2x M3 at 8 mm, fixed (straight) ends at the
    fixed points, bending ends at the moving ends.

    Coordinates. The modules are drawn in ExtruH's own frame at its y = 20 ("LH") gantry end:
      u = along the long rails, + toward HOME (X-, the idler end); gantry centre u = 0
      v = along the gantry, 0 = outer edge of the home long rail (= gantry end), + toward the other rail (Y+)
      z = above the floor: long rail 35..55, gantry 60..80, hex plate top 86, board-end motor block top ~93
    The home rail (seen from the board side: the LEFT one, the far-left corner is X0 Y0) is ExtruH's
    MIRRORED end, so every exported part, plate and render goes through hand() = mirror in v. The switch
    boards are drawn mirror-handed here so they come out as the real (unmirrorable) board.
    Rule: anything behind the gantry (u < -26) stays above z 97 so it passes over the board-end motor block.

    y_rail = tray | 2040 | 2020   (2040/2020: junction_b + right_b cradles instead of the tray segments)
    part = assembly | junction_a | junction_c | right_a | tray_left | tray_middle | tray_right | junction_b | right_b |
           carriage_arm | x_flag | x_anchor | x_spacer | print | print2
*/

part = "assembly";
y_rail = "tray";        // [tray, 2040, 2020]  Y-chain support: printed tray, or a spare 2040 / 2020 extrusion
$fn = 40;

// ---------------- machine ----------------
hex_top    = 86;
hex_pts    = [[-20, 13], [20, 13], [-20, 30], [20, 30], [0, 6], [0, 40]];   // hex plate hull circles (r 6) = screws
hex_holes  = [[7.5, 15], [-8, 14.5], [7.5, 30.5]];                         // free M3 pilots (cable clip)
gantry_len = 500;
back_u     = -21;       // outer face of the carriage back plate (ExtruH penCarriageBack: 21 mm behind the gantry centre)
back_hole_z = 85.9;     // its two free pilots (ends of the cross screws), 10 mm apart
back_hole_dv = 5;

// ---------------- endstop board (same as the Z one, see stepper_pen_lift_v7) ----------------
pcb_l = 39.4; pcb_h = 16.45; pcb_t = 1.6; sw_body_t = 6.4;
hole_sp = 18.9; edge_hole = 1.53 + 3.4 / 2; hole_end = 3.8; lever_drop = 4; standoff = 2.5;

// ---------------- chain ----------------
ch_w = 17; ch_h = 14.3;
ch_hole_sp = 8; ch_hole_end = 4.1;      // end piece: first hole 4.1 from its far end, second 8 further

// ---------------- layout ----------------
base_z0 = 88; base_z1 = 95;             // junction base plate (heads of the hex screws sit in pockets below)
up_z = 97;                              // underside of everything behind the gantry / out over the belts
// printed Y-chain tray (replaces the 2040): U channel, floor on the cut plane up_z
tray_u = [-53.8, -30];                  // outer faces (u); 2 mm clear of the carriage arm column
tray_floor = 7; tray_wall = 2.4; tray_wall_h = 10;
tray_top = up_z + tray_floor + tray_wall_h;          // 114
tray_v = [2, 170, 334, 498];            // segment boundaries along the gantry (3 segments, each fits the K1C)
pin_d = 4.0; pin_len = 26;              // 4 mm rod pins (13 mm into each segment); print 4.0, drill 4.1, epoxy
pin_z = up_z + 3.5; pin_u = [tray_u[0] + 4.6, tray_u[1] - 4.6];
// extrusion alternative (y_rail = 2040 / 2020): rail lying flat behind the gantry on two cradles (junction B, right B)
rail_w = y_rail == "2020" ? 20 : 40;
rail_u = [tray_u[1] - rail_w, tray_u[1]]; rail_z = up_z + 8; rail_v0 = 30;
rail_slots = y_rail == "2020" ? [tray_u[1] - 10] : [tray_u[1] - 10, tray_u[1] - 30];   // bottom T-slot centres (M5 + T-nut)
chain_floor = y_rail == "tray" ? up_z + tray_floor : rail_z + 20;     // Y chain lower run rests here
ychain_u = y_rail == "tray" ? (tray_u[0] + tray_u[1]) / 2 : tray_u[1] - 10;
arm_top = 105;                          // X chain arm (junction C) top
// Switch boards: hole0 = the lever-tip end. Drawn mirror-handed (see hand()): the real board, components
// up, has its lever tip at  t = -(n x e)  (n up, e = the way the lever edge faces); here  t = +(n x e).
// X switch: lying flat, lever edge facing +u (home), lever ~z 102, tip toward +v (stays on the flag, v -8..28)
x_edge_u = 31.45; x_hole_v = [5 + hole_sp, 5];
// Y switch: lying flat, lever edge facing +v (carriage), tip toward -u (the tray). The pusher in the end of
// the carriage arm's bar (u -28..-21) hits the lever 2 mm in from its tip; the PCB stays 1.2 mm off the tray.
y_edge_v = 44; y_hole_u = [-25, -25 + hole_sp];
pusher_u = -24;
// X chain moving end: arm out over the belts. Chain centre 35 mm outside the rail's outer face (clears the
// gantry wheels, which reach 18 mm out), in line with the anchor's pad.
xchain_v = -35;
xarm_u = [-13.8, 8]; xarm_v0 = xchain_v - ch_w / 2;   // arm starts 0.2 past the riser (separate pieces B and C)
// carriage arm
arm_w = 12;                             // half width (v)
arm_col = [back_u - 7, back_u];         // column (u), 7 thick: clears the tray by 2 mm
ch_R = 25;                              // Y chain bend radius used for the arm height
pad_z = chain_floor + 2 * ch_R + ch_h;                    // underside of the arm's top pad
finger_v = -36;                         // pusher finger end (v from the carriage centre)

echo(str("carriage arm pad underside z ", pad_z));

// ==================================================================
module m3_cb(x, y, ztop, depth, cb = 3) {    // vertical M3 clearance + head counterbore from the top
    translate([x, y, ztop - depth - 1]) cylinder(d = 3.3, h = depth + 2);
    translate([x, y, ztop - cb]) cylinder(d = 6.2, h = cb + 1);
}
module pilot(x, y, z0, d = 2.5, h = 9) translate([x, y, z0]) cylinder(d = d, h = h);

// box with rounded vertical edges (hull of 4 cylinders), like the ExtruH parts; p = corner, s = size
module rbox(p, s, r = 3) {
    rr = max(0.2, min(r, min(s[0], s[1]) / 2 - 0.01));
    translate(p) hull() for (x = [rr, s[0] - rr], y = [rr, s[1] - rr]) translate([x, y, 0]) cylinder(r = rr, h = s[2]);
}
// 2D: round the convex corners of a shape
module round2d(r = 3) offset(r = r) offset(delta = -r) children();
// 2D: round convex corners (r) and fillet concave ones (f): blocks built from one outline join flush
module rnd(r = 4, f = 2) offset(r = -f) offset(r = f) offset(r = r) offset(delta = -r) children();
module rsq(x0, y0, x1, y1) translate([x0, y0]) square([x1 - x0, y1 - y0]);
module zext(z0, z1) translate([0, 0, z0]) linear_extrude(z1 - z0) children();

// rail-support outlines (u, v): riser over the hex plate, Y chain pad block, rail cradle
module riser2d()  rsq(-26, 2, -14, 26);
module pad2d()    rsq(ychain_u - ch_w / 2 - 4, 2, -26, rail_v0);
module cradle2d() rsq(rail_u[0] - 2, 2, -26, 46);
module lips(v0, v1) for (u = [rail_u[0] - 2, rail_u[1]]) translate([u, v0, rail_z - 0.01]) cube([2, v1 - v0, 7]);

function sw_holes_x() = [for (v = x_hole_v) [x_edge_u - edge_hole, v]];
function sw_holes_y() = [for (u = y_hole_u) [u, y_edge_v - edge_hole]];

// ---------------- junction = 3 pieces, cut flat at z = up_z, joined with sunk M3 screws from the top ----------------
//   A: base on the hex plate (3x M3x10 into the hex plate), switch standoffs
//   B: rail block - riser + rail cradle + Y chain pad; 2x M3x30 down into A (heads sunk in the pad top)
//   C: X chain arm; 2x M3x10 down into A (heads sunk)
// Every piece prints with its flat underside on the bed, no supports.
j_b_screws = [[-18, 7], [-22, 21]];             // B -> A (inside the riser footprint, clear of the hex screw heads)
j_c_screws = [[-9.5, 5.5], [4, 5.5]];            // C -> A
r_b_screws = j_b_screws;                         // right bracket B -> A (same layout, mirrored part)
cb_d = 6.4; cb_sink = 3.5;                       // M3 socket head: 5.5 x 3, sunk 0.5 below the surface

module sunk_m3(x, y, ztop, zbot, sink = cb_sink) {               // clearance hole from zbot to ztop, head counterbore at ztop
    translate([x, y, zbot - 1]) cylinder(d = 3.4, h = ztop - zbot + 2);
    translate([x, y, ztop - sink]) cylinder(d = cb_d, h = sink + 1);
}
module a_pilot(x, y, depth = 7) translate([x, y, up_z - depth]) cylinder(d = 2.5, h = depth + 1);

module junction_a() {
    difference() {
        union() {
            zext(base_z0, base_z1) union() {
                round2d(3) hull() {
                    for (h = hex_holes) translate(h) circle(r = 5.5);
                    for (h = concat(sw_holes_x(), sw_holes_y())) translate(h) circle(r = 4.5);
                    riser2d();
                    rsq(xarm_u[0], 0.5, xarm_u[1], 10);
                }
                riser2d();
                rsq(xarm_u[0], 0.5, xarm_u[1], 10);
            }
            for (h = concat(sw_holes_x(), sw_holes_y())) translate([h[0], h[1], base_z1 - 0.01]) cylinder(d = 7, h = standoff + 0.01);
            // seats for B and C, up to the cut plane
            zext(base_z1 - 0.01, up_z) rnd(3, 2) riser2d();
            translate([xarm_u[0], 0.5, base_z1 - 0.01]) cube([xarm_u[1] - xarm_u[0], 9.5, up_z - base_z1 + 0.01]);
        }
        for (h = hex_holes) m3_cb(h[0], h[1], base_z1, base_z1 - base_z0 + 1, 3);
        for (p = hex_pts) translate([p[0], p[1], base_z0 - 1]) cylinder(d = 8, h = 3);
        for (h = concat(sw_holes_x(), sw_holes_y())) pilot(h[0], h[1], base_z1 + standoff - 9, 2.5, 10);
        for (h = j_b_screws) a_pilot(h[0], h[1], 7);
        for (h = j_c_screws) a_pilot(h[0], h[1], 6);
    }
}

module junction_c() {
    difference() {
        union() {
            rbox([xarm_u[0], xarm_v0, up_z], [xarm_u[1] - xarm_u[0], 10 - xarm_v0, arm_top - up_z], 5);
            hull() {
                rbox([-6, xarm_v0 + 4, arm_top - 0.01], [4, 4, 1], 2);
                rbox([-6, 0, arm_top - 0.01], [4, 10, 9], 2);
            }
        }
        for (i = [0, 1]) pilot(xarm_u[0] + ch_hole_end + i * ch_hole_sp, xchain_v, up_z - 1, 2.5, 8);    // X chain moving end
        translate([-12, -22, up_z - 1]) cube([4, 3, 20]);                                                   // zip-tie slot
        for (h = j_c_screws) sunk_m3(h[0], h[1], arm_top, up_z);
    }
}
// junction B (y_rail = 2040 / 2020 only): riser + rail cradle + Y chain pad; 2x M3x30 down into A, heads sunk
module junction_b() {
    difference() {
        union() {
            zext(up_z, rail_z) rnd(4, 2) union() { riser2d(); pad2d(); cradle2d(); }
            zext(rail_z - 0.01, rail_z + 20) rnd(4, 2) union() { riser2d(); pad2d(); }
            intersection() { lips(rail_v0, 46); zext(rail_z - 1, rail_z + 8) rnd(4, 2) union() { pad2d(); cradle2d(); } }
        }
        for (u = rail_slots) {          // rail: M5 up into T-nuts, heads from below
            translate([u, 38, up_z - 1]) cylinder(d = 5.5, h = 20);
            translate([u, 38, up_z - 1]) cylinder(d = 9.5, h = 4);
        }
        for (i = [0, 1]) pilot(ychain_u, 2 + ch_hole_end + i * ch_hole_sp, rail_z + 20 - 8, 2.5, 9);   // Y chain fixed end
        for (h = j_b_screws) sunk_m3(h[0], h[1], rail_z + 20, up_z);
    }
}
module junction() { junction_a(); junction_c(); if (y_rail != "tray") junction_b(); }

// ---------------- right bracket = 2 pieces (mirror of the junction's rail support) ----------------
module right_a_local() {
    difference() {
        union() {
            zext(base_z0, base_z1) union() {
                round2d(3) hull() { for (h = hex_holes) translate(h) circle(r = 5.5); riser2d(); }
                riser2d();
            }
            zext(base_z1 - 0.01, up_z) rnd(3, 2) riser2d();
        }
        for (h = hex_holes) m3_cb(h[0], h[1], base_z1, base_z1 - base_z0 + 1, 3);
        for (p = hex_pts) translate([p[0], p[1], base_z0 - 1]) cylinder(d = 8, h = 3);
        for (h = r_b_screws) a_pilot(h[0], h[1], 7);
    }
}
module right_a() translate([0, gantry_len, 0]) mirror([0, 1, 0]) right_a_local();
module right_b_local() {        // y_rail = 2040 / 2020 only: right rail cradle; 2x M3x10 down into right A
    difference() {
        union() {
            zext(up_z, rail_z) rnd(4, 2) union() { riser2d(); cradle2d(); }
            intersection() { lips(2, 46); zext(rail_z - 1, rail_z + 8) rnd(4, 2) cradle2d(); }
        }
        for (u = rail_slots) {
            translate([u, 24, up_z - 1]) cylinder(d = 5.5, h = 20);
            translate([u, 24, up_z - 1]) cylinder(d = 9.5, h = 4);
        }
        for (h = r_b_screws) sunk_m3(h[0], h[1], rail_z, up_z);
    }
}
module right_b() translate([0, gantry_len, 0]) mirror([0, 1, 0]) right_b_local();
module right_bracket() { right_a(); if (y_rail != "tray") right_b(); }


// ---------------- printed Y-chain tray: 3 segments, U channel, pinned (4 mm rod) + epoxy ----------------
// End segments carry the risers that screw onto junction A / right A (2x M3x20 each, heads sunk flush).
// Joint ends stay square; every outer corner is rounded; walls share the floor's outline (flush).
module tray_outline(i) {                 // 2D outline of segment i (0 left, 1 middle, 2 right)
    v0 = tray_v[i]; v1 = tray_v[i + 1];
    intersection() {
        rnd(3, 2) union() {
            rsq(tray_u[0], i == 0 ? v0 : v0 - 20, tray_u[1], i == 2 ? v1 : v1 + 20);
            if (i == 0) { rsq(tray_u[1] - 0.01, 2, -14, 26); }
            if (i == 2) { rsq(tray_u[1] - 0.01, gantry_len - 26, -14, gantry_len - 2); }
        }
        rsq(-100, v0, 100, v1);
    }
}
module tray_segment(i) {
    v0 = tray_v[i]; v1 = tray_v[i + 1];
    difference() {
        union() {
            zext(up_z, chain_floor) tray_outline(i);
            zext(chain_floor - 0.01, tray_top) difference() {
                tray_outline(i);
                rsq(tray_u[0] + tray_wall, v0 - 1, tray_u[1] - tray_wall, v1 + 1);     // the channel
            }
        }
        // joint pins (teardrop tunnels, tip up as printed)
        for (j = [v0, v1]) if (j != tray_v[0] && j != tray_v[3]) for (u = pin_u)
            translate([u, j - pin_len / 2 - 0.5, pin_z]) rotate([-90, 0, 0]) linear_extrude(pin_len + 1) rotate(180) tear(pin_d);
        // left end: Y chain fixed end (straight end piece on the channel floor, chain leaves toward +v)
        if (i == 0) for (k = [0, 1]) pilot(ychain_u, 2 + ch_hole_end + k * ch_hole_sp, chain_floor - 5, 2.5, 6);
        // risers onto junction A / right A
        if (i == 0) for (h = j_b_screws) sunk_m3(h[0], h[1], tray_top, up_z, 3);
        if (i == 2) for (h = r_b_screws) sunk_m3(h[0], gantry_len - h[1], tray_top, up_z, 3);
    }
}
module tear(d) hull() { circle(d = d); translate([0, d / 2 * sqrt(2)]) square(0.01, center = true); }
module tray() for (i = [0 : 2]) tray_segment(i);

// carriage arm, one piece, local v = 0 at the carriage centre: column + top pad + gusset + the finger bar
// (along -v) with the Y pusher (M3x16 + lock nut) self-tapped into the bar's end. Prints flat on its back
// face (u = back_u, the face against the carriage back plate), no supports.
finger_z = [98, 106];                   // bar height; the pusher sits at its middle (z 102)
fz_mid = (finger_z[0] + finger_z[1]) / 2;
module carriage_arm() {
    difference() {
        union() {
            // column on the back plate, up to the top pad
            rbox([arm_col[0], -arm_w, back_hole_z - 6], [arm_col[1] - arm_col[0], 2 * arm_w, pad_z + 8 - back_hole_z + 6], 3);
            // top pad over the Y chain
            rbox([ychain_u - ch_w / 2 - 1.5, -arm_w, pad_z], [arm_col[1] - ychain_u + ch_w / 2 + 1.5, 2 * arm_w, 8], 4);
            hull() {      // gusset (stays clear of the chain: u >= -32)
                rbox([arm_col[0], -arm_w, pad_z - 14], [3, 2 * arm_w, 14], 1.4);
                rbox([-32, -arm_w, pad_z - 0.01], [3, 2 * arm_w, 0.01], 1.4);
            }
            // finger bar along -v, one outline with the column section so the join is flush
            zext(finger_z[0], finger_z[1]) union() {
                rnd(3, 0.01) union() {
                    rsq(arm_col[0], finger_v + 4, arm_col[1], -arm_w + 3);
                    rsq(arm_col[0], -arm_w, arm_col[1], arm_w);
                }
                rnd(1, 0.01) rsq(arm_col[0], finger_v, arm_col[1], finger_v + 10);   // flat end face for the lock nut
            }
        }
        // 2x M3x10 into the back plate pilots, heads in counterbores on the outer face
        for (s = [-1, 1]) translate([arm_col[0] - 1, s * back_hole_dv, back_hole_z]) rotate([0, 90, 0]) {
            cylinder(d = 3.3, h = 20);
            cylinder(d = 6.2, h = 5);
        }
        // Y chain moving end (bending end piece, chain leaves toward +v): pilots from below
        for (i = [0, 1]) pilot(ychain_u, -arm_w + ch_hole_end + i * ch_hole_sp, pad_z - 1, 2.5, 8);
        // Y pusher: M3x16 self-tapped along -v into the bar's end, lock nut against the end face
        translate([pusher_u, finger_v - 1, fz_mid]) rotate([-90, 0, 0]) cylinder(d = 2.5, h = 11);
    }
}
module carriage_arm_print() translate([0, 0, back_u]) rotate([0, 90, 0]) carriage_arm();     // back face on the bed

// X flag on the idler block top, local: u = 0 at the striking face, z = 0 on the idler top
// slots: the striking face sits 8..36 mm in front of the idler's screw line, so it suits both a stock
// ExtruH (about 34) and builds where the gantry stops closer to the idler (about 10).
// The slots run the whole plate, past the side gussets. Set it so the X switch clicks 1-2 mm before the
// gantry's hard stop. flag_reach is only used to place it in the renders.
flag_slot = [8, 36];
flag_reach = 34;
module x_flag() {
    L = flag_slot[1] + 6;              // 42
    difference() {
        union() {
            rbox([0, -8, 0], [L, 36, 4], 4);
            rbox([0, -8, 0], [4, 36, 26], 1.5);
            for (v = [-8, 24]) hull() {            // side gussets (outside the slots)
                rbox([0, v, 0], [4, 4, 26], 1.5);
                rbox([0, v, 0], [14, 4, 4], 1.5);
            }
        }
        for (v = [0, 20]) hull() for (u = flag_slot) translate([u, v, -1]) cylinder(d = 3.4, h = 6);
    }
}

// X chain fixed end at the motor end, on the home side's OUTER face (v = 0), beyond the gantry's travel.
// local: u = 0 at the 2040's motor-end face (rail toward +u), v as above, z floor.
//   "I" shape: the ear (z 0..55) hangs straight down from one M5 at z 45; the chain pad sits right at its foot,
//   reaching out to the chain line (xchain_v), with a fillet along the joint (the chain is long enough).
//   anc_mount = "2020_end":  spacer + ear on the end of the 2020 cross rail between the motors (its end is flush
//                            with the 2040's outer face, 3 mm before the 2040 end); M5x30 through both into the
//                            2020's centre bore (tap M5). (The build these parts were made on.)
//   anc_mount = "side_slot": stock ExtruH (no cross rail): M5 + drop-in T-nut into the 2040's side slot,
//                            spacer_t off the rail side to clear the stand's foot.
// Prints standing as modelled (everything starts on the floor), no supports.
anc_mount = "2020_end";                 // [2020_end, side_slot]
cross_u = -3 - 10;                      // 2020 cross rail centre (its end bore)
spacer_t = 16;                          // spacer between the rail end / side and the ear (clears the stand's foot)
anc_ear = anc_mount == "2020_end" ? [cross_u - 12, cross_u + 12] : [2, 26];   // ear along u
anc_pad = anc_mount == "2020_end" ? [anc_ear[0] - 4, anc_ear[0] + 25] : [anc_ear[0], anc_ear[0] + 29];   // chain pad along u
anc_reach = anc_pad[1];                 // where the chain's fixed end ends (from the rail end)
anc_t = 5;                              // ear thickness
anc_v1 = -spacer_t - anc_t;             // the ear's outer face
module x_anchor() {
    pad_t = 7;
    vo = xchain_v - ch_w / 2 - 4;       // pad's outer edge
    fil = 9;                            // fillet ear -> pad (stops short of the chain end piece)
    difference() {
        union() {
            zext(0, pad_t) rnd(2.4, 0.01) union() { rsq(anc_ear[0], anc_v1, anc_ear[1], -spacer_t); rsq(anc_pad[0], vo, anc_pad[1], -spacer_t); }
            zext(pad_t - 0.01, 55) rnd(2.4, 0.01) rsq(anc_ear[0], anc_v1, anc_ear[1], -spacer_t);
            // fillet along the joint: v anc_v1 .. anc_v1 - (xchain clearance), z pad_t .. pad_t + fil
            fv = min(fil, anc_v1 - (xchain_v + ch_w / 2) - 0.5);
            translate([anc_ear[0] + 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(anc_ear[1] - anc_ear[0] - 2)
                polygon([[anc_v1 + 0.01, pad_t - 0.01], [anc_v1 - fv, pad_t - 0.01], [anc_v1 + 0.01, pad_t + fil]]);
        }
        translate([(anc_ear[0] + anc_ear[1]) / 2, anc_v1 - 1, 45]) rotate([-90, 0, 0]) cylinder(d = 5.5, h = anc_t + 2);   // M5
        // chain fixed end: straight end piece along u, chain leaves toward home (+u)
        for (i = [0, 1]) pilot(anc_pad[0] + 0.5 + ch_hole_end + i * ch_hole_sp, xchain_v, pad_t - 6, 2.5, 7);
    }
}
// Spacer between the rail (2020 end face, or the 2040 side) and the anchor's ear.
// M5: 2020_end spacer_t + anc_t + ~9 into the tapped end bore (M5x30); side_slot spacer_t + anc_t + ~4 into the T-nut (M5x25).
module x_spacer() {                // placed: v -spacer_t..0, on the rail side at rail height
    if (spacer_t > 0) difference() {
        rotate([90, 0, 0]) linear_extrude(spacer_t) rnd(3, 0.01) rsq(anc_ear[0], 35, anc_ear[1], 55);
        translate([(anc_ear[0] + anc_ear[1]) / 2, -spacer_t - 1, 45]) rotate([-90, 0, 0]) cylinder(d = 5.5, h = spacer_t + 2);
    }
}
module x_anchor_set() { x_spacer(); x_anchor(); }

// ---------------- reference geometry ----------------
module endstop_board(edge_dir) {   // generic: drawn by the callers
}
// span from a (toward hole1 by len): [min, max]
function span(h0, h1, off, len) = let(s = sign(h1 - h0), a = h0 - s * off) [min(a, a + s * len), max(a, a + s * len)];
module board_x() {                 // lying flat, lever edge at u = x_edge_u, hole0 (lever tip end) at v = x_hole_v[0]
    z = base_z1 + standoff;
    p = span(x_hole_v[0], x_hole_v[1], hole_end, pcb_l); b = span(x_hole_v[0], x_hole_v[1], 1, 20); l = span(x_hole_v[0], x_hole_v[1], 1, 17);
    color("Red") translate([x_edge_u - pcb_h, p[0], z]) cube([pcb_h, pcb_l, pcb_t]);
    color("Black") translate([x_edge_u - 10, b[0], z + pcb_t]) cube([10, 20, sw_body_t]);
    color("Silver") translate([x_edge_u, l[0], z + pcb_t + sw_body_t / 2]) cube([lever_drop, 17, 0.6]);
}
module board_y() {                 // lying flat, lever edge at v = y_edge_v, hole0 (lever tip end) at u = y_hole_u[0]
    z = base_z1 + standoff;
    p = span(y_hole_u[0], y_hole_u[1], hole_end, pcb_l); b = span(y_hole_u[0], y_hole_u[1], 1, 20); l = span(y_hole_u[0], y_hole_u[1], 1, 17);
    color("Red") translate([p[0], y_edge_v - pcb_h, z]) cube([pcb_l, pcb_h, pcb_t]);
    color("Black") translate([b[0], y_edge_v - 10, z + pcb_t]) cube([20, 10, sw_body_t]);
    color("Silver") translate([l[0], y_edge_v, z + pcb_t + sw_body_t / 2]) cube([17, lever_drop, 0.6]);
}
module chain_run(u, v0, v1, z) color("OrangeRed", 0.8) translate([u - ch_w / 2, min(v0, v1), z]) cube([ch_w, abs(v1 - v0), ch_h]);

module assembly(vc = 140) {
    // machine
    %translate([-300, 0, 35]) cube([600, 40, 20]);                                  // left long rail
    %translate([-300, gantry_len - 40, 35]) cube([600, 40, 20]);                    // right long rail
    color("Gray") translate([-10, 0, 60]) cube([20, gantry_len, 20]);                // gantry
    for (m = [0, 1]) color("Orange") translate([0, m * gantry_len, 0]) mirror([0, m, 0])
        translate([0, 0, 80]) linear_extrude(6) hull() for (p = hex_pts) translate(p) circle(r = 6);
    color("Peru") translate([back_u, vc - 26, 48]) cube([-back_u - 10, 52, 44]);    // carriage back plate (approx)
    color("Peru") translate([10, vc - 26, 48]) cube([11, 52, 44]);                  // carriage front plate
    color("DimGray") translate([-8.5, vc - 21, 98]) cube([23, 42, 42]);             // Z motor
    color("SandyBrown", 0.5) translate([21, vc - 24, 10]) cube([30, 48, 140]);       // pen lift (approx)
    if (y_rail == "tray") color("MediumSeaGreen") tray();                            // printed Y-chain tray
    else color("DimGray") translate([rail_u[0], rail_v0, rail_z]) cube([rail_w, 500, 20]);   // 2040 / 2020 rail
    color("SandyBrown") translate([39, -6, 55]) cube([40, 42, 26]);                 // idler block (approx)
    // new parts
    color("MediumSeaGreen") junction();
    color("MediumSeaGreen") right_bracket();
    color("Gold") translate([0, vc, 0]) carriage_arm();
    color("Khaki") translate([x_edge_u + 2, 0, 81]) x_flag();
    board_x(); board_y();
    // chains (simplified)
    chain_run(ychain_u, 2 + 26, vc + 60, chain_floor);
    chain_run(ychain_u, vc - arm_w, vc + 60, pad_z - ch_h);
    color("OrangeRed", 0.8) translate([xarm_u[0], xchain_v - ch_w / 2, up_z - ch_h]) cube([60, ch_w, ch_h]);
}

// two Creality K1C plates (220 x 220), bed corner at 0,0, 5 mm margins, no supports anywhere
module print_layout() {          // plate 1: tray segments (or rail cradles) + junction A/C + right A
    if (y_rail == "tray") {
        translate([5 - tray_u[0], 3, -up_z]) tray_segment(0);                       // 45 x 168
        translate([55 - tray_u[0], -165, -up_z]) tray_segment(1);                   // 24 x 164
        translate([84 - tray_u[0], -329, -up_z]) tray_segment(2);                   // 45 x 164
        translate([161, 4.5, -base_z0]) junction_a();                               // 58 x 45
        translate([161, 55 - 464, -base_z0]) right_a();                             // 39 x 34
        translate([193.8, 134, -up_z]) junction_c();                                // 22 x 89
    } else {
        translate([31, 4.5, -base_z0]) junction_a();
        translate([96, 5 - 464, -base_z0]) right_a();
        translate([150, 84, -up_z]) junction_c();
        translate([5 - min(rail_u[0] - 2, ychain_u - ch_w / 2 - 4), 60 - 2, -up_z]) junction_b();
        translate([5 - min(rail_u[0] - 2, ychain_u - ch_w / 2 - 4), 112 - 454, -up_z]) right_b();
    }
    %translate([0, 0, -1]) cube([220, 220, 1]);
}
module print_layout2() {         // plate 2: carriage arm, X anchor, X flag, spacer
    translate([-74.9, 151, 0]) carriage_arm_print();
    translate([3, 52.5 + 5, 0]) x_anchor();                                       // standing, 29 x 31.5
    translate([115, 13, 0]) x_flag();
    translate([170, 120, 0]) translate([0, -35, 0]) rotate([-90, 0, 0]) x_spacer();   // flat face down
    %translate([0, 0, -1]) cube([220, 220, 1]);
}

// The home end is ExtruH's mirrored gantry end: every exported part, plate and render is mirrored in v.
// mirrored = true: the build these parts were made and tested on (home corner far LEFT seen from the motor end,
// carriage back plate toward the motors). false = the other hand (home corner far RIGHT): UNTESTED - the switch
// boards are drawn for the mirrored build and cannot be mirrored, so their mounts on junction A need checking.
mirrored = true;
module hand() if (mirrored) mirror([0, 1, 0]) children(); else children();
module plate_hand() if (mirrored) translate([0, 220, 0]) mirror([0, 1, 0]) children(); else children();     // stays on the 220 x 220 bed

if (part == "assembly") hand() { assembly(); translate([-300, 0, 0]) x_anchor_set(); }
else if (part == "junction_a") hand() translate([0, 0, -base_z0]) junction_a();
else if (part == "junction_b") hand() translate([0, 0, -up_z]) junction_b();
else if (part == "right_b") hand() translate([0, -gantry_len, -up_z]) right_b();
else if (part == "tray_left") hand() translate([0, 0, -up_z]) tray_segment(0);
else if (part == "tray_middle") hand() translate([0, 0, -up_z]) tray_segment(1);
else if (part == "tray_right") hand() translate([0, 0, -up_z]) tray_segment(2);
else if (part == "junction_c") hand() translate([0, 0, -up_z]) junction_c();
else if (part == "right_a") hand() translate([0, -gantry_len, -base_z0]) right_a();
else if (part == "carriage_arm") hand() carriage_arm_print();
else if (part == "x_flag") hand() x_flag();
else if (part == "x_spacer") hand() translate([0, -35, 0]) rotate([-90, 0, 0]) x_spacer();   // flat face down
else if (part == "x_anchor") hand() x_anchor();                                            // standing as modelled
else if (part == "print") plate_hand() print_layout();
else if (part == "print2") plate_hand() print_layout2();
