# Stepper pen lift for ExtruH

`stepper_pen_lift.scad`: a compact, spring-loaded lever lift using a 17HS4023 pancake stepper.
It replaces the ExtruH servo lift (parts 15 and 16 plus the 80 mm 2020 piece) and bolts to the
same 4 tapped M3 holes on `7_pencarriage`.

The springs push the pen down and the motor arm only lifts it. Pen pressure therefore comes only
from the springs, whatever the Z position.

Size: 32 × 75 × 81 mm body (the geodave NEMA17 mount is 108 × 68 × 28 mm).

## v8: `stepper_pen_lift_v8.scad` (one-piece cage) - NOT USED, kept for reference; build v7
- **Cage:** the front panel and both rod bars are one C-shaped part (`v8_cage`). It prints lying
  on its front face with the bars standing up, no supports.
- **Back plate:** flat, 9.5 mm thick. The cage sits on its flat face, with no bosses there. The
  motor spacer shrinks to 3 mm to match.
- **Fixing:** 4× M3x50 go through the cage, with their heads sunk in the front face, and thread
  about 8.5 mm into the plate. The tips stop 1 mm short of the plate's back face. Don't use
  longer screws.
- **Unchanged from v7:** slide, crank, knob, pad (TPU). The top bar's column slot still opens at
  the back.

Assembly:
1. Bolt the plate to the carriage. Nothing is in front yet, so all 4 carriage screws are easy to
   reach.
2. Fit the motor, spacer, crank and switch.
3. On the bench, put the pen holder into the cage from behind, with the column going into the
   top bar's slot. Then fit the springs and push the rods down through the top bar and the slide,
   into the bottom bar.
4. Offer the cage up to the plate. Lift the pen holder slightly so its ledge goes over the crank
   pin. Screw it on with the 4× M3x50.
5. Fit the pen.

## v7: `stepper_pen_lift_v7.scad` (v6 with bolt-on rod bars)
- **Pen range 7.5–11 mm (after the v5 test print).** The v5 pen hole was modelled at 9.4 mm and
  printed at 9.0 × 9.4, too tight for anything but the Stabilo.
  - The clamp channel now takes pens up to 11.5 mm (pen_max), with 0.3 mm clearance per side.
  - **Limit switch:** the RAMPS-style endstop board that ships with the DLC32 (39.4 × 16.45 mm
    PCB, holes 18.9 mm apart) replaces the bare KW10.
    - It mounts upside down, lever pointing down, on two 2.5 mm standoffs above the crank.
    - It is held by 2× M3x12 screws that cut their own thread through the standoffs into the
      plate. The board sticks up about 6 mm above the plate top.
    - At full lift the column top stays 1 mm under the released lever. Set the pusher (M3x16 +
      lock nut in the column top) so it clicks about 1 mm before the top of the lift.
  - **4 mm rods** (was 3). They sit at ±11 mm and the slide is 31 mm wide, so the walls stay
    about 2 mm.
    - Bars: holes printed at 3.7 mm. Drill them to 3.9 for a press fit.
    - Slide: holes printed at 3.9 mm. Drill them to 4.0 and ream or sand until it slides
      freely.
    - Springs need an inside diameter of at least 4.5 mm.
  - The V-groove pushes a bigger pen forward, so the bar holes are slots that cover every pen
    centre, with 1.5 mm clearance around the pen.
- **Spring B pilots:** the pen holder top has two blind 2.5 mm pilots, 9 mm deep, in its front
  corners for the optional leaf springs (`pen_springs_v7.scad`, option B; M3x10 self-tapped).
- **Bars:** the top and bottom rod bars are separate parts.
  - **Shape:** rounded like the earlier bars, with flat square ends.
  - **Printing:** they print standing on their back face.
  - **Top bar slot:** the slot for the hook column opens at that face. Put the pen holder in first,
    then push the top bar on.
- **Back plate:** a flat 6 mm plate. The face the bars sit on is flat, with no bosses.
- **Screws, all M3x12:**
  - **Bars to plate:** 2 per bar, from the back of the plate. The heads sit in counterbores in the
    plate's back face, flush, so nothing sticks out against the carriage.
  - **Front panel to bars:** 4, into the front ends of the bars.
