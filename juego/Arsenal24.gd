extends RefCounted
const KEYCAP = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "−"]
const BASE = [0, 1, 2, 3, 4, 5, 1, 2, 0, 3, 4]
const DESCR = ["Pistola", "Fusil", "Escopeta", "Subfusil", "Precisión", "Ametralladora", "Semiauto", "Doble cañón", "Magnum", "Silenciado", "Cerrojo"]
const COLOR = ["a7b9bb", "37dfdb", "ffb34e", "d98452", "8dcd92", "d9b570", "c68743", "cc623a", "ceb67b", "849b88", "ae8e6f"]
var g
var screen
var badge
var belt
var alert
var ammo = [1, 1, 1, 1]
var dazzled = [0.0, 0.0, 0.0, 0.0]
var fuse = []
var flares = { }
var inspect_time = 0.0
var check = 0.0
var before = -1
var stepping = 0.0
var side = 0.0
var pulses = []
var last_reload = false
var score = []
var fired = []
func setup(game):
	g = game
	var u = g.ui
	screen = u.panel(u.hud, Vector2.ZERO, Vector2(1280, 720), Color.TRANSPARENT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alert = Control.new()
	alert.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	u.hud.add_child(alert)
	alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alert.draw.connect(draw_warnings)
	belt = u.panel(u.hud, Vector2(128, 481), Vector2(1024, 77), Color("05151cf5"))
	badge = []
	for j in 11:
		var b = u.label(belt, "", 4 + 92.4 * j, 5, 91, 64, 14, u.PAPER, true, 1)
		badge.append(b)
	reset(true)
func reset(clear_stats = false):
	if clear_stats:
		score = []
		fired = []
		for i in g.seats():
			var a = PackedInt32Array()
			a.resize(11)
			a.fill(0)
			score.append(a)
			fired.append(a.duplicate())
	if is_instance_valid(belt): belt.hide()
	if is_instance_valid(screen): screen.hide()
	pulses = []
	alert.queue_redraw()
	inspect_time = 0.0
	check = 0.0
	before = -1
	last_reload = false
	fuse = []
	for n in flares.values():
		if is_instance_valid(n): n.queue_free()
	flares = { }
	ammo = g.fill01(1)
	dazzled = g.fill01(0.0)
func pack():
	return [ammo, dazzled, fuse, score, fired]
func read(a):
	ammo = a[0]
	dazzled = a[1]
	fuse = a[2]
	score = a[3]
	fired = a[4]
func throw_flash(p):
	if p.dead > 0 or ammo[p.slot] < 1 or (g.duel.enabled and not g.duel.is_live()) or g.phase not in [1, 2, 5]: return
	var a = p.body.position + Vector3.UP * (0.99 if p.low else 1.55)
	var v = Vector3.FORWARD.rotated(Vector3.RIGHT, clampf(p.pitch, -.6, 0.13)).rotated(Vector3.UP, p.yaw)
	var dest = a + v * 17.0
	var wall = g.trace_wall(a, dest)
	if wall: dest = wall.position + wall.normal * 0.19
	fuse.append([a, dest, g.stage_time, p.slot])
	p.protect = 0.0
	ammo[p.slot] = 0
func tick(dt):
	for j in g.seats(): dazzled[j] = maxf(0.0, dazzled[j] - dt)
	for i in range(fuse.size() - 1, -1, -1):
		var row = fuse[i]
		if g.stage_time - row[2] < 1.0: continue
		fuse.remove_at(i)
		var q = row[1]
		g.pop24(g.serial, q)
		if g.mode == "host": g.pop24.rpc(g.serial, q)
		for p in g.peers.values():
			if p.dead > 0: continue
			var eye = p.body.position + Vector3.UP * 1.48
			var d = eye.distance_to(q)
			if d > 15.0 or not g.clear(eye, q): continue
			var gaze = Vector3.FORWARD.rotated(Vector3.UP, p.yaw).dot((q - eye).normalized())
			var strength = clampf(1.0 - d / 17.0, 0.21, 1.0) * (0.32 if gaze < 0.13 else 1.0)
			dazzled[p.slot] = maxf(dazzled[p.slot], strength * 2.15)
		for k in g.mobs:
			var m = g.mobs[k]
			if k == g.BOSS or m.body.position.distance_to(q) > 11 or not g.clear(q, m.body.position): continue
			m.stun = 1.68
			m.wind = 0.0
			m.dormant = false
			m.search = q
			m.remember = 5.0
func hit_from(where):
	var v = where - g.cam.position
	if v.length_squared() < 0.1: return
	if pulses.size() >= 5: pulses.pop_front()
	pulses.append([atan2(v.x, -v.z), g.stage_time + 0.84])
	alert.queue_redraw()
func draw_warnings():
	for row in pulses:
		var a = row[0] + g.cam.rotation.y - PI * 0.5
		var t = clampf((row[1] - g.stage_time) / 0.84, 0.0, 1.0)
		alert.draw_arc(Vector2(640, 360), 91.0 + 9.0 * t, a - .27, a + 0.27, 15, Color(0.99, 0.31, 0.13, t), 5.0, true)
func animate(p, dt):
	if before != p.weapon:
		if before >= 0: stepping = 1.0
		before = p.weapon
		inspect_time = 0.0
	stepping = move_toward(stepping, 0.0, dt * 5.6)
	var dip = sin(PI * stepping)
	g.gun.rotation.x -= 0.28 * dip
	g.gun.position.y -= 0.038 * dip
	if p.load > 0 and not last_reload and g.quality.active > 0 and p.weapon not in [2, 7, 10]:
		var mag = g.arena.block(g.arena, g.cam.position + g.cam.global_basis * Vector3(0.083, -.12, -.27), Vector3(0.03, 0.108, 0.054), "242b2f")
		mag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tw = mag.create_tween()
		tw.tween_property(mag, "position", mag.position + g.cam.global_basis * Vector3(0.21, -1.4, -.18), 0.53).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(mag, "rotation", Vector3(2.0, 1.0, 2.0), 0.53)
		tw.tween_callback(mag.queue_free)
	last_reload = p.load > 0
	if p.load > 0 or g.ads > 0.15 or g.recoil > 0.08 or p.act > 0 or g.trigger: inspect_time = 0.0
	inspect_time = maxf(0.0, inspect_time - dt)
	check = lerpf(check, sin(inspect_time * PI / 2.1), minf(dt * 18.0, 1.0))
	if check > 0.001:
		g.gun.rotation += check * Vector3(0.04, 1.03, -.47)
		g.gun.position += check * Vector3(0.013, 0.044, -.018)
func draw(p, dt):
	var remaining = dazzled[p.slot]
	screen.visible = remaining > 0 and p.dead <= 0 and not g.ui.pause.visible
	if screen.visible: screen.color = Color(0.76, 0.81, 0.78, minf(0.94, remaining * 1.34))
	if not pulses.is_empty():
		while not pulses.is_empty() and pulses[0][1] < g.stage_time: pulses.pop_front()
		alert.queue_redraw()
	var d = g.duel
	belt.visible = d.enabled and not g.rival.on and (d.phase == d.PREVIA or (p.dead > 0 and p.dead < 10.0 and d.is_live())) and not g.ui.pause.visible and not g.ui.plano.visible
	if belt.visible:
		for j in 11:
			var l = badge[j]
			var selected = j == d.main[p.slot]
			l.text = KEYCAP[j] + "\n" + DESCR[j]
			l.modulate = Color("ffcd72" if selected else "92b4bd")
			if l.get_meta("sel", -1) != int(selected):
				l.set_meta("sel", int(selected))
				l.add_theme_stylebox_override("normal", g.ui.style(Color("3c3640" if selected else "0d2229")))
		g.ui.prompt.text = ""
		if g.last24.active: g.ui.hint.text = "M   Mapa     ·     N   Cegadora\nP   Ascensor y compuerta"
	if d.enabled and d.is_live() and not g.rival.on:
		g.ui.hint.text = "C  Señal   ·   M  Mapa   ·   I  Inspección\nN  Cegadora  %d    Y  Granada    G  Humo" % ammo[p.slot]
		if d.flag.rules == 0 and not g.last24.active: g.ui.hint.text += "\nV / B   Marcar objetivo"
	if fuse.is_empty() and flares.is_empty(): return
	var present = []
	for r in fuse:
		var k = r[3]
		present.append(k)
		if not flares.has(k):
			flares[k] = g.arena.cone(g.arena, r[0], 0.06, 0.06, 0.22, "ffce65", 8)
		var t = clampf((g.stage_time - r[2]) / 0.76, 0.0, 1.0)
		flares[k].position = r[0].lerp(r[1], t) + Vector3.UP * (1.2 * sin(PI * t))
		flares[k].rotation.z = t * 9.0
	for k in flares.keys():
		if k not in present:
			flares[k].queue_free()
			flares.erase(k)
