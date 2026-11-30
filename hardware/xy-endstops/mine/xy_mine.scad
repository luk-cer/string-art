// PERSONAL - not for the Printables package.
// What this machine still needs after the mirror fix, as K1C plates:
//   part = junctions  - junction A + junction C + right A (orange)
//   part = rest       - carriage arm + X flag + spacer (later)
// Reused as printed (black ASA):
//   - the old tray ends   -> swapped: old tray_right at the home end (drill 2x 2.5 mm for the Y chain's
//                            fixed end, channel centre line, 6 and 14 mm from the riser end), old tray_left at the far end
//   - the old X anchor    -> turned 90 deg against the rail's side (+ spacer), pad holes re-drilled along the rail
include <../xy_endstops_chains.scad>

part = "junctions";
module junctions_plate() {
    translate([39.5, 5.5, -base_z0]) junction_a();                       // ~62 x 45
    translate([120, 5 - xarm_v0, -up_z]) junction_c();                    // 22 x 53.5
    translate([60, 120 - gantry_len, -base_z0]) right_a();                 // 39 x 34
    %translate([0, 0, -1]) cube([220, 220, 1]);
}
module rest_plate() {
    translate([-74.9, 151, 0]) carriage_arm_print();
    translate([150, 60, 0]) x_flag();
    translate([150, 120, 0]) translate([0, -35, 0]) rotate([-90, 0, 0]) x_spacer();
    %translate([0, 0, -1]) cube([220, 220, 1]);
}
if (part == "junctions") plate_hand() junctions_plate();
if (part == "rest") plate_hand() rest_plate();
