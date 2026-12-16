extends RefCounted
## Efeitos de apresentação procedural para KOKORO NO KISEKI.
## Os efeitos são desenhados sobre a cena e não interferem nas regras do jogo.

static func draw_world_ambience(canvas: CanvasItem, map_id: String, time: float) -> void:
    var tint := Color(0.04, 0.06, 0.12, 0.08)
    var particle_color := Color(1.0, 0.72, 0.80, 0.78)
    match map_id:
        "village":
            tint = Color(0.10, 0.035, 0.10, 0.08)
            particle_color = Color(1.0, 0.70, 0.79, 0.82)
            _draw_lantern(canvas, Vector2(52, 113), time, 1.0)
            _draw_lantern(canvas, Vector2(570, 101), time, 0.8)
            _draw_lantern(canvas, Vector2(448, 225), time, 0.65)
        "forest":
            tint = Color(0.015, 0.10, 0.065, 0.12)
            particle_color = Color(0.66, 1.0, 0.63, 0.82)
            _draw_fireflies(canvas, time)
        "shrine":
            tint = Color(0.09, 0.035, 0.14, 0.13)
            particle_color = Color(0.79, 0.75, 1.0, 0.84)
            _draw_spirit_seal(canvas, time)
        "mizuhama":
            tint = Color(0.015, 0.09, 0.14, 0.12)
            particle_color = Color(0.62, 0.88, 1.0, 0.78)
            _draw_water_glints(canvas, time)
        "aomi_caves":
            tint = Color(0.025, 0.08, 0.16, 0.16)
            particle_color = Color(0.54, 0.88, 1.0, 0.84)
            _draw_crystal_glow(canvas, time)
        "undersea_shrine":
            tint = Color(0.005, 0.10, 0.19, 0.20)
            particle_color = Color(0.48, 0.84, 1.0, 0.82)
            _draw_bubbles(canvas, time)
        "midori_grove", "midori_roots":
            tint = Color(0.025, 0.12, 0.055, 0.14)
            particle_color = Color(0.68, 1.0, 0.56, 0.84)
            _draw_fireflies(canvas, time)
        "shiro_peak", "shiro_observatory":
            tint = Color(0.045, 0.08, 0.17, 0.14)
            particle_color = Color(0.78, 0.88, 1.0, 0.86)
            _draw_stars(canvas, time)
        "kuro_wastes", "kuro_abyss":
            tint = Color(0.12, 0.025, 0.11, 0.18)
            particle_color = Color(0.92, 0.55, 0.82, 0.78)
            _draw_embers(canvas, time)
    canvas.draw_rect(Rect2(0, 0, 640, 360), tint, true)
    for i in range(5):
        var alpha := 0.035 - float(i) * 0.005
        canvas.draw_rect(Rect2(0, i * 2, 640, 1), Color(0.015, 0.02, 0.06, alpha), true)
        canvas.draw_rect(Rect2(0, 350 + i * 2, 640, 1), Color(0.015, 0.02, 0.06, alpha), true)
    for i in range(16):
        var base_x := float((i * 89 + 31) % 640)
        var base_y := float((i * 53 + 17) % 360)
        var drift := sin(time * (0.65 + float(i % 4) * 0.13) + float(i)) * 9.0
        var x := fposmod(base_x + drift + time * (5.0 + float(i % 3) * 2.0), 640.0)
        var y := fposmod(base_y + time * (4.0 + float(i % 5)), 360.0)
        var pulse := 0.55 + 0.35 * sin(time * 2.0 + float(i) * 1.7)
        var color := particle_color
        color.a *= pulse
        canvas.draw_rect(Rect2(roundf(x), roundf(y), 2, 2), color, true)
        if i % 3 == 0:
            canvas.draw_rect(Rect2(roundf(x) - 1, roundf(y) + 1, 4, 1), color.darkened(0.15), true)

static func draw_title_particles(canvas: CanvasItem, time: float) -> void:
    for i in range(15):
        var x := fposmod(float((i * 97) % 640) + sin(time * 0.7 + float(i)) * 13.0, 640.0)
        var y := fposmod(float((i * 41) % 360) + time * (8.0 + float(i % 4)), 360.0)
        var size := 2.0 if i % 3 == 0 else 1.0
        canvas.draw_rect(Rect2(roundf(x), roundf(y), size, size), Color(1.0, 0.72, 0.79, 0.62), true)

static func draw_battle_backdrop(canvas: CanvasItem, time: float, is_boss: bool = false) -> void:
    var upper := Color(0.12, 0.13, 0.22) if not is_boss else Color(0.17, 0.075, 0.16)
    var lower := Color(0.035, 0.065, 0.11) if not is_boss else Color(0.085, 0.035, 0.095)
    for band in range(12):
        var t := float(band) / 11.0
        var color := upper.lerp(lower, t)
        canvas.draw_rect(Rect2(0, band * 18, 640, 19), color, true)
    var center := Vector2(324, 163)
    var pulse := 0.5 + 0.5 * sin(time * 1.8)
    var seal_color := Color(0.50, 0.71, 0.95, 0.10 + pulse * 0.08) if not is_boss else Color(0.94, 0.39, 0.58, 0.13 + pulse * 0.12)
    canvas.draw_circle(center, 84 + pulse * 3.0, seal_color)
    canvas.draw_arc(center, 70, 0.0, TAU, 48, Color(seal_color.r, seal_color.g, seal_color.b, 0.42), 1.0, false)
    canvas.draw_arc(center, 54, 0.0, TAU, 48, Color(seal_color.r, seal_color.g, seal_color.b, 0.26), 1.0, false)
    for i in range(9):
        var x := float((i * 79) % 640)
        var y := 42.0 + float((i * 31) % 125)
        var dy := sin(time * 1.3 + float(i)) * 4.0
        canvas.draw_rect(Rect2(x, y + dy, 2, 2), Color(0.85, 0.78, 1.0, 0.48), true)

