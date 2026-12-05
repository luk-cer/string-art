// MKS DLC32 V2.1 case on top of a 2020 rail: slim box as tall as the original (~25 mm). The driver heatsink
// sticks up through an opening in the top; a bare 50 mm fan sits above it on 4 printed spacer posts (no walls),
// held by 4 long screws + nuts, a thin hex grille plate on top of the fan, a hex vent band around it.
// Remake of "MKS DLC32 V2.1 Case" by ryandam (Printables 618575, public domain / CC0): same board fit,
// screw positions and connector cutouts, taken from its 3MF. ExtruH-style: rounded corners, one colour.
//
// Frame (mm):  x along the rail (0..96.8),  y across it: 0 = motor plugs side, which faces INTO the plotter
// (the gantry side); 74.8 = SD, DC jack, power switch, facing OUT of the frame.  z up from the rail top.
//
//   part = assembly | case | fan_grille | spacer | lid | print
// Hardware: 4x M3 heat-set insert (M3x4x5) + 4x M3x12   (board + case + lid, from below)
//           2x M5x8 button head (ISO 7380) + 2x drop-in M5 T-nut   (lid onto the 2020)
//           4x M3x30 + nut (+ washer) through grille 1.8 + fan 10.4 + spacer 12.6 + top 2 + nut 2.4 = 29.2
part = "assembly";
$fn = 64;

// --- board (from the original case) ---
box_l = 96.8; box_w = 74.8; corner_r = 5;
wall = 2.0;                         // as the original: the board has ~0.4 mm to the walls
holes = [[7.4, 6.4], [89.4, 6.4], [7.4, 68.4], [89.4, 68.4]];   // board holes, 82 x 62
lid_t = 4.5;                        // lid plate (M5 button heads sunk in it)
board_z = 8;                        // board underside above the rail (3.5 mm under the board for pins)
pcb_t = 1.6;
heatsink = 28;                      // board underside -> top of the heatsink (measured)
hs = [41.4, 91.4, 16, 35];          // heatsink footprint x0, x1, y0, y1: 50 long (measured), depth + position from the photo
low_h = 15.4;                       // board underside -> underside of the top, as the original
top_t = 2.0;
ceil_z = board_z + low_h;           // 23.4
top_z = ceil_z + top_t;             // 25.4
ins_d = 4.0;                        // M3 heat-set insert hole

// --- rail (under the plug side) ---
rail_in = 10;                       // rail's inner edge this far in from the box's gantry side (y = 0)
rail_y = rail_in + 10;              // rail centre line
m5_x = [25.4, 71.4];                // the original lid's mounting holes, 46 mm apart

// --- wall cutouts (z above the board underside), from the original ---
out_cuts = [[23, 40, 0.5, 4.4], [51, 65, 0.5, 13], [68, 79, 1.2, 12]];   // [x0,x1,z0,z1] on y = box_w: SD, DC, switch
usb_cut = [32, 44, 0.5, 9];         // [y0, y1, z0, z1] on the x = box_l end
plug_x = [30, 86.5];                // plug side open over the motor plugs from board + 4.4 up
strip_z = 4.4;                      // the lid carries the strip below it (no 56 mm bridge on the case)
top_hole = [79, 85, 57, 71];        // as the original

// --- fan ---
fan = 50; fan_sp = 40; fan_c = [62, 27];       // over the heatsink; the nut at x 82 stays clear of the board column
fan_z = board_z + heatsink + 2;     // fan underside: 2 mm over the heatsink
post_h = fan_z - top_z;             // printed spacer posts
post_d = 8;
fan_open = 50;                      // opening = fan outline, notched round the posts
screw_land = 6;                     // radius of the solid land kept round each post
gr_t = 1.8;                         // grille plate
top_beam = 9;                       // solid top band along the plug side (y 0..9): stiffens the top over the open plug wall
plug_lip = 1;                       // wall kept under the top over the plugs
band_in = 2; band_out = 15; hex_r = 2.6; hex_rib = 1.4;   // vent band around the fan (from the fan's edge)

module rr(l, w, r) { offset(r) offset(-r) square([l, w]); }
module outline() rr(box_l, box_w, corner_r);
module inner() translate([wall, wall]) rr(box_l - 2 * wall, box_w - 2 * wall, corner_r - wall);
module zext(z0, z1) translate([0, 0, z0]) linear_extrude(z1 - z0) children();

