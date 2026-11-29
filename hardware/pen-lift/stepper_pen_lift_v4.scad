/*  Stepper pen lift for the ExtruH pen plotter - v4 (slim cage; v3 mechanism)
    ---------------------------------------------------------------------------
    v4 = v3 made slim: rods 18 mm apart around the pen, 25 mm slide, straight 34 mm
    front panel, and a "bottle" back plate that only flares where the motor screws and
    the carriage screws need it. The rod bars have round ends that the front panel
    screws into. The home switch sits on a block on the back plate, above the crank.

    Side view (from +Y):

         motor |sp|back |crank          front
        _______|  |plate|               frame
       |       |  |=====O pin  [top block] |   <- the pin lifts the slide's top block
       |_______|  |     |  rod bar ====sw  |
      ====rail====|post=======post         |
        carriage  |     |    slide         |   window
                  |     |    (cage)        |
                  |     |  [clamp]         |   <- pen clamped ~30 mm above the tip
                  |post=======post         |
                                |pen tip

    The cage is two flat parts screwed together through 4 posts:
      back  : mounting plate (bolts to the carriage, carries the motor) + 4 corner posts
              + top and bottom rod bars between the posts. Prints lying on the plate.
      front : flat frame with a window, 4 screws into the posts. The switch hangs on its
              back face. Prints flat.
    The slide (pen holder) is a cage too: top block + clamp block joined by two slim
    posts, bushings in both blocks on two 3 mm rods. The crank pin lifts the top block
    (one-way Scotch yoke): going down, the pin drops away and only the springs press
    the pen. Lift = crank_r * sin(angle); FluidNC's Z unit = mm of pin arc.

    The motor sits over the 2020 rail on a spacer (spacer = shaft_len - crank stack, so a
    standard shaft just reaches through the crank, no coupler).

    Coordinates: origin = outer face of the pen carriage at the 2020 rail centre,
    +X away from the carriage, +Y along the rail, +Z up. Paper at Z = -70.

    Parts (STLs come out already in print orientation):
      openscad -D 'part="back"' -o v4_back.stl stepper_pen_lift_v4.scad
      part = assembly | back | front | slide | crank | spacer | print

    ExtruH by pittance (CC BY-SA 4.0); lift concept after geodave (CC BY 4.0).
    This derivative: CC BY-SA 4.0.
*/

part = "assembly";  // [assembly, back, front, slide, crank, spacer, print]
slide_style = "cage";   // [cage, ring]  cage = two blocks + slim posts, ring = solid side bars
detail = $preview ? 48 : 128;
$fn = detail;

// ---------------- interface to ExtruH pen carriage ----------------
carriage_holes = [[0, 15], [15, 5], [-15, 5], [0, -3]];  // [Y, Z]
paper_z      = -70;
carriage_top = 24;      // top of the carriage wheels (V-wheel top = 23.6)
rail_x       = -21;     // 2020 rail centre, behind the carriage face

// ---------------- holes: printed as pilots, drill to size ----------------
pilot     = 2.5;    // M3 pilot: drill 3.3 for clearance, or tap / self-tap M3
m2_tap    = 1.8;
rod_pilot = 2.7;    // rod bars: drill 2.9 for a press fit on 3 mm rod
bush_d    = 2.9;    // slide bushings: ream to a sliding fit on the rod
head_d    = 6.1;    // M3 socket head counterbore (ExtruH value)
head_h    = 3;
boss_d    = 10;
boss_h    = 2;
r_out     = 4;      // outer corner radius of the plates

// ---------------- motor (17HS4023 pancake) ----------------
motor_w       = 42.3;
motor_len     = 23;
motor_boss_d  = 22;
motor_hole_sp = 31;
shaft_len     = 20;     // from the flange face - MEASURE YOURS, it sets the spacer
motor_gap     = 4;      // above the carriage wheels
mh       = motor_w / 2;
shaft_z  = carriage_top + motor_gap + mh;

// ---------------- back plate + crank ----------------
plate_t  = 5;
crank_r  = 10;          // pin radius: lift per radian, sets Z steps/mm
crank_t  = 7;
crank_d  = 2 * (crank_r + 5);
crank_x0 = plate_t + 0.5;
crank_x1 = crank_x0 + crank_t;      // shaft end is flush with this face
setback  = shaft_len - crank_x1;    // spacer thickness = motor flange behind the plate
sleeve_d = 6;           // pin: M3x12 screw + 6 mm sleeve (or MR63 bearing) + head
sleeve_l = 5;
pin_x1   = crank_x1 + sleeve_l + 3;

