// LED hood + rail for one trifold position (3 WS2812E LEDs).
// Starting sizes — measure your strip and retune before printing a full set.
// See README heading "Prints".
// Print small end down (rail flat on the bed), mouth up. No supports:
// the walls flare about 21° from vertical and the visor rises straight
// up from the mouth.
// Every setting below is a drop-down in OpenSCAD's Customizer
// (Window → Customizer).

/* [LED strip] */

// Distance between LED centres. 60 LEDs/m strip is about 16.7 mm.
led_pitch = 16.7; // [16.7:16.7 mm (60 LEDs/m), 33.3:33.3 mm (30 LEDs/m), 6.9:6.9 mm (144 LEDs/m)]

// LEDs in this hood.
leds_per_group = 3; // [1:1, 2:2, 3:3, 4:4]

// Width of the strip. Measure yours.
strip_width = 10; // [5:5 mm, 8:8 mm, 10:10 mm, 12:12 mm]

// Thickness of the strip including the LEDs. Measure yours.
strip_thickness = 2.2; // [1.6:1.6 mm bare, 2.2:2.2 mm, 3:3 mm, 4:4 mm in silicone sleeve]

/* [Rail] */

// Extra room in the channel beside the strip.
rail_channel_extra = 1; // [0.6:0.6 mm snug, 1:1 mm, 1.5:1.5 mm loose]

// Room above the strip, under the lips.
rail_channel_clearance = 0.2; // [0:None, 0.2:0.2 mm, 0.4:0.4 mm]

// Thickness of the rail floor and walls.
rail_wall = 2.4; // [1.6:1.6 mm, 2.4:2.4 mm, 3:3 mm]

// How far the lips reach over each strip edge so it can't lift out.
rail_lip = 0.8; // [0.6:0.6 mm, 0.8:0.8 mm, 1.2:1.2 mm]

// Zip-tie slot width.
zip_slot_w = 3.2; // [2.6:2.5 mm ties, 3.2:3 mm ties, 4.2:4 mm ties]

// Zip-tie slot height.
zip_slot_h = 1.6; // [1.2:1.2 mm, 1.6:1.6 mm, 2:2 mm]

/* [Hood] */

// Inner width at the LED end.
led_opening_w = 55; // [45:45 mm, 55:55 mm, 65:65 mm]

// Inner height at the LED end.
led_opening_h = 14; // [12:12 mm, 14:14 mm, 18:18 mm]

// Inner width at the mouth (guide: 90–110).
mouth_w = 100; // [90:90 mm, 100:100 mm, 110:110 mm]

// Inner height at the mouth (guide: 50–70).
mouth_h = 60; // [50:50 mm, 60:60 mm, 70:70 mm]

// Distance from the LEDs to the mouth (guide: 50–70).
hood_depth = 60; // [50:50 mm, 60:60 mm, 70:70 mm]

// Hood wall thickness.
wall = 2.4; // [1.6:1.6 mm, 2.4:2.4 mm, 3.2:3.2 mm]

// How far the student-side brim sticks out past the mouth, to hide the LEDs.
visor_length = 18; // [0:No visor, 10:10 mm, 18:18 mm, 25:25 mm, 35:35 mm]

// Shallow grooves inside the hood that catch stray light.
trap_count = 4; // [0:None, 2:2, 4:4, 6:6]

// Groove depth.
trap_depth = 0.6; // [0.4:0.4 mm, 0.6:0.6 mm, 0.8:0.8 mm]

// Groove width.
trap_width = 1.2; // [0.8:0.8 mm, 1.2:1.2 mm, 1.6:1.6 mm]

/* [Wire exit and mark] */

// Wire exit width at the DIN end.
wire_slot_w = 6; // [4:4 mm, 6:6 mm, 8:8 mm]

// Wire exit height.
wire_slot_h = 4; // [3:3 mm, 4:4 mm, 5:5 mm]

// Arrow pressed into the bottom of the rail showing data direction.
arrow_mark = true; // [true:Yes, false:No]

/* [Hidden] */

$fn = 48;
rail_channel_depth = strip_thickness + rail_channel_clearance;