function dist_rect(p, x0, x1, y0, y1) = norm([max(x0 - p[0], 0, p[0] - x1), max(y0 - p[1], 0, p[1] - y1)]);
function fan_holes() = [for (i = [-1, 1], j = [-1, 1]) [fan_c[0] + i * fan_sp / 2, fan_c[1] + j * fan_sp / 2]];
// whole flat-top hexes, band_in..band_out from the fan's square, clear of walls, columns, top hole
function band_cells() = let(R = hex_r + hex_rib / sqrt(3), dx = 1.5 * R, dy = sqrt(3) * R,
        f0 = fan_c[0] - fan / 2, f1 = fan_c[0] + fan / 2, g1 = fan_c[1] + fan / 2)
    [for (i = [0 : floor(box_l / dx)], j = [-1 : ceil(box_w / dy)])
        let(p = [i * dx + 1, j * dy + (i % 2) * dy / 2 + 1], d = dist_rect(p, f0, f1, -50, g1))
        if (d - hex_r >= band_in && d + hex_r <= band_out
            && p[0] - hex_r >= wall + 1.5 && p[0] + hex_r <= box_l - wall - 1.5
            && p[1] - hex_r >= top_beam + 1 && p[1] + hex_r <= box_w - wall - 1.5
            && min([for (q = holes) norm(p - q)]) >= hex_r + 5
            && min([for (q = fan_holes()) norm(p - q)]) >= hex_r + 5
            && dist_rect(p, hs[0] - 1.5, hs[1] + 1.5, hs[2] - 1.5, hs[3] + 1.5) >= hex_r + 2.5
            && dist_rect(p, top_hole[0], top_hole[1], top_hole[2], top_hole[3]) >= hex_r + 2) p];

module case() {
    difference() {
        union() {
            difference() {      // walls + top, 1 mm chamfer on the top edge
                hull() { zext(lid_t, top_z - 1) outline(); zext(top_z - 1, top_z) offset(-1) outline(); }
                zext(lid_t - 1, ceil_z) inner();
            }
            for (h = holes) translate([h[0], h[1], board_z + pcb_t]) cylinder(d = 7, h = ceil_z - board_z - pcb_t + 0.01);
        }
        for (h = holes) translate([h[0], h[1], board_z + pcb_t - 1]) cylinder(d = ins_d, h = 8);
        // connector cutouts
        for (c = out_cuts) translate([c[0], box_w - wall - 1, board_z + c[2]]) cube([c[1] - c[0], wall + 2, c[3] - c[2]]);
        translate([box_l - wall - 1, usb_cut[0], board_z + usb_cut[2]]) cube([wall + 2, usb_cut[1] - usb_cut[0], usb_cut[3] - usb_cut[2]]);
        translate([plug_x[0], -1, lid_t - 1]) cube([plug_x[1] - plug_x[0], wall + 2, ceil_z - plug_lip - lid_t + 1]);   // open up to a 1 mm lip under the top
        translate([top_hole[0], top_hole[2], ceil_z - 1]) cube([top_hole[1] - top_hole[0], top_hole[3] - top_hole[2], top_t + 2]);
        // fan: full opening + 4 screw holes (nuts underneath)
        translate([0, 0, ceil_z - 1]) linear_extrude(top_t + 2) intersection() {
            union() {
                translate(fan_c) fan_opening();
                translate([hs[0] - 1.5, hs[2] - 1.5]) rr(hs[1] - hs[0] + 3, hs[3] - hs[2] + 3, 2);   // heatsink + 1.5
            }
            offset(-0.01) inner();
            translate([0, top_beam]) square([box_l, box_w]);   // keep the plug-side band of the top solid
        }
        for (p = fan_holes()) translate([p[0], p[1], ceil_z - 1]) cylinder(d = 3.4, h = top_t + 2);
        for (p = fan_holes()) translate([p[0], p[1], top_z - 0.6]) cylinder(d = post_d + 0.4, h = 1);   // locates the post
        // hex vent band
        translate([0, 0, ceil_z - 1]) linear_extrude(top_t + 2) for (c = band_cells()) translate(c) circle(hex_r, $fn = 6);
    }
}

module fan_opening(size = fan_open, land = screw_land) offset(r = 2) offset(delta = -2) difference() {
    square(size, center = true);
    for (i = [-1, 1], j = [-1, 1]) translate([i * fan_sp / 2, j * fan_sp / 2]) circle(land);
}

// spacer post under each fan corner (prints upright, flared foot sits in the top's recess)
module spacer() difference() {
    union() {
        cylinder(d = post_d, h = post_h + 0.6);
        cylinder(d1 = post_d, d2 = post_d - 1.5, h = 0.6);
    }
    translate([0, 0, -1]) cylinder(d = 3.4, h = post_h + 3);
}

