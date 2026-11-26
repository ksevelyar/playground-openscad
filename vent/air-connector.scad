$fn = 128;
height = 20;
base_height = 1.5;

module diffuser_vanes() {
  vane_count = 16;
  vane_rise = 8;
  vane_slope = 30; // steepness of the vane along the wall, degrees from horizontal
  vane_inner_radius = 25;
  vane_thickness = 1.6;
  wall_inner_radius = 49.85;
  vane_root_embed = 0.6;
  vane_outer_radius = wall_inner_radius + vane_root_embed;
  vane_length = vane_outer_radius - vane_inner_radius;

  millimeters_per_degree = vane_outer_radius * 2 * 3.14159 / 360;
  vane_twist = vane_rise / (millimeters_per_degree * tan(vane_slope));

  for (v = [0:vane_count - 1]) {
    rotate([0, 0, v * 360 / vane_count])
      linear_extrude(height=vane_rise, twist=vane_twist, slices=24)
        translate([vane_inner_radius, -vane_thickness / 2, 0])
          square([vane_length, vane_thickness]);
  }
}

union() {
  difference() {
    cylinder(d=102.1, h=height);

    translate([0, 0, -1]) cylinder(d=99.7, h=62);
  }

  diffuser_vanes();
}
