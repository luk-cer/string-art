import math
import numpy as np

from plotter.gcode import write_gcode, order_polylines, PlotterProfile
from plotter import stringart as sa


def test_gcode_dialect_and_flip(tmp_path):
    out = tmp_path / "a.gcode"
    stats = write_gcode([[(10, 20), (30, 20)], [(30, 20), (30, 40)]], out, paper_height=100)
    lines = out.read_text().splitlines()
    assert lines[:4] == ["G21", "G90", "G0 Z5", "G4 P0.05"]
    assert "G0 X35.000 Y80.000" in lines          # y flipped, x past the 25 mm park strip
    assert lines.count("G0 Z0") == 1              # joined polylines: one pen-down
    assert math.isclose(stats["draw_mm"], 40)
    assert lines[-1] == "G0 X10.000 Y10.000"      # ends parked, pen up, in the strip
    assert lines[lines.index(lines[-1]) - 2] == "G0 Z5"


def test_park_strip_and_pause(tmp_path):
    import pytest
    from plotter.gcode import OutOfBounds
    out = tmp_path / "p.gcode"
    # the drawing is placed past the strip on its own: x 0 -> X25 (strip) + 10 (offset) = X35
    write_gcode([[(0, 10), (20, 10)]], out, PlotterProfile(offset_x=10), paper_height=100)
    assert "G0 X35.000 Y90.000" in out.read_text()
    # only a negative offset can push it into the strip: refused
    with pytest.raises(OutOfBounds, match="park strip"):
        write_gcode([[(0, 10), (20, 10)]], out, PlotterProfile(offset_x=-10), paper_height=100)
    # pause: pen up, park, M0, back to the stroke, pen down
    write_gcode([[(0, 10), (100, 10), (100, 50)]], out, PlotterProfile(pause_every_mm=50, corner_tol_mm=0),
                paper_height=100)
    lines = out.read_text().splitlines()
    i = lines.index("M0")
    assert lines[i - 1] == "G0 X10.000 Y10.000" and lines[i + 1].startswith("G0 X125.000")
    # park off: old behaviour, no park move
    write_gcode([[(0, 10), (20, 10)]], out, PlotterProfile(offset_x=0, park_margin_mm=0), paper_height=100)
    assert "G0 X10.000 Y10.000" not in out.read_text()


def test_order_polylines_reverses():
    ordered = order_polylines([[(100, 0), (50, 0)], [(10, 0), (0, 0)]])
    assert ordered[0] == [(10, 0), (0, 0)][::-1]


def test_ink_saturates_and_stops():
    cfg = sa.StringArtConfig(nails=60, min_skip=5, max_lines=5000, pixel_mm=2.0, diameter_mm=100)
    size = 50
    target = np.full((size, size), 0.3)
    yy, xx = np.mgrid[:size, :size]
    c = (size - 1) / 2
    target *= (xx - c) ** 2 + (yy - c) ** 2 <= (size / 2) ** 2
    strokes, cov, _ = sa.solve(target, np.ones_like(target), cfg)
    n = sum(len(s) - 1 for s in strokes)
    assert 0 < n < 5000                          # stopped on its own
    assert cov.max() < 0.95                      # no solid black blob


def test_ink_cap_limits_overdraw_and_keeps_fixed():
    from plotter.gcode import limit_ink, ink_load
    # 40 identical 20 mm strokes on one spot = 40 covers with a 0.5 mm pen on a 0.5 mm grid
    pile = [[(0.0, 0.0), (20.0, 0.0)] for _ in range(40)]
    kept, st = limit_ink(pile, 0.5, 3.0, cell_mm=0.5)
    load, _ = ink_load(kept, 0.5, 0.5)
    assert load.max() <= 3.0 * 1.2 and 80 < st["ink_removed_pct"] < 98
    # a single stroke far from everything is untouched
    kept, st = limit_ink([[(0.0, 50.0), (20.0, 50.0)]], 0.5, 3.0)
    assert st["ink_removed_pct"] == 0 and len(kept) == 1
    # fixed strokes count but are never returned or cut: with 3 covers already there, nothing fits
    kept, st = limit_ink([[(0.0, 0.0), (20.0, 0.0)]], 0.5, 2.0, cell_mm=0.5, fixed=pile[:3])
    assert kept == [] and st["ink_removed_pct"] == 100


