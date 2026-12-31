extends RefCounted
const SITES = [Vector3(19, 0, 61), Vector3(11, 0, 38), Vector3(22, 0, -26), Vector3(-27, 0, 16), Vector3(-16, 0, -59)]
const SHORT = ["Torre", "Puesto", "Cazador", "Búnker", "Iglesia"]
const NOTES = ["Nadie volvió de la presa.", "Salimos sin órdenes. Que nos perdonen.", "No soportan los silbatos.", "El último tren iba vacío.", "Alma, si oyes las campanas, corre."]
const DOOR = Vector3(0, 1.4, 52.0)
var g
var difficulty = 1
var hint
var event = -1
var storm = -1.0
var survivor
var broken = false
var barrier
var slab
var sample = 0.0
var tactic = -1
var memory = { }
var rescued = false
func setup(game):
	g = game
	hint = g.ui.label(g.ui.hud, "", 329, 178, 622, 34, 17, Color("96f9e6"), true, 1)
	hint.add_theme_stylebox_override("normal", g.ui.style(Color("041920eb")))
	hint.hide()
func clean():
	safe_until05 = 0.0
	hint.hide()
	event = -1
	storm = -1.0
	survivor = null
	broken = false
	barrier = null
	slab = null
	sample = 0.0
	tactic = -1
	memory = { }
	rescued = false
func pack():
	return [difficulty, event, storm, broken, rescued]
func read(v):
	difficulty = v[0]
	event = v[1]
	storm = v[2]
	if v[3]: shatter()
	rescued = v[4]
	update_rescue()
func choose(job, j):
	if tactic < 0 or j % [5, 3, 3, 2][difficulty] != 1: return job
	return [4, 2, 3, 1][tactic]
func track():
	var weight = [0, 0, 0, 0]
	for p in g.peers.values():
		if p.dead > 0: continue
		var q = p.body.position
		var m = memory.get(p.slot, [q, 0, 0, 0, 0])
		m[1] = clampi(m[1] + (1 if q.distance_to(m[0]) < 2.3 else -2), 0, 9)
		m[2] = clampi(m[2] + (1 if q.y > g.arena.altura(q) + 3.0 else -1), 0, 8)
		m[3] = clampi(m[3] + (1 if p.weapon in [4, 10] else -1), 0, 8)
		var indoors = false
		for h in g.arena.REFUGIOS:
			if h.distance_to(q) < 4.4: indoors = true
		m[4] = clampi(m[4] + (1 if indoors else -1), 0, 8)
		m[0] = q
		memory[p.slot] = m
		for i in 4: weight[i] = maxi(weight[i], m[[2, 1, 3, 4][i]])
	tactic = weight.find(weight.max()) if weight.max() >= 4 else -1
var safe_until05 = 0.0
func tick(dt):
	if g.phase != 1: return
	sample -= dt
	if sample > 0: return
	sample = 0.88
	track()
	if event >= 0 or g.flags == 7: return
	var kind = g.field_seed % 5


	if kind >= 2:
		if g.wave not in [0, 1] or g.preparing or g.mobs.is_empty() or g.mobs.size() >= 13: return
		if g.wave == 0 and g.stage_time < safe_until05: return
	elif g.wave >= 0: return
	for p in g.peers.values():
		if p.dead > 0: continue
		for j in 5:
			if p.body.position.distance_to(SITES[j]) > 9: continue
			event = j
			if kind == 0: storm = g.stage_time + 27.0
			elif kind == 1: update_rescue()
			else:
				var n = mini(13 - g.mobs.size(), [0, 0, 2, 3, 1][kind] + (1 if g.peers.size() > 2 else 0))
				for i in n:
					var q = SITES[j] + Vector3(11, 0, 0).rotated(Vector3.UP, g.field_seed % 6 + TAU * i / n)
					var k = 780 + i
					var job = 6 if kind == 4 else (3 if kind == 3 else i % 3)
					g.mob(k, g.arena.free_place(q), 1 if job == 1 else 0, 2)
					g.guard_pack(k, job)
					var m = g.mobs[k]
					m.search = p.body.position + Vector3.UP
					m.remember = 10.0
					m.cool = 2.1
					if kind == 4:
						m.max += 140
						m.hp = m.max
						m.rage = 4.0
			g.announce(["Frente de tormenta   /   27 s", "Superviviente   /   Busca el alijo y pulsa E", "Patrulla en el perímetro", "¡Emboscada!   /   Busca cobertura", "Un veterano vigila el puesto"][kind])
			return
