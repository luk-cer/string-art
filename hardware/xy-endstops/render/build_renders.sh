#!/bin/sh
# Renders for the Printables page. Needs ExtruH's hbot_010.scad in hardware/extruh/. Run from this folder.
set -e
O="${OPENSCAD:-/c/Program Files/OpenSCAD/openscad.exe}"
D=../out/renders; mkdir -p $D
C="--imgsize 1800,1350 --colorscheme Tomorrow --projection=p"
r() { "$O" -q -D "view=\"$1\"" -D "y_rail=\"$2\"" $C $3 -o "$D/$4.png" renders.scad; }
r overview  tray "--camera=370,240,40,55,0,32,1750"                   01_overview_tray &
r left_end  tray "--camera=150,80,100,55,0,215,780"                  02_left_end_junction &
r carriage  tray "--camera=145,230,130,62,0,240,760"                 03_carriage_arm &
wait
r x_home    tray "--camera=680,40,85,55,0,145,600"                   04_x_home_flag &
r x_anchor  tray "--camera=60,-30,25,62,0,320,520"                   05_x_chain_anchor &
r exploded  tray "--camera=150,30,135,60,0,215,620"                  06_exploded_junction &
wait
r overview  2040 "--camera=370,240,40,55,0,32,1750"                   07_overview_2040 &
r overview  2020 "--camera=370,240,40,55,0,32,1750"                   08_overview_2020 &
r left_end  2040 "--camera=150,80,100,55,0,215,780"                  09_left_end_2040 &
wait
echo "renders in $D"