- **Unchanged from v6:** knob and pad. The spacer is now 6.5 mm (from the thicker plate). The
  slide's hook column moved 1 mm toward the centre.

Assembly, all on the bench before the plate goes on the carriage:
1. Screw the bottom bar to the plate from the back.
2. Fit the motor, spacer, crank and switch.
3. Set the pen holder between the bars' places, with the column pointing up.
4. Push the top bar on from the front, so the column slides into its slot. The slot is open toward
   the plate.
5. Screw the top bar to the plate from the back. Its rear screws can't be reached once the plate is
   on the carriage.
6. Fit the springs and push the rods down through the top bar and the slide, into the bottom bar.
7. Bolt the plate to the carriage, with the front panel still off. Lower the slide so the
   screwdriver reaches the carriage screws between the rods.
8. Fit the front panel, then the pen.

## v6: `stepper_pen_lift_v6.scad` (v5 + tool-free pen clamp, smoother slide)
- **Pen clamp:**
  - a 90° V-groove at the back of the pen channel centres the pen (7.5–10.5 mm in v6; 7.5–11 mm in v7)
  - a printed knurled knob on an M3x25 presses a TPU pad onto the pen from the front, through
    the front panel window, so no hex key is needed
  - knob assembly: press an M3 nut into the knob and screw the M3x25 fully through it, then lock
    with a drop of glue
- **Slide bushings:** the +Y rod is the tight one, which locates the slide. The -Y rod runs in a
  slot that is tight front-to-back and 1 mm free sideways, so two not-quite-parallel rods can't
  bind. Each bore touches the rod only over 5 mm at the top and bottom.
  - Drill the bores to 3.0 mm.
  - Lap them with a rod offcut and a dab of toothpaste, then clean.
  - Lube with dry PTFE spray or silicone grease.
- **Holes:** all sideways holes are pointed teardrops, so no supports.
- **Depth:** the slide and cage are 5 mm deeper than v5 to fit the clamp.
- **Fork in the top bar:** the slot for the hook column is open to the -Y side. Its roof slopes,
  so it still prints without support.

Assembly:
1. Bolt the back part to the carriage.
2. Fit the motor, spacer, crank and switch.
3. Slide the pen holder in sideways from -Y: body between the bars, column into the fork, ledge
   above the top bar.
4. Fit the springs and push the rods down through the top bar and slide, into the bottom bar.
5. Screw on the front panel. It also closes the fork.

Parts:
- `v6_back`, `v6_front`, `v6_slide`, `v6_crank`, `v6_spacer`, `v6_knob`: PLA, PETG for the
  slide if you have it
- `v6_pad`: TPU

## v5: `stepper_pen_lift_v5.scad` (slim, short rods, hook)
v4 with a short rod section:

- **Rods:** about 70 mm.
- **Top rod bar:** sits between the carriage screws and the motor.
- **Cage bottom:** about 26 mm above the paper, so the pen tip stays visible.
- **Slide:** one 29 mm block, holding the bushings and the pen clamp. A slim 6 × 6 mm column rises
  from it through the top bar, ending in a ledge over the crank pin. The pin lifts the ledge. Going
  down, the pin drops away, so only the springs press the pen.
- **Switch:** above the crank, as in v4. The pusher screw goes into the top of the column.
- **Front panel:** covers only the rod section.

The mechanism, the FluidNC values (`steps_per_mm` 50.93, `mpos_mm` 10) and the hardware are the
same as v3/v4, except for the rods: 2× 3 mm × 70 mm.

Assembly order:
1. Bolt the back part to the carriage. The carriage screws sit behind the slide.
2. Fit the motor, spacer and crank.
3. Fit the switch.
4. Fit the slide, springs and rods. The rods go down through the top bar into the blind holes
   in the bottom bar.
5. Fit the front panel.

## v4: `stepper_pen_lift_v4.scad` (slim cage)
Same mechanism, hardware and FluidNC values as v3 (below), made slim:

