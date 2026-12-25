$fn = 64;

in = 25.4;

// Overall outside dimensions
length = 8 * in;
width = 4 * in;
height = 2.5 * in;

// Side-wall thickness
wall = 0.125 * in;
bottom_thickness = 0.25 * in;
outer_corner_radius = 3;

boss_diameter = 6;
boss_hole_diameter = 3.2;

arduino_boss_diameter = 5;
arduino_boss_height = 0.25 * in;
arduino_boss_pilot_diameter = 2.5;
buck_converter_hole_diameter = 2.5;
buck_converter_holes = [
    [1.2 * in, 0.875 * in],
    [3.325 * in, 0.875 * in],
    [1.2* in, 2.125 * in],
    [3.325 * in, 2.125 * in]
];
mega_board_x_offset = 0.125 * in;
mega_board_y_offset = 0.25 * in;
uno_board_x_offset = 0.125 * in;
uno_board_y_offset = 0.375 * in;
uno_board_x_size = 68.6;
uno_board_y_size = 53.4;

back_wall_inset_start = 1 * in;
back_wall_inset_end = 3.5 * in;
back_wall_inset_depth = 0.5 * in;
back_wall_inset_length = back_wall_inset_end - back_wall_inset_start;
wire_opening_size = 0.25 * in;
wire_opening_height = 1.75 * in;
wire_opening_offset = 0.75 * in;
top_notch_length = 3 * in;
top_notch_height = 0.75 * in;
top_notch_start =
    back_wall_inset_end + (length - back_wall_inset_end - top_notch_length) / 2;
opposite_top_notch_length = 3 * in;
opposite_top_notch_start = 1 * in;

vent_rows = 4;
vent_slots_per_row = 4;
vent_slot_length = 0.75 * in;
vent_slot_height = 0.125 * in;
vent_edge_margin = 0.25 * in;
vent_first_row_z = 0.5 * in;
vent_row_spacing = 0.5 * in;
vent_slot_gap =
    (width - 2 * vent_edge_margin - vent_slots_per_row * vent_slot_length)
    / (vent_slots_per_row - 1);

module rounded_outer_box() {
    hull() {
        for (x = [outer_corner_radius, length - outer_corner_radius]) {
            for (y = [outer_corner_radius, width - outer_corner_radius]) {
                translate([x, y, 0])
                    cylinder(r = outer_corner_radius, h = height);
            }
        }
    }
}

module rounded_vent_slot(slot_length, slot_height, through_depth) {
    hull() {
        rotate([0, 90, 0])
            cylinder(d = slot_height, h = through_depth, center = true);
        translate([0, slot_length - slot_height, 0])
            rotate([0, 90, 0])
                cylinder(d = slot_height, h = through_depth, center = true);
    }
}

module arduino_mount_boss() {
    difference() {
        cylinder(d = arduino_boss_diameter, h = arduino_boss_height + 0.01);
        translate([0, 0, -0.01])
            cylinder(
                d = arduino_boss_pilot_diameter,
                h = arduino_boss_height + 0.03
            );
    }
}

