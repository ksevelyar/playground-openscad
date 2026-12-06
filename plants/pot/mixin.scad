$fn = 64;

OVERCUT = 0.1;
POT_EDGE = 82;
POT_HEIGHT = 164;
WALL_WIDTH = 2.5;
CORNER_RADIUS = 3;

LEG_ANGLE = 55;
LEG_SLOPE = 1 / tan(LEG_ANGLE);
LEG_WIDTH = 6;
LEG_LENGTH = 35 - WALL_WIDTH - OVERCUT;

FIT_GAP = 0.3;
ASSEMBLY_MARGIN = 0.5;
SOCKET_LENGTH = 27.9;
SOCKET_WIDTH = 3.5;
PIN_LENGTH = SOCKET_LENGTH - FIT_GAP * 2;
PIN_WIDTH = SOCKET_WIDTH - FIT_GAP * 2;
PIN_CHAMFER = 0.4;
PIN_HEIGHT = POT_EDGE / 2 + 15 - WALL_WIDTH * 2;

FIRST_LEG_Y = WALL_WIDTH + ASSEMBLY_MARGIN;
SECOND_LEG_Y = POT_EDGE - LEG_WIDTH - WALL_WIDTH - ASSEMBLY_MARGIN;

SLOT_WIDTH = 3;
SLOT_STEP = 6;

module rounded_box(size = [10, 10, 5], corner_radius = CORNER_RADIUS) {
  translate([size[0] / 2, size[1] / 2, 0]) {
    linear_extrude(height=size[2]) {
      minkowski() {
        square([size[0] - 2 * corner_radius, size[1] - 2 * corner_radius], center=true);
        circle(r=corner_radius);
      }
    }
  }
}

function leg_profile(slope) =
  let (
    underside_z0 = WALL_WIDTH,
    underside_z1 = WALL_WIDTH + slope * LEG_LENGTH,
    top_z = POT_EDGE / 2
  ) [
      [0, underside_z0],
      [LEG_LENGTH, underside_z1],
      [LEG_LENGTH, top_z],
      [0, top_z],
  ];

function pin_profile(slope, pin_length, chamfer = 0) =
  let (
    x0 = (LEG_LENGTH - pin_length) / 2,
    x1 = (LEG_LENGTH + pin_length) / 2,
    floor_z0 = WALL_WIDTH * 2 + slope * x0,
    floor_z1 = WALL_WIDTH * 2 + slope * x1,
    top_z = WALL_WIDTH * 2 + PIN_HEIGHT,
    floor_chamfer_x = chamfer / sqrt(1 + slope * slope)
  ) chamfer == 0 ? [
      [x0, floor_z0],
      [x1, floor_z1],
      [x1, top_z],
      [x0, top_z],
    ]
  : [
    [x0 + floor_chamfer_x, floor_z0 + slope * floor_chamfer_x],
    [x1 - floor_chamfer_x, floor_z1 - slope * floor_chamfer_x],
    [x1, floor_z1 + chamfer],
    [x1, top_z - chamfer],
    [x1 - chamfer, top_z],
    [x0 + chamfer, top_z],
    [x0, top_z - chamfer],
    [x0, floor_z0 + chamfer],
  ];

module extruded_profile(profile, width) {
  translate([0, width, 0]) rotate([90, 0, 0])
      linear_extrude(height=width) polygon(points=profile);
}

module pin_vertical_edge_chamfers(pin_length, pin_width, chamfer) {
  x0 = (LEG_LENGTH - pin_length) / 2;
  x1 = (LEG_LENGTH + pin_length) / 2;
  top_z = WALL_WIDTH * 2 + PIN_HEIGHT;

  translate([0, 0, -OVERCUT])
    linear_extrude(height=top_z + OVERCUT * 2) {
      for (end = [0:1], side = [0:1]) {
        edge_x = end == 0 ? x0 : x1;
        inner_x = end == 0 ? edge_x + chamfer : edge_x - chamfer;
        outside_x = end == 0 ? edge_x - OVERCUT : edge_x + OVERCUT;
        edge_y = side == 0 ? 0 : pin_width;
        inner_y = side == 0 ? edge_y + chamfer : edge_y - chamfer;
        outside_y = side == 0 ? edge_y - OVERCUT : edge_y + OVERCUT;

        polygon(
          points=[
            [outside_x, outside_y],
            [inner_x, edge_y],
            [edge_x, inner_y],
          ]
        );
      }
    }
}

module pin_top_edge_chamfers(pin_length, pin_width, chamfer) {
  x0 = (LEG_LENGTH - pin_length) / 2;
  top_z = WALL_WIDTH * 2 + PIN_HEIGHT;

  for (side = [0:1]) {
    outer_y = side == 0 ? 0 : pin_width;
    inner_y = side == 0 ? chamfer : pin_width - chamfer;
    outside_y = side == 0 ? -OVERCUT : pin_width + OVERCUT;

    translate([x0 - OVERCUT, 0, top_z])
      rotate([90, 0, 90])
        linear_extrude(height=pin_length + OVERCUT * 2)
          polygon(
            points=[
              [outside_y, OVERCUT],
              [inner_y, 0],
              [outer_y, -chamfer],
            ]
          );
  }
}

module leg_with_pin(slope) {
  extruded_profile(leg_profile(slope), LEG_WIDTH);
  translate([0, (LEG_WIDTH - PIN_WIDTH) / 2, 0])
    difference() {
      extruded_profile(pin_profile(slope, PIN_LENGTH, PIN_CHAMFER), PIN_WIDTH);
      pin_vertical_edge_chamfers(PIN_LENGTH, PIN_WIDTH, PIN_CHAMFER);
      pin_top_edge_chamfers(PIN_LENGTH, PIN_WIDTH, PIN_CHAMFER);
    }
}

module leg_with_socket(slope) {
  difference() {
    extruded_profile(leg_profile(slope), LEG_WIDTH);
    translate([0, (LEG_WIDTH - SOCKET_WIDTH) / 2, 0])
      extruded_profile(pin_profile(slope, SOCKET_LENGTH), SOCKET_WIDTH);
  }
}

module bottom_slots() {
  between_legs_span = POT_EDGE - 2 * (CORNER_RADIUS + LEG_WIDTH);
  slot_count_half = floor((between_legs_span / 2 - SLOT_WIDTH / 2) / SLOT_STEP);
  for (slot_index = [-slot_count_half:slot_count_half])
    translate([WALL_WIDTH, POT_EDGE / 2 + slot_index * SLOT_STEP - SLOT_WIDTH / 2, -OVERCUT])
      cube([POT_EDGE, SLOT_WIDTH, WALL_WIDTH * 2 + OVERCUT * 2]);
}

module pot_shell() {
  rotate([0, -90, 0]) difference() {
      rounded_box([POT_EDGE, POT_EDGE, POT_HEIGHT]);
      translate([WALL_WIDTH, WALL_WIDTH, WALL_WIDTH * 2])
        rounded_box(
          [
            POT_EDGE - WALL_WIDTH * 2,
            POT_EDGE - WALL_WIDTH * 2,
            POT_HEIGHT + WALL_WIDTH * 2,
          ]
        );
      translate([POT_EDGE / 2, -WALL_WIDTH, -WALL_WIDTH])
        cube([POT_EDGE, POT_EDGE + WALL_WIDTH * 2, POT_HEIGHT * 2]);

      bottom_slots();
    }

  translate([-POT_HEIGHT, WALL_WIDTH, WALL_WIDTH]) cube([WALL_WIDTH, POT_EDGE - WALL_WIDTH * 2, LEG_WIDTH]);
}
