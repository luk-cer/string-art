/*  Stepper pen lift for the ExtruH pen plotter - v7 (v6 with bolt-on rod bars)
    ----------------------------------------------------------------------------
    v7: the top and bottom rod bars are separate parts with flat square ends. They sit flat on
    the plate front (no bosses there) and are held by 2 M3x12 each from the back of the plate
    (heads in counterbores); the front panel screws into their front ends with M3x12. The bars
    print standing on their back face; the top bar's column slot opens at that face.

    (v6 notes follow)
    v6 changes on top of v5:
      - pen clamp: V-groove at the back of the pen channel centres the pen; a TPU pad pushed
        by a hand thumbscrew (printed knurled knob on an M3) presses it in. No hex key.
      - slide bushings: one rod tight (round), the other in a slot (free sideways), so two
        not-quite-parallel rods cannot bind; each bore only touches the rod over short
        bands at the top and bottom.
      - all sideways holes are pointed teardrops (no supports).
      - the slot for the hook column is open to the -Y side: slide the pen holder in sideways
        (before the rods), column into the fork, ledge above the top bar.

    Side view (from +Y):

         motor |sp|back |crank                   switch on a block above the crank
        _______|  |plate|  [hook ledge]          <- the crank pin lifts the ledge
       |       |  |=====O pin |
       |_______|  |     |     | slim column
      ====rail====|=====top rod bar=======|      <- between carriage screws and motor
        carriage  |     |  [slide body]   |front    (pen clamp + bushings)
                  |=====bottom rod bar====|panel
                                  |pen tip      <- cage bottom ~26 mm above the paper

    v5 = v4 with short rods:
      - the rod section (top bar .. bottom bar) sits below the motor, between the
        carriage screws and the paper; rods ~70 mm
      - the cage bottom is raised so the pen tip stays visible
      - the slide is a single 30 mm block (bushings + pen clamp); a slim column rises
        from it through the top bar to a ledge over the crank pin (one-way hook: going
        down, the pin drops away and only the springs press the pen)
      - the front panel only covers the rod section

    Coordinates: origin = outer face of the pen carriage at the 2020 rail centre,
    +X away from the carriage, +Y along the rail, +Z up. Paper at Z = -70.
    Measured on the real plotter: paper -> side carriage screws = 75 mm (matches).

    Parts (STLs come out already in print orientation):
      openscad -D 'part="back"' -o v7_back.stl stepper_pen_lift_v7.scad
      part = assembly | back | front | bar_top | bar_bottom | slide | crank | spacer | knob | pad | print
      knob: PLA, pad: TPU

    ExtruH by pittance (CC BY-SA 4.0); lift concept after geodave (CC BY 4.0).
    This derivative: CC BY-SA 4.0.
*/

part = "assembly";  // [assembly, back, front, bar_top, bar_bottom, slide, crank, spacer, knob, pad, print]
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
rod_pilot = 3.7;    // rod bars: drill 3.9 for a press fit on 4 mm rod
bush_d    = 3.9;    // slide bushings: drill 4.0, ream/sand to a sliding fit on the rod
head_d    = 6.1;    // M3 socket head counterbore (ExtruH value)
head_h    = 3;
boss_d    = 10;
boss_h    = 2;
r_out     = 4;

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
plate_t  = 6;           // v7: 6 mm so the counterbored bar screws have plastic under the head
crank_r  = 10;          // pin radius: lift per radian, sets Z steps/mm
crank_t  = 7;
crank_d  = 2 * (crank_r + 5);
crank_x0 = plate_t + 0.5;
crank_x1 = crank_x0 + crank_t;      // shaft end is flush with this face
setback  = shaft_len - crank_x1;    // spacer thickness = motor flange behind the plate
sleeve_d = 6;           // pin: M3x12 screw + 6 mm sleeve (or MR63 bearing) + head
sleeve_l = 5;
pin_x1   = crank_x1 + sleeve_l + 3;

