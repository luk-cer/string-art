// LEGO-style assembly steps for the stepper pen lift v7. Frame = stepper_pen_lift_v7.scad
// (origin = outer face of the ExtruH pen carriage at the gantry centre, +X away from it, +Z up).
// The ExtruH pen carriage comes from ExtruH's hbot_010.scad (put it in hardware/extruh/).
//   step = 1..10 (scene), icon = part name (single part, for the parts box)
include <../stepper_pen_lift_v7.scad>
use <../../extruh/hbot_010.scad>
part = "none";
step = 1;
icon = "";
ex = 30;

module arrow(p, dir, len = 25) {
    color("Red") translate(p) {
        a = atan2(dir[1], dir[0]); b = acos(dir[2] / norm(dir));
        rotate([0, b, a]) { translate([0, 0, -len]) cylinder(d = 1.4, h = len - 4, $fn = 12); translate([0, 0, -4]) cylinder(d1 = 4, d2 = 0, h = 4, $fn = 16); }
    }
}
module screw(L, at, dir = [0, 0, -1], d = 3, head = 5.5, hh = 3) {
    color("Silver") translate(at) {
        a = atan2(dir[1], dir[0]); b = acos(dir[2] / norm(dir));
        rotate([0, b, a]) { cylinder(d = d, h = L, $fn = 16); translate([0, 0, -hh]) cylinder(d = head, h = hh, $fn = 24); }
    }
}
module ex_carriage() {                    // ExtruH pen carriage + gantry beam (context)
    rotate([0, -90, 0]) penCarriage();
    translate([-42, 0, 0]) rotate([0, -90, 180]) penCarriageBack();
    %translate([-31, -120, -10]) cube([20, 240, 20]);
}
module c_back()   color("Orange") back();
module c_bars()   color("DarkOrange") { bar_top(); bar_bottom(); }
module c_motor()  { color("OrangeRed") translate([0, 0, shaft_z]) rotate([0, -90, 0]) spacer(); motor(); }
module c_crank()  color("Khaki") crank_placed(0);
module c_slide()  color("SkyBlue") translate([0, 0, slide_z(0)]) slide();
module c_rods()   color("Silver") for (s = [-1, 1]) translate([rod_x, s * rod_y, bot0 + 1.5]) cylinder(d = rod_d, h = top1 - bot0 - 1.5);
module c_board()  color("Red") translate([sw_pcb_x, sw_hole_y[0] - sw_hole_end, sw_edge_z]) cube([sw_pcb_t, sw_pcb_l, sw_pcb_h]);
module c_front()  color("Gold") front();
pz = slide_z(0) + body_h / 2;
col_top = slide_z(0) + ceil_l + ledge_t;

