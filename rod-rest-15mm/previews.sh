#!/bin/sh
# README pictures into this folder, from the STLs (OpenSCAD preview mode keeps colours).
set -e
cd "$(dirname "$0")"
shot() { # name view camera(tx,ty,tz,rx,ry,rz,dist)
    openscad -o "$1.png" --imgsize=1200,900 --camera="$3" --colorscheme=Tomorrow \
        -D "view=\"$2\"" preview.scad 2>/dev/null
}
shot preview_stand  stand 0,-9,30,65,0,-25,470
shot preview_rig    rig   0,-109,35,58,0,-35,760
shot preview_clip   stand 30,-9,58,85,0,0,110
shot preview_under  under 0,0,-5,75,0,-15,250
