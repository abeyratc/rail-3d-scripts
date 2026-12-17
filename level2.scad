$fn = 64;

in = 25.4;

// Overall outside dimensions
length = 8 * in;
width = 4 * in;
height = 2.5 * in;

// Uniform wall thickness
wall = 0.125 * in;

boss_diameter = 6;
boss_hole_diameter = 3.2;

back_wall_inset_start = 1 * in;
back_wall_inset_end = 3.5 * in;
back_wall_inset_depth = 0.5 * in;
back_wall_inset_length = back_wall_inset_end - back_wall_inset_start;
wire_opening_size = 0.25 * in;
wire_opening_offset = 0.75 * in;
top_notch_length = 3 * in;
top_notch_height = 0.75 * in;
top_notch_start =
    back_wall_inset_end + (length - back_wall_inset_end - top_notch_length) / 2;
opposite_top_notch_length = 6 * in;
opposite_top_notch_start = (length - opposite_top_notch_length) / 2;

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

module rounded_vent_slot(slot_length, slot_height, through_depth) {
    hull() {
        rotate([0, 90, 0])
            cylinder(d = slot_height, h = through_depth, center = true);
        translate([0, slot_length - slot_height, 0])
            rotate([0, 90, 0])
                cylinder(d = slot_height, h = through_depth, center = true);
    }
}

difference() {
    union() {
        difference() {
            cube([length, width, height], center = false);

            // Keep the bottom while hollowing the enclosure with uniform walls.
            translate([wall, wall, wall])
                cube([
                    length - 2 * wall,
                    width - 2 * wall,
                    height
                ], center = false);

            // Cut a 1-by-3.5-inch opening through the bottom, centered across the width.
            translate([4.0 * in, (width - 3.5 * in) / 2, -1])
                cube([in, 3.5 * in, wall + 2], center = false);

            // Clear space for the inset section of the wall at y = width.
            translate([back_wall_inset_start, width - back_wall_inset_depth, wall])
                cube([
                    back_wall_inset_length,
                    back_wall_inset_depth + 1,
                    height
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

            // Cut a centered 6-inch notch in the opposite long wall.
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
            wall
        ])
            cube([
                back_wall_inset_length,
                wall,
                height - wall
            ], center = false);

        // Connect the recessed panel back to the original wall at both ends.
        for (return_x = [
            back_wall_inset_start - wall,
            back_wall_inset_end
        ]) {
            translate([
                return_x,
                width - back_wall_inset_depth - wall,
                wall
            ])
                cube([
                    wall,
                    back_wall_inset_depth + wall,
                    height - wall
                ], center = false);
        }

        // Add full-height corner bosses for M3 rods.
        for (boss_x = [wall, length - wall]) {
            for (boss_y = [wall, width - wall]) {
                translate([boss_x, boss_y, 0])
                    cylinder(d = boss_diameter, h = height);
            }
        }
    }

    // Bore continuous clearance holes for rods through the base and bosses.
    for (boss_x = [wall, length - wall]) {
        for (boss_y = [wall, width - wall]) {
            translate([boss_x, boss_y, -1])
                cylinder(d = boss_hole_diameter, h = height + 2);
        }
    }

    // Cut a square wire opening through the inset's far short return wall.
    translate([
        back_wall_inset_end - 1,
        width - (back_wall_inset_depth + wall + wire_opening_size) / 2,
        height - wire_opening_offset - wire_opening_size / 2
    ])
        cube([wall + 2, wire_opening_size, wire_opening_size], center = false);
}