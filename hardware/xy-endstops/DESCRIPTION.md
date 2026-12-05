# X/Y endstops + cable chains for ExtruH (MKS DLC32 / FluidNC)

**Remix of [ExtruH by pittance](ADD-LINK-TO-EXTRUH)**: an add-on for ExtruH builds that run on an
**MKS DLC32** board with FluidNC (the original ExtruH uses a different controller and has no endstops).
It adds homing switches for X and Y, and two cable chains, one along the long rails and one along the
gantry, so the pen-carriage cables never drag over the paper. Made to go with the
[stepper pen lift](ADD-LINK-TO-PEN-LIFT) (Z), but it works with any pen carriage.

> **Check which way round your machine is before printing.** These parts were made and tested on an ExtruH
> whose gantry / pen carriage is turned round compared with the ExtruH drawings. Standing at the motor end
> (where the board sits), the home corner (X0 Y0) is at the **far left**, on the idler end of the left rail,
> and the pen carriage's back plate faces the motors. The parts fit that layout as supplied.
>
> If your home corner is at the **far right** (the other hand), you need the mirror image of every printed
> part: set `mirrored = false` in the .scad and re-export (or mirror each part left-to-right in the slicer).
> Screws, T-nuts and chains stay the same. **That version is untested:** the endstop boards are real parts and
> cannot be mirrored, so on the mirrored junction A each board's lever points the other way along the board.
> Check that the X lever still lands on the flag and that the Y pusher still meets the Y lever before you
> print, and adapt the switch mounts if not.

- **Homes to the idler corner:** the gantry homes toward the idler end, the pen carriage toward the home
  gantry end (the left one, seen from the board side). Both switches ride on the gantry, so their cables join the pen-carriage bundle.
- **Bolts on:** uses the free screw holes ExtruH already has:
  - the 3 cable-clip pilots in the gantry hex plates;
  - the 2 cross-screw pilots on the pen carriage back plate;
  - the idler block's top screws;
  - the end bore of a 2020 cross rail between the motors (tap it M5), or, on a stock frame without one, the
    home rail's side slot (one drop-in T-nut).

  No drilling in the frame; at most one M5 thread tapped into the 2020's end bore.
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
| `xy_junction_a` | 1 | base on the **home** gantry hex plate (the left one, seen from the board/motor side), carries both switches |
| `xy_junction_c` | 1 | X-chain arm, out over the belts (chain 35 mm outside the rail) |
| `xy_right_a` | 1 | base on the **other** gantry hex plate |
| `xy_tray_left`, `xy_tray_middle`, `xy_tray_right` | 1 each | **tray version only** |
| `xy_junction_b_2040` + `xy_right_b_2040` (or `_2020`) | 1 each | **extrusion versions only** (rail cradles) |
| `xy_carriage_arm` | 1 | on the pen carriage back plate: Y chain moving end + the finger bar; the Y pusher screws into the bar's end. Prints on its back face (the side against the carriage) |
| `xy_x_flag` | 1 | on the idler block: the X switch hits it. Slots let it sit 8-36 mm in front of the idler screws |
| `xy_x_anchor` | 1 | X chain fixed end at the motor end, outside the home rail (the gantry never gets there): an upright ear screwed into the end of the 2020 cross rail between the motors, with the chain pad at its foot. `xy_x_anchor_side_slot` = the version for a stock frame without the cross rail (2040 side slot). Prints standing |
| `xy_x_spacer` | 1 | between the 2020's end and the anchor (side-slot version: between the 2040's side and the anchor), so the anchor clears the stand's foot. `spacer_t` default 16 |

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
| 2 | M3x10 | carriage arm to the pen carriage back plate |
| 1 | M3x16 + nut | Y pusher, into the carriage arm's bar end (the nut locks it) |
| 2 | M3 idler screws, 5 mm longer than the ones fitted (stock M3x20 → M3x25) | X flag |
| 1 | M5x30 | X anchor + spacer into the 2020 cross rail's end bore (tapped M5; M5 length = spacer_t + 14). Side-slot version instead: M5x25 + drop-in T-nut |
| 8 | M3x8 | cable chain end pieces (2 per end) |
| 4 | M3x20 | **tray:** risers to junction A / right A |
| 4 × 26 mm | 4 mm rod (steel or brass) + epoxy | **tray:** segment joints |
| 2 + 2 | M3x30 (junction B) + M3x10 (right B) | **2040/2020:** cradles to the bases |
| 4 (2040) / 2 (2020) | M5x10 + drop-in T-nut | **2040/2020:** rail to the cradles |
| ~1 m (at least ~0.75 m) + ~0.45 m | printed cable chain, 17 mm wide, end pieces with 2× M3 holes 8 mm apart | X chain, Y chain |

## Assembly
Push the gantry and pen carriage by hand. On the DLC32, `$MD` switches the motors off.