func update_rescue():
	if event < 0 or g.field_seed % 5 != 1 or g.phase != 1 or not is_instance_valid(g.arena): return
	if rescued:
		if is_instance_valid(survivor): survivor.hide()
	elif not is_instance_valid(survivor):
		survivor = g.arena.unit(0, 0)
		survivor.collision_layer = 0
		survivor.position = SITES[event] + Vector3(-1.35, 1.06, 1.3)
		survivor.rotation.y = 2.65
func near(p):
	for j in 5:
		if p.body.position.distance_to(SITES[j] + Vector3(0, 0.7, 1.5)) < 2.65: return j
	return -1
func search(p, id):
	var j = near(p)
	if j < 0: return false
	if event == j and g.field_seed % 5 == 1 and not rescued:
		rescued = true
		update_rescue()
		for o in g.peers.values(): o.kit += 1
		g.announce("MÉDICA   /   Gracias. Un botiquín para cada uno.")
	var bit = 1 << (22 + j)
	if p.loot & bit:
		if j == 0:
			p.body.position = SITES[0] + Vector3(0, 5.08, 0)
			p.body.velocity = Vector3.ZERO
		return true
	p.loot |= bit
	g.give(p, j + 6)
	g.inform(id, g.TYPE[j + 6] + "    /    «" + NOTES[j] + "»")
	return true
func draw(p):
	hint.hide()
	if p.dead > 0 or g.ui.plano.visible or g.ui.pause.visible: return
	if g.phase == 1:
		var j = near(p)
		if j < 0: return
		if not p.loot & (1 << (22 + j)):
			hint.text = "E    /    " + SHORT[j] + "    ·    " + g.TYPE[j + 6] + ("   +   rescatar" if event == j and g.field_seed % 5 == 1 and not rescued else "")
		elif j == 0: hint.text = "E   /   Subir a la torre"
		else: return
		hint.show()
	if g.phase == 2 and g.mobs.has(614) and p.body.position.distance_to(g.mobs[614].body.position) < 18:
		hint.text = "EL CIEGO    /    Agáchate y camina despacio. Usa un señuelo."
		hint.show()
static func plate(a, q, dim, t = 2):
	var board = a.block(a, q, dim, "746459", true)
	board.material_override = a.mosaico(t)
	return board
