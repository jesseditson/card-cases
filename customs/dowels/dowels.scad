include <BOSL2/std.scad>

$fn=10;

// part definition

case_inner_w = 60;
case_inner_h = 90;
case_spacing = 3;
case_rounding = 5;
case_chamfer = true;
case_cover_height = 2;
hinge_size = 8;
max_case_open_angle=50;
peg_depth = 2;

pin_depth = 10;
pin_widths = [7,9,11,13];
pin_collar_widths = [11, 13, 15, 17];
pin_collar_depth = 3;
pin_nub_width = 6;
pin_nub_height = 3;

case_depth = pin_depth + pin_collar_depth + pin_nub_height + case_spacing;
cut_pct = 0.4;

module top_reliefs() {
    // relief()
    right(5) zrot(-90) translate([0,0,-2]) {
        linear_extrude(4) {
            text("Doweling", halign="center", font="Helvetica Neue:style=Condensed Bold");
            fwd(20) text("Pins", halign="center", font="Helvetica Neue:style=Condensed Bold");
        } 
    }
}

module voids() {
    // cuboid([case_inner_w, case_inner_h, case_depth], rounding=0, edges =
    // [RIGHT+FRONT,RIGHT+BACK,LEFT+FRONT,LEFT+BACK], anchor=CENTER);
    pin_spacing_v = case_inner_h/5;
    down((pin_depth + pin_collar_depth + pin_nub_height)/2) {
        acc = 0;
        for (idx = [3:-1:0]) {
            width = pin_widths[idx];
            collar_width = pin_collar_widths[idx];
            acc = acc + collar_width;
            left(case_width /2) right(collar_width) {
                for (num = [0:1:4]) {
                    back(case_inner_h/2 - 8.5) fwd(num*pin_spacing_v) {
                        cyl(h=pin_depth, d=width, anchor=BOTTOM+CENTER);
                        up(pin_depth) cyl(h=pin_collar_depth, d=collar_width, anchor=BOTTOM+CENTER);
                        up(pin_depth + pin_collar_depth) cyl(h=pin_nub_height, d=pin_nub_width, d2=0, anchor=BOTTOM+CENTER);
                    }
                }
            }
        }
    }
}

include <../../case.scad>

// inner_cutout();
printable(phase = CASE_TOP);