module rail() {
    inner_w = leds_per_group * led_pitch + 4;
    inner_d = strip_width + rail_channel_extra;
    outer_w = inner_w + 2 * rail_wall;
    outer_d = inner_d + 2 * rail_wall;
    outer_h = rail_channel_depth + rail_wall + rail_lip;
    floor_top = -outer_h / 2 + rail_wall;

    difference() {
        cube([outer_w, outer_d, outer_h], center = true);

        // Strip channel: from the floor up to the underside of the lips.
        translate([-inner_w / 2, -inner_d / 2, floor_top])
            cube([inner_w, inner_d, rail_channel_depth]);

        // Gap between the lips, through the top. The lips stay at each edge
        // and keep the strip from lifting.
        translate([0, 0, outer_h / 2 - rail_lip / 2 + 0.05])
            cube([inner_w - 4, inner_d - 2 * rail_lip, rail_lip + 0.2], center = true);

        // Wire exit at the DIN end (negative X)
        translate([-outer_w / 2 + rail_wall / 2, 0, floor_top + wire_slot_h / 2])
            cube([rail_wall + 0.4, wire_slot_w, wire_slot_h], center = true);

        // Zip-tie slots along both long walls
        for (s = [-1, 1])
            for (x = [-inner_w / 4, inner_w / 4])
                translate([x, s * (outer_d / 2 - 0.4), 0])
                    cube([zip_slot_w, 2, zip_slot_h], center = true);

        // Arrow pressed 0.6 mm into the bottom face: data flows +X (away from DIN).
        if (arrow_mark)
            translate([-outer_w / 2 + 6, 0, -outer_h / 2 - 0.01])
                linear_extrude(0.6)
                    polygon([[-3, -2.5], [3, 0], [-3, 2.5]]);
    }
}

module hood_outer() {
    hull() {
        cube([led_opening_w + 2 * wall, led_opening_h + 2 * wall, 0.2], center = true);
        translate([0, 0, hood_depth])
            cube([mouth_w + 2 * wall, mouth_h + 2 * wall, 0.2], center = true);
    }
}

module hood_inner() {
    hull() {
        translate([0, 0, -0.2])
            cube([led_opening_w, led_opening_h, 0.2], center = true);
        translate([0, 0, hood_depth + 0.2])
            cube([mouth_w, mouth_h, 0.2], center = true);
    }
}

module visor() {
    // Student-side brim (negative Y). It starts 2 mm below the mouth, where it
    // fuses with the wall, and rises straight up past the mouth.
    if (visor_length > 0)
        translate([-(mouth_w + 2 * wall) / 2, -(mouth_h / 2 + wall), hood_depth - 2])
            cube([mouth_w + 2 * wall, wall, visor_length + 2]);
}

module light_traps() {
    if (trap_count > 0)
        for (i = [1 : trap_count]) {
            z = i * hood_depth / (trap_count + 1);
            t = z / hood_depth;
            w = led_opening_w + t * (mouth_w - led_opening_w);
            h = led_opening_h + t * (mouth_h - led_opening_h);
            translate([0, 0, z]) {
                // Grooves on the four inner walls
                for (sx = [-1, 1])
                    translate([sx * (w / 2 - trap_depth / 2), 0, 0])
                        cube([trap_depth, h - 2, trap_width], center = true);
                for (sy = [-1, 1])
                    translate([0, sy * (h / 2 - trap_depth / 2), 0])
                        cube([w - 2, trap_depth, trap_width], center = true);
            }
        }
}

module hood() {
    difference() {
        union() {
            hood_outer();
            visor();
        }
        hood_inner();
        light_traps();
        // Opening into the rail at the LED end
        translate([0, 0, -0.5])
            cube([led_opening_w - 2, led_opening_h - 2, 4], center = true);
    }
}

module assembly() {
    // Overlap the rail into the hood so they fuse into one printable body.
    rail_h = rail_channel_depth + rail_wall + rail_lip;
    translate([0, 0, -rail_h / 2 + 0.6])
        rail();
    hood();
}

assembly();
