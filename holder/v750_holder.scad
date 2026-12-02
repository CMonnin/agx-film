// Epson V750 flatbed film holder, adjustable film height.
//
// Two parts: a base (sits on the glass, film rests on its top surface)
// and a lid (pegs register it, it clamps the film edges flat).
// Strip windows are continuous, so the 120 holder takes 645 / 6x6 / 6x7 / 6x9
// alike. Crop to the frame in filmscan.
//
// Film height above the glass = base thickness = `film_height`.
// To find focus: print a base at a few heights (e.g. 1.5, 2.5, 3.5, 4.5) and
// scan the same frame on each one. The height is embossed on the base.
//
// Export from the command line:
//   openscad -D 'format="120"' -D film_height=3 -D part="base" -o base_120_h3.stl v750_holder.scad
//   openscad -D 'format="120"' -D part="lid" -o lid_120.stl v750_holder.scad
// The lid doesn't depend on film_height, so one lid fits every base of that format.
//
// Sits inside the TPU8x10 area (203 x 254 mm). Push it against the
// top (reference-arrow) edge of the bed.

/* [Main] */
format      = "120";   // ["120", "35"]
film_height = 3.0;     // mm from glass to underside of film (min 1.2)
part        = "both";  // ["base", "lid", "both"]

/* [Layout] */
strips_120   = 2;
strips_35    = 4;
window_len   = 225;    // open length of each strip window (mm)
end_margin   = 10;     // solid material past each window end
side_margin  = 8;      // solid material outside the outer strips
gap_120      = 10;     // solid material between 120 strips
gap_35       = 8;      // between 35mm strips

/* [Film] */
film_w_120   = 61.5;   // 120 film is ~61 mm; small clearance
image_w_120  = 57;     // window width; image is 56 mm
film_w_35    = 35.4;
image_w_35   = 25;     // image is 24 mm

/* [Guides / lid] */
rail_w       = 2;      // guide rails either side of each strip
rail_h       = 0.6;
lid_t        = 2.4;
groove_clr   = 0.3;    // lid groove clearance over rails
peg_d        = 4;
peg_h        = 3;
peg_clr      = 0.25;
magnets      = false;  // 6x2 mm disc magnet pockets in base + lid corners
mag_d        = 6.2;
mag_h        = 2.1;

/* [Hidden] */
$fn = 48;
is120   = format == "120";
n       = is120 ? strips_120 : strips_35;
film_w  = is120 ? film_w_120 : film_w_35;
img_w   = is120 ? image_w_120 : image_w_35;
gap     = is120 ? gap_120 : gap_35;
base_t  = max(film_height, 1.2);

pitch   = film_w + 2 * rail_w + gap;
outer_w = 2 * side_margin + n * (film_w + 2 * rail_w) + (n - 1) * gap;
outer_l = window_len + 2 * end_margin;

assert(outer_w <= 200, str("too wide for the bed: ", outer_w, " mm"));
assert(outer_l <= 254, str("too long for the bed: ", outer_l, " mm"));
echo(str("holder footprint: ", outer_w, " x ", outer_l, " mm, film at ", base_t, " mm"));

// x of the centre of strip i
function strip_x(i) = side_margin + rail_w + film_w / 2 + i * pitch;

peg_pos = [
    [side_margin / 2,            end_margin / 2],
    [outer_w - side_margin / 2,  end_margin / 2],
    [side_margin / 2,            outer_l - end_margin / 2],
    [outer_w - side_margin / 2,  outer_l - end_margin / 2],
];
mag_pos = [for (x = [side_margin / 2, outer_w - side_margin / 2], f = [0.35, 0.65]) [x, outer_l * f]];
rail_y0 = end_margin - 3;
rail_l  = window_len + 6;
assert(!magnets || base_t >= mag_h + 0.6, "magnets need film_height >= 2.7");

// Window that widens by `bevel` on one face, so the window walls don't
// shadow the frame edges at oblique angles.
module bevel_window(w, l, t, bevel, wide_at_bottom) {
    b0 = wide_at_bottom ? bevel : 0;
    b1 = wide_at_bottom ? 0 : bevel;
    hull() {
        translate([-w / 2 - b0, -b0, -0.01]) cube([w + 2 * b0, l + 2 * b0, 0.01]);
        translate([-w / 2 - b1, -b1, t])     cube([w + 2 * b1, l + 2 * b1, 0.02]);
    }
}

module base() {
    difference() {
        union() {
            cube([outer_w, outer_l, base_t]);
            // guide rails
            for (i = [0 : n - 1], s = [-1, 1])
                translate([strip_x(i) + s * (film_w / 2 + rail_w / 2) - rail_w / 2,
                           rail_y0, base_t])
                    cube([rail_w, rail_l, rail_h]);
            // registration pegs
            for (p = peg_pos)
                translate([p[0], p[1], base_t]) cylinder(d = peg_d, h = peg_h);
        }
        for (i = [0 : n - 1])
            translate([strip_x(i), end_margin, 0])
                bevel_window(img_w, window_len, base_t, min(base_t, 3), true);
        if (magnets)
            for (p = mag_pos)
                translate([p[0], p[1], base_t - mag_h + 0.01]) cylinder(d = mag_d, h = mag_h);
        // height label, engraved on top at the bottom end
        translate([outer_w / 2, end_margin / 2, base_t - 0.4])
            linear_extrude(0.5)
                text(str(format, "  h", base_t), size = 4, halign = "center", valign = "center");
        // top-edge marker so it always goes in the same way round
        translate([outer_w / 2, outer_l - end_margin / 2, base_t - 0.4])
            linear_extrude(0.5) circle(d = 3, $fn = 3);
    }
}

module lid() {
    difference() {
        cube([outer_w, outer_l, lid_t]);
        for (i = [0 : n - 1]) {
            // windows, slightly wider than the base so the lid never vignettes
            translate([strip_x(i), end_margin, 0])
                bevel_window(img_w + 1, window_len, lid_t, 1.5, false);
            // grooves for the base rails (underside, z = 0)
            for (s = [-1, 1])
                translate([strip_x(i) + s * (film_w / 2 + rail_w / 2) - (rail_w + 2 * groove_clr) / 2,
                           rail_y0 - groove_clr, -0.01])
                    cube([rail_w + 2 * groove_clr, rail_l + 2 * groove_clr,
                          rail_h + groove_clr]);
        }
        for (p = peg_pos)
            translate([p[0], p[1], -0.01]) cylinder(d = peg_d + 2 * peg_clr, h = lid_t + 0.02);
        if (magnets)
            for (p = mag_pos)
                translate([p[0], p[1], -0.01]) cylinder(d = mag_d, h = mag_h);
        // finger notch on one long side
        translate([-0.01, outer_l / 2, lid_t]) rotate([0, 90, 0]) cylinder(r = 1.6, h = 8);
    }
}

if (part == "base") base();
else if (part == "lid") lid();
else {
    base();
    translate([outer_w + 10, 0, 0]) lid();
}