// ---------------- rod section ----------------
bar_h    = 8;
cage_above_paper = 26.5;
bot0     = paper_z + cage_above_paper;   // bottom rod bar
bot1     = bot0 + bar_h;
top0     = carriage_holes[0][1] + boss_d / 2 + 0.5; // top rod bar: sits on the flat plate just above the top carriage screw boss
top1     = top0 + bar_h;                        // ... and below the motor screw bosses

// ---------------- slide (pen holder) ----------------
pen_d    = 9;           // pen barrel where clamped - Stabilo point 88: MEASURE across corners
rod_d    = 4;           // (was 3)
sl_x0    = crank_x1 + 1;
pen_x    = pin_x1 + 1 + (pen_d + 0.4) / 2;
rod_x    = pen_x;
rod_y    = 11;          // (v5: 9) wider pen channel + 4 mm rods
sl_yo    = 15.5;
// pen channel: 90 deg V at the back, TPU pad + thumbscrew at the front
pen_min  = 7.5;         // pen range the clamp takes
pen_max  = 11.5;        // biggest pen 11 mm + 0.5 because printed holes come out small (v5: 9.4 -> 9.0)
ch_c     = pen_max / 2 + 0.3;                   // channel half width
v_apex   = pen_x - (pen_d / 2) * sqrt(2);       // nominal pen sits at pen_x
ch_front = v_apex + (pen_max / 2) * sqrt(2) + pen_max / 2 + 0.3;
function pen_c(d) = v_apex + (d / 2) * sqrt(2);   // pen centre X for barrel d
pad_w    = 6;  pad_t = 2.5;  pad_l = 20;        // TPU pad (y, x, z)
slot_front = ch_front + (ch_c - pad_w / 2 - 0.2) + pad_t + 1;
sl_x1    = slot_front + 4.5;                    // M3 thread for the thumbscrew
band     = 5;           // bushing contact length at each end of the slide
slot_play = 1.0;        // floating bushing: extra room sideways
spring_min = 5;
body_h   = (top0 - bot1) - 2 * crank_r - spring_min - 0.5;   // fills the rod section
// slide bottom with the pin at angle a (0 = level); lowest (-90) just clears the bottom bar
function slide_z(a) = bot1 + 0.5 + crank_r * (1 + sin(a));
ceil_l   = shaft_z + sleeve_d / 2 - slide_z(0);     // ledge underside, slide-local
ledge_t  = 6;
col_y    = [-10, -4];   // (v7: 1 mm closer to centre so the long screw keeps a wall)   // column: on the side the pin never swings to (pin y >= -3)
col_x1   = sl_x0 + 6;
ledge_x1 = pin_x1 + 0.5;
ledge_y1 = crank_r + sleeve_d / 2 + 1;

