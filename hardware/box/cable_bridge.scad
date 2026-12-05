// Cable bridge under the 2020 cross rail: a flat strip on two posts, each post screwed up into a drop-in
// T-nut in the rail's bottom slot. The cables from the DLC32's plug side drop down, pass between the strip
// and the rail (bent back), are zip-tied to the strip, and come out on the outer side toward the hooks.
// Frame: x along the rail, y across it (rail 0..20), z up; the strip lies on the bed (prints as modelled).
//   part = bridge | assembly
// Hardware: 2x M5x16 socket head + 2x drop-in M5 T-nut.  Zip ties up to 4 mm wide.
part = "bridge";
$fn = 64;

span = 80;          // post centre to post centre
gap = 12;           // free height between strip and rail (bundle height)
strip_t = 4;
strip_w = 26;       // across the rail (rail 20 + a bit, so the cables bend round a wider edge)
strip_l = span + 20;
post_d = 14;
key = [12, 5.8, 1.5];          // tongue into the slot opening, along the rail
tie = [2.2, 4.6];              // zip-tie slot (x, y)
tie_x = [-27, -13, 13, 27];    // slot pairs either side of the bundle positions
rail_y = 10;                   // rail centre over the strip centre

module rr(l, w, r) translate([-l / 2, -w / 2]) offset(r) offset(-r) square([l, w]);

module bridge() {
    difference() {
        union() {
            // strip, top edges rounded (cables bend over them)
            hull() {
                linear_extrude(strip_t - 1.5) rr(strip_l, strip_w, 6);
                linear_extrude(strip_t) offset(-1.5) rr(strip_l, strip_w, 6);
            }
            for (s = [-1, 1]) translate([s * span / 2, 0, 0]) {
                cylinder(d = post_d, h = strip_t + gap);
                translate([0, 0, strip_t - 0.01]) cylinder(d1 = post_d + 6, d2 = post_d, h = 3);   // flared foot
                translate([-key[0] / 2, -key[1] / 2, strip_t + gap - 0.01]) cube([key[0], key[1], key[2]]);
            }
        }
        for (s = [-1, 1]) translate([s * span / 2, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = 5.5, h = 50);
            translate([0, 0, -1]) cylinder(d = 9.2, h = 1 + 5.5);   // socket head pocket from below
        }
        for (x = tie_x) translate([x - tie[0] / 2, -tie[1] / 2, -1]) cube([tie[0], tie[1], strip_t + 2]);
    }
}

module assembly() {
    color("DarkOrange") translate([0, rail_y, -20 - gap - strip_t]) bridge();
    color("DimGray") translate([-80, 0, -20]) difference() {
        cube([160, 20, 20]);
        translate([-1, 10 - 3.1, -1]) cube([162, 6.2, 7]);
    }
}

if (part == "bridge") bridge();
else if (part == "assembly") assembly();
