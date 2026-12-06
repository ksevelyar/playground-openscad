include <mixin.scad>;

module outer_shell() {
  outer_extent = POT_EDGE;

  difference() {
    rounded_box([outer_extent, outer_extent, LEG_LENGTH + WALL_WIDTH + ASSEMBLY_MARGIN]);
    translate([WALL_WIDTH, WALL_WIDTH, WALL_WIDTH])
      rounded_box(
        [
          outer_extent - WALL_WIDTH * 2,
          outer_extent - WALL_WIDTH * 2,
          LEG_LENGTH + WALL_WIDTH * 2,
        ]
      );
  }
}

outer_shell();