// ---------------- cage ----------------
W        = 17;          // half width of the front panel and the rod bars
// optional leaf springs (pen_springs_v7.scad, option B): M3 pilots in the slide top, both sides
leaf_hole   = [(slot_front - 4 + sl_x1 - 0.5) / 2, sl_yo - 3.2];   // (x, +-y): ~1.7 mm wall to the slide side
leaf_hole_depth = 9;
fx0      = sl_x1 + 0.7;
front_t  = 5;
fx1      = fx0 + front_t;
post_d   = bar_h;       // rod bars = hull of two round ends
post_y   = W - post_d / 2;
post_z   = [(top0 + top1) / 2, (bot0 + bot1) / 2];
fscrew_depth = 11;
bar_x0   = plate_t;     // bars sit flat on the plate front (no bosses there)
bar_screw_depth = 10;   // M3 pilots in the bar ends: from the plate (back) and from the front panel
fork_k   = 0.8;         // slope of the open fork's roof (x per y), clears the -Y rod hole
// limit switch: RAMPS-style endstop board (39.4 x 16.45 PCB, KW10 microswitch, 2 holes 3.4 mm at
// 18.9 mm centres) mounted upside down on two standoffs above the crank, lever pointing DOWN, so the
// pusher screw in the top of the hook column clicks it near the top of the lift.
// sw_edge_hole and sw_lever_drop measured on the board.
pusher_x = (sl_x0 + col_x1) / 2;
pusher_y = (col_y[0] + col_y[1]) / 2;
sw_pcb_t     = 1.6;
sw_body_t    = 6.4;                 // microswitch thickness off the PCB: the lever is in its middle
sw_standoff  = 2.5;                 // clears the solder pins on the back of the PCB
sw_hole_sp   = 18.9;                // hole centres (15.5 between the hole edges + 3.4)
sw_edge_hole = 1.53 + 3.4 / 2;      // lever-side PCB edge to hole centres (measured 1.53 to the hole edge)
sw_lever_drop = 4;                  // released lever tip below that edge (measured; clicks at 2)
sw_pcb_l     = 39.4;  sw_pcb_h = 16.45;
sw_hole_end  = 3.8;                 // lever-end hole centre to that end of the PCB
sw_pcb_x     = pusher_x - sw_body_t / 2 - sw_pcb_t;      // back face of the PCB
sw_x0        = sw_pcb_x - sw_standoff;                    // front of the printed block
sw_edge_z    = slide_z(90) + ceil_l + ledge_t + 1 + sw_lever_drop;  // column top at full lift + 1 + lever
sw_hole_z    = sw_edge_z + sw_edge_hole;
sw_hole_y    = [-12.9, -12.9 + sw_hole_sp];  // lever pivot near +Y hole, tip toward -Y: pusher hits ~9 mm out
sw_z0        = sw_hole_z - 5;
plate_top    = sw_hole_z + 6;           // the PCB sticks out above the plate, held by the two screws
win_f    = [-W + 6, bot1 + 4, W - 6, top0 - 2];
win_b    = [-6, bot1 + 5, 6, -16];
plate_prof = [[bot0, W], [bot1 + 3, W], [-28, 13], [-20, 13], [-10, 21],
              [21, 21], [28, 24.5], [plate_top, 24.5]];

// ---------------- pose ----------------
crank_angle = 0;

echo(str("Z steps/mm at 1/16 microstep: ", 3200 / (2 * PI * crank_r)));
echo(str("rod_x ", rod_x, "  front pilots from ", fx0 - bar_screw_depth, "  back pilots to ", bar_x0 + bar_screw_depth));
echo(str("Spacer: ", setback, " mm;  motor centre X ", -setback - motor_len / 2, ";  pen X ", pen_x));
echo(str("Rod section ", bot0, " .. ", top1, ": rods ", top1 - bot0 - 1.5, " mm;  cage bottom ",
         bot0 - paper_z, " mm above paper"));
echo(str("Slide body ", body_h, " mm; bottom ", slide_z(0), " at 0 deg (pen clamp ",
         slide_z(0) - paper_z, " above the tip), ", slide_z(90), " at 90 deg"));
