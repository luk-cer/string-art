"""LEGO-style assembly PDF for the stepper pen lift v7. Run after build_renders.sh and the step
renders (build_steps.sh). Screws are drawn 1:1 - print at 100 % (no 'fit to page')."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.image as mpimg
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle, FancyBboxPatch
import os

R = "../printables/images"; S = "../out/steps"; OUT = "../out/pen_lift_v7_assembly.pdf"
PV = "../out/pdf_pages"; os.makedirs(PV, exist_ok=True)
_pg = [0]
def save(pdf, fig):
    _pg[0] += 1; pdf.savefig(fig); fig.savefig(f"{PV}/page_{_pg[0]:02d}.png", dpi=60); plt.close(fig)
W, H = 297, 210                                   # A4 landscape, mm
MM = 1 / 25.4

STEPS = [
    (1, "Thumb knob", [("knob", 1), ("nut", 1)], [("M3x25", 3, 25, 1)],
     "Press the M3 nut into the knob, screw the M3x25 fully through, lock with a drop of glue."),
    (2, "Bottom rod bar onto the back plate", [("back", 1), ("bar_bottom", 1)], [("M3x12", 3, 12, 2)],
     "Screws from the back of the plate; heads sit flush in its counterbores."),
    (3, "Motor + spacer behind the plate", [("motor", 1), ("spacer", 1)], [("M3x16", 3, 16, 4)],
     "17HS4023 pancake. Screws from the front through the plate and the spacer."),
    (4, "Crank on the motor shaft", [("crank", 1), ("sleeve", 1)], [("M3x12", 3, 12, 1), ("M3 grub", 3, 4, 1)],
     "Flush with the shaft end, grub screw on the flat. Pin: M3x12 through the 6 mm sleeve (or an MR63 bearing)."),
    (5, "Endstop board above the crank", [("board", 1)], [("M3x12", 3, 12, 2)],
     "Lever pointing DOWN. The screws self-tap through the standoffs into the plate."),
    (6, "Pen holder + top rod bar", [("slide", 1), ("bar_top", 1)], [("M3x12", 3, 12, 2)],
     "Pen holder in first, its ledge over the crank pin. Push the top bar on from the front, screw it from the back."),
    (7, "Rods", [("rod", 2)], [],
     "4 mm x 70 mm. Bars: drill 3.9 (press fit). Pen holder bores: drill 4.0 and ream until it slides freely."),
    (8, "Onto the ExtruH pen carriage", [], [("M3x10", 3, 10, 4)],
     "The 4 tapped holes of the pen carriage. Lower the pen holder to reach the screws between the rods."),
    (9, "Front panel, pad, knob", [("front", 1), ("pad", 1)], [("M3x12", 3, 12, 4)],
     "TPU pad into the slot in front of the pen; the knob screws in through the front window."),
    (10, "Switch pusher + pen", [("nut", 1)], [("M3x16", 3, 16, 1)],
     "Pusher into the column top, lock nut; it clicks ~1 mm before the top. Pen: home Z, G0 Z1, clamp the pen touching the paper."),
]
ICON_NAME = {"back": "back plate", "spacer": "motor spacer", "motor": "17HS4023", "crank": "crank", "bar_bottom": "bottom bar",
             "bar_top": "top bar", "slide": "pen holder", "front": "front panel", "knob": "knob", "pad": "TPU pad",
             "board": "endstop board", "rod": "4 mm rod 70", "sleeve": "6 mm sleeve", "nut": "M3 nut"}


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
    if "grub" in label: hh = 0
    else: ax.add_patch(Rectangle((x, y - hd / 2), hh, hd, fc="0.55", ec="k", lw=0.6))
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
    t.text(W - 6, 4, f"Stepper pen lift v7 for ExtruH  -  {num}", fontsize=7, ha="right", color="0.5")
    save(pdf, fig)


with PdfPages(OUT) as pdf:
    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(10, H - 12, "Stepper pen lift v7", fontsize=26, weight="bold", va="top", color="#203060")
    t.text(10, H - 26, "for the ExtruH pen plotter  -  MKS DLC32 / FluidNC, NEMA17 pancake on the Z axis", fontsize=12, va="top")
    ax = fig.add_axes([0.03, 0.04, 0.46, 0.76]); ax.imshow(mpimg.imread(f"{R}/01_assembly.png")); ax.axis("off")
    ax = fig.add_axes([0.51, 0.04, 0.46, 0.76]); ax.imshow(mpimg.imread(f"{R}/02_exploded.png")); ax.axis("off")
    t.text(W - 8, 6, "Print this PDF at 100 % (screws are drawn 1:1).   Remix of ExtruH by pittance, CC BY-SA 4.0",
           fontsize=8, ha="right", color="0.4")
    save(pdf, fig)

    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(10, H - 10, "What you need", fontsize=22, weight="bold", va="top", color="#203060")
    inv = [("back", 1), ("spacer", 1), ("crank", 1), ("bar_bottom", 1), ("bar_top", 1), ("slide", 1), ("front", 1),
           ("knob", 1), ("pad", 1), ("motor", 1), ("board", 1), ("rod", 2), ("sleeve", 1), ("nut", 2)]
    for i, (name, k) in enumerate(inv):
        cx, cy = 10 + (i % 5) * 38, H - 55 - (i // 5) * 40
        iax = fig.add_axes([cx / W, cy / H, 34 / W, 27 / H]); iax.imshow(mpimg.imread(f"{S}/icon_{name}.png")); iax.axis("off")
        t.text(cx + 1, cy - 2, f"{k}x  {ICON_NAME[name]}", fontsize=8, va="top")
    sax = mm_axes(fig, 200, 20, 95, 170)
    sax.text(0, 166, "Screws (1:1)", fontsize=11, weight="bold", va="top")
    for j, (lab, d, L, k) in enumerate([("M3x10", 3, 10, 4), ("M3x12", 3, 12, 11), ("M3x16", 3, 16, 5), ("M3x25", 3, 25, 1),
                                         ("M3 grub", 3, 4, 1)]):
        screw(sax, 2, 150 - j * 22, d, L, lab, k)
    t.text(10, 22, "Print: PETG/ASA (pad: TPU), no supports. Drill: bars 3.9, pen holder bores 4.0, M3 clearance 3.3.",
           fontsize=9, va="top")
    save(pdf, fig)

    for st in STEPS:
        step_page(pdf, *st)

    fig = page(); t = mm_axes(fig, 0, 0, W, H)
    t.text(8, H - 8, "11", fontsize=44, weight="bold", va="top", color="#203060")
    t.text(36, H - 12, "Wire and set up", fontsize=15, weight="bold", va="top")
    lines = ["Motor -> DLC32 Z driver socket (TMC2209 standalone, 1/16, Vref ~0.64 V).",
             "Endstop -> DLC32 Z limit (gpio.34).",
             "FluidNC Z: steps_per_mm 50.93, homing upward onto the switch, mpos_mm 9.8 (see DESCRIPTION).",
             "First power-on: crank pin OUT, jog a little, check Z+ turns the pin UP on the switch side.",
             "Pen height: home Z ($HZ), G0 Z1, loosen the knob, let the pen touch the paper, tighten.",
             "Then G0 Z0 = pen down (only the holder's weight presses), G0 Z5 = pen up."]
    for i, l in enumerate(lines):
        t.text(36, H - 24 - i * 6.5, l, fontsize=9.5, va="top")
    ax = fig.add_axes([0.3, 0.03, 0.66, 0.55]); ax.imshow(mpimg.imread(f"{R}/03_side_pen_down.png")); ax.axis("off")
    save(pdf, fig)
print(OUT)