def test_compose_item_lands_in_its_frame_and_tone_thins(tmp_path):
    from PIL import Image
    from plotter.ui import App
    yy, xx = np.mgrid[:300, :300]
    img = (255 * (0.2 + 0.6 * (xx / 300))).astype(np.uint8)          # gradient, dark on the left
    Image.fromarray(img).save(tmp_path / "g.png")
    app = App(tmp_path / "work")
    up = app.upload((tmp_path / "g.png").read_bytes())
    lengths = []
    for tone in (1.0, 0.5):
        r = app.compose_item({"image": up["id"], "style": "hatch", "shape": "circle",
                              "frame": {"x": 30, "y": 50, "w": 60, "h": 60}, "crop": [0, 0, 300, 300],
                              "pen_mm": 0.3, "tone": tone, "params": {}})
        p = np.array([c for pl in r["polylines"] for c in pl]).reshape(-1, 2)
        assert p[:, 0].min() >= 29.9 and p[:, 0].max() <= 90.1 and p[:, 1].min() >= 49.9 and p[:, 1].max() <= 110.1
        lengths.append(r["stats"]["draw_m"])
    assert lengths[1] < 0.8 * lengths[0]                                   # lighter = fewer lines
    out = app.compose_export({"paper": {"w": 210, "h": 297}, "pen_mm": 0.3, "profile": {},
                              "parts": [{"key": r["key"], "dx": 10, "dy": 0}]})
    assert out["stats"]["draw_mm"] > 0


def test_print3d_plate_is_one_watertight_piece():
    import io, math, zipfile
    import pytest
    pytest.importorskip("shapely")
    pytest.importorskip("manifold3d")
    from plotter import print3d as p3
    # sparse string art: a few chords between points on a circle (y down, paper mm)
    ang = np.linspace(0, 2 * math.pi, 41)[:-1]
    pts = [(100 + 50 * math.cos(a), 80 + 50 * math.sin(a)) for a in ang]
    chords = [[pts[i], pts[(i * 7 + 13) % 40]] for i in range(0, 40, 3)]
    assert p3.detect_shape(chords) == "circle"
    cfg = p3.PrintConfig(line_width_mm=0.7, base_mm=0.6, line_height_mm=1.2, margin_mm=2, rim_mm=2, hole_mm=4)
    parts, info = p3.build(chords, cfg)
    assert info["shape"] == "circle" and info["swap_at_mm"] == 0.6
    for k in ("plate", "raised", "combined"):
        assert parts[k].status().name == "NoError"
    assert parts["combined"].genus() == 1                      # one through hole: the hanging hole
    w, h, z = info["size_mm"]
    assert abs(w - 2 * (50 + 2 + 0.35 + 2)) < 0.5 and abs(z - 1.8) < 1e-6
    stl = p3.stl_bytes(parts["combined"])
    assert len(stl) == 84 + 50 * parts["combined"].num_tri()
    with zipfile.ZipFile(io.BytesIO(p3.threemf_bytes([("plate", parts["plate"], "#FFFFFF"),
                                                       ("lines", parts["raised"], "#000000")]))) as z:
        model = z.read("3D/3dmodel.model").decode()
    assert model.count("<object ") == 2
    rect = [[(0, 0), (120, 0)], [(120, 0), (120, 60)], [(0, 60), (120, 60)], [(0, 0), (0, 60)], [(0, 0), (120, 60)]]
    assert p3.detect_shape(rect) == "rect"
    png = p3.preview_png(parts, cfg, dark_lines=True)
    assert png[:4] == b"\x89PNG"
    # spread: modelled narrower, so the print comes out at the asked width; never under the min feature
    _, i0 = p3.build(chords, p3.PrintConfig(line_width_mm=0.8, line_spread_mm=0.0))
    _, i1 = p3.build(chords, p3.PrintConfig(line_width_mm=0.8, line_spread_mm=0.2))
    _, i2 = p3.build(chords, p3.PrintConfig(line_width_mm=0.5, line_spread_mm=0.2))
    assert (i1["model_width_mm"], i1["printed_width_mm"]) == (0.6, 0.8)
    assert abs(i1["line_cover_pct"] - i0["line_cover_pct"]) < 0.1 * i0["line_cover_pct"]   # same printed ink
    assert (i2["model_width_mm"], i2["printed_width_mm"]) == (0.42, 0.62)