module scene(s) {
    if (s == 1) {                         // knob: nut pressed in, M3x25 through, glue
        color("Goldenrod") knob();
        color("DimGray") translate([0, 0, 7 + ex]) cylinder(d = 6.2, h = 2.4, $fn = 6);
        screw(25, [0, 0, -ex - 25], [0, 0, 1]);
        arrow([0, 0, 9 + ex - 3], [0, 0, -1], 20); arrow([0, 0, -6], [0, 0, 1], 20);
    }
    if (s == 2) {                         // bottom bar onto the back plate, screws from the back
        c_back();
        color("DarkOrange") translate([ex, 0, 0]) bar_bottom();
        for (p = posts()) if (p[1] < 0) screw(12, [-ex, p[0], p[1]], [1, 0, 0]);
        arrow([bar_x0 + ex - 2, 0, post_z[1]], [-1, 0, 0], 20);
    }
    if (s == 3) {                         // motor + spacer behind the plate
        c_back(); color("DarkOrange") bar_bottom();
        translate([-ex, 0, 0]) c_motor();
        for (h = motor_holes()) screw(16, [plate_t + boss_h + 20, h[0], h[1]], [-1, 0, 0]);
        arrow([-setback - ex - 5, 0, shaft_z + 30], [1, 0, 0], 25);
    }
    if (s == 4) {                         // crank on the shaft + pin
        c_back(); color("DarkOrange") bar_bottom(); c_motor();
        translate([ex, 0, 0]) c_crank();
        arrow([crank_x1 + ex + 12, 0, shaft_z + crank_r + 18], [-1, 0, 0], 22);
    }
    if (s == 5) {                         // endstop board on the standoffs
        c_back(); color("DarkOrange") bar_bottom(); c_motor(); c_crank();
        translate([ex, 0, 0]) c_board();
        for (y = sw_hole_y) screw(12, [sw_pcb_x + sw_pcb_t + ex + 18, y, sw_hole_z], [-1, 0, 0]);
        arrow([sw_pcb_x + ex - 3, 0, sw_edge_z + sw_pcb_h + 4], [-1, 0, 0], 20);
    }
    if (s == 6) {                         // pen holder in, top bar pushed on from the front, screws from the back
        c_back(); color("DarkOrange") bar_bottom(); c_motor(); c_crank(); c_board();
        c_slide();
        color("DarkOrange") translate([ex, 0, 0]) bar_top();
        for (p = posts()) if (p[1] > 0) screw(12, [-ex, p[0], p[1]], [1, 0, 0]);
        arrow([fx0 + ex + 6, 0, post_z[0]], [-1, 0, 0], 22);
    }
    if (s == 7) {                         // rods down through the top bar and slide into the bottom bar
        c_back(); c_bars(); c_motor(); c_crank(); c_board(); c_slide();
        color("Silver") for (sv = [-1, 1]) translate([rod_x, sv * rod_y, bot0 + 1.5 + 60]) cylinder(d = rod_d, h = top1 - bot0 - 1.5);
        for (sv = [-1, 1]) arrow([rod_x, sv * rod_y, top1 + 56], [0, 0, -1], 22);
    }
    if (s == 8) {                         // onto the ExtruH pen carriage
        ex_carriage();
        translate([ex, 0, 0]) { c_back(); c_bars(); c_motor(); c_crank(); c_board(); c_slide(); c_rods(); }
        for (h = carriage_holes) screw(10, [plate_t + boss_h + ex + 16, h[0], h[1]], [-1, 0, 0]);
        arrow([ex - 4, 0, 40], [-1, 0, 0], 22);
    }
    if (s == 9) {                         // front panel, pad, knob
        ex_carriage(); c_back(); c_bars(); c_motor(); c_crank(); c_board(); c_slide(); c_rods();
        color("Gold") translate([ex, 0, 0]) front();
        for (p = posts()) screw(12, [fx1 + boss_h + ex + 16, p[0], p[1]], [-1, 0, 0]);
        color("DimGray") translate([ch_front + 1 + ex / 2, 0, pz - pad_l / 2]) rotate([0, -90, 0]) rotate([0, 0, 90]) translate([0, 0, -pad_t]) pad();
        color("Goldenrod") translate([fx1 + 3 + 2 * ex, 0, pz]) rotate([0, 90, 0]) knob();
        screw(25, [fx1 + 3 + 2 * ex - 2, 0, pz], [-1, 0, 0]);
        arrow([fx1 + 2 * ex - 4, 0, pz + 14], [-1, 0, 0], 22);
    }
    if (s == 10) {                        // switch pusher + pen
        ex_carriage(); c_back(); c_bars(); c_motor(); c_crank(); c_board(); c_slide(); c_rods(); c_front();
        color("Goldenrod") translate([fx1 + 3, 0, pz]) rotate([0, 90, 0]) knob();
        screw(16, [pusher_x, pusher_y, col_top + 30], [0, 0, -1]);
        color("DimGray") translate([pusher_x, pusher_y, col_top + 12]) cylinder(d = 6.2, h = 2.4, $fn = 6);
        color("White") translate([pen_x, 0, paper_z + 40]) cylinder(d = pen_d, h = 170);
        arrow([pen_x, 0, top1 + 135], [0, 0, -1], 25);
    }
}

if (icon == "") scene(step);
else if (icon == "back") c_back();
else if (icon == "spacer") color("OrangeRed") spacer();
else if (icon == "motor") motor();
else if (icon == "crank") color("Khaki") crank();
else if (icon == "bar_bottom") color("DarkOrange") bar_bottom();
else if (icon == "bar_top") color("DarkOrange") bar_top();
else if (icon == "slide") color("SkyBlue") slide();
else if (icon == "front") color("Gold") front();
else if (icon == "knob") color("Goldenrod") knob();
else if (icon == "pad") color("DimGray") pad();
else if (icon == "board") color("Red") cube([sw_pcb_l, sw_pcb_h, sw_pcb_t]);
else if (icon == "rod") color("Silver") rotate([0, 90, 0]) cylinder(d = rod_d, h = 70);
else if (icon == "sleeve") color("Silver") cylinder(d = sleeve_d, h = sleeve_l);
else if (icon == "nut") color("DimGray") cylinder(d = 6.2, h = 2.4, $fn = 6);
