// PERSONAL - not for the Printables package.
// Reuses the junction A that was already printed (Y switch standoffs at the old, mirrored-board positions):
// a printed adapter sits on the two old Y standoffs and carries the Y board at the corrected position,
// raised by the adapter, so the carriage arm finger is raised to match.
//   part = y_adapter | carriage_arm | y_hook | plate | assembly_check
// Overrides of the main file's values (OpenSCAD: the last assignment wins, the main file's modules use them).
include <../xy_endstops_chains.scad>

part = "plate";

old_y_hole_u = [-21.4, -21.4 + hole_sp];     // Y standoffs on the printed junction A
ad_t   = 4;                                  // adapter plate (screw heads sunk 3 into it)
ad_boss = 2.5;                               // new standoffs on the adapter (clear the PCB's solder pins)
ad_z0  = base_z1 + standoff;                 // top of the old standoffs (97.5)
ad_lift = ad_t + ad_boss;                    // the Y board sits this much higher than in the main design

// corrected Y board, moved 0.8 mm toward the gantry centre so the adapter clears the X board edge
y_hole_u = [9.5, 9.5 - hole_sp];
// finger raised with the board: pusher at the lever height (board top + half the switch body)
finger_z = [104.5, 112.5];

echo(str("MINE: Y lever z ", ad_z0 + ad_lift + pcb_t + sw_body_t / 2, ", pusher z ", (finger_z[0] + finger_z[1]) / 2));

hy = y_edge_v - edge_hole;                   // hole line (v), same for old and new
module y_adapter() {
    difference() {
        union() {
            zext(ad_z0, ad_z0 + ad_t) rnd(3, 0.01) hull()
                for (u = concat(old_y_hole_u, y_hole_u)) translate([u, hy]) circle(r = 4.2);
            for (u = y_hole_u) translate([u, hy, ad_z0 + ad_t - 0.01]) cylinder(d = 6.5, h = ad_boss + 0.01);
        }
        for (u = old_y_hole_u) sunk_m3(u, hy, ad_z0 + ad_t, ad_z0, 3);          // M3x10 into the old standoffs
        for (u = y_hole_u) pilot(u, hy, ad_z0 + 0.8, 2.5, 10);                   // board screws M3x8, self-tapped
    }
}
module board_y_mine() translate([0, 0, ad_lift]) board_y();

if (part == "y_adapter") translate([0, 0, -ad_z0]) y_adapter();
if (part == "plate") {                       // K1C: adapter, arm, hook, flag, spacer
    translate([-74.9, 151, 0]) carriage_arm_print();
    translate([150, 160, 0]) y_hook_print();
    translate([115, 13, 0]) x_flag();
    translate([150, 120, 0]) rotate([0, 0, 90]) translate([0, 0, spacer_t]) rotate([0, -90, 0]) x_spacer();
    translate([60, 60, -ad_z0]) y_adapter();
    %translate([0, 0, -1]) cube([220, 220, 1]);
}
if (part == "assembly_check") {              // the printed junction A + adapter + boards + arm at home
    color("MediumSeaGreen") junction_a_old();
    color("Wheat") y_adapter();
    board_x_old(); board_y_mine();
    color("Gold") translate([0, 86, 0]) carriage_arm();
}
// the printed junction A / X board: main design with the old switch positions
module junction_a_old() translate([0, 0, base_z0]) import("../out/old/xy_junction_a.stl");
module board_x_old() translate([-1, 0, 0]) board_x();
