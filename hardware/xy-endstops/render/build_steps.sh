#!/bin/sh
# Step scenes + part icons for the LEGO-style assembly PDF (make_pdf.py). Run from this folder.
set -e
O="${OPENSCAD:-/c/Program Files/OpenSCAD/openscad.exe}"
D=../out/steps; mkdir -p $D
C="--imgsize 1600,1200 --colorscheme Tomorrow --projection=p"
mc() { echo "$1" | awk -F, '{printf "%s,%s,%s,%s,%s,%s,%s", $1, -$2, $3, $4, $5, 180 - $6, $7}'; }   # cameras for the mirrored scenes
s() { "$O" -q -D "step=$1" $C --camera=$(mc $2) -o $D/step_$(printf %02d $1).png steps.scad; }
s 1 0,20,110,55,0,210,330 & s 2 0,20,110,55,0,210,330 & s 3 0,-10,110,55,0,215,380 & s 4 0,480,110,55,0,210,330 & wait
s 5 -46,190,105,58,0,300,330 & s 6 -25,90,110,52,0,235,560 & s 7 -35,140,125,65,0,245,440 & s 8 -30,80,130,60,0,230,620 & wait
s 9 540,10,100,55,0,200,320 & s 10 -55,-45,40,60,0,300,430 & s 11 0,-40,90,60,0,230,400 & wait
for i in junction_a junction_c right_a tray carriage_arm x_flag x_anchor x_spacer board chain_end pin; do
    "$O" -q -D "icon=\"$i\"" --imgsize 500,400 --colorscheme Tomorrow --viewall --autocenter --camera=0,0,0,55,0,150,0 -o $D/icon_$i.png steps.scad &
done
wait
python make_pdf.py