def test_invert_puts_lines_where_the_photo_is_bright(tmp_path):
    from PIL import Image
    from plotter import pipeline, stringart as sa, hatch as hz, scribble as scr
    yy, xx = np.mgrid[:240, :240]
    img = (255 * (0.15 + 0.7 * (xx / 240))).astype(np.uint8)          # dark left, bright right
    Image.fromarray(img).save(tmp_path / "g.png")
    path = str(tmp_path / "g.png")
    builds = {
        "stringart": lambda inv: pipeline.build_stringart(path, sa.StringArtConfig(
            pen_mm=0.3, diameter_mm=80, nails=120, max_lines=400, refine=0, importance=0, invert=inv)),
        "hatch": lambda inv: pipeline.build_hatch(path, hz.HatchConfig(pen_mm=0.3, diameter_mm=80, invert=inv)),
        "scribble": lambda inv: pipeline.build_scribble(path, scr.ScribbleConfig(
            size_mm=80, dpi=60, pen_mm=0.3, hatch_mode="ink", main_lines=False, invert=inv, rotate="none")),
    }
    for name, f in builds.items():
        share = []
        for inv in (False, True):
            r = f(inv)
            seg = [(np.asarray(p)[:-1], np.asarray(p)[1:]) for p in r.polylines if len(p) > 1]
            a = np.concatenate([s[0] for s in seg]); b = np.concatenate([s[1] for s in seg])
            mid, ln = (a[:, 0] + b[:, 0]) / 2, np.hypot(*(b - a).T)
            cx = (mid.min() + mid.max()) / 2
            share.append(ln[mid > cx].sum() / ln.sum())                    # ink on the bright half
        assert share[0] < 0.45 and share[1] > 0.55, (name, share)


def test_print3d_open_mode_bridges_join_everything():
    import pytest
    pytest.importorskip("shapely")
    pytest.importorskip("manifold3d")
    from plotter import print3d as p3
    # five separate short strokes inside a rectangle outline, none touching
    strokes = [[(10 + 20 * i, 10), (20 + 20 * i, 30)] for i in range(5)] + [[(0, 0), (110, 0)], [(0, 40), (110, 40)]]
    for web in (False, True):
        cfg = p3.PrintConfig(mode="open", shape="rect", base_mm=0.4, line_height_mm=1.0, margin_mm=3,
                             rim_mm=2, hole_mm=0, web=web, anchor_mm=25)
        parts, info = p3.build(strokes, cfg)
        assert parts["combined"].status().name == "NoError"
        assert len(parts["plate"].decompose()) == 1                      # white base: one piece
        assert len(parts["raised"].decompose()) > 1                      # dark layers: lines only
        if not web:
            assert info["pieces"] >= 6 and info["bridges"] >= info["pieces"] - 1
    # fill the gaps: a grid of lines cuts the fill into islands; bridges across the slots hold them
    grid = [[(0, y), (100, y)] for y in range(0, 101, 10)] + [[(x, 0), (x, 100)] for x in range(0, 101, 10)]
    cfg = p3.PrintConfig(mode="open", fill="gaps", shape="rect", base_mm=0.4, line_height_mm=1.0,
                         line_width_mm=0.8, line_spread_mm=0.2, margin_mm=3, rim_mm=2, hole_mm=0)
    parts, info = p3.build(grid, cfg)
    assert parts["combined"].status().name == "NoError"
    assert info["pieces"] >= 100 and len(parts["plate"].decompose()) == 1
    assert info["model_width_mm"] == 1.0 and info["printed_width_mm"] == 0.8       # slots modelled wider
    assert p3.colours(cfg)[0] == p3.DARK                                           # base shows the lines


