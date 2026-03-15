function sum(values) = [for(v=values) v] * [for(v=values) 1];

// OpenSCAD settings

$fn = 40;
render_offset = 1;

// Switch dimensions

key_spacing = 5.05;
key_size = 14;
key_offset = key_size+key_spacing;
key_clip_margin = 0.8;
key_clip_thickness = 1.5;

// USB dimensions

usb_width = 10;
usb_height = 4;
usb_wall_thickness = 1;


// Plate dimensions

rows = 4;
cols = 6;
cols_stagger = [0, 0.5, 0.65, 0.5, 0.35, 0.21];
rows_stagger = [-0.45, 0, 0, 0];
plate_border = key_spacing/2;
plate_length = rows*key_offset+max(cols_stagger)*key_offset;
plate_width = cols*key_offset+max(rows_stagger)*key_offset;
plate_thickness = 3;
hole_z = plate_thickness+render_offset*2;

// Internal dimensions

chamber_height = 9;
case_bottom_thickness = 2;
plate_tolerance = 1;

// uC cutout
uc_width = 25;
uc_length = 50;
uc_z_recess = 0.5;

// Fastener dimensions

screw_dia = 2.5;
insert_dia = 3;
insert_depth = chamber_height;

screws = [
    [1,1.5],
    // [5,1],
    [9,1.5],
    [1,3],
    [4,3],
    [6,3],
    [9,3]
];


// External dimensions

body_radius = 2;
case_border = 3;
case_lip_height = 6;
case_height = case_bottom_thickness + plate_thickness + chamber_height + case_lip_height;
case_width = plate_width+case_border*2;
case_length = plate_length+case_border*2;

echo(case_height);
echo(case_width);
echo(case_length);

module switch_hole(x_pos, y_pos, rotation=0) {
    origin_offset = [-plate_width/2+key_offset/2, -plate_length/2+key_offset/2, 0];
    translate([x_pos*key_offset - key_size/2, y_pos*key_offset - key_size/2, 0] + origin_offset) {
        rotate([0, 0, rotation]) {
            translate([key_size/2, key_size/2, 0]) {
                cube([key_size, key_size, hole_z], center=true);
                translate([0,0,key_clip_thickness+render_offset])
                    cube([key_size/3+2*key_clip_margin, key_size+2*key_clip_margin, hole_z], center=true);
            }
        }
    }
}

module screw_hole(screw_dia) { 
    radius=(screw_dia/2)*1/cos(180/$fn); // fix polygon rounding error
    cylinder(h=hole_z*2,r=radius, center=true);
}

function screw_placement(x_pos, y_pos, z_pos)
    = [x_pos*key_offset, y_pos*key_offset, z_pos] + [-plate_width/2, -plate_length/2, 0];

module place_screw(x_pos, y_pos) {
    translate(screw_placement(x_pos, y_pos, 0)) screw_hole(screw_dia);
}

module screw_post(x_pos, y_pos, z_pos) {
    assert((insert_dia/2+1)*2 < key_spacing, "Screw post tops cannot be wider than key spacing");
    translate(screw_placement(x_pos, y_pos, z_pos))
    difference() {
        cylinder(chamber_height, r1=insert_dia+1, r2=insert_dia/2+1, center=true);
        screw_hole(insert_dia);
    }
}


module plate() {
    difference() {
        cube([plate_width,plate_length,plate_thickness], center=true);
        for (i=[0:rows-1]) {
            for (j=[0:cols-1]) {
                if (i==0) {
                    if (j>2 && j<5) {
                        switch_hole(j+rows_stagger[i], i+cols_stagger[j]);
                    }
                } else {
                    if (j<5) {
                        switch_hole(j+rows_stagger[i], i+cols_stagger[j]);
                    }
                }
            }
        }

        // slanted thumb
        switch_hole(5+rows_stagger[0], 0+cols_stagger[5], -30);

        // screws
        for (screw = screws ) {
            place_screw(screw[0],screw[1]);
        }
    }
}

module body() {
    difference() {
        translate([0,0,-body_radius/2]) minkowski() {
            // compensate the size increase of minkowski
            cube([case_width, case_length, case_height] - [2,2,1]*body_radius, center=true);
            sphere(body_radius);
        }
        // flat bottom
        translate([0,0,-case_height]) cube([case_width, case_length, case_height], center=true);
        // base
        translate([0,0,case_bottom_thickness]) cube([plate_width+key_clip_margin*2-key_spacing, plate_length+key_clip_margin*2-key_spacing, case_height], center=true);
        // uc cutout
        translate([0,case_length/2-uc_length/2-usb_wall_thickness,-case_height/2+case_bottom_thickness+(chamber_height+uc_z_recess)/2-uc_z_recess]) cube([uc_width, uc_length, chamber_height+uc_z_recess], center=true);
        // main hole
        translate([0,0,case_bottom_thickness+chamber_height]) cube([plate_width+plate_tolerance, plate_length+plate_tolerance, case_height], center=true);
    }
    // screw posts
    post_z = -case_height/2+chamber_height/2+case_bottom_thickness;
    for (screw = screws ) {
        screw_post(screw[0],screw[1],post_z);
    }
}

module usb_hole() {
    rotate([90,0,0])
    translate([-(usb_width-usb_height)/2,0,0])
    linear_extrude(20, [0,0,1], center=true)
    hull() {
        translate([usb_width-usb_height,0,0]) circle(usb_height/2);
        circle(usb_height/2);
    }
}

translate([0,0,-case_height/2+plate_thickness/2+chamber_height+case_bottom_thickness]) mirror([0,0,1]) plate();
difference() {
    //body();
    translate([0,case_length/2-5, -case_height/2+usb_height/2+case_bottom_thickness])
        usb_hole();
    // reset hole
    translate([case_width/2-case_border*2-8,case_length/2-case_border*2-10,-case_height/2]) cylinder(20, r=4, center=true);

}
*mirror([1,0,0]) plate();

