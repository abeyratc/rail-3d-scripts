$fn = 64;

in = 25.4;

// Overall outside dimensions
length = 9 * in;
width = 4 * in;
height = 2.5 * in;
extension_after_transformer = length - 8 * in;

// Side-wall thickness
wall = 0.125 * in;
bottom_thickness = 0.25 * in;
outer_corner_radius = 3;

boss_diameter = 9;
boss_hole_diameter = 3 / 16 * in;
boss_inset = max(wall, outer_corner_radius, boss_diameter / 2);
bottom_mount_boss_diameter = 5;
bottom_mount_boss_height = 0.125 * in;
bottom_mount_pilot_diameter = 2.5;
power_supply_x = [
    (3 + 7 / 16) * in + extension_after_transformer,
    (7 + 9 / 16) * in + extension_after_transformer
];
power_supply_y = [1 * in, (3 + 11 / 16) * in];

inlet_cutout_x = 2.0 * in;
inlet_cutout_z = 0.5 * in;
inlet_cutout_width = 1.08 * in;
inlet_cutout_height = 0.77 * in;
mount_hole_spacing = 1.57 * in;
mount_hole_diameter = 3.5;

vent_rows = 4;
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

module bottom_mount_boss() {
    difference() {
        cylinder(d = bottom_mount_boss_diameter, h = bottom_mount_boss_height + 0.01);
        translate([0, 0, -0.01])
            cylinder(d = bottom_mount_pilot_diameter, h = bottom_mount_boss_height + 0.03);
    }
}

module power_supply_mount() {
    difference() {
        hull() {
            for (x = power_supply_x) {
                for (y = power_supply_y) {
                    translate([x, y, 0])
                        cylinder(d = bottom_mount_boss_diameter, h = bottom_mount_boss_height + 0.01);
                }
            }
        }

        translate([
            power_supply_x[0] + bottom_mount_boss_diameter / 2,
            power_supply_y[0] + bottom_mount_boss_diameter / 2,
            -0.01
        ])
            cube([
                power_supply_x[1] - power_supply_x[0] - bottom_mount_boss_diameter,
                power_supply_y[1] - power_supply_y[0] - bottom_mount_boss_diameter,
                bottom_mount_boss_height + 0.03
            ]);

        for (i = [0 : 1]) {
            translate([power_supply_x[i], power_supply_y[i], -0.01])
                cylinder(d = bottom_mount_pilot_diameter, h = bottom_mount_boss_height + 0.03);
        }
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

            // Cut the opening on the same long wall as the IEC inlet.
            translate([
                3.9375 * in + extension_after_transformer,
                width - wall - 1,
                bottom_thickness + 0.125 * in
            ])
                cube([3.5 * in, wall + 2, 1.5 * in], center = false);

            // Cut an opening 1 inch from the y-axis.
            translate([in, -1, bottom_thickness + 0.5 * in])
                cube([2 * in, wall + 2, 1.5 * in], center = false);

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

            // Cut four rows of circular ventilation holes in both short sides.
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

        // Add full-height corner bosses for rods.
        for (boss_x = [boss_inset, length - boss_inset]) {
            for (boss_y = [boss_inset, width - boss_inset]) {
                translate([boss_x, boss_y, 0])
                    cylinder(d = boss_diameter, h = height);
            }
        }

        // Add a support frame around the AC-DC power supply mounts.
        translate([0, 0, bottom_thickness - 0.01])
            power_supply_mount();

        // Add mounting bosses for the AC-AC transformer.
        for (hole_x = [1 + 1 / 16, 2 + 15 / 16]) {
            for (hole_y = [5 / 16, 1 + 9 / 16]) {
                translate([hole_x * in, hole_y * in, bottom_thickness - 0.01])
                    bottom_mount_boss();
            }
        }
    }

    // Bore continuous holes for rods through the base and bosses.
    for (boss_x = [boss_inset, length - boss_inset]) {
        for (boss_y = [boss_inset, width - boss_inset]) {
            translate([boss_x, boss_y, -1])
                cylinder(d = boss_hole_diameter, h = height + 2);
        }
    }
}