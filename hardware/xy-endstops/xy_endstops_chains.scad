/*  X/Y endstops + cable chains for the ExtruH plotter (MKS DLC32, homing to the top-left corner)
    -----------------------------------------------------------------------------------------
    Parts:
      junction      - on the LEFT gantry hex plate (3x M3 into ExtruH's free cable-clip pilots):
                      X switch (lever -> X flag on the idler), Y switch (lever -> pusher on the carriage arm),
                      X chain moving end (arm out over the belts), Y chain fixed end + left end of the Y-chain rail
      right_bracket - on the RIGHT hex plate: right end of the Y-chain rail
      carriage_arm  - on the carriage back plate (2x M3x12 into the free ends of the cross-screw pilots):
                      Y chain moving end + Y pusher (M3x16 + lock nut, adjust so it clicks ~1-2 mm before the stop)
      x_flag        - on the home-end idler block top (2 of its screws, M3 +5 mm longer): X striker, slotted
      x_anchor      - X chain fixed end at the board end: M5 into the left long rail's end hole (tap M5)
    Y-chain rail: the spare 2040 (500 mm), lying flat behind the gantry, 105..125 mm above the floor.
    Chains: X ~1 m (71 cm + ~35 cm), Y ~45 cm. End pieces: 2x M3 at 8 mm, fixed (straight) ends at the
    fixed points, bending ends at the moving ends.

    Coordinates (left gantry end, ExtruH values, checked against the tape photos):
      u = along the long rails, + toward HOME (X-); gantry centre u = 0
      v = along the gantry, 0 = outer edge of the left long rail (= gantry end), + toward the right (Y+)
      z = above the floor: long rail 35..55, gantry 60..80, hex plate top 86, board-end motor block top ~93
    Rule: anything behind the gantry (u < -26) stays above z 97 so it passes over the board-end motor block.

    part = assembly | junction_a | junction_b | junction_c | right_a | right_b | carriage_arm | x_flag | x_anchor | print
*/

part = "assembly";
$fn = 40;

// ---------------- machine ----------------
hex_top    = 86;
hex_pts    = [[-20, 13], [20, 13], [-20, 30], [20, 30], [0, 6], [0, 40]];   // hex plate hull circles (r 6) = screws
hex_holes  = [[7.5, 15], [-8, 14.5], [7.5, 30.5]];                         // free M3 pilots (cable clip)
gantry_len = 500;
back_u     = -16.3;     // outer face of the carriage back plate - MEASURE (gantry back face + ~6.3)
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
rail_u = [-72, -32]; rail_z = 105; rail_v0 = 30; rail_len = 500;
ychain_u = -42;                         // chain centre over the rail's inner top slot
// X switch: lying flat, lever edge facing +u (home), lever ~z 102
x_edge_u = 30.45; x_hole_v = [5, 5 + hole_sp];   // hole0 = lever tip end
// Y switch: lying flat, lever edge facing +v (carriage), hole0 = lever tip end
y_edge_v = 44; y_hole_u = [-21.4, -21.4 + hole_sp];
// X chain moving end: arm out over the belts
xarm_u = [-13.8, 8]; xchain_v = -70.5; xarm_v0 = -79;   // arm starts 0.2 past the riser (separate pieces B and C)
// carriage arm
arm_w = 12;                             // half width (v)
arm_col = [back_u - 10, back_u];        // column (u)
ch_R = 25;                              // Y chain bend radius used for the arm height
pad_z = rail_z + 20 + ch_h / 2 + 2 * ch_R + ch_h / 2;   // underside of the arm's top pad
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
module pad2d()    rsq(-56, 2, -26, rail_v0);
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

