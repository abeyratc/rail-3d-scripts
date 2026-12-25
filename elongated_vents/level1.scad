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

inlet_cutout_x = 1.0 * in;
inlet_cutout_z = 0.5 * in;
inlet_cutout_width = 1.08 * in;
inlet_cutout_height = 0.77 * in;
mount_hole_spacing = 1.57 * in;
mount_hole_diameter = 3.5;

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

            // Cut a 4.25-by-1.5-inch opening 3.75 inches from the y-axis,
            // on the same long wall as the IEC inlet.
            translate([3.75 * in, width - wall - 1, bottom_thickness])
                cube([3.5 * in, wall + 2, 1.5 * in], center = false);

            // Cut a 2-inch square opening 1 inch from the y-axis.
            translate([in, -1, bottom_thickness])
                cube([2 * in, wall + 2, 2 * in], center = false);

            // Cut the IEC inlet opening in the opposite long wall.
            translate([inlet_cutout_x, width - wall - 1, inlet_cutout_z])
                cube([inlet_cutout_width, wall + 2, inlet_cutout_height], center = false);

            // Add two screw holes centered on the inlet cutout.
            for (x_offset = [-mount_hole_spacing / 2, mount_hole_spacing / 2]) {
                translate([
                    inlet_cutout_x + inlet_cutout_width / 2 + x_offset,
                    width - wall / 2,
                    inlet_cutout_z + inlet_cutout_height / 2
                ])
                    rotate([90, 0, 0])
                        cylinder(d = mount_hole_diameter, h = wall + 2, center = true);
            }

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
}