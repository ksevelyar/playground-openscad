$fn = 256;
height = 25;

difference() {
  union() {
    cylinder(d=135, h=1.5);
    cylinder(d=102.3, h=height);
  }

  translate([0, 0, -1]) cylinder(d=99.7, h=62);
}
