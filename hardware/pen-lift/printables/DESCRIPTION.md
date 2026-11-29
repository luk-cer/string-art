# Stepper pen lift for ExtruH + MKS DLC32 (FluidNC)

**Remix of [ExtruH by pittance](ADD-LINK-TO-EXTRUH)**: an add-on for builds that run on an
**MKS DLC32** board with FluidNC. It replaces ExtruH's servo pen lift with a stepper, driven from the
DLC32's Z axis. The original ExtruH design uses a different controller and a servo.

It bolts onto the same 4 M3 holes on the ExtruH pen carriage (`7_pencarriage`) and replaces the servo
lift parts.

## Why a stepper?
- **Homes to an endstop:** the lift homes like a real axis, so the pen height is the same every time.
- **Fast and quiet:** up or down in about 0.12 s, with no servo jitter.
- **Gentle on paper and pens:** the motor only lifts the pen. A crank pin lifts a ledge on the pen
  holder, and when the pin swings down it drops away. On the paper, only the pen holder's weight
  presses (plus an optional soft spring), whatever the Z position.
- **Pens 7.5–11 mm:** a V-groove centres the pen and a knurled thumbscrew with a TPU pad holds it.
  No tools needed.
- **Pen tip stays visible:** the cage bottom sits 26 mm above the paper.

## Parts to print
All STLs are already in print orientation and need no supports.

| file | qty | material | notes |
|---|---|---|---|
| `v7_back.stl` | 1 | PETG / ASA | back plate: carriage + motor + endstop mount |
| `v7_spacer.stl` | 1 | PETG / ASA | motor spacer (sits against the motor, which runs warm) |
| `v7_bar_top.stl` | 1 | PETG / ASA / PLA | top rod bar, slot for the hook column |
| `v7_bar_bottom.stl` | 1 | PETG / ASA / PLA | bottom rod bar |
| `v7_slide.stl` | 1 | PETG / ASA | pen holder (bushings, pen clamp, hook column) |
| `v7_front.stl` | 1 | any | front panel |
| `v7_crank.stl` | 1 | PETG / ASA | crank disc, D-bore for the motor shaft |
| `v7_knob.stl` | 1 | any | thumbscrew knob |
| `v7_pad.stl` | 1 | **TPU** | pen clamp pad |
| `spring_a.stl` | 2 | ASA / PETG | *optional* soft spring, option A |
| `spring_b.stl` + `spring_b_mirror.stl` | 1 + 1 | ASA / PETG | *optional* soft spring, option B |

**Settings:** 0.2 mm layers, 3–4 walls, 30–40 % infill. Holes are printed as pilots, so drill them
to size (see below). Sideways holes are teardrops, so they print without supports.

Avoid PLA for the back plate, spacer and crank. The pancake motor is powered all the time and runs
at about 40–50 °C.

## Bill of materials (non-printed parts)

### Shopping list
| qty | item | notes |
|---|---|---|
| 1 | NEMA17 pancake stepper **17HS4023** + cable | 23 mm body, 20 mm D-shaft. For a different shaft length, set `shaft_len` and re-export the spacer |
| 1 | stepstick driver for the DLC32 Z socket | e.g. TMC2209 (standalone) |
| 1 | mechanical endstop board + cable | the RAMPS-style one that ships with the DLC32 (KW10 switch on a 39.4 × 16.45 mm PCB, holes 18.9 mm apart) |
| 2 | **4 mm steel rod, 70 mm** | silver steel or drill blanks; cut from a longer rod and deburr the ends |
| 4 | **M3x10** socket head | |
| 11 | **M3x12** socket head | |
| 5 | **M3x16** socket head | |
| 1 | **M3x25** socket head | |
| 1 | **M3 grub screw** (set screw), 3–4 mm long | |
| 2 | **M3 hex nut** | |
| 1 | sleeve 6 mm OD × 3 mm ID × 5 mm, **or MR63 bearing** (3 × 6 × 2.5) | crank pin roller; a cut piece of brass tube also works |
| — | dry PTFE spray or silicone grease | rods |
| *opt.* | 2× M3x10 | only for spring option B |

### Where each part goes
| qty | part | where |
|---|---|---|
| 4 | M3x10 | back plate to the ExtruH pen carriage |
| 4 | M3x16 | motor, through the plate and spacer |
| 1 | M3x16 + nut | switch pusher in the top of the hook column (the nut locks it) |
| 4 | M3x12 | rod bars to the plate, from the back (heads sit in counterbores) |
| 4 | M3x12 | front panel into the rod bars |
| 2 | M3x12 | endstop board, self-tapped through the standoffs into the plate |
| 1 | M3x12 + sleeve or MR63 | crank pin |
| 1 | M3 grub screw | crank onto the motor shaft flat |
| 1 | M3x25 + nut | thumbscrew (the nut is pressed into the knob) |
| 2 | 4 mm × 70 mm rod | pressed into the top bar, through the pen holder, into the blind holes in the bottom bar |
| *opt.* | 2× M3x10 | spring option B: self-tapped into the two pilot holes in the front corners of the pen holder top |