def test_layout_rerender_at_placed_size(tmp_path):
    from PIL import Image
    from plotter.ui import App
    yy, xx = np.mgrid[:300, :300]
    img = (255 * (0.2 + 0.6 * (xx / 300))).astype(np.uint8)
    Image.fromarray(img).save(tmp_path / "g.png")
    app = App(tmp_path / "work")
    up = app.upload((tmp_path / "g.png").read_bytes())
    for style, params in (("hatch", {"diameter_mm": 80, "shape": "rect", "pen_mm": 0.3}),
                          ("scribble", {"diameter_mm": 80, "dpi": 100, "pen_mm": 0.3, "workers": 1,
                                        "hatch_mode": "ink", "rotate": "none"})):
        r = app.render({"image": up["id"], "style": style, "params": params, "crop": [0, 0, 300, 300]})
        a = app.layout_load({"job": r["job"]})
        assert a["rerender"]
        b = app.layout_rerender({"job": r["job"], "scale": 0.5})
        assert abs(b["w"] / a["w"] - 0.5) < 0.05 and abs(b["h"] / a["h"] - 0.5) < 0.05, (style, a["w"], b["w"])
        # same spacing on paper: a quarter of the area -> roughly a quarter of the line length
        assert 0.15 < b["draw_mm"] / a["draw_mm"] < 0.4, (style, b["draw_mm"] / a["draw_mm"])


def test_scribble_size_and_dpi_set_working_resolution(tmp_path):
    from PIL import Image
    from plotter import scribble as scr
    Image.new("L", (1000, 500), 128).save(tmp_path / "p.png")
    cfg = scr.ScribbleConfig(size_mm=127.0, dpi=100.0)
    pix = scr.load_gray(str(tmp_path / "p.png"), cfg)
    assert pix.shape == (250, 500)                       # 127 mm at 100 dpi = 500 px on the long side
    assert abs(scr.paper_fit(*pix.shape, cfg)[0] - 0.254) < 1e-9
    small = scr.load_gray(str(tmp_path / "p.png"), scr.ScribbleConfig(size_mm=63.5, dpi=100.0))
    assert small.shape == (125, 250)                     # half the size -> half the pixels, same mm/px


def test_importance_adds_detail_only_where_painted_hatch_and_scribble(tmp_path):
    from PIL import Image
    from plotter import scribble as scr, hatch as hz
    rng = np.random.default_rng(3)
    yy, xx = np.mgrid[:240, :240]
    g = 0.5 + 0.25 * np.sin(xx / 6.0) * np.cos(yy / 9.0) + 0.05 * rng.standard_normal((240, 240))
    Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8)).save(tmp_path / "p.png")
    mask = Image.new("L", (240, 240), 0)
    mask.paste(255, (0, 0, 120, 240))                     # left half important
    mask.save(tmp_path / "m.png")
    imp = dict(face_detect=False, importance_mask=str(tmp_path / "m.png"))

    def halves(lines):                                    # contour points left / right of centre
        p = np.array([q for l in lines for q in l], float).reshape(-1, 2)
        return (p[:, 1] < 118).sum(), (p[:, 1] > 122).sum()
    base = dict(size_mm=60.0, dpi=100.0, pen_mm=0.3, hatch=False, contour_spacing_mm=1.5, contour_min_gap=1.0)
    l0, r0 = halves(scr.scribble(str(tmp_path / "p.png"), scr.ScribbleConfig(**base))[0])
    l1, r1 = halves(scr.scribble(str(tmp_path / "p.png"), scr.ScribbleConfig(**base, importance=2.0, **imp))[0])
    assert l1 > 1.08 * l0 and abs(r1 - r0) < 0.05 * r0   # more contour detail only on the painted side

    cfg = dict(pen_mm=0.3, diameter_mm=60, shape="rect", layer_angles=(0.0,), layer_thresholds=(0.1,), seed=2)
    a, _, _ = hz.flow_hatch(str(tmp_path / "p.png"), hz.HatchConfig(**cfg), progress=None)
    b, _, _ = hz.flow_hatch(str(tmp_path / "p.png"), hz.HatchConfig(**cfg, importance=3.0, **imp), progress=None)
    la = sum(np.hypot(*np.diff(np.asarray(p), axis=0).T).sum() for p in a[0])
    lb = sum(np.hypot(*np.diff(np.asarray(p), axis=0).T).sum() for p in b[0])
    assert a[0] != b[0] and abs(lb - la) < 0.15 * la       # different strokes, about the same ink