module sunk_m3(x, y, ztop, zbot) {               // clearance hole from zbot to ztop, head counterbore at ztop
    translate([x, y, zbot - 1]) cylinder(d = 3.4, h = ztop - zbot + 2);
    translate([x, y, ztop - cb_sink]) cylinder(d = cb_d, h = cb_sink + 1);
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
            zext(base_z1 - 0.01, up_z) intersection() { rnd(4, 2) union() { riser2d(); pad2d(); cradle2d(); }; rsq(-26, -20, 60, 60); }
            translate([xarm_u[0], 0.5, base_z1 - 0.01]) cube([xarm_u[1] - xarm_u[0], 9.5, up_z - base_z1 + 0.01]);
        }
        for (h = hex_holes) m3_cb(h[0], h[1], base_z1, base_z1 - base_z0 + 1, 3);
        for (p = hex_pts) translate([p[0], p[1], base_z0 - 1]) cylinder(d = 8, h = 3);
        for (h = concat(sw_holes_x(), sw_holes_y())) pilot(h[0], h[1], base_z1 + standoff - 9, 2.5, 10);
        for (h = j_b_screws) a_pilot(h[0], h[1], 7);
        for (h = j_c_screws) a_pilot(h[0], h[1], 6);
    }
}

module junction_b() {
    difference() {
        union() {
            zext(up_z, rail_z) rnd(4, 2) union() { riser2d(); pad2d(); cradle2d(); }
            zext(rail_z - 0.01, rail_z + 20) rnd(4, 2) union() { riser2d(); pad2d(); }
            intersection() { lips(rail_v0, 46); zext(rail_z - 1, rail_z + 8) rnd(4, 2) union() { pad2d(); cradle2d(); } }
        }
        for (u = [-62, -42]) {          // rail: 2x M5 up into T-nuts, heads from below
            translate([u, 38, up_z - 1]) cylinder(d = 5.5, h = 20);
            translate([u, 38, up_z - 1]) cylinder(d = 9.5, h = 4);
        }
        for (i = [0, 1]) pilot(ychain_u, 2 + ch_hole_end + i * ch_hole_sp, rail_z + 20 - 8, 2.5, 9);   // Y chain fixed end
        for (h = j_b_screws) sunk_m3(h[0], h[1], rail_z + 20, up_z);
    }
}

module junction_c() {
    difference() {
        union() {
            rbox([xarm_u[0], xarm_v0, up_z], [xarm_u[1] - xarm_u[0], 10 - xarm_v0, rail_z - up_z], 5);
            hull() {
                rbox([-6, xarm_v0 + 4, rail_z - 0.01], [4, 4, 1], 2);
                rbox([-6, 0, rail_z - 0.01], [4, 10, 9], 2);
            }
        }
        for (i = [0, 1]) pilot(xarm_u[0] + ch_hole_end + i * ch_hole_sp, xchain_v, up_z - 1, 2.5, 8);    // X chain moving end
        for (v = [-40, -20]) translate([-12, v, up_z - 1]) cube([4, 3, 20]);                               // zip-tie slots
        for (h = j_c_screws) sunk_m3(h[0], h[1], rail_z, up_z);
    }
}
module junction() { junction_a(); junction_b(); junction_c(); }

// ---------------- right bracket = 2 pieces (mirror of the junction's rail support) ----------------
module right_a_local() {
    difference() {
        union() {
            zext(base_z0, base_z1) union() {
                round2d(3) hull() { for (h = hex_holes) translate(h) circle(r = 5.5); riser2d(); }
                riser2d();
            }
            zext(base_z1 - 0.01, up_z) intersection() { rnd(4, 2) union() { riser2d(); cradle2d(); }; rsq(-26, -20, 60, 60); }
        }
        for (h = hex_holes) m3_cb(h[0], h[1], base_z1, base_z1 - base_z0 + 1, 3);
        for (p = hex_pts) translate([p[0], p[1], base_z0 - 1]) cylinder(d = 8, h = 3);
        for (h = r_b_screws) a_pilot(h[0], h[1], 7);
    }
}
module right_b_local() {
    difference() {
        union() {
            zext(up_z, rail_z) rnd(4, 2) union() { riser2d(); cradle2d(); }
            intersection() { lips(2, 46); zext(rail_z - 1, rail_z + 8) rnd(4, 2) cradle2d(); }
        }
        for (u = [-62, -42]) {
            translate([u, 24, up_z - 1]) cylinder(d = 5.5, h = 20);
            translate([u, 24, up_z - 1]) cylinder(d = 9.5, h = 4);
        }
        for (h = r_b_screws) sunk_m3(h[0], h[1], rail_z, up_z);
    }
}
module right_a() translate([0, gantry_len, 0]) mirror([0, 1, 0]) right_a_local();
module right_b() translate([0, gantry_len, 0]) mirror([0, 1, 0]) right_b_local();
module right_bracket() { right_a(); right_b(); }

