// =====================================================================
//  Ohišje za Raspberry Pi 4 z nosilcem za DIN letev (TS35 / EN 60715)
//  Parametrično - OpenSCAD
//
//  Deli:  part = "base"  - spodnji del (Pi se privije na stebričke)
//         part = "lid"   - pokrov (natisni z zgornjo stranjo na mizi)
//         part = "clip"  - DIN sponka (natisni na boku, kot je izvožena)
//         part = "assembly" - samo za ogled
//
//  Vijaki:  4x M2.5x6 (Pi -> stebrički, samorezno v 2.2 mm luknje)
//           4x M3x10  (pokrov -> ohišje, samorezno)
//           4x M3x8   (sponka -> dno ohišja, iz notranjosti, glava pod Pi)
// =====================================================================

part = "assembly";      // [base, lid, clip, assembly]

/* [Splošno] */
wall      = 2.2;        // debelina sten
floor_t   = 2.5;        // debelina dna
lid_t     = 2.5;        // debelina pokrova
gap       = 1.0;        // zračnost okrog tiskanine
standoff  = 5.0;        // višina stebričkov
inner_h   = 25.5;       // notranja višina od dna do pokrova
tol       = 0.3;        // toleranca za prileganje

gpio_slot = true;       // reža v pokrovu za GPIO kabel
fan30     = false;      // izrez za 30 mm ventilator v pokrovu
vents     = true;       // prezračevalne reže

/* [DIN sponka] */
clip_w    = 30;         // širina sponke (vzdolž letve)
clip_t    = 8;          // debelina telesa sponke
rail_rot  = 0;          // 0 = letev vzdolž dolge stranice, 90 = vzdolž kratke

$fn = 40;
eps = 0.01;

// ---- Raspberry Pi 4 ----
pcb = [85, 56, 1.4];
holes = [[3.5,3.5],[61.5,3.5],[3.5,52.5],[61.5,52.5]];

ix = pcb.x + 2*gap;            // notranja mera X
iy = pcb.y + 2*gap;            // notranja mera Y
ox = ix + 2*wall;
oy = iy + 2*wall;
bh = floor_t + inner_h;        // višina spodnjega dela
bx = wall + gap;               // izhodišče tiskanine
by = wall + gap;
bz = floor_t + standoff;       // spodnja stran tiskanine
pt = bz + pcb.z;               // zgornja stran tiskanine
ear_d = 8;

module rrect(s, r) {           // zaobljen pravokotnik (2D)
    offset(r) offset(-r) square(s);
}

module outline2d() {
    rrect([ox, oy], 2);
    for (x=[0,ox], y=[0,oy]) translate([x,y]) circle(d=ear_d);
}

// --------------------------------------------------------------- BASE
module base() {
    difference() {
        union() {
            difference() {
                linear_extrude(bh) outline2d();
                translate([wall, wall, floor_t]) cube([ix, iy, bh]);
            }
            // stebrički
            for (h=holes) translate([bx+h.x, by+h.y, 0])
                cylinder(d=6, h=bz);
        }
        // luknje v stebričkih M2.5
        for (h=holes) translate([bx+h.x, by+h.y, floor_t])
            cylinder(d=2.2, h=standoff+1);
        // luknje za pokrov M3
        for (x=[0,ox], y=[0,oy]) translate([x,y,bh-12])
            cylinder(d=2.6, h=13);
        // luknje za DIN sponko
        for (p=clip_holes()) translate([ox/2+p.x, oy/2+p.y, -1])
            cylinder(d=3.4, h=floor_t+2);

        // ---- izrezi za priključke ----
        // stran Y=0: USB-C, 2x micro HDMI, avdio
        port_y0(11.2, 12, 7.5, 3.2/2);       // USB-C
        port_y0(26.0, 11, 7.5, 3.0/2);       // micro HDMI 0
        port_y0(39.5, 11, 7.5, 3.0/2);       // micro HDMI 1
        translate([bx+53.5, -1, pt+3])       // 3.5 mm avdio
            rotate([-90,0,0]) cylinder(d=7.5, h=wall+2);
        // stran X=85: 2x USB, Ethernet
        port_x85( 9.0, 15.0, 16.8);
        port_x85(27.0, 15.0, 16.8);
        port_x85(45.75,17.0, 14.4);
        // stran X=0: microSD (pod tiskanino)
        translate([-1, by+28-8, bz-4]) cube([wall+2, 16, 4+pcb.z+1]);

        // prezračevanje v stranicah (spodaj in zgoraj ob dolgih stenah)
        if (vents) for (i=[0:7]) {
            translate([bx+14+i*7, oy-wall-1, pt+4]) cube([3.5, wall+2, 12]);
        }
    }
}

// izrez na strani Y=0 (centar x, širina w, višina h, sredina nad PCB zc)
module port_y0(cx, w, h, zc) {
    translate([bx+cx-w/2, -1, pt+zc-h/2]) cube([w, wall+2, h]);
}
// izrez na strani X=85 (centar y, širina w, višina nad PCB h)
module port_x85(cy, w, h) {
    translate([ox-wall-1, by+cy-w/2, pt-0.8]) cube([wall+2, w, h+0.8]);
}

