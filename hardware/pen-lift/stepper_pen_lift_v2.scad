/*  Compact spring-loaded stepper pen lift for the ExtruH pen plotter - v2
    ------------------------------------------------------------------------
    Same mechanism as stepper_pen_lift.scad, restyled after the ExtruH parts
    and split in two so the motor can be fitted:

      body  : back plate + side wall + floor + rod blocks + switch face, one piece.
              Prints lying on the back plate (the biggest flat face), so every
              boss and counterbore grows straight up - no supports.
      front : motor plate. The motor is screwed to it first (shaft through the
              plate), then the plate + motor slide into the body from the front
              and 5x M3x12 screw into the ends of the walls / rod blocks.
      slide : pen carriage riding on two 3 mm rods
      arm   : tapered lever on the motor shaft

    Style (after ExtruH): plates are hulls of round corners, every screw hole is
    printed as a 2.5 mm pilot in a round boss so it can be drilled to size,
    heads sit in 6.1 mm counterbores (ExtruH boltHole(3.1, 6.1, ...)).

    Assembly coordinates
      origin = outer face of the pen carriage, at the 2020 pen-arm centreline
      +X away from the carriage, +Y along the 2020 arm, +Z up
      paper / board top is at Z = -70 (from hbot_010.scad: rail centre 70 mm)

    Parts:  openscad -D 'part="body"' -o body.stl stepper_pen_lift_v2.scad
            part = assembly | body | front | slide | arm | print

    ExtruH by pittance (CC BY-SA 4.0); lift concept after geodave (CC BY 4.0).
    This derivative: CC BY-SA 4.0.
*/

part = "assembly";  // [assembly, body, front, slide, arm, print]
detail = $preview ? 48 : 128;
$fn = detail;

// ---------------- interface to ExtruH pen carriage ----------------
carriage_holes = [[0, 15], [15, 5], [-15, 5], [0, -3]];  // [Y, Z]
paper_z = -70;

// ---------------- holes: printed as pilots, drill to size ----------------
pilot     = 2.5;    // M3 pilot: drill 3.3 for clearance, or tap / self-tap M3
m2_tap    = 1.8;
rod_pilot = 2.7;    // drill 2.9 for a press fit on 3 mm rod
head_d    = 6.1;    // M3 socket head counterbore (ExtruH value)
head_h    = 3.1;
boss_d    = 10;     // carriage-screw bosses, inside the back plate
boss_h    = 3;
mboss_d   = 10;     // screw bosses on the outside of the front plate
mboss_h   = 2;
fscrew_len = 12;    // front plate screws M3x12: pilot depth in the body

// ---------------- styling ----------------
r_out  = 3;         // outer edge radius
fillet = 2.5;       // inside fillets
back_window = true; // open the back plate behind the motor (saves filament)

// ---------------- motor ----------------
motor_w       = 42.3;
motor_len     = 23;     // body length of 17HS4023 - measure yours
motor_boss_d  = 22;
motor_hole_sp = 31;
motor_y       = -12;    // shaft position
motor_z       = -35;

// ---------------- frame ----------------
back_t  = 4;
front_t = 4;
wall    = 7;        // thick enough for the front plate screws
floor_t = 7;
clr     = 0.3;

mh       = motor_w / 2;
motor_x0 = back_t + boss_h + 0.5;   // motor rear face, clear of bosses and fillets
front_x0 = motor_x0 + motor_len;    // motor flange face = front plate rear = body front
front_x1 = front_x0 + front_t;
wall_y1  = motor_y - mh - clr;
wall_y0  = wall_y1 - wall;
floor_z1 = motor_z - mh - clr;
floor_z0 = floor_z1 - floor_t;
body_z0  = floor_z0;
motor_top = motor_z + mh;

// ---------------- pen slide ----------------
pen_d    = 11.5;        // pen barrel diameter where it is clamped
rod_d    = 3;
slide_y0 = 13;
slide_y1 = 35;
pen_y    = (slide_y0 + slide_y1) / 2;
slide_x0 = back_t + 1;
slide_x1 = front_x0 - 0.5;          // slide stays inside the body
rod_x    = [10, slide_x1 - 4];
pen_x    = (rod_x[0] + rod_x[1]) / 2;
slide_h  = 20;
ledge_t  = 7;
ledge_y1 = 26;
clamp_boss_d = 8;                   // pad around the pen clamp screws
clamp_boss_h = 2.5;