def test_scribble_contour_spacing_in_mm_and_tone():
    from plotter import scribble as scr
    pix = np.ones((200, 200)) * 0.5
    def radius(**kw):
        s = scr.Scribble(pix.copy(), scr.ScribbleConfig(size_mm=50.8, pen_mm=0.5, **kw)).preprocess()
        return s.contour_r, s.contour_rmin                # 50.8 mm / 200 px = 0.254 mm/px
    assert radius() == (4, 0)                             # off: the original cleanup_radius
    assert radius(contour_spacing_mm=1.016)[0] == 4       # 1.016 mm = 4 px
    assert radius(contour_spacing_mm=1.016, tone=0.5)[0] == 8   # lighter -> twice the gap
    r, rmin = radius(contour_spacing_mm=0.254, contour_min_gap=1.0)
    assert abs(rmin - 0.5 / 0.254) < 1e-9 and r == 2      # never closer than one pen width


def test_importance_mask_lines_up_and_weights(tmp_path):
    from PIL import Image
    from plotter.importance import importance_map
    photo = Image.new("L", (400, 300), 128)
    photo.save(tmp_path / "p.png")
    mask = Image.new("L", (400, 300), 0)
    mask.paste(255, (250, 100, 300, 150))                 # painted square, source pixels
    mask.save(tmp_path / "m.png")
    m, info = importance_map(str(tmp_path / "p.png"), (100, 0, 300, 300), 60, face=False,
                             mask_path=str(tmp_path / "m.png"))
    assert info["painted"] and m.shape == (60, 60)
    # square (250..300, 100..150) inside crop x 100..400 -> grid (150..200)/5 = 30..40, y 20..30
    assert m[25, 35] > 0.8 and m[25, 10] < 0.05 and m[50, 35] < 0.05

    cfg = sa.StringArtConfig(importance=3.0, face_detect=False, importance_mask=str(tmp_path / "m.png"),
                             crop=(100, 0, 300, 300), edge_boost=0)
    _, w, _, _ = sa.prepare_target(str(tmp_path / "p.png"), cfg, 60)
    assert w[25, 35] > 3.0 and abs(w[25, 10] - 1.0) < 0.1


def test_refine_lowers_error_and_chains_all_lines():
    from dataclasses import replace
    size = 50
    yy, xx = np.mgrid[:size, :size]
    c = (size - 1) / 2
    inside = (xx - c) ** 2 + (yy - c) ** 2 <= (size / 2) ** 2
    target = (0.15 + 0.5 * (xx > c) + 0.2 * (np.abs(yy - c) < 6)) * inside   # two tones + a dark band
    w = np.ones_like(target)
    cfg = sa.StringArtConfig(nails=80, min_skip=8, pixel_mm=2.0, diameter_mm=100, pen_mm=0.3,
                             chords="warp", refine=0)

    def err(cov):
        r = target - cov
        return float(np.sum(np.where(r > 0, r * r, cfg.overshoot * r * r)))

    s0, cov0, _ = sa.solve(target, w, cfg)
    s1, cov1, _ = sa.solve(target, w, replace(cfg, refine=5))
    assert err(cov1) < err(cov0)

    # re-chained strokes contain each line exactly once and are continuous nail sequences
    lines = [(min(a, b), max(a, b), bi) for s in s1 for a, b, bi in zip(s, s[1:], s.bends)]
    assert len(lines) == len(set(lines))
    # the coverage the solver reports matches redrawing those lines
    table = sa.LineTable(cfg.nails, size, cfg.pixel_mm, cfg.pen_mm, sa.chord_bends(cfg))
    cov = np.zeros(size * size)
    for i, j, bi in lines:
        idx = table.line_cells(i, j, bi)
        cov[idx] = 1 - (1 - cov[idx]) * (1 - min(table.alpha[i, j, bi], 0.999))
    assert np.allclose(cov.reshape(size, size), cov1, atol=1e-6)