**1. Junction (home gantry end: the left one, seen from the board side)**
1. Screw `junction_a` onto the home hex plate with 3× M3x10, into the 3 small free holes. The ExtruH
   hex plate's own screw heads sit in pockets underneath.
2. Screw the **X endstop** (lever edge toward the idler end) and the **Y endstop** (lever edge toward
   the carriage) onto the standoffs, M3x10 each. Both boards are the same part, components up; the
   standoffs are placed so each lever ends up the right way round: the X lever's tip points toward the
   gantry's middle, the Y lever's tip toward the tray, where the pusher hits it.
3. Screw `junction_c` (the X-chain arm) onto junction A: 2× M3x10 from the top, heads sunk.

**2. Other gantry end:** screw `right_a` onto the other hex plate (3× M3x10).

**3a. Tray version**
1. Press the four 26 mm rod pins into the tray segments dry (the printed holes are a tight fit).
2. Set the end segments' risers (`tray_left` at the home end) onto junction A / right A and screw them down, 2× M3x20 each,
   heads sunk flush.
3. Run the pen carriage over the full Y travel. When everything is clear, take the tray off, drill the
   pin holes to 4.1 mm, roughen the pins, and epoxy the pins and joint faces on a flat surface.

**3b. 2040 / 2020 version**
1. Screw `junction_b` onto junction A (2× M3x30) and `right_b` onto right A (2× M3x10).
2. Lay the extrusion in the cradles, butting against junction B's chain pad. Fix it with M5x10 into
   drop-in T-nuts in its bottom slot(s).

**4. Pen carriage:** screw `carriage_arm` onto the carriage back plate, 2× M3x10, into the two free holes near
its top. Put the lock nut on the M3x16 pusher and self-tap it into the end of the arm's bar.

**5. Y chain** (about 45 cm):
- **Fixed end:** the straight end piece goes at the home end of the tray or rail, 2× M3x8.
- **Moving end:** the bending end piece goes under the arm's top pad, 2× M3x8.

**6. X flag:** replace the two idler-top screws nearest the gantry with screws 5 mm longer, through the flag's
slots. Leave them loose for now.

**7. X chain** (about 1 m):
1. Tap the end bore of the 2020 cross rail between the motors M5 (home side; its end is flush with the 2040's
   outer face). Spacer on the 2020's end, the anchor's ear on the spacer, its pad on the floor pointing away from
   the rail; M5x30 through both into the bore.
   *Stock ExtruH without the cross rail:* export with `anc_mount = "side_slot"`, drop an M5 T-nut into the home
   rail's outer side slot at the motor end, spacer against the rail, anchor against the spacer, M5x25.
2. **Fixed end:** the straight end piece goes on the anchor's pad, along the rail, chain leaving toward the
   idler, 2× M3x8.
3. **Moving end:** the bending end piece goes under junction C's arm.

The chain runs straight beside the rail, 35 mm outside its outer face: clear of the gantry wheels.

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
      cycle: 3
      positive_direction: false
      mpos_mm: 0
      seek_mm_per_min: 1500
      feed_mm_per_min: 150
    motor0:
      limit_neg_pin: gpio.36:low
      pulloff_mm: 2
  y:
    homing:
      cycle: 2
      positive_direction: false
      mpos_mm: 0
      seek_mm_per_min: 1500
      feed_mm_per_min: 150
    motor0:
      limit_neg_pin: gpio.35:low
      pulloff_mm: 2
```

Home Z first, as cycle 1, so the pen is up before X/Y move. On an H-bot / CoreXY, X and Y must home in
separate cycles (here Y = 2, X = 3); `homing_runs: 2` gives a fast seek and a slow second touch. Then
enable `soft_limits` with your travel.

## Source
The parametric OpenSCAD file is `xy_endstops_chains.scad`; choose `part=` and `y_rail=`. Useful parameters:
- `back_u`: carriage back plate position;
- `flag_slot`: X flag reach;
- `anc_mount`: X anchor on the 2020 cross rail's end bore (`2020_end`, default) or the 2040's side slot (`side_slot`);
- `spacer_t`: X anchor spacer thickness (default 16);
- `xchain_v`: X chain line (35 mm outside the rail), the anchor's pad reaches out to it;
- `tray_v`: segment lengths;
- `pin_d`, `pin_len`: joint pins.

The parts are drawn at ExtruH's y = 20 gantry end and exported mirrored (`hand()`, `mirrored = true`), because
the home end of the machine they were made for is ExtruH's mirrored end; the switch boards are placed so the
real board fits. `mirrored = false` gives the other hand (untested, see the note at the top).

The renders (`render/`) use ExtruH's own `hbot_010.scad`. Put it in `hardware/extruh/` to rebuild them.

## Credits and license
- **ExtruH** by **pittance**, CC BY-SA 4.0: the plotter, and the geometry used for the fit and the renders.
- **Cable chain:** add the chain's author and link here (ADD-LINK-TO-CHAIN).

This remix is released under **CC BY-SA 4.0**.