// ---------------- slide (pen holder) ----------------
pen_d    = 9;           // pen barrel where clamped - Stabilo point 88: MEASURE across corners
rod_d    = 3;
sl_x0    = crank_x1 + 1;
pen_x    = pin_x1 + 1 + (pen_d + 0.4) / 2;
rod_x    = pen_x;
rod_y    = 9;           // rods right next to the pen
sl_yo    = 12.5;
sl_yi    = 8.5;         // ring style: inner face of the side bars
post_w   = 5;           // cage style: slim posts at the FRONT corners (pin swings at the back)
clamp_h  = 15;
top_h    = 12;          // top block = bushing length
clamp_above_tip = 30;   // slide bottom above the paper with the pin level
clamp_z0 = paper_z + clamp_above_tip;
ceil_l   = shaft_z + sleeve_d / 2 - clamp_z0;   // top block underside, slide-local
sl_h     = ceil_l + top_h;
function slide_z(a) = shaft_z + crank_r * sin(a) + sleeve_d / 2 - ceil_l;
sl_x1    = pen_x + (pen_d + 0.4) / 2 + 4;       // clamp screw thread in front of the pen

// ---------------- cage ----------------
W        = 17;          // half width of the straight front panel and the rod bars
fx0      = sl_x1 + 0.7; // front frame rear face
front_t  = 5;
fx1      = fx0 + front_t;
bar_h    = 8;
post_d   = bar_h;       // rod bars = hull of two round ends
post_y   = W - post_d / 2;
// switch (KW10 20 x 10.2 x 6.4) on a block on the back plate, above the crank,
// centred, lever down, terminals up; the pusher on the slide's top block hits the lever
sw_x0    = sl_x0 - 0.5;         // switch body front face of the block
sw_hole_sp = 9.5;
sw_z0    = slide_z(90) + sl_h + 1;
sw_z1    = sw_z0 + 10.2;
sw_hole_z = sw_z1 - 2.9;
pusher_x = sw_x0 + 3.2;
pusher_y = 7;
top0     = sw_z1;               // top rod bar sits on the switch
top1     = top0 + bar_h;
bot1     = slide_z(-90) - 0.5;
bot0     = bot1 - bar_h;
post_z   = [(top0 + top1) / 2, (bot0 + bot1) / 2];
fscrew_depth = 14;
win_f    = [-W + 6, bot1 + 4, W - 6, top0 - 2];     // front window [y0, z0, y1, z1]
win_b    = [-6, bot1 + 8, 6, -16];                   // back plate slot, below the carriage
// back plate half-width profile [z, half width]: narrow body, flares for screws
plate_prof = [[bot0, W], [bot0 + bar_h + 3, W], [-42, 13], [-22, 13], [-10, 21],
              [21, 21], [28, 24.5], [top1, 24.5]];

// ---------------- pose ----------------
crank_angle = 0;

echo(str("Z steps/mm at 1/16 microstep: ", 3200 / (2 * PI * crank_r)));
echo(str("Spacer: ", setback, " mm;  motor centre X ", -setback - motor_len / 2,
         " (rail ", rail_x, ");  pen X ", pen_x));
echo(str("Cage X x Y(front) x Z: ", fx1, " x ", 2 * W, " x ", top1 - bot0,
         ";  rods ", top1 - bot0 - 1.5, " mm;  bottom ", bot0 - paper_z, " mm above paper"));
echo(str("Slide height ", sl_h, "; bottom ", slide_z(0), " at 0 deg, ", slide_z(90), " at 90 deg"));

// ==================================================================
// helpers
module rr2d(x0, y0, x1, y1, r = [0, 0, 0, 0]) {     // corners [x0y0, x1y0, x1y1, x0y1]
    pts = [[x0, y0], [x1, y0], [x1, y1], [x0, y1]];
    sg  = [[1, 1], [-1, 1], [-1, -1], [1, -1]];
    hull() for (i = [0:3]) {
        if (r[i] > 0) translate(pts[i] + sg[i] * r[i]) circle(r = r[i]);
        else translate(pts[i] + sg[i] * 0.005) square(0.01, center = true);
    }
}
function r4(r) = [r, r, r, r];
module extrude_x(x0, len) rotate([90, 0, 90]) translate([0, 0, x0]) linear_extrude(len) children();
module cyl_x(x0, len, y, z, d) translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = len);
module tear(d) intersection() {      // flat-topped teardrop, tip +2D-y
    hull() { circle(d = d); translate([0, d / 2 * sqrt(2)]) square(0.01, center = true); }
    square(d, center = true);
}
// all three big parts print with +X up: horizontal holes get their tip at +X
module hole_z(x, y, z0, len, d) translate([x, y, z0]) linear_extrude(len) rotate(-90) tear(d);

