// Renders of the X/Y endstops + cable chains on a stock ExtruH, for the Printables page.
// Needs ExtruH's hbot_010.scad in hardware/extruh/ (see extruh_ctx.scad). Run render/build_renders.sh.
//   view  = overview | left_end | carriage | x_home | x_anchor | exploded
//   y_rail = tray | 2040 | 2020
include <../xy_endstops_chains.scad>
use <extruh_ctx.scad>
use <v7_ctx.scad>
part = "none";
view = "overview";

// ExtruH assembly2() coordinates: gantry centre x = 150 + dx, our (u, v, z) frame = ExtruH (x - 150 - dx, y - 20, z)
L_y = 450; L_x = 1000;                  // chain lengths

module chain_bend(R, along_u) {         // 180 deg bend, ring in the plane of travel, bulging toward +travel
    if (along_u) rotate([90, 0, 0]) rotate([0, 0, -90]) rotate_extrude(angle = 180, $fn = 48)
        translate([R - ch_h / 2, 0]) square([ch_h, ch_w]);
    else rotate([0, 90, 0]) rotate_extrude(angle = 180, $fn = 48) translate([R - ch_h / 2, 0]) square([ch_h, ch_w]);
}

module our_parts(dx, vc) {
    translate([150 + dx, 20, 0]) {
        color("MediumSeaGreen") { junction_a(); right_a(); }
        color("SeaGreen") junction_c();
        if (y_rail == "tray") color("MediumAquamarine") tray();
        else { color("MediumAquamarine") { junction_b(); right_b(); }
               color("SlateGray") translate([rail_u[0], rail_v0, rail_z]) cube([rail_w, 500, 20]); }
        color("Gold") translate([0, vc, 0]) carriage_arm();
        board_x(); board_y();
        // Y chain: fixed end on the tray/rail at the left, moving end under the carriage arm
        zl = chain_floor; zc = zl + ch_h / 2 + ch_R;
        v_m = vc - arm_w + 28.6; v_f = 2 + 28.6;
        v_b = (L_y - PI * ch_R + v_f + v_m) / 2;
        color("OrangeRed") {
            translate([ychain_u - ch_w / 2, v_f, zl]) cube([ch_w, v_b - v_f, ch_h]);
            translate([ychain_u - ch_w / 2, v_m, pad_z - ch_h]) cube([ch_w, v_b - v_m, ch_h]);
            translate([ychain_u - ch_w / 2, v_b, zc]) chain_bend(ch_R, false);
            translate([ychain_u - ch_w / 2, 2, zl]) cube([ch_w, 28.6, 5]);            // fixed end piece
            translate([ychain_u - ch_w / 2, vc - arm_w, pad_z - 5]) cube([ch_w, 28.6, 5]); // moving end piece
        }
    }
    // X chain: fixed end on the anchor's pad (motor end, beside the rail), moving end under junction C
    xf = motorEndSpc + anc_pad[0] + 0.5 + 28.6; xm = 150 + dx + xarm_u[0] + 28.6;
    zlo = 7; zup = up_z - ch_h; Rx = (zup - zlo) / 2 + 0.0;
    xb = (L_x - PI * Rx + xf + xm) / 2;
    color("OrangeRed") translate([0, 20 + xchain_v - ch_w / 2, 0]) {
        translate([xf, 0, zlo]) cube([xb - xf, ch_w, ch_h]);
        translate([xf - 28.6, 0, zlo]) cube([28.6, ch_w, 5]);                         // fixed end piece on the anchor's pad
        translate([xm, 0, zup]) cube([xb - xm, ch_w, ch_h]);
        translate([xb, ch_w, zlo + ch_h / 2 + Rx]) chain_bend(Rx, true);
    }
    color("Khaki") translate([709 + 6 - flag_reach, 20, 81]) x_flag();          // on the home-end idler top
    color("Tan") translate([motorEndSpc, 20, 0]) x_anchor_set();                    // rail side at the motor end
    translate([171 + dx, 20 + vc, 70]) v7_lift();                               // pen lift on the carriage face
}
motorEndSpc = 50;

module scene(dx, vc) { extruh_context(dx, vc - 90, false); our_parts(dx, vc); }

// gantry at the X home position: the switch clicks just before the arm plate meets the idler
dx_home = (709 + 6 - flag_reach) - (x_edge_u + lever_drop - 2) - 150;

// the home end is ExtruH's mirrored end (see hand() in the main file): the whole scene is mirrored
module view_scene() {
    if (view == "overview") scene(0, 140);
    else if (view == "left_end") scene(0, 120);
    else if (view == "carriage") scene(0, 220);
    else if (view == "x_home") scene(dx_home, 140);
    else if (view == "x_anchor") scene(0, 140);
    else if (view == "exploded") {          // junction pieces + tray end, lifted apart along the screw axes
        translate([150, 20, 0]) {
            color("MediumSeaGreen") junction_a();
            color("SeaGreen") translate([0, -25, 40]) junction_c();
            if (y_rail == "tray") color("MediumAquamarine") translate([0, 0, 40]) tray_segment(0);
            else color("MediumAquamarine") translate([0, 0, 40]) junction_b();
            translate([0, 0, 25]) { board_x(); board_y(); }
            color("Silver") for (h = concat(j_b_screws, j_c_screws)) translate([h[0], h[1] - (h[1] < 10 && h[0] > -14 ? 25 : 0), 90])
                cylinder(d = 1.2, h = 80);
        }
        translate([150, 20, 0]) color("Orange", 0.35) translate([0, 0, 80]) linear_extrude(6) hull() for (p = hex_pts) translate(p) circle(r = 6);
    }
}
hand() view_scene();
