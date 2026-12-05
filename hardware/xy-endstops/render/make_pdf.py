"""LEGO-style assembly PDF for the X/Y endstops + cable chains. Run after build_renders.sh and the step
renders (build_steps.sh). Screws are drawn 1:1 - print at 100 % (no 'fit to page')."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.image as mpimg
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle, FancyBboxPatch
import os

R = "../out/renders"; S = "../out/steps"; OUT = "../out/xy_endstops_assembly.pdf"
PV = "../out/pdf_pages"; os.makedirs(PV, exist_ok=True)
_pg = [0]
def save(pdf, fig):
    _pg[0] += 1; pdf.savefig(fig)
    try: fig.savefig(f"{PV}/page_{_pg[0]:02d}.png", dpi=60)       # preview; skipped if open in a viewer
    except OSError: print(f"page_{_pg[0]:02d}.png is open elsewhere, preview not updated")
    plt.close(fig)
W, H = 297, 210                                   # A4 landscape, mm
MM = 1 / 25.4

STEPS = [
    (1, "Junction A onto the home (LEFT, seen from the board) gantry hex plate", [("junction_a", 1)], [("M3x10", 3, 10, 3)],
     "Into the 3 small free holes of the hex plate. Its own screw heads sit in pockets underneath."),
    (2, "Endstop boards", [("board", 2)], [("M3x10", 3, 10, 4)],
     "Same board twice, components up.  X: lever edge toward the idler end, tip toward the gantry middle.\nY: lever edge toward the carriage, tip toward the tray.  Self-tap into the standoffs."),
    (3, "X-chain arm (junction C)", [("junction_c", 1)], [("M3x10", 3, 10, 2)], "Heads sink flush."),
    (4, "Right A onto the RIGHT gantry hex plate", [("right_a", 1)], [("M3x10", 3, 10, 3)], ""),
    (5, "Pin the tray segments together", [("tray", 1), ("pin", 4)], [],
     "4 mm rod, 26 mm. Dry fit now; after the test run drill 4.1 mm and epoxy (step 12)."),
    (6, "Tray onto junction A and right A", [], [("M3x20", 3, 20, 4)], "Heads sink flush in the risers."),
    (7, "Carriage arm onto the pen carriage back plate", [("carriage_arm", 1)], [("M3x10", 3, 10, 2), ("M3x16", 3, 16, 1)],
     "M3x10 into the 2 free holes near the top.  M3x16 + lock nut = Y pusher, self-tapped into the end of the bar."),
    (8, "Y chain (~45 cm)", [("chain_end", 2)], [("M3x8", 3, 8, 4)],
     "Straight end piece on the tray floor, bending end piece under the arm."),
    (9, "X flag on the idler block", [("x_flag", 1)], [("M3x25", 3, 25, 2)],
     "Replace the 2 idler-top screws nearest the gantry. Leave loose until step 12."),
    (10, "Spacer + X anchor + X chain fixed end", [("x_spacer", 1), ("x_anchor", 1), ("chain_end", 1)], [("M5x30", 5, 30, 1), ("M3x8", 3, 8, 2)],
     "Motor end, home side: tap the end bore of the 2020 cross rail M5. Spacer on its end, anchor on the spacer, pad on the floor\npointing away from the rail, M5x30 through both. Chain end piece on the pad, chain toward the idler. (No cross rail: see DESCRIPTION.)"),
    (11, "X chain moving end (~1 m chain)", [("chain_end", 1)], [("M3x8", 3, 8, 2)],
     "Bending end piece under the X arm (junction C). The chain runs straight beside the rail to the anchor."),
]
ICON_NAME = {"junction_a": "junction A", "junction_c": "junction C", "right_a": "right A", "tray": "tray (3)",
             "carriage_arm": "carriage arm", "x_spacer": "anchor spacer", "x_flag": "X flag", "x_anchor": "X anchor", "board": "endstop board",
             "chain_end": "chain end piece", "pin": "4 mm rod 26"}


def page():
    fig = plt.figure(figsize=(W * MM, H * MM))
    return fig


def mm_axes(fig, x, y, w, h):
    """axes whose data units are millimetres on paper (x, y = lower-left corner in mm)"""
    ax = fig.add_axes([x / W, y / H, w / W, h / H])
    ax.set_xlim(0, w); ax.set_ylim(0, h); ax.axis("off")
    return ax


def screw(ax, x, y, d, L, label, n):
    """1:1 socket head screw lying horizontally, head at x"""
    hd, hh = (5.5, 3) if d == 3 else (8.5, 5)
    ax.add_patch(Rectangle((x, y - hd / 2), hh, hd, fc="0.55", ec="k", lw=0.6))
    ax.add_patch(Rectangle((x + hh, y - d / 2), L, d, fc="0.8", ec="k", lw=0.6))
    for t in range(int(L / 0.5)):
        xx = x + hh + 0.5 * t
        ax.plot([xx, xx + 0.25], [y - d / 2, y + d / 2], color="0.45", lw=0.25)
    ax.text(x + hh + L + 3, y, f"{n}x", fontsize=13, weight="bold", va="center")
    ax.text(x, y - hd / 2 - 2.5, label, fontsize=8, va="top")


def parts_box(fig, parts, screws):
    n = len(parts) + len(screws)
    if n == 0:
        return
    h = 8 + 30 * len(parts) + 16 * len(screws)
    ax = mm_axes(fig, 8, H - 28 - h, 82, h)
    ax.add_patch(FancyBboxPatch((1, 1), 80, h - 2, boxstyle="round,pad=0,rounding_size=4", fc="#eef3ff", ec="#6a7fb5", lw=1.2))
    y = h - 6
    for name, k in parts:
        img = mpimg.imread(f"{S}/icon_{name}.png")
        iax = fig.add_axes([12 / W, (H - 28 - h + y - 27) / H, 44 / W, 26 / H]); iax.imshow(img); iax.axis("off")
        ax.text(62, y - 13, f"{k}x", fontsize=15, weight="bold", va="center")
        ax.text(62, y - 21, ICON_NAME[name], fontsize=7, va="top", color="0.3")
        y -= 30
    for label, d, L, k in screws:
        screw(ax, 6, y - 7, d, L, label + "  (1:1)", k)
        y -= 16


def step_page(pdf, num, title, parts, screws, note):
    fig = page()
    t = mm_axes(fig, 0, 0, W, H)
    t.text(8, H - 8, str(num), fontsize=44, weight="bold", va="top", color="#203060")
    t.text(32, H - 12, title, fontsize=15, weight="bold", va="top")
    if note:
        t.text(32, H - 21, note, fontsize=9.5, va="top", color="0.25")
    parts_box(fig, parts, screws)
    img = mpimg.imread(f"{S}/step_{num:02d}.png")
    ax = fig.add_axes([95 / W, 8 / H, 196 / W, 165 / H]); ax.imshow(img); ax.axis("off")
    t.text(W - 6, 4, f"X/Y endstops + cable chains for ExtruH  -  {num}", fontsize=7, ha="right", color="0.5")
    save(pdf, fig)


with PdfPages(OUT) as pdf:
    # cover
    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(10, H - 12, "X/Y endstops + cable chains", fontsize=26, weight="bold", va="top", color="#203060")
    t.text(10, H - 26, "for the ExtruH pen plotter  -  MKS DLC32 / FluidNC  -  tray version", fontsize=12, va="top")
    ax = fig.add_axes([0.02, 0.06, 0.96, 0.66]); ax.imshow(mpimg.imread(f"{R}/01_overview_tray.png")); ax.axis("off")
    t.add_patch(FancyBboxPatch((10, H - 52), 150, 17, boxstyle="round,pad=0,rounding_size=3", fc="#fff3d6", ec="#d08a00", lw=1.2))
    t.text(14, H - 38.5, "Check which way round your machine is first (page 2).", fontsize=10, weight="bold", va="top", color="#8a5a00")
    t.text(14, H - 44.5, "Made for: home corner far LEFT, seen from the motor end. Far RIGHT = mirror the parts.", fontsize=8.5, va="top", color="#8a5a00")
    t.text(W - 8, 6, "Print this PDF at 100 % (screws are drawn 1:1).   Remix of ExtruH by pittance, CC BY-SA 4.0",
           fontsize=8, ha="right", color="0.4")
    save(pdf, fig)


    # orientation page
    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(10, H - 10, "Which way round is your machine?", fontsize=22, weight="bold", va="top", color="#203060")
    lines = [("These parts were made and tested on an ExtruH whose gantry / pen carriage is turned round", False),
             ("compared with the ExtruH drawings. Stand at the motor end (where the DLC32 board sits) and look along the machine:", False),
             ("", False),
             ("Home corner (X0 Y0) far LEFT, at the idler end; pen carriage back plate facing the motors", True),
             ("    ->  print the parts as supplied. This is the build shown in this PDF.", False),
             ("", False),
             ("Home corner far RIGHT (the other hand)", True),
             ("    ->  you need the mirror image of every printed part:", False),
             ("         set  mirrored = false  in xy_endstops_chains.scad and re-export,", False),
             ("         or mirror each part left-to-right in the slicer (same screws, T-nuts and chains).", False),
             ("    ->  every picture in this PDF is then mirrored left-to-right too.", False),
             ("    !!  Untested: the endstop boards are real parts and cannot be mirrored. On the mirrored junction A each board's", False),
             ("         lever points the other way along the board. Before printing, check that the X lever still lands on the", False),
             ("         X flag and that the Y pusher still meets the Y lever, and adapt the switch mounts if they don't.", False)]
    for i, (l, b) in enumerate(lines):
        t.text(14, H - 30 - i * 7, l, fontsize=10 if b else 9.5, weight="bold" if b else "normal", va="top",
               color="#203060" if b else "0.15")
    ax = fig.add_axes([0.55, 0.04, 0.42, 0.36]); ax.imshow(mpimg.imread(f"{R}/01_overview_tray.png")); ax.axis("off")
    t.text(W - 8, 4, "the build these parts fit (home corner far left from the motor end)", fontsize=7, ha="right", color="0.5")
    save(pdf, fig)

    # inventory
    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(10, H - 10, "What you need", fontsize=22, weight="bold", va="top", color="#203060")
    inv = [("junction_a", 1), ("junction_c", 1), ("right_a", 1), ("tray", 1), ("carriage_arm", 1),
           ("x_flag", 1), ("x_anchor", 1), ("x_spacer", 1), ("board", 2), ("chain_end", 4), ("pin", 4)]
    for i, (name, k) in enumerate(inv):
        cx, cy = 10 + (i % 5) * 38, H - 62 - (i // 5) * 40
        iax = fig.add_axes([cx / W, cy / H, 34 / W, 27 / H]); iax.imshow(mpimg.imread(f"{S}/icon_{name}.png")); iax.axis("off")
        t.text(cx + 1, cy - 2, f"{k}x  {ICON_NAME[name]}", fontsize=8, va="top")
    sax = mm_axes(fig, 200, 20, 95, 170)
    sax.text(0, 166, "Screws (1:1)", fontsize=11, weight="bold", va="top")
    for j, (lab, d, L, k) in enumerate([("M3x8", 3, 8, 8), ("M3x10", 3, 10, 14), ("M3x16 + nut", 3, 16, 1),
                                         ("M3x20", 3, 20, 4), ("M3x25", 3, 25, 2), ("M5x30", 5, 30, 1)]):
        screw(sax, 2, 150 - j * 19, d, L, lab, k)
    t.text(10, 22, "Also: ~1 m (at least ~75 cm) + ~45 cm printed cable chain (17 mm wide), epoxy, 2.5 mm hex key.",
           fontsize=9, va="top")
    save(pdf, fig)

    for s in STEPS:
        step_page(pdf, *s)

    # 12: set the switches + wiring
    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(8, H - 8, "12", fontsize=44, weight="bold", va="top", color="#203060")
    t.text(36, H - 12, "Set the switches, wire, glue", fontsize=15, weight="bold", va="top")
    lines = ["Motors off ($MD), push by hand:",
             "  X: slide the flag so the switch clicks 1-2 mm before the gantry touches the idler block, tighten.",
             "  Y: turn the pusher so the switch clicks 1-2 mm before the carriage touches the hex plate, lock the nut.",
             "Wire X -> DLC32 X limit (gpio.36), Y -> Y limit (gpio.35); cables through the chains.",
             "Run the whole X and Y travel by hand. Then take the tray off, drill the pin holes 4.1 mm,",
             "roughen the pins and epoxy pins + joint faces on a flat surface.",
             "FluidNC: home Z first (cycle 1), then Y (cycle 2), then X (cycle 3), seek 1500 / feed 150 mm/min (see DESCRIPTION)."]
    for i, l in enumerate(lines):
        t.text(36, H - 24 - i * 6.5, l, fontsize=9.5, va="top")
    ax = fig.add_axes([0.25, 0.03, 0.72, 0.5]); ax.imshow(mpimg.imread(f"{R}/04_x_home_flag.png")); ax.axis("off")
    save(pdf, fig)

    # option page
    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(10, H - 10, "Option: 2040 / 2020 extrusion instead of the tray", fontsize=17, weight="bold", va="top", color="#203060")
    t.text(10, H - 22, "Print junction B + right B for your extrusion instead of the 3 tray segments (steps 5-6):\n"
           "junction B onto junction A with 2x M3x30, right B onto right A with 2x M3x10 (heads sunk);\n"
           "lay the 500 mm extrusion in the cradles against junction B's chain pad; M5x10 + drop-in T-nuts\n"
           "(2040: 4, 2020: 2). The Y chain's fixed end screws onto junction B's pad.", fontsize=9.5, va="top")
    ax = fig.add_axes([0.03, 0.03, 0.46, 0.62]); ax.imshow(mpimg.imread(f"{R}/09_left_end_2040.png")); ax.axis("off")
    ax = fig.add_axes([0.51, 0.03, 0.46, 0.62]); ax.imshow(mpimg.imread(f"{R}/07_overview_2040.png")); ax.axis("off")
    save(pdf, fig)
print(OUT)