module plate2d() {      // (y, z) bottle outline, rounded
    offset(r = -6) offset(delta = 6) offset(r = 3) offset(delta = -3)
    union() for (i = [0 : len(plate_prof) - 2]) hull() {
        translate([-plate_prof[i][1], plate_prof[i][0]]) square([2 * plate_prof[i][1], 0.01]);
        translate([-plate_prof[i + 1][1], plate_prof[i + 1][0] - 0.01]) square([2 * plate_prof[i + 1][1], 0.01]);
    }
}

function motor_holes() = [for (dy = [-1, 1], dz = [-1, 1])
    [dy * motor_hole_sp / 2, shaft_z + dz * motor_hole_sp / 2]];
function posts() = [for (s = [-1, 1], z = post_z) [s * post_y, z]];

// ==================================================================
module back() {
    difference() {
        union() {
            // plate: ExtruH style hull around the carriage screws
            extrude_x(0, plate_t) plate2d();
            // rod bars with round ends (the front panel screws into the ends)
            for (z = post_z) hull() for (s = [-1, 1])
                cyl_x(plate_t - 0.01, fx0 - plate_t + 0.01, s * post_y, z, post_d);
            // switch block, up against the top bar
            translate([plate_t - 0.01, -10, sw_z0]) cube([sw_x0 - plate_t + 0.01, 20, top0 - sw_z0 + 0.01]);
            // screw bosses on the front of the plate
            for (p = concat(carriage_holes, motor_holes()))
                cyl_x(plate_t - 0.01, boss_h + 0.01, p[0], p[1], boss_d);
        }
        // carriage and motor screws: pilot + head counterbore (head flush with the boss)
        for (p = concat(carriage_holes, motor_holes())) {
            cyl_x(-1, plate_t + boss_h + 2, p[0], p[1], pilot);
            cyl_x(plate_t + boss_h - head_h, 10, p[0], p[1], head_d);
        }
        cyl_x(-1, plate_t + 2, 0, shaft_z, motor_boss_d + 1);
        // window below the carriage (saves filament)
        extrude_x(-1, plate_t + 2) rr2d(win_b[0], win_b[1], win_b[2], win_b[3], r4(6));
        // front frame screws into the posts (self-tap M3)
        for (p = posts()) cyl_x(fx0 - fscrew_depth, fscrew_depth + 1, p[0], p[1], pilot);
        // rods: through the top bar, blind in the bottom bar
        for (s = [-1, 1]) {
            hole_z(rod_x, s * rod_y, top0 - 1, bar_h + 2, rod_pilot);
            hole_z(rod_x, s * rod_y, bot0 + 1.5, bar_h, rod_pilot);
        }
        // pen through both bars
        hole_z(pen_x, 0, bot0 - 1, top1 - bot0 + 2, pen_d + 1.5);
        // switch screws (self-tap M2) into the block
        for (s = [-1, 1]) cyl_x(sw_x0 - 8, 9, s * sw_hole_sp / 2, sw_hole_z, m2_tap);
    }
}

module front() {
    difference() {
        union() {
            extrude_x(fx0, front_t) difference() {
                rr2d(-W, bot0, W, top1, r4(r_out));
                rr2d(win_f[0], win_f[1], win_f[2], win_f[3], r4(6));
            }
            for (p = posts()) cyl_x(fx1 - 0.01, boss_h + 0.01, p[0], p[1], post_d);
        }
        for (p = posts()) {
            cyl_x(fx0 - 1, front_t + boss_h + 2, p[0], p[1], pilot);
            cyl_x(fx1 + boss_h - head_h, 10, p[0], p[1], head_d);
        }
    }
}

module spacer() {       // between motor flange and plate
    difference() {
        linear_extrude(setback) rr2d(-mh, -mh, mh, mh, r4(4));
        translate([0, 0, -1]) cylinder(d = motor_boss_d + 1, h = setback + 2);
        for (dy = [-1, 1], dz = [-1, 1])
            translate([dy * motor_hole_sp / 2, dz * motor_hole_sp / 2, -1]) cylinder(d = 3.4, h = setback + 2);
    }
}

module crank() {        // local: front face on z = 0 (print side), plate side at z = crank_t
    difference() {
        cylinder(d = crank_d, h = crank_t);
        // D-shaft bore (5 mm with flat), slight press fit
        translate([0, 0, -1]) linear_extrude(crank_t + 2) intersection() {
            circle(d = 5.1);
            translate([-3, -2.55]) square([6, 2.55 + 2.0]);
        }
        // pin: M3 screw threaded in from the front
        translate([0, crank_r, -1]) cylinder(d = pilot, h = crank_t + 2);
        // grub screw onto the flat, from the rim opposite the pin
        translate([0, 0, crank_t / 2]) rotate([90, 0, 0]) cylinder(d = pilot, h = crank_d);
    }
}

