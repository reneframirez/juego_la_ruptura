extends RefCounted


const TAPES = [Vector3(4.48, 0.77, 90), Vector3(-4.48, 0.77, 55), Vector3(4.5, 1.01, 14)]
const WORDS = ["Aquí Vidal. Sellamos las puertas. Hay algo respirando bajo los asientos. No corran.", "Alma, si me oyes, corta la corriente. La cosa del túnel sigue el ruido.", "Último tren a Valle Gris. Éramos doce. Solo quedo yo."]
const CAMPS = [Vector3(-9, 0, 66), Vector3(13, 0, -26)]
var g
var meter
var tape
var track = -1
var until = 0.0
var energy = 100.0
var exhausted = false
var outage = false
var backup = []
var leaves
var scars
var ambient
var birds = []
var flight = -15.0
var branch = 0.0
var storm = 0.0
var mist = []
func setup(game):
	g = game
	var u = g.ui
	meter = u.label(u.hud, "", 965, 121, 284, 29, 16, Color("a4efe6"), true, 1)
	meter.add_theme_stylebox_override("normal", u.style(Color("08161de2")))
	meter.hide()
func reset():
	meter.hide()
	tape = null
	ambient = null
	track = -1
	until = 0.0
	energy = 100.0
	exhausted = false
	outage = false
	backup.clear()
	birds.clear()
	flight = -15.0
	branch = 0.0
	storm = 0.0
	mist.clear()
	leaves = null
	scars = null
func build():
	var a = g.arena
	if g.phase == 2:
		tape = AudioStreamPlayer.new()
		a.add_child(tape)
		tape.bus = "Radio"
		for l in a.flicker: backup.append(l.light_color)
		for j in TAPES.size():
			var q = TAPES[j]
			var side = sign(q.x)
			if j == 2: a.block(a, q - Vector3.UP * 0.565, Vector3(0.81, 0.89, 0.8), "30404d")
			a.block(a, q, Vector3(0.25, 0.34, 0.51), "263439")
			a.block(a, q + Vector3(-side * 0.13, 0.05, 0), Vector3(0.018, 0.065, 0.34), "ffce65")
			for n in [-1, 1]: a.block(a, q + Vector3(0, 0.226, 0.18 * n), Vector3(0.045, 0.13, 0.04), "131c25")
			a.block(a, q + Vector3(0, 0.29, 0), Vector3(0.045, 0.03, 0.399), "131c25")
			a.sign3("▶  0" + str(j + 1), q + Vector3.UP * 0.53, -side * PI / 2, 0.0025, "ffce65")
			a.get_child(-1).billboard = BaseMaterial3D.BILLBOARD_ENABLED
			a.get_child(-1).visibility_range_end = 9.0
	if g.phase != 1: return
	var fog = ShaderMaterial.new()
	fog.shader = preload("res://Bruma23.gdshader")
	for q in [Vector3(-6, 0, 48), Vector3(12, 0, 6), Vector3(-13, 0, -42), Vector3(0, 0, -69)]:
		var node = MeshInstance3D.new()
		node.mesh = QuadMesh.new()
		node.mesh.size = Vector2(29, 5)
		node.material_override = fog
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = 53.0
		node.position = a.tierra(q) + Vector3.UP * 1.21
		a.add_child(node)
		mist.append(node)
	scars = Node3D.new()
	a.add_child(scars)
	for j in 12:
		var q = a.tierra(Vector3((5 + j % 4) * (-1 if j % 2 else 1), 0, 57 - 11 * j))
		for i in 3:
			var spike = a.cone(scars, q + Vector3(i * 0.31, 0.34 + i * 0.19, 0), 0.21, 0.01, 1.5 + i * 0.54, "ff5322" if i == 1 else "462438", 5)
			spike.rotation.z = (1 - i) * 0.55 + 0.1
			spike.visibility_range_end = 40.0
	scars.hide()
func near_tape(p):
	for j in TAPES.size():
		if p.body.position.distance_to(TAPES[j]) < 2.45 and g.clear(p.body.position + Vector3.UP * 1.15, TAPES[j]): return j
	return -1