// rod blocks (top one also carries the switch on its +Y face)
blk_y0    = 10;
top_y     = slide_y1 + 3;
blk_lo_z1 = floor_z1 + 2;           // slide rests here
blk_up_z0 = motor_top + clr;        // underside of upper rod block

// switch (KW10 style 20 x 10.2 x 6.4) on the +Y face of the upper block
sw_cx      = pen_x;
sw_hole_z  = -6;
sw_hole_sp = 9.5;
tab_x0 = slide_x1 - 11; tab_x1 = slide_x1 - 2;
pusher_x = (tab_x0 + tab_x1) / 2; pusher_y = top_y + 3.2;
pusher_boss_d = 8; pusher_boss_h = 6;

// ---------------- arm ----------------
arm_r  = 28;            // shaft to tip centre
arm_x0 = front_x1 + mboss_h + 2;    // 2 mm clear of the screw heads
arm_t  = 8;
hub_d  = 14;
tip_d  = 8;
ledge_x1 = arm_x0 + arm_t + 1.5;

// ---------------- front plate ----------------
// 5 screws front plate -> body, [Y, Z]: wall top, wall bottom, floor, lower block, upper block
fscrews = [[wall_y0 + wall / 2, -5],
           [wall_y0 + wall / 2, body_z0 + floor_t / 2],
           [motor_y,            body_z0 + floor_t / 2],
           [top_y - 4.5,        (body_z0 + blk_lo_z1) / 2],
           [top_y - 4.5,        blk_up_z0 + 4]];
// window the ledge passes through
win = [blk_y0, blk_lo_z1, top_y - 10, blk_up_z0];

// ---------------- assembly pose ----------------
arm_angle = 0;
slide_z = motor_z + arm_r * sin(arm_angle) + tip_d / 2 - (slide_h - ledge_t);

echo(str("Z steps/mm at 1/16 microstep (tip arc): ", 3200 / (2 * PI * arm_r)));
echo(str("Size X x Y x Z: ", front_x1 + mboss_h, " x ", top_y - wall_y0, " x ", 21 - body_z0));
echo(str("Slide travel (bottom): ", blk_lo_z1, " .. ", blk_up_z0 - slide_h, ", rest at ", slide_z));

// ==================================================================
// helpers

// rounded rectangle, per-corner radius r = [x0y0, x1y0, x1y1, x0y1]
module rr2d(x0, y0, x1, y1, r = [0, 0, 0, 0]) {
    pts = [[x0, y0], [x1, y0], [x1, y1], [x0, y1]];
    sg  = [[1, 1], [-1, 1], [-1, -1], [1, -1]];
    hull() for (i = [0:3]) {
        if (r[i] > 0) translate(pts[i] + sg[i] * r[i]) circle(r = r[i]);
        else translate(pts[i] + sg[i] * 0.005) square(0.01, center = true);
    }
}
module box_z(x0, x1, y0, y1, z0, z1, r = [0, 0, 0, 0])      // r in (x, y)
    translate([0, 0, z0]) linear_extrude(z1 - z0) rr2d(x0, y0, x1, y1, r);
// extrude a 2D (y, z) shape along +X from x0
module extrude_x(x0, len) rotate([90, 0, 90]) translate([0, 0, x0]) linear_extrude(len) children();
module cyl_x(x0, len, y, z, d) translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = len);

// teardrop with its tip cut flat at the circle (prints as a horizontal hole)
module tear(d) intersection() {
    hull() { circle(d = d); translate([0, d / 2 * sqrt(2)]) square(0.01, center = true); }
    square(d, center = true);
}
// hole along Z; the body prints with +X up, so the tip points +X
module hole_z(x, y, z0, len, d) translate([x, y, z0]) linear_extrude(len) rotate(-90) tear(d);

// ==================================================================
module back_plate_2d() {        // (y, z): ExtruH style hull around the screw bosses
    hull() {
        for (h = carriage_holes) translate(h) circle(d = boss_d + 2);
        translate([wall_y0 + r_out, body_z0 + r_out]) circle(r = r_out);
        translate([wall_y0 + r_out, -r_out]) circle(r = r_out);
        translate([top_y - r_out, body_z0 + r_out]) circle(r = r_out);
        translate([top_y - r_out, -r_out]) circle(r = r_out);
    }
}

