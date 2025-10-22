include <BOSL2/std.scad>

$fn=100;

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
pin_widths = [13, 11, 9, 7];
pin_collar_widths = [17, 15, 13, 11];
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
    pin_spacing_v = case_inner_h/5;
    down((pin_depth + pin_collar_depth + pin_nub_height)/2) {
        spacings = [for (o = 0, i = 0;i <4;o = o + pin_collar_widths[i],i = i + 1) o + pin_collar_widths[i]];
        for (idx = [0:1:3]) {
            width = pin_widths[idx];
            collar_width = pin_collar_widths[idx];
            spacing = idx == 0 ? 0 : spacings[idx-1];
            echo(idx, width, collar_width, spacing);
            right(case_width/2 - hinge_size - pin_collar_widths[3]) left(spacing) {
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
printable(phase = CASE_BOTTOM);
