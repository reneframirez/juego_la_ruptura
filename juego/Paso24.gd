extends RefCounted
const Juntar = preload("res://Juntar10.gd")
const GATE = Vector3(0, -3.6, 27.85)
var g
var glass = []
var wood = []
var hp = []
var lift = []
var gate
var open = -10.0
var seats = []
var ready = false
var memo = []
var route = [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
var watch = 0.0
var pref = [1, 1]
var hint
func setup(game):
	g = game
	hint = g.ui.label(g.ui.hud, "", 358, 206, 564, 34, 17, Color("92fcf2"), true, 1)
	hint.add_theme_stylebox_override("normal", g.ui.style(Color("061721ed")))
	hint.hide()
func clean():
	ready = false
	glass = []
	wood = []
	hp = []
	memo = []
	lift = []
	gate = null
	seats = []
	open = -10.0
	watch = 0.0
	route = [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
	pref = [1, 1]
	hint.hide()
func pack():
	return [hp, open, seats]
func read(v):
	if not ready or hp.size() != v[0].size(): return
	hp = v[0]
	open = v[1]
	seats = v[2]
	sync()
func reset():
	if not ready: return
	for i in hp.size(): hp[i] = 1 if glass[i][2] else 3
	open = -10.0
	for s in seats:
		s[0] = -1
		s[1] = -10.0
	update_gate()
	sync()
func solid(root, sz):
	var b = StaticBody3D.new()
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = sz
	b.add_child(shape)
	root.add_child(b)
	b.collision_layer = 5
	b.collision_mask = 0
	return b
func shield(q, window, mat):
	var a = g.arena
	var root = Node3D.new()
	a.add_child(root)
	root.position = q
	var size = Vector3(0.045, 1.54, 2.13) if window else Vector3(0.23, 1.59, 2.62)
	var body = solid(root, size)
	body.set_meta("break24", hp.size())
	glass.append([root, body, window])
	hp.append(1 if window else 3)
	if window:
		var sheet = a.block(root, Vector3.ZERO, size, "89c3ba")
		sheet.material_override = mat
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for h in [-.58, 0.58]:
			a.block(root, Vector3(0, h, 0), Vector3(0.05, 0.028, 2.1), "719696")
	else:
		for j in 6:
			var plank = a.block(root, Vector3(0, -.648 + j * 0.261, 0), Vector3(0.136, 0.254, 2.62), "826039")
			plank.material_override = a.mosaico(2, 2)
		for s in [-1, 1]:
			a.block(root, Vector3(0, 0, s * 1.08), Vector3(0.22, 1.62, 0.1), "4e382a")
			a.block(root, Vector3(0.093 * s, 0, 0), Vector3(0.041, 0.135, 2.91), "795032").rotation.x = 0.48
		var cell = a.red
		for j in range(-1, 2):
			cell.set_point_solid(Vector2i(roundi(q.x), roundi(q.z) + j))
func build():
	if not g.duel.enabled or g.phase != 5: return
	ready = true
	var a = g.arena
	var postes = Node3D.new()
	a.add_child(postes)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.52, 0.85, 0.88, 0.23)
	mat.roughness = 0.15
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if g.maps25.current:
		for row in g.maps25.map.boards:
			shield(Vector3(row[0], row[1], row[2]), row[3], mat)
		for part in glass: Juntar.grupo(part[0])
		memo = hp.duplicate()
		return
	gate = Node3D.new()
	a.add_child(gate)
	gate.position = GATE
	var door = solid(gate, Vector3(0.23, 2.66, 4.21))
	door.position.y = 1.33
	for i in 12:
		a.block(gate, Vector3(0, 0.105 + i * 0.22, 0), Vector3(0.21, 0.21, 4.24), "2f4349" if i % 2 else "1e2e37")
	for s in [-1, 1]:
		for j in 6:
			a.block(gate, Vector3(0.117 * s, 0.32, (j - 2.5) * 0.63), Vector3(0.018, 0.33, 0.31), "ffce65").rotation.x = 0.53
		a.block(gate, Vector3(0.129 * s, 1.7, 0), Vector3(0.045, 0.035, 3.61), "8fffee")
		a.sign3("P   /   COMPUERTA", GATE + Vector3(s * 0.21, 1.32, 0), PI / 2 * s, 0.0038, "ffce65")
		var sign_node = a.get_child(-1)
		sign_node.reparent(gate)
		a.sign3("↓   PASARELA   ↓", Vector3(s * 28.4, -.39, 31.33), 0.0, 0.0042, "8fffee")
		for x in range(26, 31): a.red.set_point_solid(Vector2i(x * s, 31))
		for j in [-1, 1]:
			for k in [-1, 1]: shield(Vector3(48.04 * s, 4.905, 22.4 * j + k * 1.295), true, mat)
			shield(Vector3(28 * s, 0.795, j * 6.85), false, mat)
			shield(Vector3(42 * s, 0.795, j * 13.6), false, mat)
			var q = Vector3(s * 30.81, 0.0, j * 13.44)
			var deck = Node3D.new()
			a.add_child(deck)
			deck.position = q
			a.block(deck, Vector3.DOWN * 0.086, Vector3(3.18, 0.2, 3.24), "405263").material_override = a.mosaico(3)
			for n in [-1, 1]:
				a.block(deck, Vector3(n * 1.44, 0.026, 0), Vector3(0.083, 0.02, 3.21), "ffce65")
				a.block(postes, q + Vector3(0, 3.7, n * 1.78), Vector3(0.32, 7.4, 0.29), "455561")
				a.block(postes, q + Vector3(0, 3.66, n * 1.612), Vector3(0.08, 7.28, 0.027), "8fffee")
			a.sign3("↑   P", q + Vector3(0, 1.04, 1.23), -s * PI / 2, 0.004, "ffce65")
			a.get_child(-1).billboard = BaseMaterial3D.BILLBOARD_ENABLED
			a.get_child(-1).visibility_range_end = 15.0
			lift.append([q, deck])
			seats.append([-1, -10.0])
	for j in range(-3, 4):
		var l = OmniLight3D.new()
		a.add_child(l)
		l.position = Vector3(8.0 * j, -1.52, 28.0)
		l.light_color = Color("65cfe1" if j else "ffb657")
		l.light_energy = 1.19
		l.omni_range = 5.5
		l.distance_fade_enabled = true
		l.distance_fade_begin = 18.0
		l.distance_fade_length = 7.0
	for part in glass: Juntar.grupo(part[0])
	for par in lift: Juntar.grupo(par[1])
	Juntar.grupo(gate)
	Juntar.grupo(postes)
	memo = hp.duplicate()
func sync():
	for i in hp.size():
		if memo[i] == hp[i]: continue
		memo[i] = hp[i]
		var part = glass[i]
		var intact = hp[i] > 0
		part[0].visible = intact
		part[1].collision_layer = 5 if intact else 0
		if not part[2]:
			var q = part[0].position
			for j in range(-1, 2): g.arena.red.set_point_solid(Vector2i(roundi(q.x), roundi(q.z) + j), intact)
		if not intact:
			var pos = part[0].position
			g.cue("steel" if part[2] else "timber", pos, -5.0)
			if g.quality.active > 0 and g.cam.position.distance_squared_to(pos) < 900:
				for j in 7:
					var frag = g.arena.block(g.arena, pos + Vector3(0, 0.5 * sin(j), 0.7 * cos(j)), Vector3(0.023, 0.098, 0.185), "bfdbe4" if part[2] else "9c6035")
					var tw = frag.create_tween()
					tw.tween_property(frag, "position", frag.position + Vector3(0.48 * sin(j), -1.42, cos(j) * 0.4), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					tw.parallel().tween_property(frag, "rotation", Vector3(3, j, 2), 0.36)
					tw.tween_callback(frag.queue_free)
func punch(hit, w, melee):
	var i = hit.collider.get_meta("break24")
	hp[i] = maxi(0, hp[i] - (2 if melee or w in [4, 8, 10] else 1))
	sync()
	if melee: return 0.0
	if glass[i][2]: return 0.84
	if w in [1, 4, 5, 6, 8, 10]: return 0.53
	return 0.0
func update_gate():
	if not is_instance_valid(gate): return
	gate.position.y = GATE.y - 2.89 * smoothstep(0.0, 0.89, g.stage_time - open) if open >= 0 else GATE.y
func interact(p):
	if not ready or g.maps25.current or p.dead > 0 or not g.duel.is_live(): return
	if open < 0 and p.body.position.distance_to(GATE) < 3.45:
		open = g.stage_time
		g.announce("Pasarela inferior   /   Compuerta desbloqueada")
		return
	for i in lift.size():
		if p.body.position.distance_to(lift[i][0]) < 1.62 and g.stage_time - seats[i][1] > 4.5:
			seats[i] = [p.slot, g.stage_time]
			p.act = 0
			p.body.velocity = Vector3.ZERO
			return
func ride(p):
	if not ready: return false
	for i in seats.size():
		if seats[i][0] != p.slot: continue
		var age = g.stage_time - seats[i][1]
		if age > 1.8:
			seats[i][0] = -1
			return false
		var q = lift[i][0]
		p.body.position = q + Vector3.UP * (0.04 + 7.06 * smoothstep(0.0, 1.43, age)) + Vector3.RIGHT * sign(q.x) * smoothstep(1.46, 1.8, age) * 2.38
		p.air = true
		p.body.velocity = Vector3.ZERO
		return true
	return false
func sample():
	if not ready or not g.duel.is_live() or g.stage_time < watch: return
	watch = g.stage_time + 0.8
	for f in 2:
		for j in 3: route[f][j] *= 0.958
		for p in g.peers.values():
			if p.dead > 0 or g.team[p.slot] == f or absf(p.body.position.x) > 54.0: continue
			for a in g.peers.values():
				if g.team[a.slot] != f or a.dead > 0: continue
				var v = p.body.position + Vector3.UP
				var src = a.body.position + Vector3.UP
				if src.distance_to(v) < 44 and g.clear(src, v) and not g.duel.obscured(src, v):
					route[f][1 + int(signf(v.z)) if absf(v.z) > 11 else 1] += 1.0
					break
		pref[f] = route[f].find(route[f].max()) if route[f].max() > 4.0 else 1
func draw(p):
	if not ready or g.maps25.current: return
	update_gate()
	hint.hide()
	for i in lift.size():
		var age = g.stage_time - seats[i][1]
		lift[i][1].position.y = 7.02 * (smoothstep(0.0, 1.43, age) - smoothstep(2.02, 4.42, age))
		if age >= 4.5 and p.body.position.distance_to(lift[i][0]) < 1.62: hint.text = "P   /   Ascensor al tejado"; hint.show()
	if open < 0 and p.body.position.distance_to(GATE) < 3.45:
		hint.text = "P   /   Abrir compuerta de mantenimiento"
		hint.show()
	if p.dead > 0 or not g.duel.is_live() or g.ui.plano.visible or g.ui.pause.visible: hint.hide()
