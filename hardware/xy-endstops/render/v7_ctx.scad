// The stepper pen lift v7 (this repo), placed by the caller on the pen carriage's outer face.
include <../../pen-lift/stepper_pen_lift_v7.scad>
part = "none";

module v7_lift() {
    color("Orange") back();
    color("DarkOrange") { bar_top(); bar_bottom(); }
    color("Gold", 0.9) front();
    color("OrangeRed") translate([0, 0, shaft_z]) rotate([0, -90, 0]) spacer();
    motor();
    color("Khaki") crank_placed(0);
    color("SkyBlue") translate([0, 0, slide_z(0)]) slide();
    color("Silver") for (s = [-1, 1]) translate([rod_x, s * rod_y, bot0 + 1.5]) cylinder(d = rod_d, h = top1 - bot0 - 1.5);
    color("Red") translate([sw_pcb_x, sw_hole_y[0] - sw_hole_end, sw_edge_z]) cube([sw_pcb_t, sw_pcb_l, sw_pcb_h]);
    color("Goldenrod") translate([fx1 + 3, 0, slide_z(0) + body_h / 2]) rotate([0, 90, 0]) knob();
}