func listen(j):
	if not is_instance_valid(tape) or j < 0 or j >= WORDS.size(): return
	track = j
	tape.stream = load("res://eco/cinta%d.wav" % j)
	until = g.stage_time + maxf(7.0, tape.stream.get_length() + 0.36)
	if not g.in_test: tape.play()
func flicker(a, dt):
	var off = g.seal > 0
	if outage != off:
		outage = off
		g.play("relay", -6)
	a.atmosphere.ambient_light_energy = move_toward(a.atmosphere.ambient_light_energy, 0.118 if off else 0.49, dt * 0.85)
	for j in a.flicker.size():
		var l = a.flicker[j]
		l.light_color = Color("ff3918") if off else backup[j]
		if off: l.light_energy = 0.38 + 0.42 * (sin(g.stage_time * 2.0) + 1.0)
func subtitle(line):
	g.ui.card.show()
	g.ui.subtitle.show()
	g.ui.subtitle.text = line
func metro(p, dt):
	flicker(g.arena, dt)
	if exhausted: g.lamps_on = false
	var on = g.lamps_on and p.dead <= 0
	energy = clampf(energy + dt * (-1.25 if on else 4.7), 0.0, 100.0)
	if energy <= 0.0 and on:
		exhausted = true
		g.lamps_on = false
		g.play("light", -7)
	if energy >= 12.0: exhausted = false
	g.lamp.visible = g.lamps_on and p.dead <= 0
	meter.visible = p.dead <= 0 and not g.ui.plano.visible and not g.ui.pause.visible
	meter.modulate = Color("ff9267") if energy < 22 else Color.WHITE
	meter.text = "U   ·   " + ("RESERVA" if outage else "LINTERNA") + "   /   " + str(int(energy)) + " %" + ("   ↑" if not g.lamps_on else "")
	if track >= 0 and until > g.stage_time:
		subtitle("0%d   /   " % (track + 1) + WORDS[track])
	elif near_tape(p) >= 0: subtitle("E    /    Escuchar el registro de emergencia  ·  La patrulla también lo oirá.")
	elif g.stage_time < 9.0: subtitle("Hay cuerpos entre los vagones. Avanza agachado. Apaga la linterna con U para recargarla.")
func startled(_origin): pass
func update(p, dt):
	if g.phase not in [1, 2]: return
	if g.ui.pause.visible and g.mode == "solo": dt = 0.0
	if g.phase == 2:
		metro(p, dt)
		return
	var t = g.stage_time
	var w = g.weather_id
	var visible = g.quality.active > 0
	for m in mist: m.visible = visible and w != 0
	scars.visible = w >= 2
	if w == 3:
		if is_instance_valid(ambient): ambient.volume_db = move_toward(ambient.volume_db, -75.0, dt * 36.0)
		return
	if w == 2 and t > storm:
		storm = t + 12.4
		g.play("echo", -6)
		var tw = g.arena.create_tween()
		tw.tween_property(g.arena.atmosphere, "ambient_light_energy", 0.89, 0.24)
		tw.tween_property(g.arena.atmosphere, "ambient_light_energy", 0.55, 0.84)
	if t > branch:
		branch = t + 1.0
		for m in g.mobs.values():
			var r = m.body.position.distance_to(p.body.position)
			var pos = m.body.position
			var moving = pos.distance_to(m.get("leaf_pos", pos)) > 0.4
			m.leaf_pos = pos
			if r > 3 and r < 17 and moving:
				g.cue("branch", m.body.position, -10)
				branch += 1.05
				break
	for i in CAMPS.size():
		if p.body.position.distance_to(CAMPS[i]) < 3.6 and g.wave < 0:
			subtitle(["BITÁCORA   /   «El tren salió vacío. Juraría que vi a Alma en la ventana».", "BITÁCORA   /   «Vidal guardó las cintas en los vagones. Agáchate. No los despiertes»."][i])
