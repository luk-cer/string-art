// Cable loop for the 2020 rail: a small tab screwed flat onto a rail face with a T-nut, and a zip-tie loop
// beside the screw (off to one side, so the screw head stays clear). On the rail's vertical face the loop's
// hole points up/down: the zip tie runs up-down round the cables lying along the rail.
// Frame: x along the rail, y out of the rail face, z across the face (slot centre at z 0).
//   part = loop | plate | assembly
// Hardware per loop: 1x M5x8 (or M3x8) button head + drop-in T-nut, 1 zip tie up to 4.8 wide.
part = "plate";
screw = 5;              // 5 or 3
$fn = 48;

base = [14, 10, 2.5];   // screw pad (x, z, thickness)
loop_l = 9;             // loop length along the rail, next to the pad
loop_h = 7;             // how far the loop stands off the face
tie = [5.4, 2.6];       // tie hole (x, y)
r = 2;

module rr(l, w, rad) translate([-l / 2, -w / 2]) offset(rad) offset(-rad) square([l, w]);

module loop() {
    lx = base[0] / 2 + loop_l / 2 - 1;       // loop centre, overlapping the pad by 1
    difference() {
        union() {
            // one outline for pad + loop, so there are no notches where they meet
            L = base[0] / 2 + loop_l - 1 + base[0] / 2;
            translate([(L - base[0]) / 2, 0, 0]) {
                linear_extrude(base[2]) rr(L, base[1], r);                                           // pad
                intersection() {                                                                     // loop block
                    linear_extrude(loop_h) rr(L, base[1], r);
                    translate([lx - loop_l / 2 - (L - base[0]) / 2, -base[1], 0]) cube([loop_l + 1, 2 * base[1], loop_h]);
                }
            }
        }
        translate([0, 0, -1]) cylinder(d = screw + 0.4, h = base[2] + 2);                     // screw
        translate([lx, 0, loop_h - 1.8 - tie[1] / 2]) cube([tie[0], base[1] + 2, tie[1]], center = true);   // tie hole, 1.8 roof
        // round the loop's top edges a little
        translate([lx, 0, loop_h]) for (s = [-1, 1]) translate([s * loop_l / 2, 0, 0]) rotate([90, 0, 0])
            difference() { cube([2, 2, base[1] + 2], center = true); translate([-s, -1, 0]) cylinder(r = 1, h = base[1] + 3, center = true); }
    }
}

// prints face-down as modelled: the tie hole is a short bridge
module plate() for (i = [0 : 5]) translate([(i % 3) * 28, floor(i / 3) * 16, 0]) loop();

module assembly() {
    color("DimGray") translate([-30, 0, -10]) difference() {
        cube([60, 20, 20]);
        translate([-1, -1, 10 - 3.1]) cube([62, 7, 6.2]);
    }
    color("DarkOrange") rotate([90, 0, 0]) loop();        // on the rail's front face (y = 0), loop to the right
}

if (part == "loop") loop();
else if (part == "plate") plate();
else if (part == "assembly") assembly();
