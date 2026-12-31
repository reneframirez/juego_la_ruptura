extends RefCounted
const C = preload("res://Catalogo28.gd")
const REGION = preload("res://Comarca28.gd")
var map = REGION.new()
var ui = preload("res://Mesa28.gd").new()
var s
var g
var d = { }
var rules = C.DEFAULT.duplicate()
var seq = 0
var meter = 0.0
var eco = 0.0
var sync = 0.0
var save_due = 0.0
var first = false
var last_day = 1
var flash = 0.0
var dirty = true
var rescue291 = { }
var hunters292 = { }
var shots292 = { }
var calls = 0
var load_seen = { }
var people_names = ["Conejo", "Ciervo", "Pez", "Ave", "Perro", "Lobo", "Comerciante", "Caminante", "Saqueador", "Vigía"]
var event_list = ["Caja de socorro", "Convoy detenido", "Ambulancia volcada", "Señal de Vidal", "Alarma de evacuación", "Alijo del guardabosques", "Petición de ayuda", "Helicóptero caído", "Radio de emergencia", "Migración de infectados"]
var flavor = ["La nieve borró la carretera. Dejamos víveres en los silos.", "La patrulla no volvió del norte. No sigan sus luces.", "Vidal dejó una llave debajo del asiento. Llegamos tarde.", "Si oyen tres pulsos, crucen hacia la antena del norte.", "La alarma todavía funciona. Salgan del camino.", "Volveré por los perros cuando baje el río.", "Hay gente esperando en el mirador. Traigan vendas.", "Se perdió el contacto sobre la cordillera. Busquen la caja.", "A todos los puestos, apaguen los focos y esperen el alba.", "Una columna cruza el valle. No disparen desde la casa."]
var rng = RandomNumberGenerator.new()
func setup(owner):
	s = owner
	g = s.g
	ui.setup(self)
func profile(n):
	var b = s.packs[n]
	var gift = [[9, 31, 18], [29, 4, 4, 40], [21, 19, 18, 18], [27, 28, 5, 5], [25, 37, 39, 39], [80, 12, 12, 12]][rules[15]]
	for k in gift: b[k] += 1
	b[5] += 6
	b[6] += 3
	b[8] += 2
	b[7] += 2
	b[4] += 2
	b[11] += 1
	b[12] += 2