static func _draw_lantern(canvas: CanvasItem, pos: Vector2, time: float, strength: float) -> void:
    var pulse := 0.82 + 0.18 * sin(time * 2.8 + pos.x * 0.02)
    canvas.draw_circle(pos, 25.0 * strength, Color(1.0, 0.58, 0.24, 0.035 * pulse))
    canvas.draw_circle(pos, 14.0 * strength, Color(1.0, 0.65, 0.32, 0.075 * pulse))
    canvas.draw_rect(Rect2(pos + Vector2(-3, -5), Vector2(6, 10)), Color(1.0, 0.71, 0.40, 0.45 * pulse), true)
    canvas.draw_rect(Rect2(pos + Vector2(-4, -6), Vector2(8, 2)), Color(0.32, 0.12, 0.10, 0.9), true)

static func _draw_fireflies(canvas: CanvasItem, time: float) -> void:
    for i in range(13):
        var x := float((i * 127 + 38) % 620) + sin(time * 0.8 + float(i)) * 12.0
        var y := float((i * 67 + 45) % 290) + cos(time * 0.65 + float(i) * 1.3) * 9.0
        var alpha := 0.28 + 0.5 * (0.5 + 0.5 * sin(time * 3.0 + float(i)))
        canvas.draw_circle(Vector2(x, y), 5.0, Color(0.38, 1.0, 0.55, 0.035 * alpha))
        canvas.draw_rect(Rect2(roundf(x), roundf(y), 2, 2), Color(0.76, 1.0, 0.67, alpha), true)

static func _draw_spirit_seal(canvas: CanvasItem, time: float) -> void:
    var pulse := 0.5 + 0.5 * sin(time * 1.4)
    var center := Vector2(318, 174)
    canvas.draw_circle(center, 64.0 + pulse * 5.0, Color(0.65, 0.40, 1.0, 0.035 + pulse * 0.025))
    canvas.draw_arc(center, 48.0, time * 0.12, time * 0.12 + TAU * 0.72, 48, Color(0.78, 0.67, 1.0, 0.48), 1.0, false)
    canvas.draw_arc(center, 36.0, -time * 0.17, -time * 0.17 + TAU * 0.68, 48, Color(0.94, 0.70, 0.92, 0.32), 1.0, false)
    for i in range(7):
        var angle := time * 0.32 + float(i) * TAU / 7.0
        var pos := center + Vector2(cos(angle), sin(angle)) * 57.0
        canvas.draw_rect(Rect2(roundf(pos.x), roundf(pos.y), 2, 2), Color(0.86, 0.75, 1.0, 0.72), true)

static func _draw_water_glints(canvas: CanvasItem, time: float) -> void:
    for i in range(9):
        var x := fposmod(float(i * 83) + time * (12.0 + float(i % 3) * 4.0), 640.0)
        var y := 80.0 + float((i * 47) % 220) + sin(time * 1.8 + float(i)) * 5.0
        canvas.draw_line(Vector2(x, y), Vector2(x + 9.0, y), Color(0.55, 0.88, 1.0, 0.18 + 0.12 * sin(time + float(i))), 1.0)

static func _draw_crystal_glow(canvas: CanvasItem, time: float) -> void:
    for i in range(5):
        var x := 72.0 + float(i) * 124.0
        var y := 92.0 + float((i * 37) % 150)
        var pulse := 0.5 + 0.5 * sin(time * 1.6 + float(i))
        canvas.draw_circle(Vector2(x, y), 13.0 + pulse * 5.0, Color(0.25, 0.75, 1.0, 0.035 + pulse * 0.035))
        canvas.draw_colored_polygon(PackedVector2Array([Vector2(x, y - 6), Vector2(x + 4, y), Vector2(x, y + 6), Vector2(x - 4, y)]), Color(0.62, 0.92, 1.0, 0.55 + pulse * 0.25))

static func _draw_bubbles(canvas: CanvasItem, time: float) -> void:
    for i in range(12):
        var x := float((i * 53 + 28) % 620) + sin(time * 0.7 + float(i)) * 8.0
        var y := 360.0 - fposmod(time * (13.0 + float(i % 4) * 5.0) + float(i * 31), 390.0)
        var radius := 1.5 + float(i % 3)
        canvas.draw_arc(Vector2(x, y), radius, 0.0, TAU, 12, Color(0.60, 0.88, 1.0, 0.42), 1.0, false)

static func _draw_stars(canvas: CanvasItem, time: float) -> void:
    for i in range(18):
        var x := float((i * 97 + 17) % 640)
        var y := float((i * 43 + 21) % 300)
        var pulse := 0.35 + 0.55 * (0.5 + 0.5 * sin(time * 1.9 + float(i) * 1.4))
        canvas.draw_rect(Rect2(roundf(x), roundf(y + sin(time + float(i)) * 2.0), 2, 2), Color(0.78, 0.9, 1.0, pulse), true)

static func _draw_embers(canvas: CanvasItem, time: float) -> void:
    for i in range(14):
        var x := fposmod(float((i * 71 + 23) % 640) + sin(time * 0.9 + float(i)) * 12.0, 640.0)
        var y := 350.0 - fposmod(time * (7.0 + float(i % 4) * 2.0) + float(i * 29), 370.0)
        var alpha := 0.25 + 0.5 * (0.5 + 0.5 * sin(time * 2.0 + float(i)))
        canvas.draw_rect(Rect2(roundf(x), roundf(y), 2, 3), Color(1.0, 0.48, 0.72, alpha), true)
