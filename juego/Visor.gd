extends Control
var ttl = 0.0
var status = 0
var point = false
var focused = false
var aim_depth = 0.0
var visible_hit = 0.0
var marks = []
var style291 = 0
var hue = Color("ffbd61")
var reduced = false
var gap = 10.0
var progress = -1.0
var low = false
var streak = 0
var flash291 = 0.0
var combat_time = 0.0
var last_kill = -9.0
var damage01 = 0
var damage_time = 0.0
var critical01 = false
var through02 = false
var fin05 = ""
var first05 = false
func reset05():
	streak = 0; last_kill = -9.0; combat_time = 0.0
	ttl = 0.0; life = 0.0; flash291 = 0.0; damage_time = 0.0; damage01 = 0
	through02 = false; critical01 = false; first05 = false; fin05 = ""
	queue_redraw()
func confirm01(amount, crit, pierce = false):
	first05 = crit
	through02 = pierce
	damage01 = (damage01 if damage_time > 0.25 else 0) + amount
	damage_time = 0.46
	critical01 = crit
	queue_redraw()
func motion(p, dt, g):
	var old = gap
	var t = clampf(8.0 + p.heat * 1.88 + g.speed_fx * 3.9 + (6.0 if p.air else 0.0) - (1.8 if p.low else 0.0) + g.recoil * 5.0, 6.0, 27.0)
	gap = lerpf(gap, t, 1.0 - exp(-16.0 * dt))
	var portion = 1.0 - clampf(p.load / g.reload_period(p), 0.0, 1.0) if p.load > 0 and p.dead <= 0 else -1.0
	var warn = p.mags[p.weapon] <= maxi(1, floori(g.CAP[p.weapon] * 0.2))
	if not g.ui.pause.visible: combat_time += dt
	if p.dead > 0 and (streak > 0 or ttl > 0.0 or damage_time > 0.0): reset05()
	if progress != portion or low != warn or (style291 == 0 and absf(old - gap) > 0.018):
		progress = portion
		low = warn
		queue_redraw()
func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1280, 720)
func ping(result):
	status = result
	if status == 2:
		streak = streak + 1 if combat_time - last_kill < 4.0 else 1
		last_kill = combat_time
		fin05 = ("A LA CABEZA" if first05 else "BAJA") if streak == 1 else ("DOBLE BAJA" if streak == 2 else "BAJA ×" + str(streak))
		flash291 = 0.94
	first05 = false
	ttl = 0.185
	queue_redraw()
func _process(dt):
	if damage_time > 0.0:
		damage_time = maxf(0.0, damage_time - dt)
		queue_redraw()
	if flash291 > 0.0:
		flash291 = maxf(0.0, flash291 - dt)
		queue_redraw()
	if life > 0.0:
		life = maxf(0.0, life - dt)
		queue_redraw()
	if ttl > 0.0:
		ttl = maxf(0.0, ttl - dt)
		queue_redraw()