difference() {
    union() {
        difference() {
            rounded_outer_box();

            // Keep the thicker bottom while hollowing the enclosure.
            translate([wall, wall, bottom_thickness])
                cube([
                    length - 2 * wall,
                    width - 2 * wall,
                    height - bottom_thickness
                ], center = false);

            // Cut a 0.5-by-3.5-inch opening between the unrotated boards.
            translate([4.4 * in, (width - 3.5 * in) / 2, -1])
                cube([0.5 * in, 3.5 * in, bottom_thickness + 2], center = false);

            // Clear space for the inset section of the wall at y = width.
            translate([
                back_wall_inset_start,
                width - back_wall_inset_depth,
                bottom_thickness
            ])
                cube([
                    back_wall_inset_length,
                    back_wall_inset_depth + 1,
                    height - bottom_thickness
                ], center = false);

            // Center the notch between the inset and end, clear of the corner boss.
            translate([
                top_notch_start,
                width - wall - 1,
                height - top_notch_height
            ])
                cube([
                    top_notch_length,
                    wall + 2,
                    top_notch_height + 1
                ], center = false);

            // Cut a 3-inch notch starting 1 inch from the y-axis.
            translate([
                opposite_top_notch_start,
                -1,
                height - top_notch_height
            ])
                cube([
                    opposite_top_notch_length,
                    wall + 2,
                    top_notch_height + 1
                ], center = false);

            // Cut four rows of rounded ventilation slots in both short sides.
            for (row = [0 : vent_rows - 1]) {
                vent_z = vent_first_row_z + row * vent_row_spacing;
                for (column = [0 : vent_slots_per_row - 1]) {
                    vent_y = vent_edge_margin
                        + column * (vent_slot_length + vent_slot_gap);
                    for (side_x = [wall / 2, length - wall / 2]) {
                        translate([side_x, vent_y + vent_slot_height / 2, vent_z])
                            rounded_vent_slot(
                                vent_slot_length,
                                vent_slot_height,
                                wall + 2
                            );
                    }
                }
            }
        }

        // Add the recessed back-wall panel.
        translate([
            back_wall_inset_start,
            width - back_wall_inset_depth - wall,
            bottom_thickness
        ])
            cube([
                back_wall_inset_length,
                wall,
                height - bottom_thickness
            ], center = false);

        // Connect the recessed panel back to the original wall at both ends.
        for (return_x = [
            back_wall_inset_start - wall,
            back_wall_inset_end
        ]) {
            translate([
                return_x,
                width - back_wall_inset_depth - wall,
                bottom_thickness
            ])
                cube([
                    wall,
                    back_wall_inset_depth + wall,
                    height - bottom_thickness
                ], center = false);
        }

        // Add full-height corner bosses for M3 rods.
        for (boss_x = [wall, length - wall]) {
            for (boss_y = [wall, width - wall]) {
                translate([boss_x, boss_y, 0])
                    cylinder(d = boss_diameter, h = height);
            }
        }

        // Mega uses its four outer mounting holes, without rotation.
        for (hole = [
            [13.97, 2.54],
            [15.24, 50.80],
            [90.17, 50.80],
            [96.52, 2.54]
        ]) {
            translate([
                mega_board_x_offset + hole[0],
                mega_board_y_offset + hole[1],
                bottom_thickness - 0.01
            ])
                arduino_mount_boss();
        }

        // Uno uses all four mounting holes, without rotation.
        for (hole = [
            [14.0, 2.5],
            [15.2, 50.8],
            [66.0, 7.6],
            [66.0, 35.6]
        ]) {
            translate([
                length - uno_board_x_offset - uno_board_x_size + hole[0],
                width - uno_board_y_offset - uno_board_y_size + hole[1],
                bottom_thickness - 0.01
            ])
                arduino_mount_boss();
        }
    }

    // Bore continuous clearance holes for rods through the base and bosses.
    for (boss_x = [wall, length - wall]) {
        for (boss_y = [wall, width - wall]) {
            translate([boss_x, boss_y, -1])
                cylinder(d = boss_hole_diameter, h = height + 2);
        }
    }

    // Drill the buck-converter pattern through the y = width wall.
    for (hole = buck_converter_holes) {
        hole_y = hole[0] >= back_wall_inset_start
            && hole[0] <= back_wall_inset_end
            ? width - back_wall_inset_depth - wall / 2
            : width - wall / 2;
        translate([hole[0], hole_y, hole[1]])
            rotate([90, 0, 0])
                cylinder(
                    d = buck_converter_hole_diameter,
                    h = wall + 2,
                    center = true
                );
    }

    // Drill the matching pattern through y = 0, measured from x = length.
    for (hole = buck_converter_holes) {
        translate([length - hole[0], wall / 2, hole[1]])
            rotate([90, 0, 0])
                cylinder(
                    d = buck_converter_hole_diameter,
                    h = wall + 2,
                    center = true
                );
    }

    // Cut a wire opening through the inset's far short return wall.
    translate([
        back_wall_inset_end - 1,
        width - (back_wall_inset_depth + wall + wire_opening_size) / 2,
        height - wire_opening_offset - wire_opening_height / 2
    ])
        cube([wall + 2, wire_opening_size, wire_opening_height], center = false);
}