var red293 = preload("res://Red293.gd").new()
func init_world(saved):
	rescue291.clear(); hunters292.clear(); shots292.clear()
	if not saved.is_empty() and saved.has("tierra"): rules = saved.tierra.rules.duplicate()
	elif g.in_test and str(OS.get_cmdline_user_args()).contains("26") or (g.in_test and str(OS.get_cmdline_user_args()).contains("qa27-noche")): rules = [1, 0, 0, 1, 1, 1, 1, 4, 2, 1, 2, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0]
	elif not saved.is_empty(): rules[1] = 0; rules[2] = 0
	if g.noche.on:
		rules = C.DEFAULT.duplicate()
		rules[13] = 0; rules[14] = 0; rules[17] = 0; rules[12] = 0
	rng.seed = s.seed26
	d = { "rules": rules.duplicate(), "built": map.fixed.duplicate(true), "used": { }, "cars": [], "people": [], "drops": { }, "states": [], "xp": [], "tools": [0, 0, 0, 0], "home": [null, null, null, null], "dur": [{ }, { }, { }, { }], "known": [128, 128, 128, 128], "rep": [0, 0, 0, 0], "perma": [false, false, false, false], "counter": 1, "event": [], "next": 145.0, "dormant": [], "log": [], "rev": 1, "version": 28 }
	meter = 0.0
	sync = 0.0
	eco = 0.0
	save_due = 0.0
	calls = 0
	seq = 0
	first = false
	load_seen.clear()
	dirty = true
	for i in 4:
		var b = s.packs[i]
		while b.size() < C.ITEM.size(): b.append(0)
		if saved.is_empty(): profile(i)
		d.states.append([100.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 100.0, 0.0, 0.0, 0.0])
		d.xp.append([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	for z in [[0, -2, 137], [2, 2, 132], [1, 6, 103], [3, 3, 197], [4, 196, 3], [5, -199, 4], [1, -3, -196], [0, 400, 207], [4, 204, -401], [2, 98, -94], [5, -397, 4], [3, 195, 200]]:
		var idx = d.cars.size()
		d.cars.append([z[0], map.at(z[1], z[2]), 0.0, 75.0 if idx < 4 else 45.0, 32.0 if idx < 4 else 0.0, 0.0, [], { }, false, 0 if idx in [1, 2, 3] else (1 if idx == 0 else 2)])

	for i in 46:
		var type = i % 6
		var q = Vector3(rng.randf_range(-418.0, 418.0), 0, rng.randf_range(-418.0, 418.0))
		if type == 2: q.z = 50 + sin(q.x * PI / 50) * 4.0
		if i < 6: q = [Vector3(-8, 0, 135), Vector3(18, 0, 147), Vector3(11, 0, 52), Vector3(8, 0, 120), Vector3(6, 0, 117), Vector3(190, 0, -44)][i]
		if type != 2:
			if s.ridge295 and preload("res://Altura295.gd").en_roca(q.x, q.z): q.x = 81.0 if q.x > 0.0 else -281.0
			q = map.at(q.x, q.z)
		d.people.append([type, q, 40.0 + type * 12.0, q, -1, 0.0, float(i)])
	for info in [[6, 5, 128], [7, -7, 120], [6, 203, 2], [8, -196, -204], [8, -207, -201], [7, -5, 208], [6, -396, 1], [9, 3, -194], [8, 399, -206], [7, 196, 203]]:
		var q = map.at(info[1], info[2])
		d.people.append([info[0], q, 155.0 if rules[14] else 0.0, q, -1, 0.0, 1.0])
	for o in g.peers.values():
		if o.model.bones.has_node("Arca"):
			var paint = Color(["33614e", "9e502e", "285579", "d2d4ba"][rules[20]])
			o.model.bones.get_node("Arca").material_override.set_shader_parameter("accent", paint)
			o.model.bones.get_node("SuperHero_Male").material_override.set_shader_parameter("cloth", paint.darkened(0.26))
	if saved.has("tierra"):
		d = saved.tierra.duplicate(true)
		for row in d.cars: row[6] = []; row[5] = 0.0
		for p in g.peers.values():
			p.body.position = saved.positions[p.slot]
			p.dest = p.body.position
			if d.perma[p.slot]: p.dead = 999999.0; p.hp = 0; p.fallen26 = true; p.body.collision_layer = 0
		if g.mode != "client":
			for m in saved.get("near", []): revive(m)
	if g.noche.on: d.people.clear(); d.dormant.clear()
	last_day = s.day()
	map.open_world()
	red293.init(self, not saved.is_empty())
	map.stream()
	ui.reset()
func pack():
	return [d.cars, d.states, d.tools, d.perma, d.event, d.known, d.red293.serial, d.red293.clock]
func read(v):
	if d.is_empty(): return
	d.cars = v[0]
	d.states = v[1]
	d.tools = v[2]
	d.perma = v[3]
	d.event = v[4]
	d.known = v[5]
	if v.size() >= 8 and d.has("red293") and d.red293.serial == v[6] and d.red293.job >= 0: d.red293.clock = v[7]
func broadcast(dt):
	if g.mode != "host": return
	sync -= dt
	if sync > 0: return
	sync = 0.23
	var fresh = dirty
	for id in g.peers:
		if id <= 1: continue
		if not load_seen.has(id) or load_seen[id] != g.serial:
			fresh = true
			load_seen[id] = g.serial
	if fresh:
		var state = d.duplicate()
		state.erase("dormant")
		var bytes = var_to_bytes(state)
		g.district28.rpc(g.serial, bytes.size(), bytes.compress(FileAccess.COMPRESSION_ZSTD))
		dirty = false
	else:
		var a = []
		for i in d.people.size():
			var r = d.people[i]
			if r[2] <= 0 or s.director.distance2(r[1]) < 98.0 * 98.0: a.append([i, r[1], r[2], r[4]])
		g.people28.rpc(g.serial, a)
func receive(v):
	if d.is_empty(): return
	d = v
	rules = d.rules
	red293.reconcile()
	map.refresh()
	if ui.panel.visible: ui.redraw()
func change():
	dirty = true
	d.rev += 1
	map.refresh()
func weather():
	if rules[16]: return rules[16] - 1
	return 0 if s.elapsed < 150 else absi(hash([s.seed26, int(s.elapsed / 150.0)])) % 6
func limit(n):
	return 34.0 + (24 if s.packs[n][78] else (13 if s.packs[n][51] else 0)) + level(n, 1) * 1.2
func level(n, k): return mini(10, int(d.xp[n][k] / 15.0))
func xp(n, k, v = 1):
	d.xp[n][k] = mini(150, d.xp[n][k] + v)
func speed(n):
	var st = d.states[n]
	return clampf((1.0 - .23 * int(st[0] < 18) - .32 * int(st[2] > 0) - .19 * int(st[4] > 34) - .1 * int(st[7] < 18)) * (0.68 if C.weight(s.packs[n]) > limit(n) else 1.0) + 0.012 * level(n, 0), 0.39, 1.13)
func powered(pt):
	for r in d.built.values():
		if r[0] in [16, 19] and r[3] > 0 and pt.distance_squared_to(r[1]) < 324:
			if r[0] == 16 and r[4] and r[6] > 0: return true
			if r[0] == 19 and not s.night() and weather() != 3: return true
	return false
func near(pt, kinds, dist = 4.3):
	for i in d.built:
		var r = d.built[i]
		if r[0] in kinds and r[3] > 0 and r[1].distance_squared_to(pt) < dist * dist: return i
	return 0
func has_work(p, k):
	if k == 0: return true
	return near(p.body.position, [[0], [12], [13, 28], [27]][k]) != 0
func ride(n):
	for j in d.cars.size():
		if n in d.cars[j][6]: return j
	return -1
func craft(p, k):
	if k < 0 or k >= C.REC.size(): return ""
	var a = C.REC[k]
	var b = s.packs[p.slot]
	if not has_work(p, a[3]): return "Necesitas acercarte a una estación de tipo " + C.WORK[a[3]]
	for j in a[2]:
		if b[j] < a[2][j]: return "Falta " + C.ITEM[j]
	for j in a[2]: b[j] -= a[2][j]
	match a[0]:
		46: p.kit += 1
		47: p.stock[p.weapon] += g.CAP[p.weapon]
		48: g.grenades[p.slot] += 1
		_: b[a[0]] += a[1] + (1 if a[3] == 2 and level(p.slot, 6) >= 3 else 0)
	xp(p.slot, [9, 3, 6, 4][a[3]], 3)
	return "Preparado   ·   " + C.ITEM[a[0]]
func use(p, k):
	if k < 2 or k >= C.ITEM.size(): return ""
	var n = p.slot
	var b = s.packs[n]
	var st = d.states[n]
	if b[k] <= 0: return "No queda " + C.ITEM[k]
	if k in [25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 80]:
		d.tools[n] = k if d.tools[n] != k else 0
		return ("Equipado   ·   " + C.ITEM[k] + "   /   Clic para usar") if d.tools[n] else "Arma de fuego lista"
	match k:
		2, 43, 61, 67: b[0] = minf(100.0, b[0] + 64.0)
		3, 44, 45: b[1] = minf(100.0, b[1] + 60.0); st[0] = minf(100.0, st[0] + 26)
		15: b[1] = minf(100.0, b[1] + 44.0); st[8] = 44.0
		18: st[1] = 0.0; p.hp = mini(g.VIDA, p.hp + 28 + level(n, 5) * 2)
		19: st[3] = maxf(0.0, st[3] - 38.0); st[1] = 0.0
		20: st[2] = 0.0
		21: st[3] = 0.0; st[8] = 0.0
		22: st[2] = 0.0; st[4] = 0.0
		77: st[0] = 100.0; st[7] = 100.0; st[8] = 0.0
		65:
			for j in 10: xp(n, j, 5)
		_: return "Uso automático, ingrediente o material de construcción"
	if k in [18, 19, 20, 21, 22]: xp(n, 5, 3)
	b[k] -= 1
	return "Usaste " + C.ITEM[k]
func skill_wear(n, k):
	if not k: return
	var charges = d.dur[n].get(k, 55)
	charges -= 1
	if charges <= 0:
		s.packs[n][k] = maxi(0, s.packs[n][k] - 1)
		d.tools[n] = 0
		d.dur[n].erase(k)
	else: d.dur[n][k] = charges
func place_at(p, k, rot, floor28):
	var v = p.body.position
	var dir = Vector3.FORWARD.rotated(Vector3.UP, p.yaw if p.slot != g.slot else g.yaw)
	var distance = clampf(3.85 + p.pitch * 1.5, 2.34, 5.7)
	var pt = v + dir * distance
	var wall = k in [1, 2, 3, 7, 8, 9, 21, 24, 25]
	var step = 1.5 if wall else (3.0 if k in [0, 4, 6, 5] else 0.5)
	pt.x = snappedf(pt.x, step)
	pt.z = snappedf(pt.z, step)
	if wall:
		if rot % 2 == 0: pt.x = snappedf(pt.x, 3.0); pt.z = snappedf(pt.z - 1.5, 3.0) + 1.5
		else: pt.z = snappedf(pt.z, 3.0); pt.x = snappedf(pt.x - 1.5, 3.0) + 1.5
	pt.y = g.arena.altura(pt) + floor28 * 2.8 + (0.04 if k != 0 else -.046)
	if k in [4, 6]: pt.y += 2.68
	return pt
func build_issue(p, k, rot, pt):
	if s.ridge295:
		var h295 = preload("res://Altura295.gd")
		if h295.en_roca(pt.x, pt.z, 1.5): return "Mantén libre el paso por la cueva"
		if h295.campamento(pt.x, pt.z): return "Mantén libre el campamento"
	if k >= C.STRUCT.size() or k < 0: return "Pieza inválida"
	if absf(pt.x) > 494 or absf(pt.z) > 494 or pt.distance_to(p.body.position) > 10.0: return "Fuera de alcance"
	for x in s.world.nodes:
		if x.position.distance_squared_to(pt) < 2.5: return "Deja libre el suministro"
	for o in g.peers.values():
		if o.body.position.distance_to(pt) < 1.32: return "Alguien ocupa el lugar"
	for i in d.built:
		var r = d.built[i]
		if r[3] > 0 and r[1].distance_to(pt) < 0.76 and not ((k == 0) != (r[0] == 0)): return "Espacio ocupado"
	if pt.y - g.arena.altura(pt) > 1.95 and near(pt, [1, 2, 3, 5, 20, 24, 25, 30, 4], 4.6) == 0: return "Necesitas un apoyo cercano"
	if not rules[11]:
		for j in C.COST[k]:
			if s.packs[p.slot][j] < C.COST[k][j]: return "Falta " + C.ITEM[j]
	if d.built.size() > 475: return "Alcanzaste el límite de construcción de este mundo"
	var dim = C.DIM[k]
	var shape = BoxShape3D.new()
	shape.size = Vector3(dim[0] * 0.91, maxf(0.05, dim[1] * 0.61), dim[2] * 0.86)
	var query = PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(Vector3.UP, PI * 0.5 * rot), pt + Vector3.UP * (dim[1] * 0.57 + 0.13))
	query.collision_mask = 4 | 16
	if not g.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty(): return "Choca con otra estructura"
	return ""
func build(p, k, rot, floor28):
	if k < 0 or k >= C.STRUCT.size(): return ""
	var pt = place_at(p, k, rot, floor28)
	var problem = build_issue(p, k, rot, pt)
	if problem: return problem
	if not rules[11]:
		for j in C.COST[k]: s.packs[p.slot][j] -= C.COST[k][j]
	d.built[d.counter] = [k, pt, rot, health(k, 1), k == 13, { }, 0.0, 1]
	d.counter += 1
	xp(p.slot, 3, 4)
	s.call_noise(pt, 16.0, 2.0)
	g.cue("clavo28", pt, -9.0)
	change()
	ui.last_preview = null
	return "Construcción lista   ·   " + C.STRUCT[k]
func health(k, rank): return (440 if k == 25 else (315 if k in [24, 21] else (70 if k == 7 else 150))) + 90 * (rank - 1)
func total(box):
	var count = 0
	for v in box.values(): count += v
	return count
func storage(p):
	var pt = p.body.position
	var k = near(pt, [10, 22, 26], 3.5)
	if k: return [d.built[k][5], 90, C.STRUCT[d.built[k][0]]]
	for c in d.cars:
		if c[1].distance_to(pt) < 3.75: return [c[7], [114, 58, 8, 22, 180, 90][c[0]], C.CARS[c[0]]]
	return [{ }, 0, "Sin contenedor"]
func transfer(p, op, k):
	var n = p.slot
	var b = s.packs[n]
	if k < 2 or k >= b.size(): return ""
	var box = storage(p)
	if op == 1:
		if box[0].get(k, 0) < 1: return "Nada para retirar"
		box[0][k] -= 1; b[k] += 1
		if box[0][k] == 0: box[0].erase(k)
		return "Retiraste " + C.ITEM[k]
	if b[k] < 1: return "Sin existencias"
	if op == 0:
		if box[1] == 0: return "Acércate a un cofre o vehículo"
		if total(box[0]) >= box[1]: return "Contenedor lleno"
		box[0][k] = box[0].get(k, 0) + 1
	elif op == 2:
		var other = null
		for o in g.peers.values():
			if o != p and s.close_to(p, o): other = o; break
		if not other: return "Acércate a un compañero"
		s.packs[other.slot][k] += 1
	else:
		var point = p.body.position + Vector3.FORWARD.rotated(Vector3.UP, p.yaw) * 1.55
		d.drops[d.counter] = [map.at(point.x, point.z), { k: 1 }]
		d.counter += 1
	b[k] -= 1
	if b[k] == 0 and d.tools[n] == k: d.tools[n] = 0
	return "Entregado   ·   " + C.ITEM[k]
func target(p, filter = ""):
	var pos = p.body.position
	var j = ride(p.slot)
	if j >= 0: return ["auto", j, "Bajar de " + C.CARS[d.cars[j][0]]]
	var best = 3.76
	var res = []
	var dir = Vector3.FORWARD.rotated(Vector3.UP, p.yaw)
	var candidates = []
	if not filter: red293.targets(candidates)
	for i in d.drops: candidates.append(["drop", i, "Recuperar objetos", d.drops[i][0]])
	if d.event.size(): candidates.append(["event", 0, event_list[d.event[0]], d.event[1]])
	if not filter:
		var key = map.cell(pos)
		for x in [-1, 0, 1]:
			for z in [-1, 0, 1]:
				for i in map.cells.get(key + Vector2i(x, z), []):
					if not d.used.has(i):
						var r = map.spots[i]
						candidates.append(["spot", i, r[2], r[1]])
	for i in d.built:
		var r = d.built[i]
		if r[3] > 0 and (not filter or filter == "build"):
			candidates.append(["build", i, C.STRUCT[r[0]] + "  ·  " + str(r[3]) + " PV", r[1]])
	for i in d.cars.size():
		var car = d.cars[i]
		candidates.append(["auto", i, C.CARS[car[0]] + ("  ·  reparar" if car[9] > 0 or car[3] <= 0 else "  ·  subir"), car[1]])
	for i in d.people.size():
		var r = d.people[i]
		if r[2] > 0 and r[0] >= 6 and r[0] != 8: candidates.append(["person", i, people_names[r[0]], r[1]])
	for a in candidates:
		if filter and a[0] != filter: continue
		var delta = a[3] - pos
		var dist = delta.length()
		if dist > 3.76: continue
		if a[0] in ["spot", "drop", "person", "stand293", "call293"] and not g.clear(pos + Vector3.UP * 1.38, a[3] + Vector3.UP * 1.18): continue
		var rank = dist - .86 * dir.dot(delta.normalized())
		if a[0] == "call293": rank -= 4.0
		if a[0] == "stand293": rank -= 0.28
		if rank < best:
			best = rank
			res = a
	return res
func search(p, i):
	var r = map.spots[i]
	var k = r[0]
	var n = p.slot
	var b = s.packs[n]
	if d.used.has(i): return "Ya fue recogido"
	var tool = d.tools[n]
	var number = 2 if k == 0 and tool in [25, 28] or k == 1 and tool == 26 or k == 2 and tool in [80, 30] else 1
	var found = [{ 5: 3, 81: 1 }, { 6: 3, 8: 1 }, { 12: 2, 14: 2 }, { 5: 1 }, { 7: 2, 18: 2, 21: 1 }, { 54: 2, 10: 1, 16: 1 }, { 2: 3, 3: 1, 66: 1 }, { 4: 3, 8: 2, 5: 3, 10: 1 }, { 3: 3, 2: 2, 7: 2 }, { 11: 2, 9: 1, 14: 1 }, { 4: 2, 11: 1, 8: 2 }][k].duplicate()
	if k > 2: found[[4, 8, 10, 11, 41, 65, 16, 17, 54][absi(hash([i, s.seed26, s.day()])) % 9]] = 1
	for key in found:
		found[key] = maxi(1, roundi(found[key] * [0.66, 1.0, 1.6][rules[6]])) * number
		b[key] += found[key]
	d.used[i] = s.day()
	if number == 2: skill_wear(n, tool)
	if k in [0, 1]: xp(n, 1, 2); s.call_noise(r[1], 21.0, 1.2); g.cue("rama28", r[1], -9.0)
	else: xp(n, 9)
	change()
	return C.cost_tex(found)

func structure(p, id, op):
	var r = d.built[id]
	var b = s.packs[p.slot]
	var k = r[0]
	var st = d.states[p.slot]
	if op == 1:
		if b[5] < 1: return "Necesitas madera"
		if r[3] >= health(k, r[7]): return "Estructura intacta"
		b[5] -= 1; r[3] = mini(health(k, r[7]), r[3] + 88 + level(p.slot, 3) * 6)
		xp(p.slot, 3, 2)
		return "Reparado"
	if op == 2:
		if r[7] >= 5: return "Nivel máximo"
		if b[8] < 2 or b[5] < 2: return "Necesitas dos metales y dos maderas"
		b[8] -= 2; b[5] -= 2; r[7] += 1; r[3] += 90
		xp(p.slot, 3, 4)
		return "Refuerzo de nivel " + str(r[7])
	if op == 3:
		if not r[5].is_empty(): return "Vacía el contenedor primero"
		if id < 0: return "Puedes abrir o reforzar esta puerta"
		if not rules[11]:
			for j in C.COST[k]: b[j] += int(C.COST[k][j] * 0.5)
		clear_home(r[1])
		d.built.erase(id)
		return "Pieza desmontada"
	match k:
		2, 21:
			if not r[4] and r[1].distance_to(p.body.position) < 0.72: return "Aléjate un paso"
			r[4] = not r[4]
			return "Puerta abierta" if r[4] else "Puerta cerrada"
		10, 22, 26: return "Tab   /   Mochila y Almacén"
		11, 23, 29:
			d.home[p.slot] = r[1] + Vector3.UP * 0.9
			st[0] = 100.0; st[7] = 100.0
			p.hp = mini(g.VIDA, p.hp + 25)
			return "Descansaste   ·   Refugio vinculado"
		12, 27, 28: return "Tab   /   Fabricar aquí"
		13: st[4] = 0.0; return "Te calentaste   ·   Tab para cocinar"
		14:
			if r[6] == 0:
				if b[12] <= 0: return "Necesitas semillas"
				b[12] -= 1; r[6] = s.elapsed + 180.0
				return "Siembra lista   ·   3 min"
			if r[6] > s.elapsed: return "Cosecha en %d s" % ceili(r[6] - s.elapsed)
			r[6] = 0.0; b[2] += 3 + level(p.slot, 7); b[12] += 2
			xp(p.slot, 7, 5)
			return "Cosecha de alimentos y semillas"
		15:
			var units = int(r[6])
			b[3] += units; r[6] -= units
			return "Agua recogida × %d   ·   Se llena con lluvia" % units
		16:
			if r[4]: r[4] = false; return "Generador detenido"
			if r[6] <= 0:
				if not b[11]: return "Falta gasolina"
				b[11] -= 1; r[6] = 240.0
			r[4] = true
			return "Generador activo   ·   Radio de 18 m"
		17, 18, 31:
			r[4] = not r[4]
			return "Apagado" if not r[4] else ("Encendido" if powered(r[1]) else "Falta energía a menos de 18 m")
		19: return "Suministra energía durante el día"
	return "Tab   /   Refugio para reparar, reforzar o desmontar"
func vehicle(p, idx, op):
	var car = d.cars[idx]
	var n = p.slot
	var b = s.packs[n]
	if op == 4:
		if car[0] == 2: return "La bicicleta se mueve a pedal"
		if b[11] < 1: return "Falta gasolina"
		if car[4] >= 99: return "Depósito lleno"
		b[11] -= 1; car[4] = minf(100.0, car[4] + 44.0)
		return "Combustible   ·   %d %%" % car[4]
	if op == 5 or (not op and (car[9] or car[3] <= 0) and not n in car[6]):
		if car[3] >= 100.0 and not car[9]: return "Vehículo intacto"
		var cost = 1 if car[9] != 2 else 3
		var part = 41 if car[9] == 2 else 40
		if car[9] and b[part]: b[part] -= 1
		elif b[4] >= cost: b[4] -= cost
		else: return "Requiere %d repuestos o la pieza" % cost
		car[9] = 0; car[3] = minf(100.0, car[3] + 52.0 + level(n, 4) * 3.0)
		xp(n, 4, 4)
		return "Reparado   ·   E para subir"
	if op == 6: car[8] = not car[8]; return "Luces " + ("encendidas" if car[8] else "apagadas")
	if n in car[6]:
		if absf(car[5]) > 2.5: return "Frena para bajar"
		for side in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
			var pt = car[1] + side.rotated(Vector3.UP, car[2]) * 3.3
			if via297(car[1] + Vector3.UP, map.at(pt.x, pt.z) + Vector3.UP):
				car[6].erase(n)
				p.body.position = map.at(pt.x, pt.z) + Vector3.UP * 0.32
				p.body.collision_layer = 8
				p.body.velocity = Vector3.ZERO
				car[5] = 0.0
				return "A pie"
		return "Acceso bloqueado"
	if car[6].size() >= [4, 4, 1, 2, 4, 4][car[0]]: return "Vehículo lleno"
	car[6].append(n)
	p.body.velocity = Vector3.ZERO
	if n == g.slot: g.yaw = car[2]; g.pitch = 0.0
	return "W S   ·   A D   ·   Espacio frena   ·   E bajar   ·   X cámara"

func via297(origin, end):
	var query = PhysicsRayQueryParameters3D.create(origin, end, 4, s.world.piso297)
	return g.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
func drive(p, j, dt):
	var r = d.cars[j]
	var n = p.slot
	p.shoot = false; p.bash = false; p.trigger_window = 0.0; p.loud = 0.0; p.air = false
	if r[6][0] == n:
		var kind = r[0]
		var v = r[5]
		var speed = [17.0, 22.0, 9.0, 21.0, 15.0, 19.0][kind]
		var moving = r[3] > 0 and not r[9] and (r[4] > 0 or kind == 2)
		var axis = p.dir if p.age < 0.55 else Vector2.ZERO
		var aim = -axis.y * speed if moving else 0.0
		if aim < 0: aim *= 0.44
		v = move_toward(v, 0.0 if p.jump else aim, dt * (31.0 if p.jump else (6.5 if kind == 2 else 10.0)))
		r[2] -= axis.x * dt * signf(v) * minf(1.7, absf(v) * 0.5)
		var dir = Vector3.FORWARD.rotated(Vector3.UP, r[2]) * signf(v)
		var small = kind in [2, 3]
		var nose = 1.21 if small else 2.26
		var look = r[1] + dir * nose
		var span = map.at(look.x, look.z).y - r[1].y if dir != Vector3.ZERO else 0.0
		var slope = span / nose

		if slope > 0:
			var top = speed / (1.0 + slope * (1.38 if kind == 2 else 0.83))
			if absf(v) > top: v = signf(v) * move_toward(absf(v), top, dt * 17.0)
		if slope > 1.42: v = 0.0
		var q = r[1] + dir * absf(v) * dt
		var side = dir.cross(Vector3.UP) * (0.35 if small else 0.91)
		var stop = false
		if absf(v) > 0.0001:
			var displacement = (dir + Vector3.UP * slope) * (absf(v) * dt + nose)
			for offset in [side, Vector3.ZERO, -side]:
				var line = r[1] + offset + Vector3.UP * 0.9
				if not via297(line, line + displacement): stop = true; break
		for k in d.cars.size():
			if j != k and d.cars[k][1].distance_to(q) < 3.55 and d.cars[k][1].distance_to(q) < d.cars[k][1].distance_to(r[1]): stop = true
		if stop or maxf(absf(q.x), absf(q.z)) > 495:
			r[3] = maxf(0.0, r[3] - maxf(0.0, absf(v) - 5.0) * 0.96)
			v = 0.0
		else: r[1] = map.at(q.x, q.z)
		r[5] = v
		if kind != 2 and absf(v) > 0.3:
			r[4] = maxf(0.0, r[4] - absf(v) * dt * 0.012)
			p.loud = 1.2
			if g.tick % 60 == 0: s.call_noise(r[1], 50.0, 2.0)
		p.jump = false
	p.body.position = r[1] + Vector3.UP * 0.35
	p.body.collision_layer = 0
	p.body.velocity = Vector3.ZERO
func perform(id, p, k):
	var n = p.slot
	var b = s.packs[n]
	if d.perma[n]: return "Personaje perdido   ·   Inicia otro mundo"
	if k == 590:
		s.store_game(id)
		return ""
	if p.dead > 0: return ""
	if k == 592:
		d.tools[n] = 0
		return "Arma de fuego"
	if k >= 3000 and k < 3100: return use(p, k - 3000)
	if k >= 4000 and k < 4400: return transfer(p, int((k - 4000) / 100.0), k % 100)
	if k >= 2000 and k < 2200: return craft(p, k - 2000)
	if ride(n) >= 0 and k not in [504, 505, 506, 1]: return "Baja primero del vehículo"
	if k >= 1000 and k < 1600: return build(p, int((k - 1000) / 16.0), (k - 1000) % 4, int(((k - 1000) % 16) / 4.0))
	if k == 520:
		if absf(p.body.position.z - 50.0 - sin(p.body.position.x * PI / 50.0) * 4.0) > 8.0: return "Acércate al río"
		if b[31]:
			if s.elapsed < d.states[n][10]: return "Espera a que vuelvan los peces"
			d.states[n][10] = s.elapsed + 12.0; b[52] += 1 + int(b[62] > 0)
			if b[62]: b[62] -= 1
			xp(n, 9, 2)
			return "Pescado fresco"
		b[15] += 1
		return "Agua turbia   ·   Filtra o hierve antes de beber"
	if k == 521:
		if b[4] < 1 or d.tools[n] == 0: return "Equipa una herramienta y consigue un repuesto"
		b[4] -= 1; d.dur[n][d.tools[n]] = 55
		return "Herramienta reparada"
	var hit = target(p, "build" if k in [501, 502, 503] else ("auto" if k in [504, 505, 506] else ""))
	if hit.is_empty(): return "Acércate al objeto"
	var j = hit[1]
	match hit[0]:
		"stand293", "call293": return red293.action(p, hit[0], j) if k == 1 else ""
		"spot": return search(p, j)
		"person":
			var r = d.people[j]
			if r[0] == 6:
				if b[4] < 2: return "Canje   ·   Dos repuestos por agua, comida y una venda"
				b[4] -= 2; b[2] += 2; b[3] += 1; b[18] += 1; d.rep[n] += 1
				return "Canje completado   ·   Reputación +1"
			if r[4] == n: r[4] = -1; r[3] = r[1]; return "Vigilará esta posición"
			if r[4] >= 0: return "Ya acompaña a alguien"
			if b[2] < 1: return "Ofrece una ración para reclutar"
			b[2] -= 1; r[4] = n; r[0] = 9; d.rep[n] += 2
			return "Un nuevo vigía te acompaña"
		"build": return structure(p, j, k - 500 if k != 1 else 0)
		"auto": return vehicle(p, j, k - 500 if k != 1 else 0)
		"drop":
			var items = d.drops[j][1]
			for item in items: b[item] += items[item]
			d.drops.erase(j)
			return "Bolsa recuperada"
		"event":
			var loot = [4, 8, 18, 10, 11, 65, 21, 40, 41, 67][d.event[0]]
			b[loot] += 2; b[4] += 3; d.rep[n] += 1
			var msg = flavor[d.event[0]]
			d.log.push_front(msg)
			if d.log.size() > 6: d.log.pop_back()
			d.event = []
			return msg
	return ""
func act(id, p, k):
	if g.noche.on and k == 590: return
	var msg = perform(id, p, k)
	if msg: g.inform(id, msg)
	change()
	if ui.panel.visible: ui.redraw()
func alert(p, amount):
	if not rules[18] or p.hp <= 0: return
	var st = d.states[p.slot]
	if amount >= 30: st[1] = maxf(st[1], 21.0); st[2] = maxf(st[2], 24.0)
	if rules[9] and rng.randf() < 0.075: st[3] = maxf(5.0, st[3])
func return_base(p):
	var n = p.slot
	var b = s.packs[n]
	var lost = { }
	for r in d.cars: r[6].erase(n)
	for i in range(5, b.size()):
		var removed = 0 if not rules[12] else (int(b[i] / 2.0) if rules[12] == 1 else b[i])
		if removed: lost[i] = removed; b[i] -= removed
	if not lost.is_empty():
		d.drops[d.counter] = [p.drop_point26, lost]
		d.counter += 1
	if rules[12] >= 2:
		p.unlock = 1; p.weapon = 0; p.kit = 0
		for i in range(1, p.stock.size()): p.stock[i] = 0
	d.tools[n] = 0
	d.states[n] = [92.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 95.0, 0.0, 0.0, 0.0]
	if d.home[n] != null: p.body.position = d.home[n]
	change()
func revive(row):
	if g.mobs.size() >= s.director.cap(): return
	s.director.serial += 1
	var k = s.director.serial
	var idx = row[0]
	g.mob(k, row[1], [0, 1, 2, 1, 1, 1, 0, 2, 2, 1][idx], 2, idx)
	var m = g.mobs[k]
	m.hp = row[2]; m.anchor = row[1]; m.search = row[1]; m.dormant = false
func remember(m):
	if d.dormant.size() < 240: d.dormant.append([m.trial, m.body.position, m.hp])
func assault():
	var day = s.day()
	return s.night() and rules[10] > 0 and (day % [1, 3, 7, 14][rules[10]] == 0 or day == 3)
func clear_home(pos):
	for j in 4:
		if d.home[j] != null and d.home[j].distance_squared_to(pos + Vector3.UP * 0.9) < 0.01: d.home[j] = null
func wall_hit(m, pt):
	if m.cool > 0: return false
	var start = m.body.position
	var dir = (pt - start).normalized()
	var block = g.trace_wall(start, start + dir * 2.4)
	if block.is_empty(): return false
	var obj = block.collider.get_parent()
	if not obj.has_meta("fort"): return false
	var id = obj.get_meta("fort")
	if not d.built.has(id): return false
	var r = d.built[id]
	if m.trial == 5 and r[0] in [7, 8, 9]:
		var q = start + dir * 2.86
		if g.clear(start + Vector3.UP * 2.0, q + Vector3.UP * 2.0): m.body.position = g.arena.tierra(q) + Vector3.UP * 1.06
	else:
		r[3] = maxi(0, r[3] - (52 if m.trial == 8 else (26 if m.trial == 2 else 10)))
		if not r[3]:
			clear_home(r[1])
			if r[5].size(): d.drops[d.counter] = [r[1], r[5]]; d.counter += 1
			change()
		dirty = true
	m.cool = 1.35
	m.swing = 0.42
	s.call_noise(start, 9.0, 0.6)
	return true
func wild_shot(p, src, dir, reach):
	var best = reach
	var victim = -1
	for i in d.people.size():
		var r = d.people[i]
		if r[2] <= 0.0 or r[0] == 2: continue
		var diff = r[1] + Vector3.UP * (1.1 if r[0] >= 6 else 0.75) - src
		var dist = diff.dot(dir)
		if dist < 0 or dist >= best or (diff - dir * dist).length() > 0.83: continue
		victim = i; best = dist
	if victim < 0: return false
	var r = d.people[victim]
	r[2] -= 65.0
	if r[0] == 8: hunters292[victim] = [src, s.elapsed + 3.6]
	if r[0] >= 6 and r[0] != 8:
		r[0] = 8; r[4] = -1; d.rep[p.slot] -= 3
	if r[2] <= 0.0:
		red293.fallen(victim)
		d.drops[d.counter] = [r[1], ({ 13: 2, 17: 1 } if r[0] < 6 else { 4: 3, 18: 1, 11: 1 })]
		d.counter += 1
		xp(p.slot, 2, 2)
		change()
	return true
func tool_shot(p):
	var n = p.slot
	var k = d.tools[n]
	var b = s.packs[n]
	if b[k] <= 0: d.tools[n] = 0; return
	var bow = k in [37, 38]
	p.delay = 0.68 if not bow else (1.03 if k == 38 else 0.6)
	if bow:
		if b[39] < 1: return
		b[39] -= 1
	p.swing = 0.34
	p.loud = 0.19
	skill_wear(n, k)
	var src = p.body.position + Vector3.UP * (1.55 if not p.low else 0.98)
	var dir = Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, p.pitch) * Vector3.FORWARD
	var length = 63.0 if bow else (3.75 if k == 36 else 2.8)
	var hit = g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(src, src + dir * length, 11, [p.body.get_rid()]))
	if wild_shot(p, src, dir, length if hit.is_empty() else src.distance_to(hit.position)): return
	if hit.is_empty(): return
	var body = hit.collider
	if body.has_meta("bot"):
		var id = body.get_meta("bot")
		if g.mobs.has(id):
			var foe = g.mobs[id]
			foe.stun = 0.54
			foe.wind = 0.0
			if g.hurt_mob(id, (164 if k == 38 else 102) if bow else (110 if k in [25, 33, 36] else 79)): p.kills += 1
			xp(n, 2)
