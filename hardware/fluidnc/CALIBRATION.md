# Bring-up and calibration: ExtruH + DLC32 + FluidNC (switch homing)

Config: `config_dlc32_extruh.yaml`. Work through the steps in order; each one only relies on the ones
before it. Commands go in any FluidNC console (WebUI terminal, a serial terminal, UGS...).

**Stop buttons:** `!` = feed hold (stops at once), `Ctrl-X` = reset. Keep a hand near the power switch
for the first homing. `$MD` = motors off (move things by hand), `$ME` = motors on.

Machine directions (standing at the motor end, where the board is):
- **X0** = idler end (far end), **X+** = gantry moves toward the motors (toward you).
- **Y0** = left rail, **Y+** = pen carriage moves toward the right rail.
- Home = X0 Y0, the far-left corner.

---

## 1. Drivers and current (power off)
- Microstepping: X and Y drivers must be **the same**; 1/16 = MS1 and MS2 both high (jumpers on). The
  config assumes 1/16 (80 steps/mm). If you had them set for UART addresses (X: both low = 1/8,
  Y: MS1 high = 1/32), set both to 1/16 now. Step 7 checks it anyway.
- Vref (TMC2209, 0.11 ohm sense): current = Vref x 0.71.
  - X / Y (17HS8401, rated 1.7 A): **Vref 1.2-1.4 V** (0.85-1.0 A). Plenty for a pen plotter, stays cool.
  - Z pancake: keep the tested **0.64 V** (about 0.45 A).

## 2. Upload the config
1. Upload `config_dlc32_extruh.yaml` (WebUI: Files / FluidNC flash). Either name it `config.yaml`, or
   keep the name and set `$Config/Filename=config_dlc32_extruh.yaml`.
2. Restart (`$Bye`, or power cycle), then `$SS`. **No `Error` / `failed` lines** = config accepted.
3. `$CD` prints the live config: check `stepstick` (not `tmc_2209`) for X and Y.

## 3. Switches (motors off: `$MD`)
1. Type `?` with nothing pressed: the status must have **no `Pn:`** (or no X/Y/Z in it).
2. Press each switch lever by hand and type `?` while holding it (or run `$Limits`, which shows the pins live):
   - X switch (on junction A, the one the X flag hits) -> `Pn:X` only.
   - Y switch (the one the carriage pusher hits) -> `Pn:Y` only.
   - Z switch (pen lift) -> `Pn:Z` only.