// carriage arm, local v = 0 at the carriage centre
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
            // pusher finger toward the Y switch: rounded tip, flush (square) where it enters the column
            rbox([arm_col[0], finger_v, 99], [arm_col[1] - arm_col[0], 12, 6], 4);
            translate([arm_col[0], finger_v + 4, 99]) cube([arm_col[1] - arm_col[0], -arm_w - finger_v - 4 + 4, 6]);
        }
        // 2x M3x12 into the back plate pilots, heads in counterbores on the outer face
        for (s = [-1, 1]) translate([arm_col[0] - 1, s * back_hole_dv, back_hole_z]) rotate([0, 90, 0]) {
            cylinder(d = 3.3, h = 20);
            cylinder(d = 6.2, h = 5);
        }
        // Y chain moving end (bending end piece, chain leaves toward +v): pilots from below
        for (i = [0, 1]) pilot(ychain_u, -arm_w + ch_hole_end + i * ch_hole_sp, pad_z - 1, 2.5, 8);
        // pusher: M3x16 self-tapped along -v, lock nut
        translate([(arm_col[0] + arm_col[1]) / 2, finger_v - 1, 102]) rotate([-90, 0, 0]) cylinder(d = 2.5, h = 14);
    }
}

// X flag on the idler block top, local: u = 0 at the striking face, z = 0 on the idler top
module x_flag() {
    difference() {
        union() {
            rbox([0, -5, 0], [16, 30, 4], 4);
            rbox([0, -5, 0], [4, 30, 26], 1.5);
            for (v = [-5, 21]) hull() {            // side gussets
                rbox([0, v, 0], [4, 4, 26], 1.5);
                rbox([0, v, 0], [14, 4, 4], 1.5);
            }
        }
        for (v = [0, 20]) hull() for (u = [7, 13]) translate([u, v, -1]) cylinder(d = 3.4, h = 6);
    }
}

// X chain fixed end at the board end; local: u = 0 at the rail end face (rail toward +u), v as above, z floor
module x_anchor() {
    pad_t = 7;
    difference() {
        union() {
            // one outline per height: floor pad + strip (0..pad_t), strip (..12), ear on the rail end face (..55)
            v0 = xchain_v - ch_w / 2 - 4;
            zext(0, pad_t) rnd(2.4, 0.01) union() { rsq(-5, v0, 0, 22); rsq(-5, v0, 28, v0 + ch_w + 8); }
            zext(pad_t - 0.01, 12) rnd(2.4, 0.01) union() { rsq(-5, v0, 0, 22); }
            zext(12 - 0.01, 55) rnd(2.4, 0.01) rsq(-5, -2, 0, 22);
        }
        translate([-6, 10, 45]) rotate([0, 90, 0]) { cylinder(d = 5.5, h = 10); }   // M5 into the rail end hole
        for (i = [0, 1]) pilot(2 + ch_hole_end + i * ch_hole_sp, xchain_v, pad_t - 6, 2.5, 7);
    }
}

