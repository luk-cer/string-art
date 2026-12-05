// LEGO-style assembly steps for the X/Y endstops + cable chains (tray version unless y_rail is set).
// Frame = xy_endstops_chains.scad (u, v, z); ExtruH parts come from ExtruH's hbot_010.scad (ghosted).
//   step = 1..11 (scene), icon = part name (single part, for the parts box)
include <../xy_endstops_chains.scad>
use <../../extruh/hbot_010.scad>
part = "none";
step = 1;
icon = "";
ex = 35;            // explode distance for the new parts

module ex_hex(right = false) {       // ExtruH gantry end (ghost): gantry beam, bracket stack, long rail
    m = right ? 1 : 0;
    translate([0, m * gantry_len, 0]) mirror([0, m, 0]) {
        translate([0, 0, 80]) railBracketSupport();
        translate([0, 0, 56]) railBracket();
        translate([-60, 0, 35]) cube([140, 40, 20]);
    }
    translate([-10, right ? gantry_len - 90 : 0, 60]) cube([20, 90, 20]);
}
module ex_carriage(vc) {
    translate([-21, vc, 70]) rotate([0, -90, 180]) penCarriageBack();
    translate([21, vc, 70]) rotate([0, -90, 0]) penCarriage();
    translate([-10, vc - 60, 60]) cube([20, 120, 20]);
}
module ex_idler() translate([550, 0, 55]) { pulleyMount(); pulleyMountSupport(); }
module ex_rail_end() { translate([-100, 0, 35]) cube([160, 40, 20]); translate([-100 - 3 - 20, 0, 35]) cube([20, 160, 20]); }   // 2040 end + the 2020 cross rail

module arrow(p, dir, len = 30) {      // red arrow ending at p, pointing along dir (unit-ish vector)
    color("Red") translate(p) {
        a = atan2(dir[1], dir[0]); b = acos(dir[2] / norm(dir));
        rotate([0, b, a]) { translate([0, 0, -len]) cylinder(d = 1.6, h = len - 4, $fn = 12); translate([0, 0, -4.5]) cylinder(d1 = 4.5, d2 = 0, h = 4.5, $fn = 16); }
    }
}
module screw(L, at, dir = [0, 0, -1], d = 3, head = 5.5, hh = 3) {     // socket screw, tip at 'at' + L*dir
    color("Silver") translate(at) {
        a = atan2(dir[1], dir[0]); b = acos(dir[2] / norm(dir));
        rotate([0, b, a]) { cylinder(d = d, h = L, $fn = 16); translate([0, 0, -hh]) difference() { cylinder(d = head, h = hh, $fn = 24); translate([0, 0, -0.1]) cylinder(d = 2.5, h = 1.6, $fn = 6); } }
    }
}
module rod_pin(at) color("Goldenrod") translate(at) rotate([-90, 0, 0]) cylinder(d = pin_d, h = pin_len, $fn = 20);

