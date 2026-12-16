#!/bin/sh
# README pictures into this folder, from the STLs (OpenSCAD preview mode keeps colours).
set -e
cd "$(dirname "$0")"
shot() { # name view camera(tx,ty,tz,rx,ry,rz,dist)
    openscad -o "$1.png" --imgsize=1200,900 --camera="$3" --colorscheme=Tomorrow \
        -D "view=\"$2\"" preview.scad 2>/dev/null
}
shot preview_wound   wound   0,4,6,50,0,20,190
shot preview_parts   parts   0,0,4,55,0,0,230
shot preview_face    face    0,0,0,0,0,0,150
shot preview_section section 0,0,8,75,0,0,120
