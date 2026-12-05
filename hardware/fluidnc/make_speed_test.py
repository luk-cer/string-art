"""Speed / acceleration test for the plotter: writes speed_test_<n>.gcode, one file per level.

Each level:
  1. acceleration is NOT set here (read-only at run time in FluidNC): put the level's value in the config's
     acceleration_mm_per_sec2 for X and Y, upload, restart, $H, then run the file,
  2. draws a 10 mm reference cross slowly (F1000),
  3. pen up: 40 hard moves over the whole bed at the test feed (long runs, short zigzags, reversals),
  4. comes back slowly and draws the cross again: lands on the first one = no lost steps,
  5. draws a zigzag next to the cross, pen down, at the test feed (line quality).
Crosses sit in a 3 x 2 grid inside X40..230 / Y30..160 (an A4 sheet taped past the park strip).

python make_speed_test.py  -> speed_test_1.gcode .. speed_test_6.gcode
"""
import random

# (feed, accel); levels 7-8 need max_rate_mm_per_min raised to their feed in the config.
# Levels 2 and 4 were skipped on the first run (below the proven 10000 / 1500), so 7 and 8 use their spots.
LEVELS = [(3000, 1500), (5000, 1500), (5000, 3000), (8000, 3000), (10000, 3000), (10000, 5000),
          (15000, 5000), (20000, 5000)]
SPOTS = [(60, 60), (130, 60), (200, 60), (60, 130), (130, 130), (200, 130), (130, 60), (60, 130)]
AREA = (40, 10, 480, 320)      # stress moves stay inside (soft limits 515 x 330)
SLOW = 1000
UP, DOWN = "G0 Z5", "G0 Z0"


def cross(x, y):
    return [UP, f"G1 X{x - 5:.2f} Y{y:.2f} F{SLOW}", DOWN, f"G1 X{x + 5:.2f} Y{y:.2f} F{SLOW}", UP,
            f"G1 X{x:.2f} Y{y - 5:.2f} F{SLOW}", DOWN, f"G1 X{x:.2f} Y{y + 5:.2f} F{SLOW}", UP]


def level(n, feed, acc):
    x, y = SPOTS[n - 1]
    rnd = random.Random(n)
    g = [f"; speed test level {n}: F{feed}; needs X/Y acceleration_mm_per_sec2 = {acc} in the config", "G21", "G90", UP]
    g += cross(x, y)
    # stress, pen up
    x0, y0, x1, y1 = AREA
    for i in range(40):
        k = i % 4
        if k == 0:      # long X run
            p = (x1 if i % 8 == 0 else x0, rnd.uniform(y0, y1))
        elif k == 1:    # long Y run
            p = (rnd.uniform(x0, x1), y1 if i % 8 == 1 else y0)
        elif k == 2:    # diagonal anywhere
            p = (rnd.uniform(x0, x1), rnd.uniform(y0, y1))
        else:           # short reversals: zigzag of 6 x 5 mm
            cx, cy = rnd.uniform(x0 + 20, x1 - 20), rnd.uniform(y0 + 20, y1 - 20)
            for j in range(6):
                g.append(f"G1 X{cx + (5 if j % 2 else -5):.2f} Y{cy + j:.2f} F{feed}")
            continue
        g.append(f"G1 X{p[0]:.2f} Y{p[1]:.2f} F{feed}")
    g += cross(x, y)
    # line quality: zigzag pen down at the test feed, right of the cross
    zx, zy = x + 10, y - 12
    g += [f"G1 X{zx:.2f} Y{zy:.2f} F{SLOW}", DOWN]
    for j in range(1, 7):
        g.append(f"G1 X{zx + (20 if j % 2 else 0):.2f} Y{zy + 4 * j:.2f} F{feed}")
    g += [UP, f"G1 X10 Y10 F{SLOW}"]
    return g


if __name__ == "__main__":
    for n, (f, a) in enumerate(LEVELS, 1):
        with open(f"speed_test_{n}.gcode", "w") as fh:
            fh.write("\n".join(level(n, f, a)) + "\n")
        print(f"speed_test_{n}.gcode  F{f} accel {a}")
