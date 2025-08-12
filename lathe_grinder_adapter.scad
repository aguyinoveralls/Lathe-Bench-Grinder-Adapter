// Make the preview fast to render, while the final render is a much higher quality.
$fn = $preview ? 64 : 128;

// The size of the arbor needed to match your Bench Grinder Wheel.
Arbor = "1in"; // ["1 1/4in", "1in", "5/8in", "1/2in", "3/8in"]

// The thickness of the Bench Grinder Wheel.
WheelThickness = "1/2in"; // ["1 1/2in", "1 1/4in", "1in", "5/8in", "1/2in"]

// The gap intnded to be between the two halves (to allow the bolt to exert pressure to properly hold the grinder wheel) in mm.
Gap = 3;

// This is the bolt size needed to properly interface with the faceplate.
FaceplateBoltSize = "M5"; // ["M10", "M8", "M5", "M4"]

// The distance between faceplate bolt holes in inches (this distance is the distance between the center of the holes diagonally).
FaceplateDiagonal = 2.375;

// The size of the bases of the plates, in inches.
FaceplateDiameter = 3.15;

/* [Hidden] */

function Select (item, arr) = arr[search([item], arr)[0]];

ArborMapping = [
    [ "1 1/4in", 31.75, 10 ],
    [ "1in", 25.4, 10 ],
    [ "5/8in", 15.875, 8 ],
    [ "1/2in", 12.7, 5 ],
    [ "3/8in", 9.525, 5 ]
];

GrinderWheelMappings = [
    [ "1 1/2in", 38.1 ],
    [ "1 1/4in", 31.75 ],
    [ "1in", 25.4 ],
    [ "5/8in", 15.875 ],
    [ "1/2in", 12.7 ]
];

FaceplateBoltMapping = [
    [ "M4", 4 ],
    [ "M5", 5 ],
    [ "M8", 8 ],
    [ "M10", 10 ]
];

// The size of the arbor's diameter in mm.
arborSize = Select(Arbor, ArborMapping)[1];

// The MX bolt type to use for the insert on the arbor.
arborType = Select(Arbor, ArborMapping)[2];

faceplateBoltType = Select(FaceplateBoltSize, FaceplateBoltMapping)[1];

// The size of the thickness of the grinder wheel in mm.
grinderWheelThickness = Select(WheelThickness, GrinderWheelMappings)[1];

// Gap in-between plates acting as arbor, in mm.
arborGap = Gap;

// Distance between holes diagonally.
diagonal = FaceplateDiagonal * 25.4; // mm

// The diameter of the faceplate in mm.
faceplateDiameter = FaceplateDiameter * 25.4; // mm

RuthexInsertSizes = [
    // size, diam, depth
    [ 0, 0, 0 ], // DNE
    [ 1, 0, 0 ], // DNE AFAIK
    [ 2, 3.2, 5 ],
    [ 3, 4, 6.7 ],
    [ 4, 5.6, 9.1 ],
    [ 5, 6.4, 9.6 ],
    [ 6, 8, 13.7 ],
    [ 7, 0, 0 ], // DNE AFAIK
    [ 8, 9.6, 13.7 ],
    [ 9, 0, 0 ], // DNE AFAIK
    [ 10, 12, 13.7 ]
];

function RuthexMXMinHeight (x) = RuthexInsertSizes[x][2] + 4;

module RuthexMX (x) {
    cylinder(h = RuthexInsertSizes[x][2], d = RuthexInsertSizes[x][1]);
}

module BoltX (x, length) {
    cylinder(h = length, d = x + 0.1);
}

module render_preview () {
    if ($preview) {
        children();
    }
}

module FaceplateInsertType () {
    if ("M10" == FaceplateBoltSize) {
        RuthexMX(10);
    }
    else if ("M8" == FaceplateBoltSize) {
        RuthexMX(8);
    }
    else if ("M5" == FaceplateBoltSize) {
        RuthexMX(5);
    }
    else if ("M4" == FaceplateBoltSize) {
        RuthexMX(4);
    }
}

module ArborBoltType () {
    // This is dependent on the arbor size, as the sizes required for each bolt may not work on
    // some arbors.
    RuthexMX(arborType);
}

module ArborBolt (length) {
    BoltX(arborType, length);
}

module heatSetInsertHolesDiagonal () {
    FaceplateInsertType();
    translate([diagonal, 0, 0]) {
        FaceplateInsertType();
    }
}

module facePlateInserts () {
    heatSetInsertHolesDiagonal();
    translate([diagonal/2, -diagonal/2, 0]) {
        rotate([0, 0, 90]) {
            heatSetInsertHolesDiagonal();
        }
    }
}

module facePlateLeft (totalHeight) {
    translate([0, 0, totalHeight - grinderWheelThickness / 2 - arborGap / 2])
    cylinder(h = grinderWheelThickness / 2, d = arborSize);
    cylinder(h = totalHeight - grinderWheelThickness / 2, d = faceplateDiameter);

}

module facePlateRight (totalHeight) {
    translate([0, 0, totalHeight - grinderWheelThickness / 2 - arborGap / 2]) {
        cylinder(h = grinderWheelThickness / 2, d = arborSize);
    }
    cylinder(h = totalHeight - grinderWheelThickness / 2, d = faceplateDiameter);
}

module LatheFaceplate () {
    difference() {
        facePlateLeft(grinderWheelThickness / 2 + RuthexMXMinHeight(faceplateBoltType));
        translate([-diagonal/2, 0, 0])
        facePlateInserts();
        ArborBoltType();
        ArborBolt(grinderWheelThickness + RuthexMXMinHeight(arborType));
    }
}

module WheelSlot () {
    difference() {
        facePlateRight(grinderWheelThickness / 2 + 5);
        ArborBolt(grinderWheelThickness / 2 + 5);
    }
}

LatheFaceplate();
translate([faceplateDiameter + 5, 0, 0]) {
    WheelSlot();
}