- **Rods:** 18 mm apart, either side of the pen.
- **Slide:** 25 mm wide, with its slim posts at the front corners.
- **Front panel:** a straight 34 mm strip with a window. Its 4 screws go into the round ends of
  the rod bars.
- **Back plate:** bottle-shaped. It is 26 mm at the waist and flares only for the motor-screw
  bosses (49 mm) and the carriage-screw bosses (42 mm).
- **Home switch:** on a block on the back plate, centred above the crank. The pusher screw sits in
  the slide's top block. Fix the switch with 2× M2 self-tapped into the block before fitting the
  front panel.

The STLs (`v4_back`, `v4_front`, `v4_slide`, `v4_crank`, `v4_spacer`) come out already lying in
their print position.

## v3: `stepper_pen_lift_v3.scad` (cage, pen centred, motor over the rail)
**Layout**
- **Motor:** sits on top of the pen carriage, centred over the 2020 rail. It's mounted behind
  the back plate on a printed spacer.
- **Pen:** centred on the carriage, 26 mm in front of its face.
- **Pen clamp:** about 30 mm above the tip.
- **Cage:** two flat parts screwed together through 4 corner posts.
- **Lifting:** a crank pin, 10 mm off the shaft centre, pushes up on the slide's top block. When
  the pin turns down, it drops away, so only the springs press the pen on the paper.

The STLs come out already lying in their print position, with no supports needed:

| file | part |
|---|---|
| `v3_back.stl` | back plate: carriage + motor mount, 4 posts, top and bottom rod bars |
| `v3_front.stl` | front frame with window; the switch hangs on its back |
| `v3_slide.stl` | pen holder: top block + clamp block + slim posts (`slide_style = "ring"` for solid side bars) |
| `v3_crank.stl` | crank disc |
| `v3_spacer.stl` | motor spacer |

**Measure first:**
- **`shaft_len`:** the motor shaft length from the flange face. It sets the spacer thickness,
  shaft_len - 12.5 = 7.5 mm for a 20 mm shaft.
- **`pen_d`:** the pen diameter at the clamp. For the Stabilo point 88, measure across the corners.

**Hardware, beyond the v1 list:**
- 2× 3 mm rods, 150 mm. Press them into the top bar; the bottom bar holes are blind.
- Springs over the rods, between the slide top and the top bar.
- 4× M3x10 (carriage), 4× M3x16 (motor through plate + spacer), 4× M3x12 (front frame into the posts)
- Crank pin: M3x12 + a 6 mm sleeve or MR63 bearing. 1× M3 grub on the shaft flat.
- 2× M3 pen clamp, 1× M3x16 + nut (switch pusher)
- KW10 switch: 2× M2x12 + nuts, through the front frame

**Drill:**
- M3 clearance holes: 3.3 mm
- Rod bars: 2.9 mm (press fit)
- Slide bushings: ream until the slide runs freely with no play

**Assembly:**
1. Remove the servo cable clip from the carriage.
2. Bolt the motor and spacer to the back plate.
3. Fit the crank. The sides are open, so the grub is easy to reach.
4. Fit the slide, springs and rods.
5. Bolt the back part to the carriage.
6. Screw on the front frame, with the switch fitted.
7. Insert the pen from below.

**FluidNC Z values for v3:**
- `steps_per_mm: 50.93`
- `max_travel_mm: 16`
- homing `mpos_mm: 10`

Z0 is the pin level with the shaft, with the pen just touching the paper. `G0 Z5` lifts it ~5 mm.

## v2: `stepper_pen_lift_v2.scad`
Same mechanism and FluidNC config as v1. It is restyled to match the ExtruH parts and split into
four parts so the motor can be fitted:

| part | print |
|---|---|
| `body`: back plate, side wall, floor, rod blocks, switch face | lying on the back plate |
| `front`: motor plate | lying on its rear face (bosses up) |
| `slide` | upside down |
| `arm` | flat |

No part needs supports. All bosses and head counterbores point up when printed.

Every screw hole is printed as a pilot inside a round boss. Drill each one to suit:

