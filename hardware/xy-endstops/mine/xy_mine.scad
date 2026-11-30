// PERSONAL - not for the Printables package.
// One K1C plate with what this machine still needs after the mirror fix. Reused as printed:
//   - the old junction A  -> goes on the OTHER (far) hex plate, in place of right_a
//   - the old tray ends   -> swapped: old tray_right at the home end (drill 2x 2.5 mm for the Y chain's
//                            fixed end, channel centre line, 6 and 14 mm from the riser end), old tray_left at the far end
//   - the old X anchor    -> turned 90 deg against the rail's side (+ spacer), pad holes re-drilled along the rail
// Skip x_flag / x_spacer in the slicer if the 42 mm flag / the spacer block are already printed.
include <../xy_endstops_chains.scad>

part = "mine";
module mine_plate() {
    translate([39.5, 5.5, -base_z0]) junction_a();                       // ~62 x 45
    translate([120, 5 - xarm_v0, -up_z]) junction_c();                    // 22 x 53.5
    translate([-74.9, 151, 0]) carriage_arm_print();
    translate([150, 60, 0]) x_flag();
    translate([150, 120, 0]) translate([0, -35, 0]) rotate([-90, 0, 0]) x_spacer();
    %translate([0, 0, -1]) cube([220, 220, 1]);
}
if (part == "mine") plate_hand() mine_plate();
