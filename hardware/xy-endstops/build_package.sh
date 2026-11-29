#!/bin/sh
# Export every STL (all three Y-chain versions), the K1C plates and the renders into out/, and zip it.
# Run from this folder (Git Bash). Renders need ExtruH's hbot_010.scad in ../extruh/.
set -e
O="${OPENSCAD:-/c/Program Files/OpenSCAD/openscad.exe}"
F=xy_endstops_chains.scad
e() { mkdir -p "out/$1"; "$O" -q -D "y_rail=\"$1\"" -D "part=\"$2\"" -o "out/$1/$3.stl" $F; }
for p in junction_a junction_c right_a tray_left tray_middle tray_right carriage_arm y_finger x_flag x_anchor x_anchor_idler x_spacer; do e tray $p xy_$p & done
wait
for r in 2040 2020; do e $r junction_b xy_junction_b_$r & e $r right_b xy_right_b_$r & done
for r in tray 2040 2020; do e $r print xy_plate1_k1c_$r & done
e tray print2 xy_plate2_k1c &
wait
(cd render && sh build_renders.sh && sh build_steps.sh)
cp DESCRIPTION.md $F out/
rm -f xy_endstops_chains.zip
python -c "import zipfile,glob; z=zipfile.ZipFile('xy_endstops_chains.zip','w',zipfile.ZIP_DEFLATED); [z.write(f) for f in sorted(glob.glob('out/**/*.stl',recursive=True)+['out/DESCRIPTION.md','out/xy_endstops_chains.scad','out/xy_endstops_assembly.pdf'])]"
echo "done: out/ and xy_endstops_chains.zip"