3. Fixes:
   - Letter shows when **not** pressed and goes away when pressed: wrong polarity. Remove `:low` from that
     pin (`gpio.36` / `gpio.35`), re-upload.
   - Wrong letter (X press shows Y): the plugs are swapped at the board; swap them.
   - Nothing at all: cable / plug orientation (signal, GND, VCC order on the board's connector).

**Do not home until all three behave.**

## 4. Directions (no homing yet)
1. Move the gantry and the carriage to the middle by hand (`$MD`), then `$ME`. If the console says
   `Alarm`, `$X` unlocks.
2. Small relative jogs, one at a time:
   - `$J=G91 X10 F600` -> the gantry must move **10 mm toward the motors**, the carriage must not move
     along the gantry.
   - `$J=G91 Y10 F600` -> the carriage must move **10 mm toward the right rail**, the gantry must not move.
3. Fixes (all in the config; H-bot / CoreXY: each move uses both motors):

| What you see | Fix |
|---|---|
| X jog moves the carriage along the gantry (and Y jog moves the gantry) | invert **one** motor: Y `direction_pin: i2so.6` -> `i2so.6:low`, then test again |
| X right, Y backwards | swap the two motors: swap the `step_pin` + `direction_pin` lines between the X and Y `stepstick` blocks |
| X backwards, Y right | swap the two motors as above **and** invert both `direction_pin`s |
| X and Y both backwards | invert both `direction_pin`s (`i2so.2:low` -> `i2so.2`, `i2so.6` -> `i2so.6:low`) |
| a single-axis jog moves diagonally | one motor isn't turning: plug, Vref, cable |

Re-upload and repeat until both jogs are right.

## 5. Switches trip in the right place (before homing)
Slow jogs toward home, watching the switch:
1. `$J=G91 Y-5 F300` repeatedly until the carriage pusher is a few mm from the Y switch, then 1 mm at a
   time, `?` after each. `Pn:Y` must appear **1-2 mm before** the carriage would touch the hex plate.
   Adjust the pusher screw (lock nut) if not.
2. Same for X: `$J=G91 X-5 F300` toward the idler, `Pn:X` 1-2 mm before the gantry would touch the idler
   block. Adjust the X flag in its slots if not.

## 6. Homing
1. `$HZ`: pen lifts until the Z switch clicks, backs off 1 mm. (Already proven.)
2. `$HY`: carriage seeks toward the left rail, touches, backs off, touches slowly, backs off 2 mm.
   Hand on reset; if it runs the wrong way or doesn't stop at the switch: `Ctrl-X` and go back to step 4/5.
3. `$HX`: same for the gantry toward the idler end.
4. `$H`: all three in order (Z, Y, X). `?` -> `MPos:0.000,0.000,...` for X and Y.
5. Repeatability: `G0 X100 Y100`, then `$H` and `G0 X100 Y100` again, 3 times. With the pen down
   (`G0 Z0`, then `G0 Z5`) at X100 Y100 each time, the dots should sit on top of each other (< 0.2 mm).

## 7. Scale (steps per mm), squareness, orientation
Pen set first (step 9 can be done before this), paper taped down with its edge at least 25 mm from the
home end (X0): the first 25 mm is the park strip, where the pen waits.
1. Run `calib_scale.gcode`: a 200 x 150 mm rectangle at X30 Y20 with both diagonals, 10 mm ticks and
   arrows marked X and Y.
2. Measure with a steel ruler, edge to edge on the line centres:
   - bottom edge (along the X arrow) -> should be **200.0**
   - left edge (along the Y arrow) -> should be **150.0**
   - the two diagonals -> both **250.0**
3. Scale: `new steps_per_mm = 80 x 200 / measured` (X), `80 x 150 / measured` (Y).
   - About half or double (100 / 400 mm): microstepping differs from 1/16 (step 1), fix that rather
     than the number.
   - Within 1-2 %: belt tension / pulley; put the corrected value in. Put the new number in the config
     and draw again.
4. Diagonals differ by more than ~1 mm: the gantry isn't square to the rails. Loosen the gantry's
   rail brackets on one side, square it (equal diagonals), tighten, draw again.
5. Orientation: the arrows show which way +X and +Y run on the paper. If the picture comes out mirrored,
   fix it in the G-code generator (`flip_y` in `plotter/gcode.py`'s settings), not in the machine.

## 8. Travel and soft limits
1. `$H`, then jog out slowly (`$J=G91 X50 F1500`, then smaller steps) until the gantry is **5 mm**
   before it would hit anything at the motor end (motor mounts, X anchor, the DLC32 case). `?` -> note X.
2. Same for Y toward the right rail (carriage 5 mm before the right hex plate). Note Y.
3. In the config: `max_travel_mm` = those values, `soft_limits: true` for X and Y. Upload, restart, `$H`.
4. In the plotter profile (UI: Machine X / Y travel, or `plotter/gcode.py`): `machine_x_mm` / `machine_y_mm` = the same
   values (the generator checks drawings fit). (Measured: 515 x 330.)
5. Optional, once all is proven: `hard_limits: true` on X and Y (any switch hit during a job = alarm stop).

## 9. Pen (Z)
From the config notes (pen lift v7):
1. `$H` (pen up). `G0 Z1` = crank pin level.
2. Loosen the pen clamp, let the pen touch the paper, clamp it **at Z1**.
3. `G0 Z0` = pen down (the hook leaves the pin, only the springs press). `G0 Z5` = pen up: check the tip
   clears the paper by a few mm.
4. Dot test: `G0 X50 Y50`, `G0 Z0`, `G0 Z5`, repeat at a few places: dots round and the same size =
   pressure OK. Faint: lower the pen 0.5 mm in the clamp; blobby or tearing: softer spring / raise it.

## 10. Park strip
The G-code generator keeps X 0..25 mm (the home end) free of paper and parks the pen there, up, at X10 Y10:
at the end of every plot and at each M0 pause (it returns to the stroke afterwards). Tape the paper past
X25: drawings are placed past the strip automatically (`offset_x` = 0 means the paper's edge is at the
strip's end; raise it to move the drawing further). Change the strip with Park strip / Park X / Park Y in
the UI profile.

**Placing the paper:** every plot also gets `plot_corners.gcode` (UI: "Paper corners" link next to
G-code). Run it first on the bare bed (or on strips of masking tape): it draws an L at each corner of
where the paper must lie. Then tape the paper with its corners in the Ls and run the plot.

**Plotter panel (UI sidebar):** with "connected" ticked the UI talks to the board over WiFi (address
192.168.50.175): Home, Paper corners, Test, Plot (each uploads its file to the SD card as
`ui_*.gcode` when it changed, then runs it), Pen up, Pause / Resume, Stop (hold, reset, pen up).
Speed presets re-make the current G-code at once; "quick lifts" = full lift, no dwell. (A short hop to
Z3 did not lift the pen: the crank pin doesn't reach the hook. Measure the real clearance height
before setting "Short hop".) Test patterns: Surface = zigzag rows (pen down all along: pale bits = the
pen loses contact, e.g. floor defects with no board) and dash rows (a short hop in every gap: joined
dashes = the hop drags) over the whole sheet. Pen speed = one column per speed (hatch, 10 short strokes, circle);
pick the fastest column whose hatch is even and whose short strokes all start cleanly, then go one
step slower.

## 11. First real plot
Slow first: `draw_feed` 1000-1500 mm/min, acceleration as configured (1500). Raise once lines are clean.

---
Bring-up log, 2026-12-05 (steps 1-6 done):
- Z: new cable reversed one coil -> `direction_pin: i2so.4:low`. Z switch GND crimp was loose (homing ran
  past it). The crank has no stop, so after power-off it can sit past the switch: Z seek raised to one
  full turn (`seek_scaler: 4.0`, 64 mm) so `$H` works from any angle. `after_homing` move removed (it
  also ran after `$HX`/`$HY` and pushed an unhomed crank past the switch).
- X/Y: X jog ran toward the switch, Y was right -> motors swapped + both directions inverted (X now
  i2so.5/6:low, Y i2so.1/2).
- X switch: a washer shorted the switch board (board browned out while released). Flag moved ~4 mm
  toward the switch; trips ~4 mm before the idler. Y trips ~1 mm before the hex plate.
- `$H` (Z, Y, X) works. Pencil clamped at Z1, ~1-2 mm clear at Z5.
- Pen: dots were too faint to see with a pencil; 10 mm lines at three places all drew fine.
- Scale (step 7): at 80 steps/mm the 200 x 150 rectangle measured 200.7 x 150.5, diagonals 251 / 251
  (square). 79.72 for X and Y -> redraw measured 200 x 150, diagonals 250 / 250.
- Travel (step 8): X 515, Y 330, soft limits on; plotter profile machine_x_mm / machine_y_mm = 515 / 330.
- Speed (`make_speed_test.py`: reference cross, 40 hard pen-up moves, cross again + zigzag at speed):
  no lost steps and clean zigzags at 5000/3000, 10000/3000, 10000/5000 and 15000/5000 (feed / accel);
  belts vibrate at 15000. Set max rate 12000, accel 4000; plotter profile draw_feed 3000 (ink pens: raise
  only while lines stay solid). Redo after tensioning the belts (levels 7-8 = 15000 / 20000).

- 2026-12-06: motors went limp after every move (X/Y gantry free, Z crank turned back by the springs, so
  Z lost its position and pen heights made no sense). Not idle_ms (255 / 0 / 10000000 all the same, and
  v4.1.1's `idle_disable: false` didn't help either): the shared EN line `i2so.0` ended up "disabled" after
  each move. Fix: `shared_stepper_disable_pin: NO_PIN` (drivers always enabled; `$MD` no longer frees
  them, power off to move by hand). Firmware updated to FluidNC v4.1.1 (flash backup of v4.0.0 kept
  outside the repo). The first Z pancake died (clicked, no torque); the spare is fitted.
- Board panics during homing happened without USB and not with USB plugged in: suspect the 24 V supply /
  its connector; recheck if it recurs.

Record the final numbers here:

| | value |
|---|---|
| X steps_per_mm | 79.72 |
| Y steps_per_mm | 79.72 |
| X max_travel_mm | 515 (~7 mm short of the motor end, checked at Y10 and Y330) |
| Y max_travel_mm | 330 (~7 mm short of the right hex plate) |
| X / Y max rate / accel | 12000 mm/min / 4000 mm/s2 |
| draw_feed (profile) | 3000 mm/min |
| X / Y Vref | 1.15 V (~0.82 A) |
| Z Vref | 0.64 V (~0.45 A) |