static func sites(a):
	for i in 5:
		var q = SITES[i]
		var box = q + Vector3(0, 0.34, 1.47)
		a.block(a, box, Vector3(1.54, 0.67, 0.76), "324444")
		a.block(a, box + Vector3.UP * 0.352, Vector3(1.62, 0.08, 0.81), "647463")
		for s in [-1, 1]:
			a.block(a, box + Vector3(s * 0.51, 0, 0), Vector3(0.09, 0.79, 0.84), "172527")
			a.block(a, box + Vector3(s * 0.51, 0.11, 0.426), Vector3(0.06, 0.18, 0.04), "8fffee")
			a.block(a, box + Vector3(0, 0.593, s * 0.09), Vector3(0.84, 0.085, 0.065), "16242b")
		a.block(a, box + Vector3(-.42, 0.57, 0), Vector3(0.34, 0.18, 0.23), "95623a")
		a.sign3(SHORT[i].to_upper() + "    /    0" + str(i + 1), box + Vector3(0, 0.9, 0), 0, 0.0029, "8fffee")
		if i == 0:
			for s in [-1, 1]:
				for t in [-1, 1]: plate(a, q + Vector3(s * 1.86, 3.38, t * 1.83), Vector3(0.24, 6.94, 0.24))
				for j in [-1, 1]:
					a.beam(q + Vector3(s * 1.86, 0, -j * 1.81), q + Vector3(s * 1.86, 4.62, j * 1.81), 0.13, "615443")
				a.block(a, q + Vector3(0, 5.54, s * 1.84), Vector3(3.9, 0.15, 0.17), "594330")
				a.block(a, q + Vector3(s * 0.62, 2.4, 2.17), Vector3(0.09, 4.8, 0.11), "493a2e")
			for j in 13: a.block(a, q + Vector3(0, 0.28 + j * 0.36, 2.16), Vector3(1.32, 0.07, 0.12), "876c4c")
			plate(a, q + Vector3.UP * 4.74, Vector3(4.16, 0.24, 4.16))
			a.get_child(-1).set_meta("roof", true)
			for s in [-1, 1]: a.block(a, q + Vector3(s * 1.22, 7.22, 0), Vector3(2.74, 0.19, 4.92), "494035").rotation.z = -s * 0.32
		elif i == 1:
			for s in [-1, 1]:
				plate(a, q + Vector3(s * 2.84, 1.33, -.7), Vector3(0.2, 2.9, 0.23))
				for j in 3:
					for k in 5: a.block(a, q + Vector3(s * (2.87 + 0.08 * j), 0.17 + j * 0.3, k * 0.8 - 2), Vector3(0.72, 0.32, 0.78), "746647" if k % 2 else "5c6245").rotation.y = 0.07 * sin(k + j)
				a.wall(q + Vector3(2.87 * s, 0.44, -.38), Vector3(0.71, 0.89, 3.93))
				a.block(a, q + Vector3(s * 1.49, 2.75, -.32), Vector3(3.22, 0.11, 4.06), "585e3f").rotation.z = -s * 0.24
			a.sign3("MILICIA   /   312", q + Vector3(0, 2.51, 1.75), 0, 0.0044)
		elif i in [2, 3]:
			var mat = 0 if i == 3 else 2
			plate(a, q + Vector3(0, 1.49, -2.52), Vector3(6.15, 3.21, 0.43), mat)
			for s in [-1, 1]:
				plate(a, q + Vector3(2.94 * s, 1.49, -.35), Vector3(0.31, 3.21, 4.41), mat)
				plate(a, q + Vector3(2.18 * s, 1.05, 1.78), Vector3(1.61, 2.11, 0.28), mat)
				a.block(a, q + Vector3(s * 2.92, 2.41, 1.88), Vector3(0.18, 0.28, 0.18), "ffce65")
			if i == 3:
				plate(a, q + Vector3(0, 3.13, -.23), Vector3(7.12, 0.42, 5.96), 0)
				a.get_child(-1).set_meta("roof", true)
				a.sign3("B • 09    /    CUARENTENA", q + Vector3(0, 2.55, 1.9), 0, 0.004)
				for j in 7: a.block(a, q + Vector3(-2 + j * 0.67, 1.88, -2.2), Vector3(0.5, 0.13, 0.15), "111920")
			else:
				for s in [-1, 1]: a.block(a, q + Vector3(1.68 * s, 3.52, -.28), Vector3(3.87, 0.19, 5.97), "4a3c32").rotation.z = -s * 0.38
				a.cone(a, q + Vector3(0, 2.21, -2.12), 0.4, 0.4, 0.16, "d6c49a").rotation.x = PI * 0.5
				for s in [-1, 1]:
					for j in 3: a.beam(q + Vector3(0.22 * s, 2.31, -2.12), q + Vector3((0.45 + j * 0.28) * s, 3.02 - j * 0.22, -2.08), 0.054, "d4ba89")
		else:
			plate(a, q + Vector3(0, 2.34, -3.7), Vector3(5.38, 4.9, 0.47), 0)
			for s in [-1, 1]:
				for j in 2: plate(a, q + Vector3(s * 3.52, 0.37, 1.18 + 1.68 * j), Vector3(2.15, 0.71, 0.45))
				a.beam(q + Vector3(0, 7.71, 0.2), q + Vector3(4.15 * s, 5.2, 0.2), 0.34, "554638")
			a.block(a, q + Vector3(0, 3.07, -3.42), Vector3(0.18, 2.36, 0.14), "bb8248")
			a.block(a, q + Vector3(0, 3.56, -3.42), Vector3(1.63, 0.16, 0.14), "bb8248")