def test_flow_hatch_smoke(tmp_path):
    from PIL import Image
    from plotter import hatch as hz
    yy, xx = np.mgrid[:120, :120]
    img = (255 * np.clip(np.hypot(xx - 60, yy - 60) / 60, 0, 1)).astype(np.uint8)
    p = tmp_path / "g.png"
    Image.fromarray(img).save(p)
    cfg = hz.HatchConfig(diameter_mm=60, cell_mm=0.5, crop=(0, 0, 120, 120))
    layers, _, _ = hz.flow_hatch(p, cfg, progress=None)
    assert len(layers) == 4
    assert len(layers[0]) > len(layers[3]) > 0   # darker layers cover less area


def test_ui_backend_render(tmp_path):
    import io
    from PIL import Image
    from plotter.ui import App
    yy, xx = np.mgrid[:200, :200]
    img = (255 * np.clip(np.hypot(xx - 100, yy - 100) / 100, 0, 1)).astype(np.uint8)
    buf = io.BytesIO(); Image.fromarray(img).save(buf, "PNG")
    app = App(tmp_path)
    up = app.upload(buf.getvalue())
    for style, params in [("hatch", {"layers": 2, "diameter_mm": 60}),
                          ("stringart", {"nails": 60, "max_lines": 200, "diameter_mm": 60, "pixel_mm": 2})]:
        r = app.render({"image": up["id"], "crop": up["crop"], "style": style, "params": params,
                        "profile": {"draw_feed": 2000, "header": ["G21", "G90"]}})
        assert r["polylines"] and r["stats"]["draw_mm"] > 0
        g = app.job_file(r["job"], "plot.gcode").read_text()
        assert "F2000" in g


def test_gcode_modal_feed_and_corner_rounding(tmp_path):
    from plotter.gcode import round_corners
    zig = [(i * 1.0, (i % 2) * 1.0) for i in range(20)]          # 90 deg corners
    r = round_corners(zig, 0.05)
    a, q = np.asarray(zig), np.asarray(r)
    # every rounded point stays within tol of the original path
    A, B = a[:-1], a[1:]
    AB = B - A
    t = np.clip(((q[:, None] - A) * AB).sum(-1) / (AB * AB).sum(-1), 0, 1)
    d = np.hypot(*(q[:, None] - (A + t[..., None] * AB)).transpose(2, 0, 1)).min(1)
    assert d.max() <= 0.05 + 1e-9
    assert r[0] == zig[0] and r[-1] == zig[-1]
    out = tmp_path / "z.gcode"
    st_round = write_gcode([zig], out, PlotterProfile(flip_y=False, draw_feed=6000))
    g1 = [l for l in out.read_text().splitlines() if l.startswith("G1")]
    assert sum("F" in l for l in g1) == 1                          # F written once (modal)
    st_sharp = write_gcode([zig], out, PlotterProfile(flip_y=False, draw_feed=6000, corner_tol_mm=0))
    assert st_round["draw_minutes"] < st_sharp["draw_minutes"]     # less braking at corners
    assert st_sharp["draw_minutes"] > st_sharp["draw_ideal_minutes"]


def test_time_estimate_straight_line():
    from plotter.gcode import estimate_time
    p = PlotterProfile(accel_mm_s2=1000)
    # 100 mm at 60 mm/s, accel 1000: 100/60 + 60/1000
    t = estimate_time([("xy", 100.0, 0.0, 3600.0)], p)
    assert math.isclose(t["total"], 100 / 60 + 60 / 1000, rel_tol=1e-6)


