#!/bin/sh
# Step scenes + part icons for the pen lift's LEGO-style assembly PDF (make_pdf_v7.py). Run from this folder.
# Needs ExtruH's hbot_010.scad in ../../extruh/.
set -e
O="${OPENSCAD:-/c/Program Files/OpenSCAD/openscad.exe}"
D=../out/steps; mkdir -p $D
C="--imgsize 1600,1200 --colorscheme Tomorrow --projection=p"
s() { "$O" -q -D "step=$1" $C --camera=$2 -o $D/step_$(printf %02d $1).png steps_v7.scad; }
s 1 0,0,2,60,0,30,210 & s 2 10,0,-5,60,0,230,460 & s 3 -10,0,30,60,0,220,470 & s 4 10,0,45,60,0,40,400 & s 5 10,0,50,60,0,40,400 & wait
s 6 20,0,15,60,0,230,500 & s 7 25,0,35,55,0,40,520 & s 8 10,0,15,60,0,40,560 & s 9 40,0,5,60,0,40,540 & s 10 30,0,55,55,0,40,680 & wait
for i in back spacer motor crank bar_bottom bar_top slide front knob pad board rod sleeve nut; do
    "$O" -q -D "icon=\"$i\"" --imgsize 500,400 --colorscheme Tomorrow --viewall --autocenter --camera=0,0,0,55,0,30,0 -o $D/icon_$i.png steps_v7.scad &
done
wait
python make_pdf_v7.py