func build():
	if g.phase != 2: return
	var a = g.arena
	var material = ShaderMaterial.new()
	material.shader = preload("res://Filtracion24.gdshader")
	for patch in [[0, 52, 3.1, 23], [3.6, 47, 4.1, 15], [-8.83, 43, 4.8, 10]]:
		a.block(a, Vector3(patch[0], 0.022, patch[1]), Vector3(patch[2], 0.025, patch[3]), "10252e").material_override = material
	var car = Node3D.new()
	a.add_child(car)
	car.position = Vector3(-4.8, 0.57, 103)
	car.rotation = Vector3(0.11, -.226, -.33)
	a.block(car, Vector3(0, 0, 0), Vector3(3.21, 0.69, 7.4), "2f4048").material_override = a.mosaico(3)
	a.block(car, Vector3(0, 3.31, 0.5), Vector3(3.32, 0.29, 6.12), "566366")
	for s in [-1, 1]:
		a.block(car, Vector3(s * 1.49, 1, 0), Vector3(0.21, 1.51, 7.3), "606e71")
		a.block(car, Vector3(s * 1.6, 1.44, 0), Vector3(0.054, 0.27, 7.33), "ae3d21")
		for j in 5: a.block(car, Vector3(s * 1.49, 2.36, 1.45 * j - 2.55), Vector3(0.21, 1.74, 0.16), "7b8682")
		a.block(car, Vector3(s * 0.91, 0.89, 3.66), Vector3(0.58, 0.26, 0.09), "ff5322")
		a.block(car, Vector3(s * 0.82, 1.1, 3.49), Vector3(1.61, 1.82, 0.21), "424b4c")
		a.block(car, Vector3(s * 0.75, 2.54, 3.48), Vector3(1.31, 0.99, 0.12), "111d26")
	for j in 4:
		var local = Vector3(0, 1.05, j * 1.86 - 2.73)
		a.wall(car.transform * local, Vector3(3.32, 3.16, 1.9))
		a.get_child(-1).rotation = car.rotation
	a.sign3("TREN 13   /   FIN DE VÍA", Vector3(-4.9, 3.87, 97.8), PI, 0.003, "ffce65")
	for s in [-1, 1]:
		var c = Vector3(32 * s, 1.45, (90 if s < 0 else 52) - 12.8)
		a.block(a, c, Vector3(2.67, 1.55, 1.11), "344e50", true).material_override = a.mosaico(1)
		for j in 11: a.block(a, c + Vector3(-.95, 0.55 - .11 * j, 0.57), Vector3(0.61, 0.061, 0.08), "151f24")
		for j in 3: a.cone(a, c + Vector3(0.34 * j, 0.35, 0.59), 0.12, 0.12, 0.11, "ffce65" if j == 0 else "8fffee").rotation.x = PI * 0.5
		a.sign3("AUX 1   /   RESERVA" if s < 0 else "REFUGIO   /   AUX 2", c + Vector3(0, 1.08, 0), 0, 0.0038)
	barrier = Node3D.new()
	a.add_child(barrier)
	barrier.position = DOOR
	a.wall(DOOR, Vector3(2.65, 2.87, 0.16))
	slab = a.get_child(-1)
	slab.set_meta("roof", true)
	for j in 9: a.block(barrier, Vector3(0.307 * j - 1.226, 0, 0), Vector3(0.092, 2.8, 0.11), "675742")
	for y in [-1, 1]:
		a.block(barrier, Vector3(0, y, 0.08), Vector3(2.6, 0.14, 0.1), "90402d")
		a.block(barrier, Vector3(0, 0, 0.16), Vector3(3.2, 0.11, 0.071), "b48b46").rotation.z = y * 0.6
	if broken:
		broken = false
		shatter()