func care291(i, r, ally):
	if not ally or ally.dead > 0 or r[1].distance_squared_to(ally.body.position) > 10.0: return false
	if ally.hp > g.VIDA * 0.37 or s.elapsed < rescue291.get(i, -1.0): return false
	if not g.clear(r[1] + Vector3.UP, ally.body.position + Vector3.UP): return false

	if s.packs[ally.slot][18] < 1: return false
	s.packs[ally.slot][18] -= 1
	rescue291[i] = s.elapsed + 32.0
	ally.hp = mini(g.VIDA, ally.hp + 36)
	g.announce("El vigía usó una venda para ayudar a " + g.NAMES[ally.slot] + ".")
	change()
	return true
func people_step(dt):
	for i in d.people.size():
		var r = d.people[i]
		if r[2] <= 0 or r[0] == 2: continue
		var player = null
		var best = 89.0
		for p in g.peers.values():
			var length = r[1].distance_to(p.body.position)
			if length < best and p.dead <= 0: best = length; player = p
		if not player: continue
		r[5] -= dt
		var goal = r[3]
		var k = r[0]
		var v = 1.2
		if k == 8:
			var origin = r[1] + Vector3.UP * 1.28
			var aim = player.body.position + Vector3.UP
			var sight = best < 27.0 and g.clear(origin, aim)
			var heard = g.tick - player.noise_tick < 52 and r[1].distance_to(player.noise_point) < player.get("noise292", 37.0)
			if sight or heard:
				var contact292 = player.body.position if sight else player.noise_point
				hunters292[i] = [contact292, s.elapsed + (4.0 if sight else 2.4)]
				for j in range(maxi(0, i - 2), mini(d.people.size(), i + 3)):
					var peer = d.people[j]
					if j != i and peer[0] == 8 and peer[2] > 0 and peer[1].distance_squared_to(r[1]) < 625.0:
						hunters292[j] = [contact292, s.elapsed + 2.1]
			var mark = hunters292.get(i, [])
			if not mark.is_empty() and mark[1] > s.elapsed:
				var delta = mark[0] - r[1]
				delta.y = 0.0
				var dir292 = delta.normalized()
				var flank292 = dir292.cross(Vector3.UP) * (3.6 if i % 2 else -3.6)
				goal = mark[0] + flank292 - dir292 * (5.0 if i % 2 else 9.0)
				goal.y = r[1].y
				if r[2] < 52: goal = r[1] - dir292 * 4.0 + flank292
				v = 3.45 if goal.distance_to(r[1]) > 1.22 else 0.0
				if sight and best < 16.0 and r[5] <= 0.0:
					g.hurt(player, 14); r[5] = 2.1
					g.tracer(origin, aim, "ffbf72")
					if g.mode == "host": g.bolt.rpc(origin, aim, 1)
					s.call_noise(r[1], 23.0, 1.0)
					g.cue("w3", r[1], -13.0)
					shots292[i] = s.elapsed
		elif k == 9:
			if r[4] >= 0:
				var ally = g.teammate(r[4])
				if ally:
					var flank = Vector3(-1.7 if i % 2 else 1.7, 0, 1.35).rotated(Vector3.UP, ally.yaw)
					goal = ally.body.position + flank
					if not g.clear(r[1] + Vector3.UP, goal + Vector3.UP): goal = ally.body.position
					v = 6.8 if goal.distance_to(r[1]) > 1.26 else 0.0
					if care291(i, r, ally): r[5] = 1.42
			if r[5] <= 0:
				var priority = INF
				var victim = null
				for m in g.mobs.keys():
					var loc = g.mobs[m].body.position
					var cost = loc.distance_squared_to(goal) + loc.distance_squared_to(r[1]) * 0.23
					if cost < priority and loc.distance_squared_to(r[1]) < 324.0 and g.clear(loc, r[1] + Vector3.UP):
						priority = cost
						victim = m
				if victim != null:
					g.tracer(r[1] + Vector3.UP * 1.3, g.mobs[victim].body.position, "95d6b9")
					if g.mode == "host": g.bolt.rpc(r[1] + Vector3.UP * 1.3, g.mobs[victim].body.position, 0)
					shots292[i] = s.elapsed
					g.hurt_mob(victim, 43)
					r[5] = 1.5
		elif k < 6:
			var behavior = red293.wildlife(i, r, player, best, dt)
			goal = behavior[0]
			v = behavior[1]
		else: continue
		var q = r[1].move_toward(goal, v * dt)
		if maxf(absf(q.x), absf(q.z)) < 494 and g.clear(r[1] + Vector3.UP, q + Vector3.UP): r[1] = map.at(q.x, q.z) + Vector3.UP * (4.0 if k == 3 else 0.0)