## Drilling
| hole | printed | drill to |
|---|---|---|
| rod holes in both bars | 3.7 | 3.9 (press fit on the 4 mm rod) |
| rod bushings in the slide | 3.9 | 4.0, then ream or sand until it slides freely without play |
| M3 clearance holes | 2.5 | 3.3 |
| M3 threads (pusher, thumbscrew, bar screw holes, crank pin and grub, spring B holes) | 2.5 | self-tap or tap M3 |

The slide has one round bushing (+Y side), which locates it, and one slot (−Y side), so two rods
that aren't quite parallel can't bind. Lube the rods with dry PTFE spray or silicone grease.

## Assembly
See the exploded view. Do steps 1–6 on the bench, before the plate goes on the carriage.

1. **Knob:** press an M3 nut into the knob. Screw the M3x25 fully through it and lock it with a drop of glue.
2. **Bottom bar:** screw it to the plate from the back with 2× M3x12.
3. **Motor:** fit it behind the plate with the spacer between them, using 4× M3x16.
4. **Crank:** push it onto the shaft, flush with the shaft end, and tighten the grub screw on the flat.
   Fit the crank pin: M3x12 through the sleeve into the crank.
5. **Endstop board:** fit it upside down, lever pointing down, on the two standoffs above the crank,
   with 2× M3x12.
6. **Pen holder and top bar:**
   - Set the pen holder in place with its hook column pointing up and its ledge over the crank pin.
   - Push the top bar on from the front, so the column slides into the bar's slot. The slot is open
     toward the plate.
   - Screw the top bar on from the back with 2× M3x12. These screws can't be reached once the
     plate is on the carriage.
7. **Rods:**
   - Push them down through the top bar and the pen holder into the blind holes in the bottom bar.
   - Thread the optional spring A onto a rod before it goes through the top bar.
8. **Mount:**
   - Bolt the plate to the ExtruH pen carriage (4× M3x10).
   - Lower the pen holder so a screwdriver reaches the carriage screws between the rods.
9. **Finish:**
   - Screw on the front panel (4× M3x12).
   - Slide the TPU pad into the slot in front of the pen, then screw the thumbscrew in through the
     front panel window.
10. **Switch pusher:** screw the M3x16 into the top of the hook column and lock it with the nut. Adjust
    it so the switch clicks about 1 mm before the top of the lift, with the pin roughly 50° above
    level.

## Wiring
- **Motor:** to the DLC32 **Z** driver socket. I use a TMC2209 in standalone mode at 1/16 microstepping,
  Vref 0.64 V (about 0.45 A).
  - Microstepping doesn't change heat much. Vref sets it.
  - If the motor gets too hot to touch, lower the Vref.
- **Endstop:** to the DLC32 **Z endstop** input (gpio.34).

## FluidNC
`fluidnc_dlc32_with_z.yaml` is a complete DLC32 config with the Z axis added. The Z block is the
important part:

- `steps_per_mm: 50.93`: 1/16 microstepping, and the crank pin radius is 10 mm. Z is measured in
  mm of pin arc.
- Homes upward onto the switch, then `mpos_mm: 9.8`.
- `max_rate_mm_per_min: 4000` and `acceleration_mm_per_sec2: 1200`. Tested smooth up to 5000 / 1500.

**First power-on:**
1. Remove the crank pin.
2. Jog Z by a small amount to check which way the motor turns. Z+ must turn the pin **up** on the
   switch side.
3. If it's wrong, flip the direction pin (`i2so.4:low`) or swap one motor coil.

**Setting the pen height:**
1. Home Z (`$HZ`).
2. `G0 Z1`: the crank pin is now level.
3. Loosen the thumbscrew, let the pen rest on the paper, and tighten it.

Now `Z0` = pen down (the pin drops 1 mm below the ledge, so only the holder's weight presses) and
`Z5` = pen up, about 5 mm.

Use `G0 Z5` and `G0 Z0` as the pen-up and pen-down commands in your G-code generator.

## Optional soft springs
The pen holder's weight is enough for most pens. If you want a little more pressure, print one
spring option. Fit option A **or** B, not both: they share the same space.

- **Option A, accordion:**
  - A printed zig-zag spring, threaded onto each rod.
  - Gives roughly 0.1–0.5 N with the pen down.
  - Tune it with `acc_t`, 0.45–0.6 mm.
- **Option B, leaf:**
  - Two leaves screwed onto the front corners of the pen holder top, with M3x10 into the pilot
    holes that are already there. Each one's tip presses against the top bar.
  - Gives about 0.2 N with the pen down and 0.7 N at the switch.
  - Tune it with `leaf_t`, 0.6–0.9 mm.

Keep springs soft. A normal steel spring (such as a LEGO suspension spring) stalls the pancake motor.

## Source
Parametric OpenSCAD: `stepper_pen_lift_v7.scad` and `pen_springs_v7.scad`. Choose the part
with `part=` / `sp=`, for example:

    openscad -D 'part="back"' -o v7_back.stl stepper_pen_lift_v7.scad

Useful parameters: `pen_min`/`pen_max` (pen range), `shaft_len` (motor shaft), `rod_d`,
`cage_above_paper`.

## Credits and license
- **ExtruH** by **pittance**, CC BY-SA 4.0: the plotter this is made for, and the carriage
  interface.
- **Lift concept** after geodave's "Z axis servo/stepper motor pen plotter mount for V-slot", CC BY 4.0.

This remix is released under **CC BY-SA 4.0**.
