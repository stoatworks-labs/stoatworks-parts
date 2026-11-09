#!/bin/sh
# README pictures into this folder (OpenSCAD preview mode keeps colours). Run
# ./build.sh first: the printed parts are drawn from its STLs.
#
# Cameras are eye,centre vectors in the real unit's frame: +y out of the rear
# panel, z up, the left rear screw at the origin and the unit running to -x. They
# look at the plate from behind and to its right (-x), because OpenSCAD's key
# light comes from the picture's lower left and a plate seen from the other side
# comes out dark grey.
set -e
cd "$(dirname "$0")"
mkdir -p build
shot() { # name view eye-and-centre
    openscad -o "$1.png" --imgsize=1200,900 --camera="$3" --projection=p \
        --colorscheme=Tomorrow -D "view=\"$2\"" preview.scad 2>/dev/null
}
# the section's pieces, cut by CGAL, which the preview's difference() is not
for p in unit body gate plug; do
    openscad -o "build/_cut_$p.stl" -D "view=\"cut_$p\"" preview.scad 2>/dev/null
done
shot preview_fitted  fitted  -88,185,95,-32,8,4
shot preview_guard   guard   -125,105,45,-38,14,6
shot preview_logo    logo    -82,50,20,-61.9,2,8.2
shot preview_section section -120,55,40,-24,14,8
rm -f build/_cut_*.stl