// ---------------------------------------------------------------- LID
module lid() {
    difference() {
        union() {
            linear_extrude(lid_t) outline2d();
            // centrirni rob, ki sede v ohišje
            translate([0,0,-2]) linear_extrude(2+eps) difference() {
                translate([wall+tol, wall+tol]) square([ix-2*tol, iy-2*tol]);
                translate([wall+tol+1.4, wall+tol+1.4])
                    square([ix-2*tol-2.8, iy-2*tol-2.8]);
            }
        }
        // vijaki M3 z ugrezom
        for (x=[0,ox], y=[0,oy]) translate([x,y,-3]) {
            cylinder(d=3.4, h=10);
            translate([0,0,3+lid_t-1.8]) cylinder(d1=3.4, d2=6.6, h=1.8+eps);
        }
        // GPIO reža
        if (gpio_slot)
            translate([bx+32.5-27, by+52-3, -3]) cube([54, 6, 10]);
        // ventilator 30 mm nad SoC
        if (fan30) translate([bx+29, by+30, -3]) {
            cylinder(d=28, h=10);
            for (a=[45:90:360]) rotate(a) translate([12*sqrt(2),0,0])
                cylinder(d=3.2, h=10);
        }
        // prezračevalne reže
        if (vents) for (i=[0:8]) {
            sx = bx + 6 + i*6;
            if (!fan30 || sx < bx+29-17 || sx > bx+29+15)
                translate([sx, by+6, -3]) cube([2.5, 38, 10]);
        }
        // reže tudi nad USB/ETH delom
        if (vents) for (i=[0:3])
            translate([bx+62+i*5.5, by+8, -3]) cube([2.5, 40, 10]);
    }
}

// --------------------------------------------------------------- CLIP
function clip_holes() =
    let(p = [[-9,-8],[9,-8],[-9,8],[9,8]])
    rail_rot == 0 ? p : [for (q=p) [q.y, q.x]];

// Profil sponke v ravnini (Y, Z): z=0 je stik z dnom ohišja,
// sprednja ploskev letve je na z = -clip_t. Zgoraj (+Y) fiksni kavelj,
// spodaj (-Y) vzmetni zapah z valovito vzmetjo.
module clip_profile() {
    T  = clip_t;
    fz = -T - 1;          // zadnja stran prirobnice letve (debelina 1 mm)
    lz = fz - 0.3;        // zgornja ploskev kavljev
    bt = 1.0;             // debelina vzmeti
    bg = 1.3;             // razmik
    zt = -3;              // vrh vzmeti
    zb = -T - 6.5;        // dno vzmeti (letev je globoka 7.5 mm)
    // telo
    translate([-17, -T]) square([35, T]);
    // tanka plošča nad vzmetjo
    translate([-20.4 - 5*(bt+bg), -2]) square([20.4 + 5*(bt+bg) - 17 + eps, 2]);
    // fiksni kavelj (+Y)
    translate([18, lz-2]) square([3, -(lz-2)]);
    polygon([[18,lz],[15.8,lz],[16.4,lz-2],[18,lz-2]]);
    // drsnik (-Y)
    translate([-20.4, zb]) square([2.5, zt-zb]);
    polygon([[-15.8,lz],[-17.9-eps,lz],[-17.9-eps,lz-2.3]]); // klin
    // vzmet (5 nosilcev)
    for (i=[0:4]) {
        y0 = -20.4 - bg - bt - i*(bt+bg);
        top = (i == 4) ? -1 : zt;
        translate([y0, zb]) square([bt, top-zb]);
        // mostički: sodi spodaj, lihi zgoraj
        if (i % 2 == 0)
            translate([y0+bt-eps, zb]) square([bg+2*eps, 1.2]);
        else
            translate([y0+bt-eps, zt-1.2]) square([bg+2*eps, 1.2]);
    }
}

module clip() {          // v koordinatah sestava (letev vzdolž X)
    difference() {
        multmatrix([[0,0,1,-clip_w/2],[1,0,0,0],[0,1,0,0],[0,0,0,1]])
            linear_extrude(clip_w) clip_profile();
        for (p=[[-9,-8],[9,-8],[-9,8],[9,8]])
            translate([p.x, p.y, -clip_t+0.8]) cylinder(d=2.6, h=clip_t);
    }
}

module din_rail(l=140) {
    color("silver") rotate([0,90,0]) linear_extrude(l, center=true)
    translate([clip_t, 0]) rotate(90) difference() {
        // TS35x7.5 prerez (Y-Z)
        union() {
            translate([-17.5, 0]) square([5, 1]);
            translate([12.5, 0]) square([5, 1]);
            translate([-13.5, 0]) square([1, 7.5]);
            translate([12.5, 0]) square([1, 7.5]);
            translate([-13.5, 6.5]) square([27, 1]);
        }
    }
}

// ------------------------------------------------------------- OUTPUT
if (part == "base") base();
else if (part == "lid") translate([0,0,lid_t]) mirror([0,0,1]) lid();
else if (part == "clip") translate([0,0,clip_w/2]) rotate([0,-90,0]) clip();
else {
    color("SteelBlue") base();
    color("LightSteelBlue", 0.6) translate([0,0,bh]) lid();
    color("green") translate([bx, by, bz]) cube(pcb);
    translate([ox/2, oy/2, 0]) rotate(rail_rot) {
        color("orange") clip();
    }
}