// ---------------- reference geometry ----------------
module endstop_board(edge_dir) {   // generic: drawn by the callers
}
module board_x() {                 // lying flat, lever edge at u = x_edge_u, hole0 at v = x_hole_v[0]
    z = base_z1 + standoff;
    color("Red") translate([x_edge_u - pcb_h, x_hole_v[0] - hole_end, z]) cube([pcb_h, pcb_l, pcb_t]);
    color("Black") translate([x_edge_u - 10, x_hole_v[0] - 1, z + pcb_t]) cube([10, 20, sw_body_t]);
    color("Silver") translate([x_edge_u, x_hole_v[0] - 1, z + pcb_t + sw_body_t / 2]) cube([lever_drop, 17, 0.6]);
}
module board_y() {
    z = base_z1 + standoff;
    color("Red") translate([y_hole_u[0] - hole_end, y_edge_v - pcb_h, z]) cube([pcb_l, pcb_h, pcb_t]);
    color("Black") translate([y_hole_u[0] - 1, y_edge_v - 10, z + pcb_t]) cube([20, 10, sw_body_t]);
    color("Silver") translate([y_hole_u[0] - 1, y_edge_v, z + pcb_t + sw_body_t / 2]) cube([17, lever_drop, 0.6]);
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
    color("DimGray") translate([rail_u[0], rail_v0, rail_z]) cube([40, rail_len, 20]); // Y-chain rail
    color("SandyBrown") translate([39, -6, 55]) cube([40, 42, 26]);                 // idler block (approx)
    // new parts
    color("MediumSeaGreen") junction();
    color("MediumSeaGreen") right_bracket();
    color("Gold") translate([0, vc, 0]) carriage_arm();
    color("Khaki") translate([x_edge_u + 2, 0, 81]) x_flag();
    board_x(); board_y();
    // chains (simplified)
    chain_run(ychain_u, 2 + 26, vc + 60, rail_z + 20);
    chain_run(ychain_u, vc - arm_w, vc + 60, pad_z - ch_h);
    color("OrangeRed", 0.8) translate([xarm_u[0], xchain_v - ch_w / 2, up_z - ch_h]) cube([60, ch_w, ch_h]);
}

// one Creality K1C plate (220 x 220), bed corner at 0,0, 5 mm margins; all 8 pieces, no supports
module print_layout() {
    translate([60, 88, 5]) rotate([0, -90, 0]) x_anchor();                                  // 55 x 105
    translate([117, -74.9, 0]) rotate([-90, 0, 0]) translate([0, -arm_w, 0]) carriage_arm(); // 36 x 117
    translate([119.8, 84, -up_z]) junction_c();                                             // 22 x 89
    translate([207, 3, -up_z]) junction_b();                                                // 60 x 44
    translate([207, 54 - 454, -up_z]) right_b();                                           // 60 x 44
    translate([198, 10, 0]) x_flag();                                                       // 16 x 30
    translate([31, 127.5, -base_z0]) junction_a();                                          // 58 x 45
    translate([94, 128 - 464, -base_z0]) right_a();                                        // 39 x 34
    %translate([0, 0, -1]) cube([220, 220, 1]);                                             // K1C bed
}

if (part == "assembly") assembly();
else if (part == "junction_a") translate([0, 0, -base_z0]) junction_a();
else if (part == "junction_b") translate([0, 0, -up_z]) junction_b();
else if (part == "junction_c") translate([0, 0, -up_z]) junction_c();
else if (part == "right_a") translate([0, -gantry_len, -base_z0]) right_a();
else if (part == "right_b") translate([0, -gantry_len, -up_z]) right_b();
else if (part == "carriage_arm") rotate([-90, 0, 0]) translate([0, -arm_w, 0]) carriage_arm();      // +v face on the bed
else if (part == "x_flag") x_flag();
else if (part == "x_anchor") translate([0, 0, 5]) rotate([0, -90, 0]) x_anchor();      // rail-end face on the bed
else if (part == "print") print_layout();
