include <BOSL2/std.scad>

// part definition
card_depth = 1;
card_count = 8;
case_depth = card_depth * card_count;
case_inner_w = 56;
case_inner_h = 85;
case_spacing = 4;
case_rounding = 5;
case_chamfer = true;
case_cover_height = 6;
hinge_size = 3.7;
max_case_open_angle=50;
peg_depth = 2;

cut_pct = 0.35;

module top_reliefs() {
    relief() translate([0,8,-1]) scale(0.5) zrot(180)  {
        linear_extrude(3) import("archival.svg", center=true);
    }
    relief() translate([0,0,-1]) difference() {
        translate([0,-4,-8]) scale(10) xrot(-94) yrot(180) import("archival.stl");
        translate([-hinge_size/2,0,0]) cuboid([case_inner_w, case_inner_h, 100],anchor=TOP+CENTER);
    }
}

module voids() {
    cuboid([case_inner_w, case_inner_h, case_depth], rounding=0, edges = [RIGHT+FRONT,RIGHT+BACK,LEFT+FRONT,LEFT+BACK], anchor=CENTER);
}

include <../../case.scad>

// inner_cutout();
printable(phase = CASE_TOP);
