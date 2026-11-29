// Soft pen-down springs for stepper_pen_lift_v7 (print in ASA, or PETG; PLA creeps)
//
// The gap between the pen holder top and the top rod bar underside is
//   15 mm at pen down (pin level), ~10 mm at pen up (Z5), ~6.7 mm at the homing switch, 5 mm at the very top.
// The springs must stay soft over that whole range (target total ~0.2-0.5 N at pen down, < ~1.5 N at
// the switch) or the pancake motor stalls (a LEGO spring did).
//
// A: "accordion" spring threaded on each rod (2 pcs). Pull the rod up out of the top bar, thread it on, push back.
//    Zig-zag of thin beams; prints lying on its side so the beams bend along their extrusion lines.
// B: leaf spring (2 pcs, mirrored) screwed onto the front corners of the pen holder top; its tip presses
//    up against the top bar underside behind the pen holder. M3x10 self-tapped into the 2.5 mm pilot
//    hole in the pen holder top (or glue it). Prints on its edge.
//
// Print: 100% infill (they are thin anyway), 0.2 layers, walls = 2 for beams/leaves.
// Tune: A with acc_t (0.45 soft .. 0.6 firm), B with leaf_t (0.6 soft .. 0.9 firm).
//
// sp = assembly | assembly_a | assembly_b | a | b | b_mirror | print

sp = "print";

include <stepper_pen_lift_v7.scad>
part = "none";                  // silences the included v7 file's own output

$fn = 48;
E_asa = 2000;                   // MPa, for the echo estimates

// ---------------------------------------------------------------- A: accordion
acc_w   = 7;                    // width (around the rod)
acc_t   = 0.5;                  // beam thickness: 0.45 soft, 0.5, 0.6 firm
acc_pad = 1.2;                  // top/bottom contact pads
acc_n   = 4;                    // active beams
acc_H   = 19;                   // free height (pen down gap 15 -> 4 mm preload)
acc_x0  = col_x1 + 0.7 + 0.5;   // stays in front of the hook column slot (-Y side)
acc_x1  = sl_x1 - 1.5;          // and on the pen holder top
acc_hole = rod_d + 0.6;

module accordion2d(H = acc_H) {      // (x, z), z = 0 on the pen holder top
    p  = (H - acc_pad) / (acc_n + 1);            // centre-line pitch
    r  = p / 2;                                  // bend radius (centre line)
    xa = acc_x0 + r + acc_t / 2;
    xb = acc_x1 - r - acc_t / 2;
    zc = [for (i = [0 : acc_n + 1]) acc_pad / 2 + i * p];
    th = [for (i = [0 : acc_n + 1]) (i == 0 || i == acc_n + 1) ? acc_pad : acc_t];
    for (i = [0 : acc_n + 1]) translate([xa, zc[i] - th[i] / 2]) square([xb - xa, th[i]]);
    for (i = [0 : acc_n]) {
        right = (i % 2 == 0);
        cx = right ? xb : xa;
        translate([cx, zc[i] + r]) difference() {
            circle(r = r + acc_t / 2);
            circle(r = r - acc_t / 2);
            translate([right ? -2 * r - 1 : 0, -r - 1]) square([2 * r + 1, 2 * r + 2]);
        }
    }
}

// local: x as in the machine, y across the beam (0..acc_w), z up from the pen holder top
module spring_a(H = acc_H) {
    difference() {
        rotate([90, 0, 0]) translate([0, 0, -acc_w]) linear_extrude(acc_w) accordion2d(H);
        // rod hole (vertical); in print orientation it is a horizontal teardrop
        translate([rod_x, acc_w / 2, -1]) cylinder(d = acc_hole, h = H + 2);
    }
}
module spring_a_print() {    // lying on its side: beams in the XY plane, rod hole horizontal (teardrop)
    difference() {
        linear_extrude(acc_w) accordion2d();
        translate([rod_x, -1, acc_w / 2]) rotate([-90, 0, 0]) linear_extrude(acc_H + 2) rotate(180) tear(acc_hole);
    }
}