echo(str("Back plate height ", plate_top - bot0, ";  endstop PCB edge z ", sw_edge_z, ", holes z ", sw_hole_z, " y ", sw_hole_y, ", standoff face x ", sw_pcb_x));
echo(str("Leaf spring pilots x ", leaf_hole[0], " y +-", leaf_hole[1], ": wall to slide side ", sl_yo - leaf_hole[1] - pilot / 2, ", rod bore centre ", rod_x, " (x gap ", leaf_hole[0] - rod_x, ")"));
echo("Bar screws: 4x M3x12 from the back of the plate (counterbored), 4x M3x12 through the front panel");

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
module tear(d) hull() {               // pointed 45 deg teardrop, tip +2D-y: prints without support
    circle(d = d);
    translate([0, d / 2 * sqrt(2)]) square(0.01, center = true);
}
// the big parts print with +X up: horizontal holes get their tip at +X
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
            extrude_x(0, plate_t) plate2d();
            // switch block above the crank
            translate([plate_t - 0.01, sw_hole_y[0] - 5.5, sw_z0])
                cube([sw_x0 - plate_t + 0.01, sw_hole_sp + 11, plate_top - sw_z0]);
            for (y = sw_hole_y) cyl_x(sw_x0 - 0.01, sw_standoff + 0.01, y, sw_hole_z, 7);
            for (p = concat(carriage_holes, motor_holes()))
                cyl_x(plate_t - 0.01, boss_h + 0.01, p[0], p[1], boss_d);
        }
        // carriage and motor screws: pilot + head counterbore (head flush with the boss)
        for (p = concat(carriage_holes, motor_holes())) {
            cyl_x(-1, plate_t + boss_h + 2, p[0], p[1], pilot);
            cyl_x(plate_t + boss_h - head_h, 10, p[0], p[1], head_d);
        }
        cyl_x(-1, plate_t + 2, 0, shaft_z, motor_boss_d + 1);
        extrude_x(-1, plate_t + 2) rr2d(win_b[0], win_b[1], win_b[2], win_b[3], r4(4));
        // bar screws from the back: clearance (pilot, drill 3.3) + head counterbore in the back face
        for (p = posts()) {
            cyl_x(-1, plate_t + 2, p[0], p[1], pilot);
            cyl_x(-1, head_h + 0.2 + 1, p[0], p[1], head_d);
        }
        // switch screws: M3x12 self-tapped through standoff + block into the plate (or longer + nut at the back)
        for (y = sw_hole_y) cyl_x(-1, sw_pcb_x + 2, y, sw_hole_z, pilot);
    }
}

module bar(z0, top) {    // rod bar: rounded like the v4-v6 bars, flat square ends (screwed faces, no bosses);
                        // prints standing on its back face; the column slot opens at that face
    zc = z0 + bar_h / 2;
    difference() {
        hull() for (sy = [-1, 1]) cyl_x(bar_x0, fx0 - bar_x0, sy * post_y, zc, bar_h);
        // M3 pilots: from the back (screw through the plate) and from the front (front panel)
        for (p = posts()) {
            cyl_x(bar_x0 - 1, bar_screw_depth + 1, p[0], zc, pilot);
            cyl_x(fx0 - bar_screw_depth, bar_screw_depth + 1, p[0], zc, pilot);
        }
        // rods (teardrop, tip up when printed): through the top bar, blind in the bottom bar
        for (sy = [-1, 1]) hole_z(rod_x, sy * rod_y, top ? z0 - 1 : z0 + 1.5, bar_h + 2, rod_pilot);
        // pen: the V-groove moves a bigger pen forward, so the hole is a slot covering every pen centre
        hull() for (d = [pen_min, pen_max]) hole_z(pen_c(d), 0, z0 - 1, bar_h + 2, d + 1.5);
        // top bar: slot for the hook column, open at the back face (push the bar on from the front)
        if (top) translate([bar_x0 - 1, col_y[0] - 0.7, z0 - 1])
            cube([col_x1 + 0.7 - bar_x0 + 1, col_y[1] - col_y[0] + 1.4, bar_h + 2]);
    }
}
module bar_top()    bar(top0, true);
module bar_bottom() bar(bot0, false);