func update(dt):
	broadcast(dt)
	if g.mode == "client": return
	meter += dt; eco += dt; save_due += dt
	if eco > 0.22:
		people_step(eco)
		eco = 0.0
	if meter < 1.0: return
	var step = meter
	meter = 0.0
	red293.second(step)
	if s.day() != last_day:
		last_day = s.day()
		var restock = [0, 3, 7, 14, 1][rules[7]]
		for k in d.used.keys():
			if restock > 0 and s.day() - d.used[k] >= restock: d.used.erase(k)
		change()
	if rules[17] > 0 and save_due >= [0, 180, 300, 600][rules[17]]:
		save_due = 0.0
		if s.signal_time < 0 or s.signal_time >= 90:
			var ok = true
			for p in g.peers.values():
				if p.dead > 0 and not d.perma[p.slot]: ok = false
			if ok: s.store_game(1)
	if s.elapsed >= d.next:
		var type28 = rng.randi_range(0, 9)
		var j = rng.randi_range(0, REGION.LOC.size() - 1)
		var loc = REGION.LOC[j]
		d.event = [type28, map.at(loc[0] - 4, loc[1] + 1), s.elapsed + 210.0, j]
		d.next = s.elapsed + 270.0
		g.play("radio28", -15.0)
		g.announce(event_list[type28] + "   ·   " + REGION.NAMES[j])
		if type28 in [4, 9]: s.call_noise(d.event[1], 105.0, 19.0)
		change()
	if d.event.size() and s.elapsed > d.event[2]: d.event = []; change()
	for i in range(d.dormant.size() - 1, -1, -1):
		if g.mobs.size() >= s.director.cap(): break
		if s.director.distance2(d.dormant[i][1]) < 4900.0 and (rules[4] != 0 or s.night()):
			revive(d.dormant[i]); d.dormant.remove_at(i)
	for r in d.built.values():
		if r[3] <= 0: continue
		if r[0] == 15 and weather() in [2, 3]: r[6] = minf(8.0, r[6] + 0.062 * step)
		if r[0] == 16 and r[4]:
			r[6] -= step
			if r[6] <= 0: r[4] = false; change()
			else: s.call_noise(r[1], 42.0, 2.0)
		if r[0] == 18 and r[4] and powered(r[1]) and r[6] < s.elapsed:
			for m in g.mobs.values():
				if m.body.position.distance_to(r[1]) < 11.0:
					g.announce("Alarma   ·   Infectados en el perímetro")
					g.cue("alarm", r[1], -8.0)
					r[6] = s.elapsed + 21.0; break
	for p in g.peers.values():
		if p.dead > 0: continue
		var n = p.slot
		var b = s.packs[n]
		var st = d.states[n]
		for j in REGION.LOC.size():
			if absf(p.body.position.x - REGION.LOC[j][0]) < 30 and absf(p.body.position.z - REGION.LOC[j][1]) < 30:
				d.known[n] |= 1 << (9 + j)
		for j in 9:
			if p.body.position.distance_squared_to(s.POS[j]) < 484.0: d.known[n] |= 1 << j
		if p.dir.length() > 0.1:
			if p.low: xp(n, 8)
			if p.sprint: xp(n, 0)
		if not rules[8]: continue
		st[0] = clampf(st[0] + (0.43 if not p.sprint else -.97) * step, 0.0, 100.0)
		st[7] = maxf(0.0, st[7] - (0.042 - .0012 * level(n, 9)) * step)
		if s.night() or weather() in [2, 3, 5]:
			st[4] = clampf(st[4] + (0.115 if b[23] == 0 and not near(p.body.position, [13, 23], 6) else -.22) * step, 0.0, 75.0)
		else: st[4] = maxf(0.0, st[4] - .2 * step)
		for j in [1, 2, 8]: st[j] = maxf(0.0, st[j] - step)
		if st[3] > 0: st[3] = minf(100.0, st[3] + 0.24 * step)
		if st[1] > 0 or st[8] > 0.0 or st[3] > 38.0 or st[4] > 60.0: g.hurt(p, 1 if st[3] < 65 else 3)
	if int(s.elapsed) % 10 == 0: dirty = true
func save_rows():
	var list = []
	for m in g.mobs.values(): list.append([m.trial, m.body.position, m.hp])
	return list
func supply_rate(): return [0.0, 0.29, 0.5][rules[8]] if rules[1] != 0 else [0.0, 0.5, 1.0][rules[8]]
func preview(p):
	if is_instance_valid(map.ghost): map.ghost.queue_free()
	map.ghost = null
	ui.last_preview = null
	if ui.build_id < 0: return
	var idx = ui.build_id
	map.ghost = map.art.create(g.arena, "pieza_" + str(idx))
	var mat = StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	map.ghost.material_override = mat
func draw(p, dt):
	if d.is_empty(): return
	map.draw(p, dt)
	if ride(p.slot) >= 0 or d.tools[p.slot] != 0: g.gun.hide()
	ui.draw(p, dt)
	red293.draw(p, dt)
func handle(event): return ui.handle(event)