// ---------------------------------------------------------------- B: leaf
leaf_t   = 0.8;                 // 0.6 soft .. 0.9 firm
leaf_w   = 4;                   // across (Y)
leaf_y1  = W + 0.2;             // outer edge (just inside the cage width)
leaf_y0  = leaf_y1 - leaf_w;    // inner edge: clears the rod (rod_y + rod_d/2 + 0.2)
anc_x0   = slot_front - 4;      // anchor block on the pen holder top, front corner
anc_x1   = sl_x1 - 0.5;
anc_h    = 3;                   // anchor block height
anc_y0   = leaf_hole[1] - 3;    // anchor is wider than the leaf: room for the screw head (d 6)
anc_hole = leaf_hole;           // screw position (x, y): pilot holes are already in the v7 pen holder top
tip_x    = bar_x0 + 3;          // tip presses the bar behind the pen holder
tip_h    = 18;                  // free tip height above the pen holder top (gap at pen down: 15)

module leaf2d() {               // (x, z)
    hull() { translate([anc_x0, 0]) square([anc_x1 - anc_x0, anc_h]); }
    // straight leaf from the anchor's back top edge to the tip, with a rounded tip
    hull() {
        translate([anc_x0 + 0.5, anc_h - leaf_t / 2]) circle(d = leaf_t);
        translate([tip_x + 1.2, tip_h - 1.2]) circle(d = leaf_t);
    }
    translate([tip_x + 1.2, tip_h - 1.2]) circle(r = 1.2);    // smooth contact bump
}

module spring_b() {             // right-hand (+Y) leaf, machine coordinates, z = 0 on the pen holder top
    difference() {
        union() {
            translate([0, leaf_y1, 0]) rotate([90, 0, 0]) linear_extrude(leaf_w) leaf2d();
            translate([anc_x0, anc_y0, 0]) cube([anc_x1 - anc_x0, leaf_y1 - anc_y0, anc_h]);
        }
        translate([anc_hole[0], anc_hole[1], -1]) cylinder(d = 3.3, h = anc_h + 2);
        translate([anc_hole[0], anc_hole[1], anc_h - 1.2]) cylinder(d = 6, h = 2);   // head recess (shallow)
    }
}
module spring_b_print() {       // on its edge: profile in XY, outer (y1) face on the bed
    translate([0, 0, leaf_y1]) rotate([-90, 0, 0]) spring_b();
}

// ---------------------------------------------------------------- estimates
function kb(w, t, L) = E_asa * w * pow(t, 3) / (4 * pow(L, 3));     // cantilever, N/mm
acc_L = acc_x1 - acc_x0;
echo(str("A: x ", acc_x0, "..", acc_x1, ", beam ~", acc_L - 4, " mm; per spring ~",
         kb(acc_w, acc_t, acc_L - 4) / acc_n, " .. ", 4 * kb(acc_w, acc_t, acc_L - 4) / acc_n,
         " N/mm (cantilever .. guided), solid height ", 2 * acc_pad + acc_n * acc_t));
leaf_L = norm([anc_x0 - tip_x, tip_h - anc_h]);
echo(str("B: leaf ", leaf_L, " mm, per leaf ~", kb(leaf_w, leaf_t, leaf_L), " N/mm; tip strain at the switch ",
         100 * 3 * leaf_t * (tip_h - 6.7) / (2 * leaf_L * leaf_L), " %"));

// ---------------------------------------------------------------- output
module springs_assembly(a = true, b = true) {   // A and B are alternatives: show one in renders

    gap = top0 - (slide_z(crank_angle) + body_h);
    assembly();
    zt = slide_z(crank_angle) + body_h;
    if (a) color("MediumPurple") for (s = [-1, 1])
        translate([0, s * rod_y - acc_w / 2, zt]) spring_a(gap);
    if (b) color("Orchid") translate([0, 0, zt]) { spring_b(); mirror([0, 1, 0]) spring_b(); }
}

if (sp == "assembly") springs_assembly();
else if (sp == "assembly_a") springs_assembly(true, false);
else if (sp == "assembly_b") springs_assembly(false, true);
else if (sp == "a") spring_a_print();
else if (sp == "b") spring_b_print();
else if (sp == "b_mirror") mirror([0, 1, 0]) spring_b_print();
else if (sp == "print") {
    spring_a_print();
    translate([0, 25, 0]) spring_a_print();
    translate([0, 50, 0]) spring_b_print();
    translate([0, 100, 0]) mirror([0, 1, 0]) spring_b_print();
}
