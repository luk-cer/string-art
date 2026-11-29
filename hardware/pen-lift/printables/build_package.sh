#!/bin/sh
# Rebuild the Printables package: STLs, renders, sources and a zip. Run from this folder (Git Bash).
set -e
O="${OPENSCAD:-/c/Program Files/OpenSCAD/openscad.exe}"
C="--imgsize 1800,1350 --colorscheme Tomorrow"
mkdir -p stl images source

for p in back front bar_top bar_bottom slide crank spacer knob pad; do
  "$O" -q -D "part=\"$p\"" -o "stl/v7_$p.stl" ../stepper_pen_lift_v7.scad &
done
for p in a b b_mirror; do
  "$O" -q -D "sp=\"$p\"" -o "stl/spring_$p.stl" ../pen_springs_v7.scad &
done
wait

"$O" -q -D 'view="assembly"' $C --camera=20,0,15,62,0,38,480 --projection=p -o images/01_assembly.png renders.scad
"$O" -q -D 'view="exploded"' $C --camera=60,0,30,62,0,38,720 --projection=p -o images/02_exploded.png renders.scad
"$O" -q -D 'view="assembly"' -D crank_angle=0  $C --camera=10,0,10,90,0,0,420 --projection=o -o images/03_side_pen_down.png renders.scad
"$O" -q -D 'view="assembly"' -D crank_angle=29 $C --camera=10,0,10,90,0,0,420 --projection=o -o images/04_side_pen_up.png renders.scad
"$O" -q -D 'view="assembly"' $C --camera=0,0,15,62,0,215,480 --projection=p -o images/05_rear.png renders.scad
"$O" -q -D 'view="print"' $C --viewall --autocenter --camera=0,0,0,40,0,20,0 --projection=p -o images/06_print_layout.png renders.scad
cp ../preview_v7_switch.png images/07_endstop_mount.png 2>/dev/null || true
"$O" -q -D 'sp="assembly_a"' $C --camera=25,0,0,62,0,38,330 --projection=p -o images/08a_spring_option_a.png ../pen_springs_v7.scad
"$O" -q -D 'sp="assembly_b"' $C --camera=25,0,0,62,0,38,330 --projection=p -o images/08b_spring_option_b.png ../pen_springs_v7.scad
"$O" -q -D 'sp="print"' $C --viewall --autocenter --camera=0,0,0,40,0,20,0 --projection=p -o images/09_springs_print.png ../pen_springs_v7.scad

cp ../stepper_pen_lift_v7.scad ../pen_springs_v7.scad source/
cp ../../fluidnc/config_z_bringup.yaml source/fluidnc_dlc32_with_z.yaml

(cd ../render && sh build_steps.sh) && cp ../out/pen_lift_v7_assembly.pdf .
rm -f pen_lift_extruh_dlc32.zip
python -c "import zipfile,glob; z=zipfile.ZipFile('pen_lift_extruh_dlc32.zip','w',zipfile.ZIP_DEFLATED); [z.write(f) for f in sorted(glob.glob('stl/*')+glob.glob('source/*'))+['DESCRIPTION.md','pen_lift_v7_assembly.pdf']]"
echo "done: stl/ images/ source/ pen_lift_extruh_dlc32.zip"
