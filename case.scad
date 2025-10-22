include <BOSL2/std.scad>

/* Usage:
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

cut_pct = 0.4;

module top_reliefs() {
    relief() translate([0,0,0]) zrot(98)  {
        linear_extrude(2) scale(0.6) import("customs/houseguest.svg", center=true);
        cuboid([76, 45, 2]);
    }
    // relief() translate([0,8,-1]) scale(0.5) zrot(180)  {
    //     linear_extrude(3) import("archival.svg", center=true);
    // }
    // relief() translate([0,0,-1]) difference() {
    //     translate([0,-4,-8]) scale(10) xrot(-94) yrot(180) import("archival.stl");
    //     translate([-hinge_size/2,0,0]) cuboid([case_inner_w, case_inner_h, 100],anchor=TOP+CENTER);
    // }
}

module voids() {
    cuboid([case_inner_w, case_inner_h, case_depth], rounding=0, edges = [RIGHT+FRONT,RIGHT+BACK,LEFT+FRONT,LEFT+BACK], anchor=CENTER);
}

include <../../case.scad>

// inner_cutout();
printable(phase = CASE_TOP);

*/

// animatable
case_open_amount = $t;

// computed
case_height = case_depth + case_cover_height;
case_width = case_inner_w + (case_spacing * 2) + hinge_size/2;
cut_depth = case_height * cut_pct;
peg_size = hinge_size * 0.6;
registration_peg_size = [2,4,2];
hinge_x = case_width/2 - hinge_size/2;
hinge_z = case_height-cut_depth -hinge_size;
hinge_clearance = 1;
hinge_length = case_inner_h * 0.8;

module case(rounding = 6) {
    difference() {
        cuboid([
                case_width,
                case_inner_h + (case_spacing * 2),
                case_height
            ],
            chamfer = case_chamfer ? rounding : undef,
            rounding = !case_chamfer ? rounding : undef,
            trimcorners=!case_chamfer,
            anchor = BOTTOM+CENTER
        );
        children();
    }
}

// Cuts an object (first child) by using the second object (the second child) to
// mask it. The second object should completely cover the object.
module cut_with_hinge(top_only=false, bottom_only=false, height=0, depth=10, gap=0.1) {
    // Render the top half
    if (!bottom_only) {
        difference() {
            children(1);
            translate([0,0,-height-depth]) children(0);
        }
        // Top hinge that inserts into bottom
        difference() {
            children(2);
            children(6);
        }
        // Registration pegs
        children(7);
    }
    if (!top_only) {
        // Render the bottom half
        difference() {
            children(1);
            translate([0,0,height-(depth + gap)]) children(0);
            // Cut outs for hinge & clearance
            children(3);
            children(4);
            // Registration holes
            children(8);
        }
        // Hinge pegs
        children(5);
    }
}