// honeycomb of flat-top hexes fully inside [0,w] x [0,h]
module hex_field(w, h, r, rib) {
    R = r + rib / sqrt(3); dx = 1.5 * R; dy = sqrt(3) * R; fl = r * sqrt(3) / 2;
    nx = floor((w - 2 * r) / dx); ny = ceil(h / dy);
    x0 = (w - nx * dx) / 2;
    for (i = [0 : nx], j = [-1 : ny]) let(x = x0 + i * dx, y = (h - (ny - 1) * dy) / 2 + j * dy + (i % 2) * dy / 2)
        if (x - r >= -0.01 && x + r <= w + 0.01 && y - fl >= -0.01 && y + fl <= h + 0.01) translate([x, y]) circle(r, $fn = 6);
}

// thin grille plate on top of the fan (no side walls)
module fan_grille() {
    difference() {
        linear_extrude(gr_t) rr(fan, fan, 4);
        translate([0, 0, -1]) linear_extrude(gr_t + 2) intersection() {
            translate([fan / 2, fan / 2]) fan_opening(fan - 4, screw_land);   // same shape as the opening in the top, 2 mm rim
            translate([1, 1]) hex_field(fan - 2, fan - 2, 3.4, 1.2);
        }
        for (i = [-1, 1], j = [-1, 1]) translate([fan / 2 + i * fan_sp / 2, fan / 2 + j * fan_sp / 2, -1]) cylinder(d = 3.4, h = gr_t + 2);
    }
}

module lid() {
    difference() {
        union() {
            zext(0, lid_t) outline();
            zext(lid_t - 0.01, lid_t + 1.5) difference() { offset(-0.3) inner(); offset(-1.6) inner(); }   // locating lip
            for (h = holes) translate([h[0], h[1], lid_t - 0.01]) cylinder(d = 7, h = board_z - lid_t);    // board standoffs
            translate([plug_x[0] + 0.3, 0, lid_t - 0.01]) cube([plug_x[1] - plug_x[0] - 0.6, wall, board_z + strip_z - lid_t]);
        }
        for (h = holes) translate([h[0], h[1], -1]) { cylinder(d = 3.4, h = 20); cylinder(d = 6.2, h = 1 + 3.2); }
        for (x = m5_x) translate([x, rail_y, -1]) { cylinder(d = 5.4, h = 20); translate([0, 0, 1 + lid_t - 2.9]) cylinder(d = 10.5, h = 5); }
    }
}

// ---------------- context ----------------
module rail2020(l = 170) color("DimGray") translate([box_l / 2 - l / 2, rail_y - 10, -20]) difference() {
    cube([l, 20, 20]); translate([-1, 10 - 3.1, 14]) cube([l + 2, 6.2, 7]);
}
module board() {
    color("#1f7a3a") translate([3.4, 2.4, board_z]) cube([90, 70, pcb_t]);
    color("RoyalBlue") translate([hs[0], hs[2], board_z + pcb_t]) cube([hs[1] - hs[0], hs[3] - hs[2], heatsink - pcb_t]);   // heatsink (approx.)
}
module fan_box(s, t) difference() { cube([s, s, t]); translate([s / 2, s / 2, -1]) cylinder(d = s - 3, h = t + 2); }

module assembly() {
    color("DarkOrange") case(); color("Chocolate") lid(); rail2020(); board();
    for (p = fan_holes()) color("Orange") translate([p[0], p[1], top_z - 0.6]) spacer();
    %translate([fan_c[0] - fan / 2, fan_c[1] - fan / 2, fan_z]) fan_box(fan, 10);
    color("Orange") translate([fan_c[0] - fan / 2, fan_c[1] - fan / 2, fan_z + 10]) fan_grille();
}

if (part == "assembly") assembly();
else if (part == "case") translate([0, box_w, top_z]) rotate([180, 0, 0]) case();    // top on the bed
else if (part == "fan_grille") fan_grille();
else if (part == "spacer") spacer();
else if (part == "lid") lid();
else if (part == "print") {
    translate([5, 0, 0]) translate([0, box_w, top_z]) rotate([180, 0, 0]) case();
    translate([5, box_w + 12, 0]) lid();
    translate([115, 5, 0]) fan_grille();
    for (i = [0 : 3]) translate([125 + i * 12, 70, 0]) spacer();
    %translate([0, -5, -1]) cube([220, 220, 1]);
}
