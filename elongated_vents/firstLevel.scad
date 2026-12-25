$fn = 64;

in = 25.4;

// Overall outside dimensions
length = 10.5 * in;
width = 4.5 * in;
height = 2.5 * in;

// Uniform wall thickness
wall = 0.125 * in;

inlet_cutout_x = 5.5 * in;
inlet_cutout_z = 0.5 * in;
inlet_cutout_width = 1.08 * in;
inlet_cutout_height = 0.77 * in;
mount_hole_spacing = 1.57 * in;
mount_hole_diameter = 3.5;
side_inset_start = 8.5 * in;
side_inset_length = 1 * in;
side_inset_depth = 0.75 * in;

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

union() {
    difference() {
        cube([length, width, height], center = false);

        // Keep the bottom and inset the selected section of the opposite wall.
        difference() {
            translate([wall, wall, wall])
                cube([
                    length - 2 * wall,
                    width - 2 * wall,
                    height
                ], center = false);

            translate([
                side_inset_start,
                width - side_inset_depth - wall,
                wall - 1
            ])
                cube([
                    side_inset_length,
                    side_inset_depth,
                    height + 2
                ], center = false);
        }

        translate([side_inset_start, width - side_inset_depth, wall])
            cube([side_inset_length, side_inset_depth + 1, height], center = false);

        // Cut an opening in the x-axis side wall, above the bottom.
        translate([in, -1, wall])
            cube([4.25 * in, wall + 2, 1.5 * in], center = false);

        // Cut a 2-inch square opening from 7 to 9 inches along the x-axis.
        translate([7 * in, -1, wall])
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

    // Connect the inset wall to the original wall at both ends.
    for (x_start = [
        side_inset_start - wall,
        side_inset_start + side_inset_length
    ]) {
        translate([x_start, width - side_inset_depth - wall, wall])
            cube([
                wall,
                side_inset_depth + wall,
                height - wall
            ], center = false);
    }
}