module case_part(top_only = false, bottom_only = false) {
    cut_with_hinge(top_only, bottom_only, case_height, cut_depth) {
        cube([
            case_width + 2,
            case_inner_h + (case_spacing * 2) + 2,
            case_height * 2
        ], anchor = BOTTOM+CENTER);
        difference() {
            case(case_rounding);
            children();
        };
        // hinge
        translate([hinge_x,0,hinge_z]) cuboid([hinge_size,hinge_length,hinge_size], rounding=hinge_size/2, edges = [BOT+LEFT, BOT+RIGHT], anchor = BOTTOM+CENTER);
        // hinge hole
        translate([hinge_x,0,hinge_z]) cuboid([hinge_size+hinge_clearance,hinge_length + hinge_clearance,hinge_size+hinge_clearance], rounding=(hinge_size+hinge_clearance)/2, edges = [BOT+LEFT], anchor = BOTTOM+CENTER);
        // hinge clearance curve
        translate([hinge_x,0,hinge_z]) difference() {
            union() {
                cube([hinge_size,case_inner_h + (case_spacing * 2),hinge_size], anchor = BOTTOM+LEFT);
                rot(a=max_case_open_angle, v=[0,1,0], cp=[0,0,0]) cube([hinge_size,case_inner_h + (case_spacing * 2),hinge_size*2], anchor = BOTTOM+LEFT);
            }
            cuboid([hinge_size/2,case_inner_h + (case_spacing * 2),hinge_size], rounding=hinge_size/2, edges = [TOP+RIGHT, BOT+RIGHT], anchor = BOTTOM+LEFT);
        }
        // pegs
        group() {
            translate([hinge_x,-hinge_length/2,hinge_z + hinge_size/2 - peg_size/2]) ycyl(h=peg_depth,d=peg_size, rounding=peg_depth*0.4, anchor=BOTTOM+CENTER);
            translate([hinge_x,hinge_length/2,hinge_z + hinge_size/2 - peg_size/2]) ycyl(h=peg_depth,d=peg_size, rounding=peg_depth*0.4, anchor=BOTTOM+CENTER);
        }
        // peg holes
        group() {
            peg_hole_size = peg_size + 0.4;
            peg_hole_depth = peg_depth + 0.5;
            translate([hinge_x,-hinge_length/2,hinge_z+hinge_size/2-peg_hole_size/2]) ycyl(h=peg_hole_depth,d=peg_hole_size, anchor=BOTTOM+CENTER);
            translate([hinge_x,hinge_length/2,hinge_z+hinge_size/2-peg_hole_size/2]) ycyl(h=peg_hole_depth,d=peg_hole_size, anchor=BOTTOM+CENTER);
        }
        // registration pegs
        reg_peg_x = -(case_width/2 - hinge_size/2 - registration_peg_size[0]/2);
        reg_peg_z = case_height-cut_depth;
        reg_peg_top_y = -case_inner_h/2 + 20;
        reg_peg_bottom_y = case_inner_h/2 - 20;
        group () {
            translate([reg_peg_x, reg_peg_top_y, reg_peg_z]) cuboid(registration_peg_size, rounding=.3, edges = [BOTTOM+RIGHT,BOTTOM+LEFT], anchor=TOP+CENTER);
            translate([reg_peg_x, reg_peg_bottom_y, reg_peg_z]) cuboid(registration_peg_size, rounding=.3, edges = [BOTTOM+RIGHT,BOTTOM+LEFT], anchor=TOP+CENTER);
        }
        // registration peg holes
        registration_peg_spacing = 0.2;
        registration_peg_hole_size = [
            registration_peg_size[0] + registration_peg_spacing,
            registration_peg_size[1] + registration_peg_spacing,
            registration_peg_size[2] + registration_peg_spacing
        ];
        group () {
            reg_peg_hole_x = reg_peg_x + registration_peg_spacing / 2;
            translate([reg_peg_hole_x, reg_peg_top_y, reg_peg_z - registration_peg_spacing/2]) cuboid(registration_peg_hole_size, anchor=TOP+CENTER);
            translate([reg_peg_hole_x, reg_peg_bottom_y, reg_peg_z - registration_peg_spacing/2]) cuboid(registration_peg_hole_size, anchor=TOP+CENTER);
        }
    }
}

module inner_cutout() {
    translate([-(case_spacing/2)+(hinge_size/2),0,case_height/2]) {
        voids();
    }
}

module relief() {
    children();
    difference() {
        hull() children();
        cuboid([case_inner_h * 2, case_inner_w * 2, case_height/2], anchor=BOTTOM+CENTER);
    }
}

module case_top() {
    case_part(true, false) {
        inner_cutout();
        translate([0,0,case_height]) top_reliefs();
    };
}

module case_bottom() {
    case_part(false, true) inner_cutout();
}

FULL=0;
CASE_TOP=1;
CASE_BOTTOM=2;
RELIEFS=3;
module printable(phase) {
    translate([0,0,-case_height+cut_depth]) {
        // Rotation center hint
        // translate([hinge_x, 0, hinge_z + hinge_size/2]) ycyl(200, 2);
        yrot(max_case_open_angle * case_open_amount, cp=[hinge_x, 0, hinge_z + hinge_size/2]) union() {
            if (phase == FULL || phase == CASE_TOP) {
                case_top();
            }
            if (phase == FULL || phase == RELIEFS) {
                translate([0,0,case_height]) top_reliefs();
            }
        }
        if (phase == FULL || phase == CASE_BOTTOM) {
            case_bottom();
        }
    }
}