func _draw():
	var c = Vector2(640, 360)
	if damage_time > 0.0:
		var x = c + Vector2(38.0, 24.0 if reduced else 30.0 - damage_time * 13.0)
		var alpha = minf(damage_time * 6.0, 1.0)
		var word = ("◆ " if critical01 else "") + str(damage01) + ("  /  PASÓ" if through02 else "")
		var ink = Color("ffc568" if critical01 else "b9f6f2")
		ink.a = alpha
		draw_string_outline(preload("res://OpenSans-Bold.ttf"), x, word, HORIZONTAL_ALIGNMENT_LEFT, 96, 17, 4, Color(0.02, 0.05, 0.08, alpha))
		draw_string(preload("res://OpenSans-Bold.ttf"), x, word, HORIZONTAL_ALIGNMENT_LEFT, 96, 17, ink)
	if not point and style291 != 2:
		var col = Color("ffbd67") if low else Color("f1f8ed")
		if style291 == 0:
			for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				var a = c + dir * gap
				var b = c + dir * (gap + 6.0)
				draw_line(a, b, Color("041012cb"), 4.0, true)
				draw_line(a, b, col, 1.65, true)
		draw_circle(c, 3.1, Color("03131af5"))
		draw_circle(c, 1.92, hue if not low else col)
	if progress >= 0.0:
		draw_arc(c, 25.0, -PI * 0.5, TAU - PI * 0.5, 48, Color("08151be6"), 4.0, true)
		if progress > 0.001: draw_arc(c, 25.0, -PI * 0.5, progress * TAU - PI * 0.5, 48, hue, 2.8, true)
	if flash291 > 0.001:
		var alpha = minf(flash291 * 3.0, 1.0)
		var x = Vector2(682, 322 if reduced else 308 + 14 * flash291)
		draw_rect(Rect2(x, Vector2(119, 26)), Color(0.015, 0.06, 0.08, 0.75 * alpha))
		draw_rect(Rect2(x, Vector2(3, 26)), Color(0.98, 0.56, 0.23, alpha))
		draw_string(preload("res://OpenSans-Bold.ttf"), x + Vector2(12, 18), fin05, HORIZONTAL_ALIGNMENT_LEFT, 105, 13, Color(1.0, 0.85, 0.61, alpha))
	if life > 0.0:
		var tint = Color("ff5836" if strong else "fff3d9")
		tint.a = clampf(life * 2.0, 0.0, 0.88)
		draw_arc(c, 91.0 - life * 17.0, bearing - .38, bearing + 0.38, 18, tint, 4.0 if strong else 2.0, true)
	if focused:
		draw_arc(c, 244.0, 0, TAU, 120, Color("f401070b"), 3.0, true)
		draw_line(c + Vector2(0, 22), c + Vector2(0, 227), Color("ca1c2323"), 1.55)
		for s in [-1, 1]:
			draw_line(c + Vector2(s * 22, 0), c + Vector2(s * 229, 0), Color("ca1c2323"), 1.55)
			for j in range(1, 6):
				draw_line(c + Vector2(-4, 27 * j), c + Vector2(4, 27 * j), Color("d01b241e"), 1.5)
				draw_line(c + Vector2(s * 28 * j, -4), c + Vector2(s * 28 * j, 4), Color("d01b241e"), 1.5)
	if point:
		draw_circle(c, 3.8, Color("b21c2428"))
		draw_circle(c, 2.2, Color("ff6839"))
	if ttl > 0:
		var col = [Color.WHITE, Color("d4fff6"), Color("ff7141"), Color("ffcc59"), Color("ffb267")][status]
		col.a = clampf(ttl * 12.0, 0.0, 1.0)
		if status == 3:
			draw_arc(c, 13.0, 0.28, PI - .28, 24, col, 2.5, true)
		else:
			if status == 2:
				var ring05 = 17.0 + (0.0 if reduced else (0.185 - ttl) * 65.0)
				var tone05 = Color(1.0, 0.65, 0.29, 0.88 * col.a)
				for quadrant in 4:
					var offset05 = quadrant * PI * 0.5
					draw_arc(c, ring05, offset05 - .23, offset05 + 0.23, 5, tone05, 2.0, true)
			for i in 4:
				var u = Vector2.from_angle(PI * 0.25 + i * PI * 0.5)
				draw_line(c + u * 8, c + u * (16.0 + ttl * 19), Color(0.0, 0.0, 0.0, col.a * 0.7), 4, true)
				draw_line(c + u * 8, c + u * (16.0 + ttl * 19), col, 2.1, true)

var bearing = 0.0
var strong = false
var life = 0.0
func danger(delta, yaw, impact):
	var local = delta.rotated(Vector3.UP, -yaw)
	bearing = atan2(local.z, local.x)
	life = 0.48
	strong = impact
	queue_redraw()
