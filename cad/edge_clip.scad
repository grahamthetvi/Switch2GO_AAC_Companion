// Trifold edge clip with a hood-arm mount. See README heading "Prints".
// Measure your board thickness and pick panel_thickness before printing.
// Starting sizes only — foam/poster trifolds vary.
// Every setting below is a drop-down in OpenSCAD's Customizer
// (Window → Customizer).

/* [Print] */

// How the part sits. "On its side" prints the U and the arm with no supports.
orientation = "side"; // [side:On its side (print this way), assembled:Upright, as it clips on the board]

/* [Board] */

// Thickness of your trifold panel. Measure it with calipers.
panel_thickness = 5; // [3:3 mm poster board, 4:4 mm, 5:5 mm foam board, 6:6 mm, 8:8 mm, 10:10 mm foam board]

// Extra squeeze on the jaws so the clip grips. More = tighter.
clip_grip = 0.4; // [0:None, 0.2:Light, 0.4:Medium, 0.6:Firm]

/* [Clip] */

// Side-to-side width of the clip.
clip_width = 40; // [30:30 mm, 40:40 mm, 50:50 mm]

// How far the jaws reach down the panel.
clip_depth = 28; // [20:20 mm, 28:28 mm, 35:35 mm]

// Wall thickness of the jaws.
clip_wall = 3; // [2.4:2.4 mm, 3:3 mm, 4:4 mm]

// Corner rounding.
fillet = 1.2; // [0.6:Small, 1.2:Medium, 1.5:Large]

/* [Hood arm] */

// How far the arm reaches out toward the choice.
arm_length = 40; // [30:30 mm, 40:40 mm, 50:50 mm, 60:60 mm]

// Arm width.
arm_w = 16; // [12:12 mm, 16:16 mm, 20:20 mm]

// Arm thickness.
arm_t = 4; // [3:3 mm, 4:4 mm, 5:5 mm]

// How far below the top of the clip the arm sits.
arm_drop = 8; // [0:0 mm, 4:4 mm, 8:8 mm, 12:12 mm]

/* [Screw] */

// Hole for the screw that holds the hood.
hood_mount_hole = 3.2; // [3.2:M3 clearance, 2.5:M3 self-tapping, 4.2:M4 clearance]

// Counterbore width for the screw head.
hood_mount_cs = 6.2; // [6.2:M3 button head, 5.8:M3 socket head, 8.2:M4 button head]

/* [Hidden] */

$fn = 48;

inner_t = panel_thickness - clip_grip;
outer_t = inner_t + 2 * clip_wall;
outer_h = clip_depth + clip_wall;
overlap = 0.5; // arm fuses into the outer jaw wall by this much

module rounded_cube(size, r) {
    hull() {
        for (x = [-1, 1], y = [-1, 1], z = [-1, 1])
            translate([
                x * (size[0] / 2 - r),
                y * (size[1] / 2 - r),
                z * (size[2] / 2 - r)
            ])
                sphere(r);
    }
}

module u_clip() {
    difference() {
        translate([0, 0, outer_h / 2])
            rounded_cube([clip_width, outer_t, outer_h], fillet);

        // Slot that slides over the panel from -Z
        translate([0, 0, clip_depth / 2 - 0.1])
            cube([clip_width + 1, inner_t, clip_depth + 0.2], center = true);

        // Lead-in chamfer at the open end
        rotate([0, 90, 0])
            linear_extrude(clip_width + 2, center = true)
                polygon([
                    [0, -inner_t / 2 - 0.6],
                    [0, inner_t / 2 + 0.6],
                    [-3, inner_t / 2],
                    [-3, -inner_t / 2]
                ]);
    }
}

module hood_arm() {
    arm_z = outer_h - arm_t / 2 - arm_drop;  // arm centre height
    y0 = outer_t / 2 - overlap;              // starts inside the outer wall, never in the slot
    hole_y = outer_t / 2 + arm_length - 8;

    difference() {
        union() {
            // Arm extends in +Y (toward the choice) from the outer jaw face.
            translate([-arm_w / 2, y0, arm_z - arm_t / 2])
                cube([arm_w, arm_length + overlap, arm_t]);
            // Gusset from the arm up to the top of the clip, outside the slot.
            translate([-arm_w / 2, y0, arm_z - arm_t / 2])
                cube([arm_w, clip_wall + overlap, arm_t + arm_drop]);
        }
        translate([0, hole_y, arm_z])
            cylinder(h = arm_t + 2, d = hood_mount_hole, center = true);
        // Counterbore 0.8 mm deep from the top of the arm
        translate([0, hole_y, arm_z + arm_t / 2 - 0.8 + 1])
            cylinder(h = 2, d = hood_mount_cs, center = true);
    }
}

module edge_clip() {
    union() {
        u_clip();
        hood_arm();
    }
}

if (orientation == "side")
    // Lay the clip on its side face so the U and arm print as a flat profile.
    translate([0, 0, clip_width / 2])
        rotate([0, 90, 0])
            edge_clip();
else
    edge_clip();