func shatter():
	if broken: return
	broken = true
	if not is_instance_valid(slab): return
	slab.collision_layer = 0
	var t = barrier.create_tween()
	t.tween_property(barrier, "position", DOOR - Vector3.UP * 3.2, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	g.cue("growl", DOOR, -3.0)
func decorate(m):
	m.max = 510 if g.mode == "solo" else 850
	m.hp = m.max
	var fig = m.body.get_meta("rig")
	fig.scale *= 1.38
	m.body.get_child(0).shape.height = 2.86
	m.body.get_child(0).position.y = 0.36
	var mask = BoneAttachment3D.new()
	fig.bones.add_child(mask)
	mask.bone_name = "Head"
	fig.tube(mask, Vector3(0, 0.069, 0), Vector3(0, 0.145, 0), 0.153, 0.154, "291d1a")
	for side in [-1, 1]:
		for j in 3:
			var v = Vector3((0.13 + 0.07 * j) * side, 0.34 - .075 * j, -.09)
			fig.tube(mask, Vector3(0.065 * side, 0.077, 0), v, 0.052, 0.014, "d2aa73")
			fig.tube(mask, v, v + Vector3(0.025 * side, 0.073, 0.03), 0.018, 0.001, "7c2e21")
	fig.weld(mask, "ciego24")
func blind(m, dt):
	m.cool -= dt
	m.remember -= dt
	var pos = m.body.position
	if pos.distance_to(DOOR) < 2.8: shatter()
	if m.wind > 0:
		m.wind -= dt
		if m.wind <= 0:
			m.cool = 1.76
			m.swing = 0.47
			for p in g.peers.values():
				var q = g.watch(m, p)
				if p.dead <= 0 and q.distance_to(pos) < 3.7 and q.distance_to(m.aimpoint) < 2.32 and g.clear(pos, q): g.hurt(p, 54)
		return
	var closest = 999.0
	var chosen = null
	for p in g.peers.values():
		if p.dead > 0: continue
		var q = g.watch(m, p)
		var dist = q.distance_to(pos)
		var gun = p.noise_tick > m.get("heard", -1001) and g.tick - p.noise_tick < 80 and p.noise_point.distance_to(pos) < (11.0 if p.weapon == 9 else 44.0)
		var step = not p.low and p.body.velocity.length() > 1.3 and dist < (21.0 if p.sprint else 6.5)
		if dist < 1.44 or (g.ringing10 <= 0 and (gun or step)):
			var cost = dist - (40 if gun else 0)
			if cost < closest:
				closest = cost
				chosen = p.noise_point if gun else q
				if gun: m.heard = p.noise_tick
	if chosen != null:
		if m.remember < 0:
			g.howl(pos, g.serial)
			if g.mode == "host": g.howl.rpc(pos, g.serial)
		m.search = chosen
		m.remember = 7.2
	if m.remember <= 0: return
	if pos.distance_to(m.search) > 2.44: g.travel(m, m.search, dt, 6.73)
	elif m.cool <= 0:
		m.wind = 0.81
		m.aimpoint = m.search
		m.remember = 0.0
		g.spot(m, m.search, dt)
		g.cue("growl", pos, -4.0)