vc_s = 140;
module scene(s) {
    if (s == 1) {                     // junction A on the left hex plate
        %ex_hex();
        color("MediumSeaGreen") translate([0, 0, ex]) junction_a();
        for (h = hex_holes) { screw(10, [h[0], h[1], base_z1 + ex + 25]); arrow([h[0], h[1], base_z1 + ex + 20], [0, 0, -1], 14); }
        arrow([30, 50, base_z0 + 8], [0, 0, -1], 25);
    }
    if (s == 2) {                     // endstop boards
        %ex_hex();
        color("MediumSeaGreen") junction_a();
        translate([0, 0, ex]) { board_x(); board_y(); }
        for (h = concat(sw_holes_x(), sw_holes_y())) screw(10, [h[0], h[1], base_z1 + ex + 20]);
        arrow([x_edge_u - 8, 14, base_z1 + ex - 3], [0, 0, -1], 20);
        arrow([-10, y_edge_v - 8, base_z1 + ex - 3], [0, 0, -1], 20);
    }
    if (s == 3) {                     // junction C (X chain arm)
        %ex_hex();
        color("MediumSeaGreen") junction_a(); board_x(); board_y();
        color("SeaGreen") translate([0, 0, ex]) junction_c();
        for (h = j_c_screws) screw(10, [h[0], h[1], arm_top + ex + 18]);
        arrow([-3, -40, up_z + ex - 3], [0, 0, -1], 25);
    }
    if (s == 4) {                     // right A
        %ex_hex(true);
        color("MediumSeaGreen") translate([0, 0, ex]) right_a();
        for (h = hex_holes) screw(10, [h[0], gantry_len - h[1], base_z1 + ex + 25]);
        arrow([-10, gantry_len - 20, base_z0 + 8], [0, 0, -1], 25);
    }
    if (s == 5) {                     // tray joint (same for both joints): 2 pins, push together (epoxy later)
        color("MediumAquamarine") intersection() { tray_segment(0); translate([-100, 110, 0]) cube([200, 100, 200]); }
        color("Aquamarine") translate([0, 40, 0]) intersection() { tray_segment(1); translate([-100, 170, 0]) cube([200, 70, 200]); }
        for (u = pin_u) rod_pin([u, tray_v[1] + 20 - pin_len / 2, pin_z]);
        arrow([ychain_u, 150, tray_top + 4], [0, 1, 0], 25);
        arrow([ychain_u, 240, tray_top + 4], [0, -1, 0], 25);
    }
    if (s == 6) {                     // tray onto the bases
        %ex_hex(); %ex_hex(true);
        color("MediumSeaGreen") { junction_a(); right_a(); } color("SeaGreen") junction_c(); board_x(); board_y();
        color("MediumAquamarine") translate([0, 0, ex]) tray();
        for (h = j_b_screws) screw(20, [h[0], h[1], tray_top + ex + 22]);
        for (h = r_b_screws) screw(20, [h[0], gantry_len - h[1], tray_top + ex + 22]);
        arrow([-40, 250, up_z + ex - 3], [0, 0, -1], 25);
    }
    if (s == 7) {                     // carriage arm
        %ex_carriage(vc_s);
        color("Gold") translate([-ex, vc_s, 0]) carriage_arm();
        for (sv = [-1, 1]) screw(12, [arm_col[0] - ex - 22, vc_s + sv * back_hole_dv, back_hole_z], [1, 0, 0]);
        screw(16, [pusher_u - ex, vc_s + finger_v - 22, fz_mid], [0, 1, 0]);
        arrow([arm_col[0] - ex + 4, vc_s, 140], [1, 0, 0], 25);
    }
    if (s == 8) {                     // Y chain
        %ex_hex(); %ex_carriage(vc_s);
        color("MediumSeaGreen") junction_a(); color("MediumAquamarine") tray(); color("Gold") translate([0, vc_s, 0]) carriage_arm();
        color("OrangeRed") {
            translate([ychain_u - ch_w / 2, 2, chain_floor + ex]) cube([ch_w, 28.6, 6]);
            translate([ychain_u - ch_w / 2, vc_s - arm_w, pad_z - 6 - ex]) cube([ch_w, 28.6, 6]);
        }
        for (k = [0, 1]) screw(8, [ychain_u, 2 + ch_hole_end + k * ch_hole_sp, chain_floor + ex + 20]);
        for (k = [0, 1]) screw(8, [ychain_u, vc_s - arm_w + ch_hole_end + k * ch_hole_sp, pad_z - ex - 20], [0, 0, 1]);
        arrow([ychain_u, 30, chain_floor + ex], [0, 0, -1], 20); arrow([ychain_u, vc_s + 18, pad_z - ex - 2], [0, 0, 1], 20);
    }
    if (s == 9) {                     // X flag on the idler
        %ex_idler();
        color("Khaki") translate([709 + 6 - flag_reach - 150, 0, 81 + ex]) x_flag();
        for (v = [0, 20]) screw(25, [565, v, 81 + ex + 30]);
        arrow([540, 10, 81 + ex - 3], [0, 0, -1], 25);
    }
    if (s == 10) {                    // spacer + X anchor on the rail's outer side (motor end) + X chain fixed end
        %ex_rail_end();
        uc = -100 + (anc_ear[0] + anc_ear[1]) / 2;
        if (anc_mount == "side_slot") color("DimGray") translate([uc - 5, -3, 42]) cube([10, 3, 6]);   // drop-in T-nut in the side slot
        color("Wheat") translate([-100, -ex / 2, 0]) x_spacer();
        color("Tan") translate([-100, -ex, 0]) x_anchor();
        screw(anc_mount == "side_slot" ? 25 : 30, [uc, anc_v1 - ex - 12, 45], [0, 1, 0], 5, 8.5, 5);
        color("OrangeRed") translate([-100 + anc_pad[0] + 0.5, xchain_v - ex - ch_w / 2, 7 + ex]) cube([28.6, ch_w, 6]);
        for (k = [0, 1]) screw(8, [-100 + anc_pad[0] + 0.5 + ch_hole_end + k * ch_hole_sp, xchain_v - ex, 7 + ex + 20]);
        arrow([uc, anc_v1 - ex + 2, 70], [0, 1, 0], 25);
    }
    if (s == 11) {                    // X chain moving end under junction C
        %ex_hex();
        color("MediumSeaGreen") junction_a(); color("SeaGreen") junction_c(); board_x(); board_y(); color("MediumAquamarine") tray_segment(0);
        color("OrangeRed") translate([xarm_u[0], xchain_v - ch_w / 2, up_z - 6 - ex]) cube([28.6, ch_w, 6]);
        for (k = [0, 1]) screw(8, [xarm_u[0] + ch_hole_end + k * ch_hole_sp, xchain_v, up_z - ex - 20], [0, 0, 1]);
        arrow([0, xchain_v, up_z - ex - 2], [0, 0, 1], 20);
    }
}

// the home end is ExtruH's mirrored end (see hand() in the main file): every scene and icon is mirrored
module shown() {
    if (icon == "") scene(step);
    else if (icon == "junction_a") color("MediumSeaGreen") junction_a();
    else if (icon == "junction_c") color("SeaGreen") junction_c();
    else if (icon == "right_a") color("MediumSeaGreen") right_a();
    else if (icon == "tray") color("MediumAquamarine") for (i = [0 : 2]) translate([0, (i - 1) * 30, 0]) tray_segment(i);
    else if (icon == "carriage_arm") color("Gold") carriage_arm();
    else if (icon == "x_spacer") color("Wheat") x_spacer();
    else if (icon == "x_flag") color("Khaki") x_flag();
    else if (icon == "x_anchor") color("Tan") x_anchor();
    else if (icon == "board") board_x();
    else if (icon == "chain_end") color("OrangeRed") cube([28.6, ch_w, 6]);
    else if (icon == "pin") rod_pin([0, 0, 0]);
}
hand() shown();
