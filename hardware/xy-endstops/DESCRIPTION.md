# X/Y endstops + cable chains for ExtruH (MKS DLC32 / FluidNC)

**Remix of [ExtruH by pittance](ADD-LINK-TO-EXTRUH)**: an add-on for ExtruH builds that run on an
**MKS DLC32** board with FluidNC (the original ExtruH uses a different controller and has no endstops).
It adds homing switches for X and Y, and two cable chains, one along the long rails and one along the
gantry, so the pen-carriage cables never drag over the paper. Made to go with the
[stepper pen lift](ADD-LINK-TO-PEN-LIFT) (Z), but it works with any pen carriage.

- **Homes to the idler corner:** the gantry homes toward the idler end, the pen carriage toward the left
  gantry end. Both switches ride on the gantry, so their cables join the pen-carriage bundle.
- **Bolts on:** uses the free screw holes ExtruH already has:
  - the 3 cable-clip pilots in the gantry hex plates;
  - the 2 cross-screw pilots on the pen carriage back plate;
  - the idler block's top screws;
  - the rail end hole.

  No drilling into the frame.
- **Prints without supports:** every piece is cut flat, and the pieces screw together with sunk M3
  screws (no bosses).
- **Three ways to carry the Y chain**, set with `y_rail` in the .scad:

| `y_rail` | Y chain lies on | added to the gantry |
|---|---|---|
| `tray` (default) | a printed U-channel tray: 3 segments, pinned with 4 mm rod + epoxy | ~0.13 kg |
| `2040` | a spare 2040 extrusion, 500 mm, on two printed cradles | ~0.5 kg |
| `2020` | a spare 2020 extrusion, 500 mm, on two printed cradles | ~0.3 kg |

## Parts to print (PETG or ASA, 0.2 mm, 3-4 walls, 30-40 % infill, no supports)
| file | qty | where |
|---|---|---|
| `xy_junction_a` | 1 | base on the **left** gantry hex plate, carries both switches |
| `xy_junction_c` | 1 | X-chain arm, out over the belts |
| `xy_right_a` | 1 | base on the **right** gantry hex plate |
| `xy_tray_left`, `xy_tray_middle`, `xy_tray_right` | 1 each | **tray version only** |
| `xy_junction_b_2040` + `xy_right_b_2040` (or `_2020`) | 1 each | **extrusion versions only** (rail cradles) |
| `xy_carriage_arm` | 1 | on the pen carriage back plate: Y chain moving end + the finger bar. Prints on its back face (the side against the carriage) |
| `xy_y_hook` | 1 | the Y pusher tip: straight piece butted flat on the end of the arm's bar, 1× M3x20 through the bar (glue it too if it wiggles) |
| `xy_x_flag` | 1 | on the idler block: the X switch hits it. Slots let it sit 8-36 mm in front of the idler screws |
| `xy_x_anchor` | 1 | X chain fixed end at the motor end of the left rail |
| `xy_x_spacer` | 1 | spacer between the rail end and the anchor, if the stand's foot sticks out past the rail end. Set `spacer_t` = how far the foot sticks out from the leg + 1 mm (default 16) |
| `xy_x_anchor_idler` | (1) | the same, mirrored, for the **idler end**: use it if your X motor sits right at the rail end (stock ExtruH), so the motor-end hole can't be reached |

Ready-made plates for a 220 × 220 bed (Creality K1C):
- `xy_plate1_k1c_<tray|2040|2020>`
- `xy_plate2_k1c`

Use PETG or ASA, not PLA, for the tray: PLA slowly sags under a constant load.

## Hardware
| qty | item | for |
|---|---|---|
| 2 | mechanical endstop board (the RAMPS-style one that ships with the DLC32) + cable | X, Y |
| 8 | M3x10 | junction A + right A to the hex plates (3 + 3), junction C to A (2) |
| 4 | M3x10 | endstop boards (self-tapped into the standoffs) |
| 2 | M3x12 | carriage arm to the pen carriage back plate |
| 1 | M3x16 + nut | Y pusher (the nut locks it) |
| 1 | M3x20 | Y hook onto the carriage arm's bar |
| 2 | M3 idler screws, 5 mm longer than the ones fitted (stock M3x20 → M3x25) | X flag |
| 1 | M5x10 (M5x30 with the 16 mm spacer) + M5 tap | X anchor into the rail end hole |
| 8 | M3x8 | cable chain end pieces (2 per end) |
| 4 | M3x20 | **tray:** risers to junction A / right A |
| 4 × 26 mm | 4 mm rod (steel or brass) + epoxy | **tray:** segment joints |
| 2 + 2 | M3x30 (junction B) + M3x10 (right B) | **2040/2020:** cradles to the bases |
| 4 (2040) / 2 (2020) | M5x10 + drop-in T-nut | **2040/2020:** rail to the cradles |
| ~1 m + ~0.45 m | printed cable chain, 17 mm wide, end pieces with 2× M3 holes 8 mm apart | X chain, Y chain |

