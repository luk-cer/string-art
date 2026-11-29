// Renders for the Printables page of stepper pen lift v7.
//   openscad -D 'view="exploded"' --imgsize 1800,1350 -o exploded.png renders.scad
// view = assembly | exploded | print | springs
// crank_angle (from v7) poses the lift: 0 = pen down, 29 = Z5 pen up, 50 = homing switch.

view = "assembly";

include <../stepper_pen_lift_v7.scad>
part = "none";          // silence v7's own output

module board() {        // endstop board stand-in: PCB, microswitch, lever
    color("Red") translate([sw_pcb_x, sw_hole_y[0] - sw_hole_end, sw_edge_z]) cube([sw_pcb_t, sw_pcb_l, sw_pcb_h]);
    color("Black") translate([sw_pcb_x + sw_pcb_t, sw_hole_y[0] - 1, sw_edge_z + 0.7]) cube([sw_body_t, 20, 10]);
    color("Silver") translate([pusher_x - 0.3, sw_hole_y[0] - 1, sw_edge_z - sw_lever_drop]) cube([0.6, 17, 0.6]);
}

module exploded() {
    color("Orange") back();
    color("DimGray") translate([-setback - motor_len - 30, -mh, shaft_z - mh]) cube([motor_len, motor_w, motor_w]);
    color("Silver") cyl_x(-setback - 30, shaft_len, 0, shaft_z, 5);
    color("OrangeRed") translate([-16, 0, shaft_z]) rotate([0, -90, 0]) spacer();
    color("Khaki") translate([42, 0, 0]) crank_placed(0);
    translate([0, 0, 28]) board();
    color("DarkOrange") { bar_top(); translate([0, 0, -20]) bar_bottom(); }
    color("SkyBlue") translate([62, 0, slide_z(0)]) slide();
    color("DimGray") translate([62 + sl_x1 + 14, 0, slide_z(0) + body_h / 2 - pad_l / 2])
        rotate([0, -90, 0]) rotate([0, 0, 90]) translate([0, 0, -pad_t]) pad();
    color("Gold") translate([95, 0, 0]) front();
    color("Goldenrod") translate([fx1 + 112, 0, slide_z(0) + body_h / 2]) rotate([0, 90, 0]) knob();
    color("Silver") for (s = [-1, 1])
        translate([rod_x, s * rod_y, top1 + 60]) cylinder(d = rod_d, h = top1 - bot0 - 1.5);
}

if (view == "assembly") assembly();
else if (view == "exploded") exploded();
else if (view == "print") print_layout();