def test_bounds_check_refuses_and_writes_nothing(tmp_path):
    import pytest
    from plotter.gcode import OutOfBounds
    out = tmp_path / "b.gcode"
    # inside: fine
    write_gcode([[(10, 10), (200, 10)]], out, paper_height=210, paper_width=297)
    out.unlink()
    # machine is 515 long in X: a stroke to x=600 is refused
    with pytest.raises(OutOfBounds, match="machine area"):
        write_gcode([[(10, 10), (600, 10)]], out, paper_height=297, paper_width=700)
    assert not out.exists()
    # offset pushes it negative
    with pytest.raises(OutOfBounds):
        write_gcode([[(10, 10), (20, 10)]], out, PlotterProfile(offset_x=-50), paper_height=210)
    # off the paper
    with pytest.raises(OutOfBounds, match="paper"):
        write_gcode([[(10, 10), (300, 10)]], out, paper_height=210, paper_width=297)
    # footer moves are checked too
    with pytest.raises(OutOfBounds):
        write_gcode([[(10, 10), (20, 10)]], out, PlotterProfile(footer=["G0 X600 Y0"]), paper_height=210)
    # check can be switched off (paper check still applies only when paper_width is given)
    write_gcode([[(10, 10), (400, 10)]], out, PlotterProfile(check_bounds=False), paper_height=297)


def test_short_hop_for_short_travel(tmp_path):
    out = tmp_path / "h.gcode"
    pls = [[(10, 10), (20, 10)], [(22, 10), (30, 10)], [(100, 10), (110, 10)]]
    st = write_gcode(pls, out, PlotterProfile(hop_up="G0 Z2", hop_max_mm=10, dwell_s=0), paper_height=210)
    lines = out.read_text().splitlines()
    assert lines.count("G0 Z2") == 1            # 2 mm gap: hop
    assert lines.count("G0 Z5") == 3            # start, 70 mm travel, end
    assert st["pen_lifts"] == 4
    full = write_gcode(pls, out, PlotterProfile(hop_up="", dwell_s=0), paper_height=210)
    assert st["pen_lift_minutes"] < full["pen_lift_minutes"]


def test_paper_corners_file(tmp_path):
    from plotter.gcode import write_gcode, PlotterProfile
    out = tmp_path / "plot.gcode"
    write_gcode([[(10, 10), (50, 50)]], str(out), PlotterProfile(), paper_height=297, paper_width=210)
    text = (tmp_path / "plot_corners.gcode").read_text()
    # paper sits at X 25..235 (past the park strip), Y 0..297
    for corner in ("X25.000 Y0.000", "X235.000 Y0.000", "X235.000 Y297.000", "X25.000 Y297.000"):
        assert f"G1 {corner}" in text
    assert text.count("G0 Z0") == 4 and text.rstrip().endswith("G0 X10.000 Y10.000")


def test_pen_speed_test_uses_profile():
    from plotter.pentest import pen_speed_test_gcode
    from plotter.gcode import PlotterProfile
    g = pen_speed_test_gcode(PlotterProfile(dwell_s=0, hop_up="G0 Z3"), [3000, 5000])
    assert "G4" not in "\n".join(g) and "G0 Z3" in g          # no dwell, short hops between short strokes
    assert any("F5000" in l for l in g) and g[-1] == "G0 X10.00 Y10.00"
    xs = [float(l.split("X")[1].split()[0]) for l in g if l.startswith(("G0 X", "G1 X"))]
    assert min(x for x in xs if x > 10) >= 25                 # past the park strip


def test_surface_test_covers_paper():
    from plotter.pentest import surface_test_gcode
    from plotter.gcode import PlotterProfile
    g = surface_test_gcode(PlotterProfile(dwell_s=0, hop_up="G0 Z3"), 210, 297)
    xy = [(float(l.split("X")[1].split()[0]), float(l.split("Y")[1].split()[0]))
          for l in g if l.startswith(("G0 X", "G1 X"))][:-1]           # last = park
    assert min(x for x, _ in xy) >= 35 and max(x for x, _ in xy) <= 225   # paper X 25..235, 10 mm margin
    assert min(y for _, y in xy) >= 10 and max(y for _, y in xy) <= 287
    assert g.count("G0 Z3") > 100                                        # dash gaps use the short hop