module crank_placed(a) {
    translate([crank_x1, 0, shaft_z]) rotate([0, -90, 0]) rotate([0, 0, -a]) {
        crank();
        color("Silver") translate([0, crank_r, -sleeve_l]) cylinder(d = sleeve_d, h = sleeve_l);
        color("DimGray") translate([0, crank_r, -sleeve_l - 3]) cylinder(d = 5.5, h = 3);
    }
}

module slide() {        // local z = 0 at the slide bottom
    difference() {
        union() {
            if (slide_style == "ring")
                extrude_x(sl_x0, sl_x1 - sl_x0) difference() {
                    rr2d(-sl_yo, 0, sl_yo, sl_h, r4(3));
                    translate([-sl_yi, clamp_h]) square([2 * sl_yi, ceil_l - clamp_h]);
                }
            else {
                extrude_x(sl_x0, sl_x1 - sl_x0) rr2d(-sl_yo, ceil_l, sl_yo, sl_h, r4(3));    // top block
                extrude_x(sl_x0, sl_x1 - sl_x0) rr2d(-sl_yo, 0, sl_yo, clamp_h, r4(3));      // clamp block
                for (s = [-1, 1])                                                           // slim posts
                    translate([sl_x1 - post_w, s > 0 ? sl_yo - 4 : -sl_yo, clamp_h - 1])
                        cube([post_w, 4, ceil_l - clamp_h + 2]);
            }
        }
        for (s = [-1, 1]) {
            hole_z(rod_x, s * rod_y, -1, sl_h + 2, rod_d + 1.5);        // clearance
            hole_z(rod_x, s * rod_y, -1, clamp_h + 1, bush_d);         // bottom bushing
            hole_z(rod_x, s * rod_y, ceil_l, top_h + 1, bush_d);       // top bushing
        }
        // pen: clamp bore at the bottom, clearance through the top block
        hole_z(pen_x, 0, -1, clamp_h + 2, pen_d + 0.4);
        hole_z(pen_x, 0, ceil_l - 1, top_h + 2, pen_d + 3);
        // pen clamp screws from the front (tap M3)
        for (z = [4, clamp_h - 4]) cyl_x(pen_x, 30, 0, z, pilot);
        // switch pusher (M3x16 + lock nut)
        translate([pusher_x, pusher_y, sl_h - 10]) cylinder(d = pilot, h = 11);
    }
}

// ---------------- reference geometry ----------------
module motor() {
    color("DimGray") translate([-setback - motor_len, -mh, shaft_z - mh]) cube([motor_len, motor_w, motor_w]);
    color("Silver") cyl_x(-setback, shaft_len, 0, shaft_z, 5);
}

module assembly() {
    color("Orange") back();
    color("Gold", 0.85) front();
    color("OrangeRed") translate([0, 0, shaft_z]) rotate([0, -90, 0]) spacer();
    motor();
    color("Khaki") crank_placed(crank_angle);
    color("SkyBlue") translate([0, 0, slide_z(crank_angle)]) slide();
    color("Silver") for (s = [-1, 1])
        translate([rod_x, s * rod_y, bot0 + 1.5]) cylinder(d = rod_d, h = top1 - bot0 - 1.5);
    color("White", 0.6) translate([pen_x, 0, paper_z]) cylinder(d = pen_d, h = 168);
    color("Black") translate([sw_x0, -10, sw_z0]) cube([6.4, 20, 10.2]);
    %translate([-42, -26, -carriage_top]) cube([42, 52, 2 * carriage_top]);
    %translate([rail_x - 10, -80, -10]) cube([20, 160, 20]);
    %translate([-60, -60, paper_z - 1]) cube([140, 120, 1]);
}

// print orientation: X becomes up
module back_print()  rotate([0, -90, 0]) back();
module front_print() rotate([0, -90, 0]) translate([-fx0, 0, 0]) front();
module slide_print() rotate([0, -90, 0]) translate([-sl_x0, 0, 0]) slide();

module print_layout() {
    back_print();
    translate([0, 75, 0]) front_print();
    translate([0, -70, 0]) slide_print();
    translate([100, -40, 0]) crank();
    translate([100, 30, 0]) spacer();
}

if (part == "assembly") assembly();
else if (part == "back") back_print();
else if (part == "front") front_print();
else if (part == "slide") slide_print();
else if (part == "crank") crank();
else if (part == "spacer") spacer();
else if (part == "print") print_layout();