module frame2d() {              // (y, z) section of wall + floor + rod blocks
    offset(r = -fillet) offset(delta = fillet)          // inside fillets
    offset(r = r_out) offset(delta = -r_out)            // outside rounds
    union() {
        translate([wall_y0, body_z0]) square([wall, -body_z0]);
        translate([wall_y0, body_z0]) square([blk_y0 - wall_y0 + 0.01, floor_t]);
        translate([blk_y0, body_z0]) square([top_y - blk_y0, blk_lo_z1 - body_z0]);
        translate([blk_y0, blk_up_z0]) square([top_y - blk_y0, -blk_up_z0]);
    }
}

module body() {
    difference() {
        union() {
            extrude_x(0, back_t) back_plate_2d();
            extrude_x(back_t - 0.01, front_x0 - back_t + 0.01) frame2d();
            // bosses around the carriage screws (stretched down so none just touches the frame)
            for (h = carriage_holes) hull() for (dz = [0, -2])
                cyl_x(back_t - 0.01, boss_h + 0.01, h[0], h[1] + dz, boss_d);
            // 45 deg fillets where the wall and floor meet the back plate
            translate([0, 0, floor_z1 - 0.01]) linear_extrude(-floor_z1)
                polygon([[back_t - 0.01, wall_y1 - 0.01], [back_t + boss_h, wall_y1 - 0.01],
                         [back_t - 0.01, wall_y1 + boss_h]]);
            translate([0, blk_y0 + 0.01, 0]) rotate([90, 0, 0]) linear_extrude(blk_y0 - wall_y1 + 0.02)
                polygon([[back_t - 0.01, floor_z1 - 0.01], [back_t + boss_h, floor_z1 - 0.01],
                         [back_t - 0.01, floor_z1 + boss_h]]);
        }
        // carriage screws: pilot + head counterbore (head flush with the boss)
        for (h = carriage_holes) {
            cyl_x(-1, back_t + boss_h + 2, h[0], h[1], pilot);
            cyl_x(back_t + boss_h - head_h, head_h + 12, h[0], h[1], head_d);
        }
        // window behind the motor
        if (back_window)
            extrude_x(-1, back_t + 2)
                rr2d(wall_y1 + 5, floor_z1 + 5, motor_y + mh - 5, motor_top - 5, [4, 4, 4, 4]);
        // guide rods (pilot, drill for press fit) and pen clearance
        for (x = rod_x) hole_z(x, pen_y, body_z0 - 1, -body_z0 + 2, rod_pilot);
        hole_z(pen_x, pen_y, body_z0 - 1, -body_z0 + 2, pen_d + 3);
        // microswitch screws (self-tap M2) into the +Y face of the upper block
        for (s = [-1, 1])
            translate([sw_cx + s * sw_hole_sp / 2, top_y - 10, sw_hole_z])
                rotate([-90, 0, 0]) cylinder(d = m2_tap, h = 11);
        // front plate screws (self-tap M3)
        for (s = fscrews) cyl_x(front_x0 - fscrew_len, fscrew_len + 1, s[0], s[1], pilot);
    }
}

module front() {
    difference() {
        union() {
            extrude_x(front_x0, front_t) difference() {
                rr2d(wall_y0, body_z0, top_y, 0, [r_out, r_out, r_out, r_out]);
                rr2d(win[0], win[1], win[2], win[3], [2, 2, 2, 2]);
            }
            for (dy = [-1, 1], dz = [-1, 1])
                cyl_x(front_x1 - 0.01, mboss_h + 0.01,
                      motor_y + dy * motor_hole_sp / 2, motor_z + dz * motor_hole_sp / 2, mboss_d);
            for (s = fscrews) cyl_x(front_x1 - 0.01, mboss_h + 0.01, s[0], s[1], mboss_d);
        }
        // motor boss
        cyl_x(front_x0 - 1, front_t + 2, motor_y, motor_z, motor_boss_d + 1);
        // motor and body screws: pilot + head counterbore in the boss
        for (p = concat([for (dy = [-1, 1], dz = [-1, 1])
                            [motor_y + dy * motor_hole_sp / 2, motor_z + dz * motor_hole_sp / 2]],
                        fscrews)) {
            cyl_x(front_x0 - 1, front_t + mboss_h + 2, p[0], p[1], pilot);
            cyl_x(front_x1 + mboss_h - 2, 10, p[0], p[1], head_d);
        }
        // hex-key access to the lowest carriage screw
        translate([front_x0 - 1, -3.75, -3 - 3.75]) cube([front_t + mboss_h + 2, 7.5, 10]);
    }
}

