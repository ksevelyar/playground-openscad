$fn = 256;
height = 35;

difference() {
  cylinder(d=102.3, h=height);

  translate([0, 0, -1]) cylinder(d=99.7, h=62);
}