| hole | printed | drill to |
|---|---|---|
| 4× carriage screws (6.1 mm head counterbore, M3x10) | 2.5 | 3.3 |
| front plate: 4× motor + 5× body screws | 2.5 | 3.3 |
| 5× body holes for the front plate screws (M3x12) | 2.5 | self-tap M3 |
| 2× guide rods in the body | 2.7 | 2.9 (press fit) |
| pen clamp, switch pusher, arm grub screw | 2.5 | tap / self-tap M3 |

v2 assembly:
1. Bolt the body to the pen carriage (4× M3x10).
2. Press in the rods, threading the slide and springs onto them.
3. Fix the switch to the +Y face of the upper block.
4. Screw the motor to the front plate (4× M3x8).
5. Slide the motor and plate into the body from the front and fix with 5× M3x12.
6. Fit the arm.

The window in the back plate only saves filament. Turn it off with `back_window = false`.
Generate the STLs with `openscad -D 'part="front"' -o front.stl stepper_pen_lift_v2.scad`, and the
same for `body`, `slide` and `arm`.

## Print (PLA, 3+ perimeters, no supports)
STLs are not in the repo. Generate them from the .scad file (command below).

| file | orientation |
|---|---|
| `body.stl` | lying on its outer side wall (the wall next to the motor) |
| `slide.stl` | upside down (ledge flush with the bed) |
| `arm.stl` | flat |

Re-export after changing parameters with
`openscad -D 'part="body"' -o body.stl stepper_pen_lift.scad` (also `slide` and `arm`).
Main parameters: `pen_d` (pen barrel diameter), `motor_len` (measure your motor), `arm_r`.

## Hardware
- 17HS4023 pancake stepper + cable to the DLC32 **Z** socket (A4988/DRV8825/TMC2209 stepstick)
- 2× 3 mm steel rod, 60 mm. Use silver steel, drill blanks, or DVD-drive rods.
- 2× small springs over the rods, ~3.5 mm ID, ~20 mm free length. Ballpoint pen springs work.
- 4× M3x10 (body to carriage), 4× M3x8 (motor), 2× M3x8 (pen clamp), 1× M3 grub screw (arm)
- 1× M3x16 + nut (switch pusher), 1× KW10-type microswitch (20 × 10 × 6.4 mm) + 2× M2x8

## Assembly
1. Ream the rod holes to 3 mm. Tap or self-tap the 2.5 mm holes for M3 (ExtruH convention).
2. Bolt the body to the pen carriage with 4× M3x10 **before** fitting the motor. The motor drops
   in from the top. The notch in the front plate gives hex-key access to the lowest screw later.
3. Fit the motor with its cable connector facing up, using 4× M3x8 through the front plate.
4. Push one rod up through the lower block, through the slide, and through a spring, into the
   upper block. Repeat for the other rod.
5. Fit the arm on the shaft so the tip sits under the slide's ledge. Tighten the grub screw.
6. Screw the switch to the switch plate, lever down. Thread the M3x16 pusher into the slide tab
   so its head presses the lever just before the slide reaches the top. Lock it with the nut.

## Driver current
Set the Z driver to ~0.4 A, which is plenty and keeps the motor cool. The 17HS4023 is rated 0.7 A.
- A4988 (0.1 Ω sense): Vref ≈ 0.32 V
- TMC2209 standalone: Vref ≈ 0.55 V

## Calibrating pen height
1. `$H`: Z homes up to the switch and sets Z = 8. X and Y home after it.
2. `G0 Z0`: arm moves down.
3. Loosen the pen clamp, let the pen rest on the paper, and lift it so there is ~1–2 mm
   between the slide's ledge and the arm tip. Tighten the clamp.
4. `G0 Z5` should now lift the pen ~3–4 mm. For more lift, use `G0 Z7` as the plotter's pen-up
   command.

Pen force is set by the springs. Shorten or stretch them, or add washers.

Credits: ExtruH by pittance (CC BY-SA 4.0); lift concept after geodave's V-slot pen mount (CC BY 4.0).
This derivative is CC BY-SA 4.0.
