// ZX81 Hi-Res Graphics Board (v3) - two-part enclosure (base + lid)
//
// The PCB has no mounting holes, so the board is clamped around its edge:
// it rests on the base walls, and the lid's inner walls press down on the
// same 2 mm rim. The lid's outer skirt slides over the PCB edge and the
// top of the base, which is a friction fit. Both finger tabs (J1, J2)
// stick out through notches in the skirt, so they stay fully exposed.
//
// Board geometry is taken from the KiCad Edge.Cuts layer (origin = PCB
// top-left corner, x right, y down in KiCad; here y is flipped so the
// model is upright). Measure your real board before printing: the
// outline was scaled from a photograph and is good to about +/-1 mm.
//
// Render:  openscad -D 'part="base"' -o base.stl zx81_hires_enclosure.scad
//          openscad -D 'part="lid"'  -o lid.stl  zx81_hires_enclosure.scad
//          openscad -D 'part="assembly"' ...  (preview only)

part = "assembly";       // "base" | "lid" | "assembly"

// ---- PCB (mm) --------------------------------------------------------
body_w   = 134.3;        // main body, x 40 .. 174.3 in KiCad
body_h   = 100.14;       // main body, y 38.66 .. 138.8 in KiCad
tab_x    = 0;            // both finger tabs start at the left edge
tab_w    = 59.6;         // x 40 .. 99.6
tab_d    = 9.1;          // largest tab depth (bottom tab, 9.1 mm)
pcb_t    = 1.6;

// ---- Enclosure (mm) --------------------------------------------------
wall     = 2.0;          // base wall / lid inner clamp wall
rim      = 2.0;          // width of PCB edge that is clamped
skirt    = 1.6;          // lid outer skirt thickness
fit      = 0.25;         // clearance per side for sliding fits
floor_t  = 1.6;          // base floor
under    = 4.0;          // space under PCB for leads (THT legs ~2 mm)
over     = 14.0;         // space over PCB for socketed DIPs + disc caps
top_t    = 1.6;          // lid roof
overlap  = 3.0;          // how far the skirt overlaps the base below the PCB
tab_gap  = 0.5;          // extra clearance around the finger tabs

base_h   = floor_t + under;            // PCB sits on top of this
lid_in_h = over;                       // clamp walls reach down to the PCB
skirt_h  = over + pcb_t + overlap;     // skirt height below roof

$fn = 32;

module rrect(w, h, r) {
    translate([r, r]) offset(r = r) square([w - 2*r, h - 2*r]);
}

// ---- Base ------------------------------------------------------------
module base() {
    difference() {
        linear_extrude(base_h) square([body_w, body_h]);
        translate([wall, wall, floor_t])
            linear_extrude(base_h) square([body_w - 2*wall, body_h - 2*wall]);
    }
    // central support ribs under the PCB (kept clear of the DIP pin rows
    // by being low: they stop 2 mm below the board and only catch flex)
    for (x = [body_w * 0.33, body_w * 0.66])
        translate([x - 0.8, wall, 0]) cube([1.6, body_h - 2*wall, floor_t + under - 2]);
}

// ---- Lid -------------------------------------------------------------
// Built upside down relative to use: roof at z = 0 when printing.
module lid_shape() {
    ow = body_w + 2*(fit + skirt);
    oh = body_h + 2*(fit + skirt);
    difference() {
        // outer shell
        translate([-(fit + skirt), -(fit + skirt), 0])
            linear_extrude(top_t + skirt_h) rrect(ow, oh, 2);
        // cavity inside the skirt (fits over PCB + base)
        translate([-fit, -fit, top_t + over])
            linear_extrude(skirt_h) square([body_w + 2*fit, body_h + 2*fit]);
        // cavity inside the clamp walls (component space)
        translate([rim, rim, top_t])
            linear_extrude(over + 1) square([body_w - 2*rim, body_h - 2*rim]);
        // between clamp wall and skirt there is nothing to remove: the
        // clamp wall is the ring rim..0 under the roof, height = over.

        // finger-tab notches through the skirt at both ends (y = 0 and
        // y = body_h). Cut from the PCB top plane to the skirt's open edge.
        for (y = [-(fit + skirt) - 1, body_h - 1])
            translate([tab_x - tab_gap, y, top_t + over - tab_gap])
                cube([tab_w + 2*tab_gap, fit + skirt + 2, skirt_h]);

        // ventilation slots in the roof, over the IC area (right part)
        for (i = [0:7])
            translate([body_w*0.45 + i*8.5, body_h*0.18, -1])
                linear_extrude(top_t + 2) rrect(3, body_h*0.64, 1.4);

        // label, engraved 0.6 mm into the top surface
        translate([body_w*0.22, body_h*0.62, -0.01]) mirror([0, 1, 0])
            linear_extrude(0.6) text("ZX81", size = 12, halign = "center",
                                     font = "Liberation Sans:style=Bold");
        translate([body_w*0.22, body_h*0.40, -0.01]) mirror([0, 1, 0])
            linear_extrude(0.6) text("HI-RES", size = 9, halign = "center",
                                     font = "Liberation Sans:style=Bold");
        // tab end markers so the board goes in the right way round
        translate([tab_w/2, body_h - 7, -0.01]) mirror([0, 1, 0])
            linear_extrude(0.6) text("J1: TO RAM PACK", size = 4, halign = "center",
                                     font = "Liberation Sans:style=Bold");
        translate([tab_w/2, 4, -0.01]) mirror([0, 1, 0])
            linear_extrude(0.6) text("J2: ZX81", size = 4, halign = "center",
                                     font = "Liberation Sans:style=Bold");
    }
}

// The lid is modelled roof-down (print orientation). In the model y is
// flipped from KiCad: y = 0 is the J1 (RAM-pack, bottom) edge and
// y = body_h is the J2 (ZX81, top) edge. The text is mirrored so it
// reads correctly once the lid is turned over (about the x axis) onto the base.
module lid() { lid_shape(); }

module pcb_ghost() {
    color("green", 0.6) {
        linear_extrude(pcb_t) square([body_w, body_h]);
        translate([tab_x, -8.66 - 0.44, 0]) linear_extrude(pcb_t) square([tab_w, 9.1]);
        translate([tab_x, body_h, 0]) linear_extrude(pcb_t) square([tab_w, 8.66]);
    }
}

if (part == "base") base();
else if (part == "lid") lid();
else {
    color("dimgray") base();
    translate([0, 0, base_h]) pcb_ghost();
    color("lightgray", 0.5)
        translate([0, body_h, base_h + pcb_t + over + top_t])
            mirror([0, 1, 0]) mirror([0, 0, 1]) lid();
}
