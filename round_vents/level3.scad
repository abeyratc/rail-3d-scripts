$fn = 64;

in = 25.4;

// Overall outside dimensions
length = 9 * in;
width = 4 * in;
height = 1.5 * in;
extension_after_pi = length - 8 * in;

// Uniform wall thickness
wall = 0.125 * in;
bottom_thickness = 0.25 * in;
outer_corner_radius = 3;

y0_wall_inset_start = 2 * in;
y0_wall_inset_end = 3.7 * in;
y0_wall_inset_depth = 0.9 * in;

boss_diameter = 9;
boss_hole_diameter = 3 / 16 * in;
boss_inset = max(wall, outer_corner_radius, boss_diameter / 2);

pi_boss_diameter = 6;
pi_boss_height = 0.25 * in;
pi_boss_pilot_diameter = 2.1;
pi_boss_x_offset = 0.75 * in;
pi_board_y_offset = wall + 1.0 * in;
pi_board_y_size = 56;
pi_mounting_holes = [
    [3.5, 3.5],
    [61.5, 3.5],
    [3.5, 52.5],
    [61.5, 52.5]
];
pi_boss_x_positions = [
    2.784 * in,
    0.5 * in,
    2.784 * in,
    0.5 * in
];

vent_rows = 2;
vent_holes_per_row = 6;
vent_hole_inner_diameter = 0.125 * in;
vent_hole_outer_diameter = 0.25 * in;
vent_edge_margin = 0.5 * in;
vent_first_row_z = 0.5 * in;
vent_row_spacing = 0.5 * in;
vent_hole_gap =
    (width - 2 * vent_edge_margin - vent_holes_per_row * vent_hole_outer_diameter)
    / (vent_holes_per_row - 1);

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

module raspberry_pi_mount_boss() {
    difference() {
        cylinder(d = pi_boss_diameter, h = pi_boss_height + 0.01);
        translate([0, 0, -0.01])
            cylinder(d = pi_boss_pilot_diameter, h = pi_boss_height + 0.03);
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

            // Clear space for the inset section of the y = 0 wall.
            translate([y0_wall_inset_start, -1, bottom_thickness])
                cube([
                    y0_wall_inset_end - y0_wall_inset_start,
                    y0_wall_inset_depth + wall + 2,
                    height - bottom_thickness
                ], center = false);

            // Cut a 2-by-3.5-inch opening through the bottom, centered across the width.
            translate([5 * in + extension_after_pi, (width - 3.5 * in) / 2, -1])
                cube([2 * in, 3.5 * in, bottom_thickness + 2], center = false);

            // Cut tapered ventilation holes in both short sides.
            for (row = [0 : vent_rows - 1]) {
                vent_z = vent_first_row_z + row * vent_row_spacing;
                for (column = [0 : vent_holes_per_row - 1]) {
                    vent_y = vent_edge_margin + vent_hole_outer_diameter / 2
                        + column * (vent_hole_outer_diameter + vent_hole_gap);
                    for (side_x = [wall / 2, length - wall / 2]) {
                        translate([side_x, vent_y, vent_z])
                            rotate([
                                0,
                                side_x < length / 2 ? 90 : -90,
                                0
                            ])
                                cylinder(
                                    d1 = vent_hole_outer_diameter,
                                    d2 = vent_hole_inner_diameter,
                                    h = wall + 0.02,
                                    center = true
                                );
                    }
                }
            }
        }

        // Add the inset panel and end returns.
        translate([y0_wall_inset_start, y0_wall_inset_depth, bottom_thickness])
            cube([
                y0_wall_inset_end - y0_wall_inset_start,
                wall,
                height - bottom_thickness
            ], center = false);
        for (return_x = [
            y0_wall_inset_start - wall,
            y0_wall_inset_end
        ]) {
            translate([return_x, 0, bottom_thickness])
                cube([
                    wall,
                    y0_wall_inset_depth + wall,
                    height - bottom_thickness
                ], center = false);
        }

        // Add full-height corner bosses for rods.
        for (boss_x = [boss_inset, length - boss_inset]) {
            for (boss_y = [boss_inset, width - boss_inset]) {
                translate([boss_x, boss_y, 0])
                    cylinder(d = boss_diameter, h = height);
            }
        }

        // Use the requested x positions and the Pi's documented y hole coordinates.
        for (boss_index = [0 : 3]) {
            hole = pi_mounting_holes[boss_index];
            translate([
                pi_boss_x_offset + pi_boss_x_positions[boss_index],
                pi_board_y_offset + pi_board_y_size - hole[1],
                bottom_thickness - 0.01
            ])
                raspberry_pi_mount_boss();
        }
    }

    // Bore continuous holes for rods through the base and bosses.
    for (boss_x = [boss_inset, length - boss_inset]) {
        for (boss_y = [boss_inset, width - boss_inset]) {
            translate([boss_x, boss_y, -1])
                cylinder(d = boss_hole_diameter, h = height + 2);
        }
    }

    // Cut the opening through the inset y = 0 panel.
    translate([1.875 * in, y0_wall_inset_depth - 1, bottom_thickness])
        cube([2.15 * in, wall + 2, 0.75 * in], center = false);
}