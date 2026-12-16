#!/bin/sh
# The STLs, from mic_cable_reel.scad. Run after changing anything in it.
set -e
cd "$(dirname "$0")"
V=mic_cable_reel_v0.1
openscad -o $V.stl       -D 'part="B"'    mic_cable_reel.scad   # front flange + snap, with the mark
openscad -o $V-body.stl  -D 'part="B"'    mic_cable_reel.scad   # the same, for a two-colour print
openscad -o $V-logo.stl  -D 'part="logo"' mic_cable_reel.scad   # the mark, to fill the recess
openscad -o $V-core.stl  -D 'part="A"'    mic_cable_reel.scad   # back flange + core
