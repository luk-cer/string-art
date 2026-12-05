// ExtruH context for the renders: the stock ExtruH frame, gantry and pen carriage (from ExtruH's own
// hbot_010.scad by pittance, CC BY-SA 4.0 - put it in hardware/extruh/), with the gantry moved by dx
// along the rails and the pen carriage by dy along the gantry. Coordinates = ExtruH's assembly2().
include <../../extruh/hbot_010.scad>

module extruh_context(dx = 0, dy = 0, belts_on = true) {
    // 2040 rails
    color("DimGray") translate([motorEndSpc, 40, 45]) rotate([-90, 0, 0]) rotate([0, 90, 0]) vSlot40(len2040);
    color("DimGray") translate([motorEndSpc, len2020 + 40 - 40, 45]) rotate([-90, 0, 0]) rotate([0, 90, 0]) vSlot40(len2040);
    // our 2020 cross rail between the motors (not in stock ExtruH): 500 mm, ends flush with the 2040s' outer
    // faces, same height, 3 mm in front of their motor ends; the motor mounts sit half on it, half on the 2040s
    color("DimGray") translate([motorEndSpc - 3 - 10, 20, 45]) rotate([-90, 0, 0]) vSlot20(len2020);
    // steppers + mount, end pulleys + idler mounts
    // motors + mounts moved out past the cross rail (as built: motor centre ~36 mm beyond the 2020's centre)
    motor_dx = -19;
    translate([motor_dx, 0, 0]) {
        translate([-1.05, -1.05, 8]) stepper();
        translate([-1.05, len2020 - 1.05, 8]) stepper();
        for (m = [0, 1]) translate([0, m * 540, 0]) mirror([0, m, 0]) translate([20, 20, 52 + 3]) stepperMount2();
    }
    translate([len2040 + motorEndSpc - 20, 20, 65]) printPulley(12, 6.5, 18, 1.5, 0.1);
    translate([len2040 + motorEndSpc - 20, 20 + len2020, 65]) printPulley(12, 6.5, 12 + 4, 1.5, 0.1);
    translate([len2040, 20, 52 + 3]) { pulleyMount(); pulleyMountSupport(); }
    translate([0, 540, 0]) mirror([0, 1, 0]) translate([len2040, 20, 52 + 3]) { pulleyMount(); pulleyMountSupport(); }
    // feet at both motor corners, under the 2020's end and the 2040's start (as built; flange 15 mm past the outer face)
    for (m = [0, 1]) translate([0, m * 540, 0]) mirror([0, m, 0]) translate([motorEndSpc - 3 - 20, 20, 0]) railFoot(35);
    if (belts_on && dx == 0 && dy == 0) belts();
    translate([dx, 0, 0]) {
        // gantry 2020 + rail brackets + rollers + mid pulleys
        color("LightGrey") translate([150, 40 - 20, 70]) rotate([-90, 0, 0]) vSlot20(len2020);
        translate([130, 33.1, 66.7 - 1.1]) pulley();
        translate([130, 20 + len2020 - 33.1 + 20, 66.7 - 1.1]) pulley();
        translate([130 + 40, 33.1, 66.7 - 1.1]) pulley();
        translate([130 + 40, 20 + len2020 - 33.1 + 20, 66.7 - 1.1]) pulley();
        for (m = [0, 1]) translate([0, m * 540, 0]) mirror([0, m, 0]) {
            translate([150, 40 - 20, 56]) railBracket();
            translate([150, 40 - 20, 56 + 20 + 4]) railBracketSupport();
            translate([150, 40 - 20, 28]) railBracketLower();
            translate([150, 40 - 20, 45]) {
                translate([40, -wheelRailShift, 0]) vRoller();
                translate([-40, -wheelRailShift, 0]) vRoller();
                translate([20, 40 + wheelRailShift, 0]) vRoller();
            }
        }
        // pen carriage (front + back plates, rollers), moved along the gantry by dy
        translate([0, -160 + dy, 0]) {
            translate([150, 250, 70 + 10 + wheelRailShift]) rotate([0, 90, 0]) vRoller();
            translate([150, 250 + 40, 70 + 10 + wheelRailShift]) rotate([0, 90, 0]) vRoller();
            translate([150, 250 + 40 / 2, 70 - 10 - wheelRailShift]) rotate([0, 90, 0]) vRoller();
            translate([150 + 21, 250 + 40 / 2, 70]) rotate([0, -90, 0]) penCarriage();
            translate([150 + 21 - 42, 250 + 40 / 2, 70]) rotate([0, -90, 180]) penCarriageBack();
        }
    }
}