## Assembly
Push the gantry and pen carriage by hand. On the DLC32, `$MD` switches the motors off.

**1. Junction (left gantry end)**
1. Screw `junction_a` onto the left hex plate with 3× M3x10, into the 3 small free holes. The ExtruH
   hex plate's own screw heads sit in pockets underneath.
2. Screw the **X endstop** (lever pointing toward the idler end) and the **Y endstop** (lever pointing
   along the gantry) onto the standoffs, M3x10 each. Both boards are the same part, components up; the
   standoffs are placed so each lever ends up the right way round (the Y lever's tip points toward the
   idler end, where the pusher hits it).
3. Screw `junction_c` (the X-chain arm) onto junction A: 2× M3x10 from the top, heads sunk.

**2. Right gantry end:** screw `right_a` onto the right hex plate (3× M3x10).

**3a. Tray version**
1. Press the four 26 mm rod pins into the tray segments dry (the printed holes are a tight fit).
2. Set the left and right segments' risers onto junction A / right A and screw them down, 2× M3x20 each,
   heads sunk flush.
3. Run the pen carriage over the full Y travel. When everything is clear, take the tray off, drill the
   pin holes to 4.1 mm, roughen the pins, and epoxy the pins and joint faces on a flat surface.

**3b. 2040 / 2020 version**
1. Screw `junction_b` onto junction A (2× M3x30) and `right_b` onto right A (2× M3x10).
2. Lay the extrusion in the cradles, butting against junction B's chain pad. Fix it with M5x10 into
   drop-in T-nuts in its bottom slot(s).

**4. Pen carriage:** screw `carriage_arm` onto the carriage back plate, 2× M3x12, into the two free holes near
its top. Screw `y_hook` onto the end of the arm's bar (it points toward the carriage's front) with 1× M3x20 from the bar's outer face, head sunk. Screw the M3x16 pusher + nut into the hook's tip.

**5. Y chain** (about 45 cm):
- **Fixed end:** the straight end piece goes at the left end of the tray or rail, 2× M3x8.
- **Moving end:** the bending end piece goes under the arm's top pad, 2× M3x8.

**6. X flag:** replace the two idler-top screws nearest the gantry with screws 5 mm longer, through the flag's
slots. Leave them loose for now.

**7. X chain** (about 1 m):
1. Tap the left long rail's end hole M5 and screw on the anchor with M5x10 (with the spacer: M5 × 10 + spacer thickness, e.g. M5x30 for 16 mm): `x_anchor` at the motor end, or
   `x_anchor_idler` at the idler end if the X motor sits right at the motor end.
2. **Fixed end:** the straight end piece goes on the anchor's floor pad.
3. **Moving end:** the bending end piece goes under junction C's arm.

The chain lies on the table or floor beside the rail, outside the idler and motor blocks.

**8. Set the switches** (motors off, push by hand):
- **X:** slide the flag so the X switch clicks **1-2 mm before** the gantry touches the idler block, then
  tighten the flag.
- **Y:** turn the pusher screw so the Y switch clicks 1-2 mm before the pen carriage touches the hex
  plate, then lock the nut.

**9. Wiring:**
- **Cables:** run both switch cables and the pen carriage's cables through the chains to the board.
- **X switch:** DLC32 **X limit** (gpio.36).
- **Y switch:** DLC32 **Y limit** (gpio.35).

## FluidNC
Homing runs toward the idler corner (negative X and Y). The lever travel is only about 2 mm, so the
**seek speed must be slow**: at 16000 mm/min the gantry needs about 24 mm to stop.

```yaml
  x:
    homing:
      cycle: 2
      positive_direction: false
      mpos_mm: 0
      seek_mm_per_min: 1500
      feed_mm_per_min: 300
    motor0:
      limit_neg_pin: gpio.36:low
      pulloff_mm: 2
  y:
    homing:
      cycle: 2
      positive_direction: false
      mpos_mm: 0
      seek_mm_per_min: 1500
      feed_mm_per_min: 300
    motor0:
      limit_neg_pin: gpio.35:low
      pulloff_mm: 2
```

Home Z first, as cycle 1, so the pen is up before X/Y move. Then enable `soft_limits` with your travel.

## Source
The parametric OpenSCAD file is `xy_endstops_chains.scad`; choose `part=` and `y_rail=`. Useful parameters:
- `back_u`: carriage back plate position;
- `flag_slot`: X flag reach;
- `spacer_t`: X anchor spacer thickness (foot overhang past the rail end + 1 mm, 0 = none);
- `tray_v`: segment lengths;
- `pin_d`, `pin_len`: joint pins.

The renders (`render/`) use ExtruH's own `hbot_010.scad`. Put it in `hardware/extruh/` to rebuild them.

## Credits and license
- **ExtruH** by **pittance**, CC BY-SA 4.0: the plotter, and the geometry used for the fit and the renders.
- **Cable chain:** add the chain's author and link here (ADD-LINK-TO-CHAIN).

This remix is released under **CC BY-SA 4.0**.