module front() {
    difference() {
        union() {
            extrude_x(fx0, front_t) difference() {
                rr2d(-W, bot0, W, top1, r4(r_out));
                rr2d(win_f[0], win_f[1], win_f[2], win_f[3], r4(4));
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
        translate([0, 0, -1]) linear_extrude(crank_t + 2) intersection() {    // D-shaft bore
            circle(d = 5.2);                                   // +0.1 after the v5 test (fit was tight)
            translate([-3, -2.6]) square([6, 2.6 + 2.05]);
        }
        translate([0, crank_r, -1]) cylinder(d = pilot, h = crank_t + 2);     // pin screw
        translate([0, 0, crank_t / 2]) rotate([90, 0, 0]) cylinder(d = pilot, h = crank_d);  // grub
    }
}

module crank_placed(a) {
    translate([crank_x1, 0, shaft_z]) rotate([0, -90, 0]) rotate([0, 0, -a]) {
        crank();
        color("Silver") translate([0, crank_r, -sleeve_l]) cylinder(d = sleeve_d, h = sleeve_l);
        color("DimGray") translate([0, crank_r, -sleeve_l - 3]) cylinder(d = 5.5, h = 3);
    }
}

module pen_cavity2d() {  // (x, y): V-groove + channel + chevron roof + pad slot
    sw = pad_w / 2 + 0.2;
    polygon([[v_apex, 0], [v_apex + ch_c, ch_c], [ch_front, ch_c], [ch_front + ch_c - sw, sw],
             [slot_front, sw], [slot_front, -sw], [ch_front + ch_c - sw, -sw], [ch_front, -ch_c],
             [v_apex + ch_c, -ch_c]]);
}

module bore(y, d, len, play = 0) {   // teardrop bore along Z, optionally slotted in Y
    hull() for (dy = [-play / 2, play / 2]) hole_z(rod_x, y + dy, 0, len, d);
}

module slide() {        // local z = 0 at the slide bottom
    difference() {
        union() {
            // body: bushings + pen clamp
            extrude_x(sl_x0, sl_x1 - sl_x0) rr2d(-sl_yo, 0, sl_yo, body_h, r4(3));
            // hook: column up through the top bar + ledge over the crank pin
            extrude_x(sl_x0, col_x1 - sl_x0) rr2d(col_y[0], body_h - 1, col_y[1], ceil_l + ledge_t, [0, 0, 2, 2]);
            extrude_x(sl_x0, ledge_x1 - sl_x0) rr2d(col_y[0], ceil_l, ledge_y1, ceil_l + ledge_t, [0, 2, 2, 2]);
        }
        // bushings: +Y rod tight (locates), -Y rod in a slot (floats sideways); contact only in
        // a band at each end, relieved in between
        for (s = [-1, 1]) {
            pl = s > 0 ? 0 : slot_play;
            translate([0, 0, -1]) bore(s * rod_y, bush_d, band + 1, pl);
            translate([0, 0, body_h - band]) bore(s * rod_y, bush_d, band + 1, pl);
            translate([0, 0, band]) bore(s * rod_y, rod_d + 0.8, body_h - 2 * band, pl);
        }
        // pen cavity through the full height
        translate([0, 0, -1]) linear_extrude(body_h + 2) pen_cavity2d();
        // thumbscrew: M3 tapped into the front wall, mid height
        cyl_x(slot_front - 1, sl_x1 - slot_front + 2, 0, body_h / 2, pilot);
        // optional spring B screws: M3x10 self-tapped, blind from the top
        for (s = [-1, 1]) hole_z(leaf_hole[0], s * leaf_hole[1], body_h - leaf_hole_depth, leaf_hole_depth + 1, pilot);
        // switch pusher (M3x16 + lock nut) down into the column top
        translate([pusher_x, pusher_y, ceil_l + ledge_t - 12]) cylinder(d = pilot, h = 13);
    }
}

module knob() {         // knurled thumb knob: M3 nut pressed in, M3x25 screw locked with glue
    difference() {
        union() {
            cylinder(d = 14, h = 7);
            for (i = [0:11]) rotate(i * 30) translate([7, 0, 0]) cylinder(d = 2.4, h = 7, $fn = 16);
        }
        translate([0, 0, -1]) cylinder(d = 3.3, h = 10);
        translate([0, 0, 7 - 2.6]) cylinder(d = 6.4, h = 3, $fn = 6);      // M3 nut pocket
        translate([0, 0, -0.01]) cylinder(d1 = 4.5, d2 = 3.3, h = 0.6);    // chamfer
    }
}

module pad() {          // TPU: slides in the pad slot, the screw tip sits in the dimple
    difference() {
        translate([-pad_w / 2, 0, 0]) cube([pad_w, pad_l, pad_t]);
        translate([0, pad_l / 2, pad_t]) sphere(d = 3.2);
    }
}

// ---------------- reference geometry ----------------
module motor() {
    color("DimGray") translate([-setback - motor_len, -mh, shaft_z - mh]) cube([motor_len, motor_w, motor_w]);
    color("Silver") cyl_x(-setback, shaft_len, 0, shaft_z, 5);
}

module assembly() {
    color("Orange") back();
    color("DarkOrange") { bar_top(); bar_bottom(); }
    color("Gold", 0.85) front();
    color("OrangeRed") translate([0, 0, shaft_z]) rotate([0, -90, 0]) spacer();
    motor();
    color("Khaki") crank_placed(crank_angle);
    color("SkyBlue") translate([0, 0, slide_z(crank_angle)]) slide();
    color("Silver") for (s = [-1, 1])
        translate([rod_x, s * rod_y, bot0 + 1.5]) cylinder(d = rod_d, h = top1 - bot0 - 1.5);
    color("White", 0.6) translate([pen_x, 0, paper_z]) cylinder(d = pen_d, h = 168);
    // endstop board (lever end toward -Y), microswitch + lever
    color("Red") translate([sw_pcb_x, sw_hole_y[0] - sw_hole_end, sw_edge_z]) cube([sw_pcb_t, sw_pcb_l, sw_pcb_h]);
    color("Black") translate([sw_pcb_x + sw_pcb_t, sw_hole_y[0] - 1, sw_edge_z + 0.7]) cube([sw_body_t, 20, 10]);
    color("Silver") translate([pusher_x - 0.3, sw_hole_y[0] - 1, sw_edge_z - sw_lever_drop]) cube([0.6, 17, 0.6]);
    pz = slide_z(crank_angle) + body_h / 2;
    pen_fx = v_apex + (pen_d / 2) * sqrt(2) + pen_d / 2;                 // front of the pen
    color("DimGray") translate([pen_fx, 0, pz - pad_l / 2]) rotate([0, -90, 0]) rotate([0, 0, 90])
        translate([0, 0, -pad_t]) pad();
    color("Silver") cyl_x(pen_fx + pad_t - 1, fx1 + 6 - pen_fx, 0, pz, 3);
    color("Goldenrod") translate([fx1 + 3, 0, pz]) rotate([0, 90, 0]) knob();
    %translate([-42, -26, -carriage_top]) cube([42, 52, 2 * carriage_top]);
    %translate([rail_x - 10, -80, -10]) cube([20, 160, 20]);
    %translate([-60, -60, paper_z - 1]) cube([140, 120, 1]);
}

// print orientation: X becomes up
module back_print()  rotate([0, -90, 0]) back();
module front_print() rotate([0, -90, 0]) translate([-fx0, 0, 0]) front();
module slide_print() rotate([0, -90, 0]) translate([-sl_x0, 0, 0]) slide();
module bar_top_print()    rotate([0, -90, 0]) translate([-bar_x0, 0, 0]) bar_top();      // standing on its back face
module bar_bottom_print() rotate([0, -90, 0]) translate([-bar_x0, 0, 0]) bar_bottom();

module print_layout() {
    back_print();
    translate([0, 60, 0]) front_print();
    translate([0, -55, 0]) slide_print();
    translate([90, -40, 0]) crank();
    translate([90, 30, 0]) spacer();
    translate([90, -80, 0]) knob();
    translate([120, -80, 0]) pad();
    translate([-140, 70, 0]) bar_top_print();
    translate([-100, 70, 0]) bar_bottom_print();
}

if (part == "assembly") assembly();
else if (part == "back") back_print();
else if (part == "front") front_print();
else if (part == "bar_top") bar_top_print();
else if (part == "bar_bottom") bar_bottom_print();
else if (part == "slide") slide_print();
else if (part == "crank") crank();
else if (part == "spacer") spacer();
else if (part == "knob") knob();
else if (part == "pad") pad();
else if (part == "print") print_layout();