module slide() {        // local z = 0 at slide bottom
    difference() {
        union() {
            box_z(slide_x0, slide_x1, slide_y0, slide_y1, 0, slide_h, [3, 3, 3, 3]);
            // ledge the arm lifts, through the front plate window
            // (flush with top -> prints upside down without supports)
            box_z(slide_x1 - 3, ledge_x1, slide_y0, ledge_y1, slide_h - ledge_t, slide_h, [0, 3, 3, 0]);
            // tab with a round end around the switch pusher
            translate([0, 0, slide_h - 4]) linear_extrude(4) hull() {
                translate([tab_x0, slide_y1 - 1]) square([tab_x1 - tab_x0, 1]);
                translate([pusher_x, pusher_y]) circle(d = tab_x1 - tab_x0);
            }
            // boss under the tab: more thread for the pusher screw
            translate([pusher_x, pusher_y, slide_h - 4 - pusher_boss_h])
                cylinder(d = pusher_boss_d, h = pusher_boss_h + 0.01);
            // pad around the pen clamp screws, runs to the top face (= print bed)
            hull() {
                translate([pen_x, slide_y1 - 0.01, 5]) rotate([-90, 0, 0])
                    cylinder(d = clamp_boss_d, h = clamp_boss_h);
                translate([pen_x - clamp_boss_d / 2, slide_y1 - 0.01, slide_h - 0.01])
                    cube([clamp_boss_d, clamp_boss_h, 0.01]);
            }
        }
        for (x = rod_x)
            translate([x, pen_y, -1]) cylinder(d = rod_d + 0.3, h = slide_h + 2);
        translate([pen_x, pen_y, -1]) cylinder(d = pen_d + 0.4, h = slide_h + 2);
        // pen clamp screws from +Y (tap M3)
        for (z = [5, 14])
            translate([pen_x, pen_y, z]) rotate([-90, 0, 0]) cylinder(d = pilot, h = 20);
        // switch pusher screw (M3x16 + lock nut, adjust trigger height)
        translate([pusher_x, pusher_y, slide_h - 4 - pusher_boss_h - 1]) cylinder(d = pilot, h = 20);
    }
}

module arm2d() {        // tapered lever: hull of hub and tip
    difference() {
        hull() {
            circle(d = hub_d);
            translate([0, arm_r]) circle(d = tip_d);
        }
        circle(d = 5.2);
    }
}

module arm_flat() {     // shaft along z, arm along +y
    difference() {
        linear_extrude(arm_t) arm2d();
        // M3 grub screw from the side opposite the bar
        translate([0, 0, arm_t / 2]) rotate([90, 0, 0]) cylinder(d = pilot, h = hub_d);
    }
}

module arm_placed(a) {
    translate([arm_x0, motor_y, motor_z]) rotate([a, 0, 0]) rotate([0, 90, 0]) arm_flat();
}

// ---------------- reference geometry ----------------
module motor() {
    color("DimGray") translate([motor_x0, motor_y - mh, motor_z - mh])
        cube([motor_len, motor_w, motor_w]);
    color("Silver") translate([front_x0, motor_y, motor_z]) rotate([0, 90, 0]) {
        cylinder(d = motor_boss_d, h = 2);
        cylinder(d = 5, h = 20);
    }
}

module assembly() {
    color("Orange") body();
    color("Goldenrod") front();
    motor();
    color("SkyBlue") translate([0, 0, slide_z]) slide();
    color("Gold") arm_placed(arm_angle);
    color("Silver") for (x = rod_x)
        translate([x, pen_y, body_z0]) cylinder(d = rod_d, h = -body_z0);
    color("White", 0.6) translate([pen_x, pen_y, paper_z]) cylinder(d = pen_d, h = 130);
    color("Black") translate([sw_cx - 10, top_y, sw_hole_z - 5]) cube([20, 6.4, 10.2]);
    // ExtruH pen carriage plate and paper, for reference
    %translate([-6, -26, -22]) cube([6, 52, 44]);
    %translate([-20, -60, paper_z - 1]) cube([90, 120, 1]);
}

module print_layout() {
    // body lying on the back plate, front plate lying on its rear face: X becomes up
    rotate([0, -90, 0]) body();
    translate([95, 0, 0]) rotate([0, -90, 0]) translate([-front_x0, 0, 0]) front();
    // slide upside down, arm flat
    translate([165, top_y + 25, slide_h]) rotate([180, 0, 0]) slide();
    translate([235, 0, 0]) arm_flat();
}

if (part == "assembly") assembly();
else if (part == "body") body();
else if (part == "front") front();
else if (part == "slide") slide();
else if (part == "arm") arm_flat();
else if (part == "print") print_layout();
