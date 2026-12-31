extends RefCounted
const C = preload("res://Catalogo28.gd")
const NAMES = ["Hospital San José", "Puerto Seco", "Taller del Sur", "Estación Las Nieves", "Silos del Este", "Mirador de Piedra", "Campamento Norte", "El Maitén", "La Fundición", "Condorito", "Paso Cordillera", "El Morro", "Santa Elvira", "Las Ánimas", "Polvorín", "La Aguada", "Puesto Los Tilos", "Aduana", "Hotel Andino", "Pinares", "Granja El Sol", "El Retén", "Quinta Verde", "Campamento Lago"]
const LOC = [[-200, 0], [0, -200], [0, 200], [200, 0], [200, 200], [-200, -200], [200, -200], [-200, 200], [-400, -400], [-200, -400], [0, -400], [200, -400], [400, -400], [400, -200], [400, 0], [400, 200], [400, 400], [200, 400], [0, 400], [-200, 400], [-400, 400], [-400, 200], [-400, 0], [-400, -200]]
var t
var a
var art = preload("res://Arte28.gd").new()
var spots = []
var fixed = { }
var rendered = { }
var sector = { }
var ultimo_sector = { }
var cells = { }
var agents = { }
var lights = { }
var cars = []

func postura297(o, r, dt):
	var here = r[1]
	if o.get_meta("last297", Vector3.INF).distance_squared_to(here) > 0.0625:
		var f = Vector3.FORWARD.rotated(Vector3.UP, r[2]) * (1.0 if r[0] in [2, 3] else 1.57)
		var pitch = atan2(at(here.x + f.x, here.z + f.z).y - at(here.x - f.x, here.z - f.z).y, 2.0 * f.length())
		o.set_meta("pitch297", clampf(pitch, -.86, 0.86))
		o.set_meta("last297", here)
	o.rotation.x = lerpf(o.rotation.x, o.get_meta("pitch297", 0.0), minf(1.0, dt * 13.0))
var bodies = []
var actor
var weapon
var lastitem = -1
var rain
var prevWeather = -1
var check = -2.0
var signature = -1
var ghost
var footprints = []
func at(x, z): return Vector3(x, preload("res://Cuenca26.gd").elev(x, z, t != null and t.s.town294, t != null and t.s.ridge295), z)
func spot(k, p, txt):
	if t.s.ridge295 and k < 3:
		var area = preload("res://Altura295.gd")
		if area.en_roca(p.x, p.z, 2.0) or area.campamento(p.x, p.z): return
	var id = spots.size()
	spots.append([k, p, txt])
	var q = cell(p)
	if not cells.has(q): cells[q] = []
	cells[q].append(id)
func cell(p): return Vector2i(floori(p.x / 50), floori(p.z / 50))
func label(parent, v, txt, dist = 21.0, size = 0.005):
	var tag = Label3D.new()
	parent.add_child(tag)
	tag.position = v
	tag.text = txt
	tag.font_size = 40
	tag.outline_size = 5
	tag.pixel_size = size
	tag.modulate = Color("f2dbac")
	tag.visibility_range_end = dist
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return tag
func solid(p, d):
	a.wall(p, d)
	return a.get_child(-1)
func build(land, owner):
	a = land
	t = owner
	sector.clear()
	ultimo_sector.clear()
	cells.clear()
	spots.clear()
	rendered.clear()
	agents.clear()
	cars.clear()
	bodies.clear()
	lights.clear()
	fixed.clear()
	footprints.clear()
	weapon = null
	lastitem = -1
	ghost = null
	check = -2.0
	signature = -1
	prevWeather = -1
	for k in [-1, 1]:
		solid(Vector3(499 * k, 5, 0), Vector3(2, 50, 1000))
		solid(Vector3(0, 5, 499 * k), Vector3(1000, 50, 2))
	var rng = RandomNumberGenerator.new()
	rng.seed = 128133
	for i in LOC.size():
		var pos = Vector3(LOC[i][0], 0, LOC[i][1])
		var name28 = NAMES[i]
		zones(i, pos)
		for j in range(2 if i % 3 else 3):
			var base = pos + Vector3(11 if j % 2 == 0 else -11, 0, -4 if j < 2 else 12)
			if j == 2: base.z = pos.z + 9.0
			var design = [6, 9, 3, 1, 7, 5, 8, 0, 4, 2, 3, 5, 6, 1, 4, 0, 7, 8, 1, 0, 7, 2, 0, 3][i] if j == 0 else ((i * 7 + j * 3) % 11)
			if not j and i in [0, 3, 12, 18]: design = 11
			house(base, design, name28 if not j else ["BODEGA", "CASA", "TALLER"][j])
			spot(4 + (i + j) % 5, base + Vector3(-2.35, 0.12, -1.51), ["Vitrina", "Armario", "Despensa", "Herramientas", "Nevera"][(i + j) % 5])
			spot(9, base + Vector3(2.12, 0.12, -.66), "Cajón de viaje")
		var tower = pos + Vector3(-11, 0, 10)
		art.create(a, "torre_" + str(i % 3), tower).visibility_range_end = 216
		solid(tower + Vector3.UP * 5, Vector3(4, 10, 4))
		for j in range(3 if i % 2 else 5):
			var pt = pos + Vector3(-11 + j * 3.1, 0, 18.0)
			spot(1 + j % 2, at(pt.x, pt.z), "Piedra" if j % 2 == 0 else "Hierbas")
		for j in 29:
			var pt = pos + Vector3(rng.randf_range(-75, 75), 0, rng.randf_range(-70, 70))
			if absf(pt.x - pos.x) < 18 or absf(pt.z - pos.z) < 20: continue
			if minf(absf(wrapf(pt.x, -50.0, 50.0)), absf(wrapf(pt.z, -50.0, 50.0))) < 5: continue
			spot(0, at(pt.x, pt.z), "Pino")
	for j in 3600:
		var p = at(rng.randf_range(-494.0, 494.0), rng.randf_range(-494.0, 494.0))
		if maxf(absf(p.x), absf(p.z)) < 162.0 or minf(absf(wrapf(p.x, -50.0, 50.0)), absf(wrapf(p.z, -50.0, 50.0))) < 7: continue
		if absf(p.z - 50) < 8: continue
		if minf(absf(wrapf(p.x, -100.0, 100.0)), absf(wrapf(p.z, -100.0, 100.0))) < 21 and maxf(absf(wrapf(p.x, -100.0, 100.0)), absf(wrapf(p.z, -100.0, 100.0))) < 25: continue
		var k = 0 if j % 6 < 4 else 1 + j % 2
		spot(k, p, ["Pino", "Piedra", "Hierbas"][k])
	for j in 8:
		for z in [114.0, 129.0, 140.0]:
			var x = (-1 if j % 2 else 1) * (7 + floori(j / 2.0) * 3.8)
			spot(j % 3, at(x, z), ["Pino", "Piedra", "Hierbas"][j % 3])
	spot(7, Vector3(-4, 0, 123), "Caja del capataz")
	spot(8, Vector3(4, 0, 123), "Despensa del refugio")
	spot(9, Vector3(5, 0, 132), "Bolso de viaje")
	for j in 9:
		for k in [-1, 1]:
			var p = t.s.POS[j] + Vector3(5 * k, 0, 4)
			spot(4 + (j + 2 * k + 5) % 6, at(p.x, p.z), "Maleta abandonada")
	for r in t.s.world.data.grid:
		if absf(r[3] - 2.32) < 0.01 and absf(r[5] - 4.8) < 0.1: spot(10, Vector3(r[0] + 1.63, 0, r[2]), "Desguazar vehículo")

	if t.s.town294:
		for entry in preload("res://Huella294.gd").layouts():
			var center = Vector3(entry[0], 0.0, entry[1])
			var angle = entry[2] * PI * 0.5
			house(center, int(entry[3]), entry[4], angle, false)
			spot(4 + int(entry[3]) % 5, center + Vector3(-2.35, 0.12, -1.51).rotated(Vector3.UP, angle), "Reserva de " + entry[4].to_lower())
			a.district294.houses_added += 1
	if t.s.ridge295:
		for i in 2:
			var q = preload("res://Altura295.gd").MINAS[i]
			spot(6 + i, Vector3(q.x + 2.34, 0.06, q.y - 5), "Alijo de la galería")
			spot(4 + i, Vector3(q.x - 2.29, 0.06, q.y + 8), "Mochila del minero")
func part294(p, angle, offset, sz):
	var turn = absf(sin(angle)) > 0.5
	return solid(p + offset.rotated(Vector3.UP, angle), Vector3(sz.z, sz.y, sz.x) if turn else sz)
func house(b, style, txt, angle = 0.0, door = true):
	a.district294.shop(b, style, angle)
	part294(b, angle, Vector3(0, 1.6, -4), Vector3(10, 3.2, 0.22))
	part294(b, angle, Vector3(0, 3.36, 0), Vector3(10.6, 0.19, 8.7))
	for j in [-1, 1]:
		part294(b, angle, Vector3(5 * j, 1.6, 0), Vector3(0.22, 3.2, 8))
		part294(b, angle, Vector3(j * 3, 1.6, 4), Vector3(4, 3.2, 0.22))
		part294(b, angle, Vector3(j * 3.96, 1.1, 0), Vector3(1.2, 2.2, 3.32))
	part294(b, angle, Vector3(0, 0.5, -3.35), Vector3(6, 1, 1.2))
	var sig = label(a, b + Vector3(0, 2.96, 4.285).rotated(Vector3.UP, angle), txt.to_upper(), 38.0, minf(0.012, 0.207 / txt.length()))
	sig.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sig.double_sided = false
	sig.rotation.y = angle
	if door:
		var id = -1 - fixed.size()
		fixed[id] = [2, b + Vector3(0, 0, 4), 0, 125, false, { }, 0.0, 1]
func rain_start():
	rain = CPUParticles3D.new()
	a.add_child(rain)
	rain.emitting = false
	rain.amount = 240 if t.g.quality.active > 0 else 84
	rain.lifetime = 0.92
	rain.direction = Vector3(0.12, -1, 0.095)
	rain.spread = 3.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(8, 3, 8)
	rain.initial_velocity_min = 13.0
	rain.initial_velocity_max = 18.0
	rain.mesh = BoxMesh.new()
	rain.mesh.size = Vector3(0.011, 0.44, 0.011)
	rain.mesh.material = a.mat("97bdcf")
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func open_world():
	sky_audio = sound_node()
	car_audio = sound_node()
	fire_audio = sound_node()
	beacons.clear()
	rain_start()
	for row in t.d.cars:
		var node = art.create(a, "auto_" + str(row[0]), row[1], row[2])
		cars.append(node)
		var light = SpotLight3D.new()
		node.add_child(light)
		light.position = Vector3(0, 1.09, -1.55)
		light.spot_angle = 39.0
		light.spot_range = 24.0
		light.light_energy = 3.2
		light.visible = false
		var body = StaticBody3D.new()
		a.add_child(body)
		body.collision_layer = 16
		body.position = row[1]
		var shape = CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(1, 1.4, 2.6) if row[0] in [2, 3] else Vector3(2.15, 1.72, 4.7)
		shape.position.y = 0.94
		body.add_child(shape)
		bodies.append(body)
	for i in t.d.people.size():
		var r = t.d.people[i]
		var model
		if r[0] >= 6:
			model = preload("res://Figura.gd").new()
			a.add_child(model)
			model.position = r[1]
			model.dress(a.rigs, 3, 0, ["448b71", "86703f", "b3432d", "4477a4"][r[0] - 6])
			model.bones.get_node("Arca").material_override.set_shader_parameter("uniforme", true)
			model.bones.get_node("SuperHero_Male").material_override.set_shader_parameter("cloth", Color(["175447", "785b39", "743418", "253742"][r[0] - 6]))
			model.harness([0, 3, 1, 0][r[0] - 6])
			if r[0] in [6, 7]: model.weapon.hide()
			else:
				model.gear292(1 if r[0] == 8 else 3, 1 if r[0] == 8 else 2)
				model.arm292(3 if r[0] == 8 else 6, 4)
		else: model = art.create(a, "bicho_" + str(r[0]), r[1])
		if r[0] < 6: model.scale = Vector3.ONE * [0.38, 1.24, 0.31, 0.33, 0.64, 0.87][r[0]]
		if r[0] >= 6: label(model, Vector3.UP * 2.23, t.people_names[r[0]], 15.0)
		agents[i] = model
	refresh(true)
func refresh(force = false):
	waypoints()
	for id in rendered.keys():
		if not t.d.built.has(id): erase(id)
	for id in t.d.built:
		var r = t.d.built[id]
		var state = [r[0], r[4], r[7], r[3] > 0]
		if rendered.has(id):
			if rendered[id][1] == state: continue
			erase(id)
		if r[3] <= 0: continue
		var o = Node3D.new()
		a.add_child(o)
		o.position = r[1]
		o.set_meta("fort", id)
		o.rotation.y = r[2] * PI * 0.5
		rendered[id] = [o, state]
		var k = r[0]
		var d = C.DIM[k]
		var swing = k in [2, 21] and r[4]
		var m = art.create(o, "pieza_" + str(k))
		if id < 0: m.scale.x = 0.66
		if swing:
			m.rotation.y = PI * 0.5
			m.position = Vector3(-1.0, 0, 1.0) if id < 0 else Vector3(-1.43, 0, 1.46)
		if r[7] > 1:
			for j in r[7] - 1: a.block(o, Vector3(0, 0.5 + 0.54 * j, d[2] * 0.5 + 0.05), Vector3(d[0] * 0.97, 0.14, 0.075), "8f9aa7")
		if k in [13, 14, 23]: m.scale = Vector3.ONE
		if not swing:
			if k in [5, 20]:

				collision(o, Vector3(0, 1.28, 0), Vector3(1.52, 0.21, 4.18), 0.75)
				if k == 20: collision(o, Vector3(0, 2.8, -2.9), Vector3(3, 0.16, 3))
			elif k != 23:
				collision(o, Vector3(0, d[1] * 0.5, 0), Vector3(2.0 if id < 0 else d[0], d[1], d[2]))
		if k in [13, 17, 31] and r[4]:
			var lamp = OmniLight3D.new()
			o.add_child(lamp)
			lamp.position.y = 1.0 if k == 13 else d[1]
			lamp.light_color = Color("ff934a" if k == 13 else "ffefb0")
			lamp.omni_range = 7 if k == 13 else (19 if k == 31 else 10)
			lamp.light_energy = 2.1
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 28
			lights[id] = lamp
	for key in sector.keys():
		for row in sector[key].get_meta("points"):
			var show = not t.d.used.has(row[0])
			row[1].visible = show
			if row[2] != null: row[2].collision_layer = 5 if show else 0
func erase(id):
	if is_instance_valid(rendered[id][0]): rendered[id][0].queue_free()
	rendered.erase(id)
	lights.erase(id)
func collision(parent, p, size, rot = 0.0):
	var body = StaticBody3D.new()
	parent.add_child(body)
	body.position = p
	body.rotation.x = rot
	body.collision_layer = 5
	var shape = CollisionShape3D.new()
	body.add_child(shape)
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	return body
func stream():
	var centers = { }
	for o in t.g.peers.values():
		if t.g.mode == "client" and o.slot != t.g.slot: continue
		centers[cell(o.body.position)] = 1
	if centers == ultimo_sector: return
	ultimo_sector = centers
	var wanted = { }
	for key in centers:
		for x in range(-2, 3):
			for z in range(-2, 3): wanted[key + Vector2i(x, z)] = 1
	for k in sector.keys():
		if not wanted.has(k): sector[k].queue_free(); sector.erase(k)
	for k in wanted:
		if sector.has(k) or not cells.has(k): continue
		var parent = Node3D.new()
		a.add_child(parent)
		sector[k] = parent
		var refs = []
		for i in cells[k]:
			var r = spots[i]
			var node = art.create(parent, ("pino_" + str(int(i % 6 == 1))) if r[0] == 0 else "caja_" + str(r[0]), r[1], float(i) * 0.59)
			var tree = null
			if r[0] == 0: tree = collision(parent, r[1] + Vector3.UP * 2, Vector3(0.44, 4, 0.44))
			if r[0] > 2: label(node, Vector3.UP * 1.21, r[2], 9.0)
			node.visibility_range_end = 103 if not r[0] else 58
			node.visible = not t.d.used.has(i)
			if tree and not node.visible: tree.collision_layer = 0
			refs.append([i, node, tree])
		parent.set_meta("points", refs)
var next_vis298 = 0.0
func draw(p, dt):
	next_vis298 -= dt
	var scan298 = next_vis298 <= 0.0
	if scan298: next_vis298 = 0.125
	check -= dt
	if check <= 0:
		check = 0.27
		stream()
		for k in lights:
			lights[k].visible = t.d.built[k][0] == 13 or t.powered(t.d.built[k][1])
	rain.position = t.g.cam.position + Vector3.UP * 7
	weather_audio(p, dt)
	t.s.world.biome.air(p, t, dt)
	if t.weather() != 0:
		a.atmosphere.fog_density = maxf(a.atmosphere.fog_density, [0.0, 0.009, 0.013, 0.019, 0.034, 0.014][t.weather()])
		a.sun.light_energy = minf(a.sun.light_energy, 0.39 if t.weather() != 3 else (0.85 if fmod(t.s.elapsed, 12.0) < 0.27 else 0.17))
	for i in t.d.cars.size():
		var r = t.d.cars[i]
		var o = cars[i]
		if not scan298 and absf(r[5]) < 0.01 and r[1].distance_squared_to(p.body.position) > 1024.0: continue
		o.position = o.position.lerp(r[1], minf(1.0, dt * 19.0)) if o.position.distance_to(r[1]) < 6.0 else r[1]
		o.rotation.y = lerp_angle(o.rotation.y, r[2], minf(1.0, dt * 24.0))
		postura297(o, r, dt)
		o.get_child(0).visible = r[8] and r[4] > 0 and r[3] > 0
		bodies[i].position = r[1]
		bodies[i].rotation = Vector3(o.rotation.x, r[2], 0.0)
	for i in agents:
		var r = t.d.people[i]
		var node = agents[i]
		if not scan298 and not node.visible: continue
		node.visible = r[2] > 0.0 and r[1].distance_squared_to(p.body.position) < 6400.0
		if r[0] >= 6:
			node.set_active(node.visible and node.position.distance_squared_to(p.body.position) < 1600.0)
			if node.visible and r[0] in [8, 9]:
				if node.gun_code292 < 0:
					node.gear292(1 if r[0] == 8 else 3, 1 if r[0] == 8 else 2)
					node.arm292(3 if r[0] == 8 else 6, 4)
				node.strike = maxf(0.0, 0.34 - (t.s.elapsed - t.shots292.get(i, -10.0)))
				if node.strike > 0.0: node.rotation.y = atan2(node.position.x - p.body.position.x, node.position.z - p.body.position.z)
		if not node.visible: continue
		var delta = r[1] - node.position
		if delta.length_squared() > 0.007: node.rotation.y = lerp_angle(node.rotation.y, atan2(delta.x, delta.z) + (PI if r[0] >= 6 else 0.0), minf(1.0, dt * 8))
		node.position = node.position.lerp(r[1], minf(1.0, dt * 6.0)) if delta.length() < 8 else r[1]
	if t.ride(p.slot) >= 0:
		var j = t.ride(p.slot)
		var pose = cars[j].position + Vector3.UP * (1.62 if t.first else 2.7)
		if not t.first:
			var end = pose + Vector3.BACK.rotated(Vector3.UP, t.g.yaw) * 6.2 + Vector3.UP * 1.43
			var hit = t.g.trace_wall(pose, end)
			pose = end if hit.is_empty() else hit.position + hit.normal * 0.23
		else: pose += Vector3.FORWARD.rotated(Vector3.UP, cars[j].rotation.y) * 1.28
		if t.d.cars[j][6][0] == p.slot and absf(t.d.cars[j][5]) > 0.3:
			t.g.yaw = lerp_angle(t.g.yaw, t.d.cars[j][2], dt * 3.3)
		t.g.cam.position = pose
		t.g.cam.rotation = Vector3(t.g.pitch - .18 if not t.first else t.g.pitch, t.g.yaw, 0.0)
	var held = t.d.tools[p.slot]
	if lastitem != held:
		if is_instance_valid(weapon): weapon.queue_free()
		weapon = null
		lastitem = held
		if held: weapon = art.create(t.g.cam, "arma_" + str(held))
	if is_instance_valid(weapon):
		weapon.visible = t.ride(p.slot) < 0 and p.dead <= 0
		weapon.position = Vector3(0.34, -.36, -.75)
		weapon.rotation = Vector3(-.5 - p.swing * 3.0, 0, -.17)

var sky_audio
var current_loop = ""
var car_audio
var fire_audio
var audio_clock = 0.0
var beacons = { }
func sound_node():
	var o = AudioStreamPlayer.new()
	a.add_child(o)
	o.bus = "Entorno"
	o.volume_db = -22.0
	return o
func loop(o, key, vol):
	if not o.playing or o.get_meta("name28", "") != key:
		o.set_meta("name28", key)
		o.stream = t.g.mix09.samples[key + "28"]
		o.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		o.stream.loop_end = roundi(o.stream.get_length() * o.stream.mix_rate)
		o.play()
	o.volume_db = vol
func weather_audio(p, dt):
	if not t.g.mix09.enabled: return
	audio_clock -= dt
	var car = t.ride(p.slot)
	if car >= 0 and t.d.cars[car][0] != 2:
		loop(car_audio, "motor", -23.0)
		car_audio.pitch_scale = 0.79 + absf(t.d.cars[car][5]) * 0.063
	else: car_audio.stop()
	if audio_clock > 0: return
	audio_clock = 0.51
	var w = t.weather()
	if w in [2, 3]:
		var hit = t.g.trace_wall(p.body.position + Vector3.UP * 1.7, p.body.position + Vector3.UP * 9.0)
		loop(sky_audio, "lluvia", -18 if hit.is_empty() else -29)
		if w == 3 and fposmod(t.s.elapsed, 12.0) < 0.52: t.g.play("trueno28", -13)
	else: loop(sky_audio, "brisa", -31.0)
	if t.near(p.body.position, [13], 6): loop(fire_audio, "fuego", -23.0)
	else: fire_audio.stop()
func waypoints():
	for k in beacons.keys():
		if (k >= 0 and not t.d.drops.has(k)) or (k < 0 and t.d.event.is_empty()):
			beacons[k].queue_free()
			beacons.erase(k)
	for k in t.d.drops:
		if k in beacons: continue
		var o = art.create(a, "bolsa_3", t.d.drops[k][0])
		o.scale = Vector3.ONE * 0.59
		label(o, Vector3.UP * 1.66, "BOLSA", 24.0, 0.009)
		beacons[k] = o
	if not t.d.event.is_empty():
		var r = t.d.event
		if beacons.has(-1) and beacons[-1].position.distance_to(r[1]) > 2:
			beacons[-1].queue_free()
			beacons.erase(-1)
		if not beacons.has(-1):
			var o = art.create(a, "bolsa_6", r[1])
			label(o, Vector3.UP * 1.56, t.event_list[r[0]].to_upper(), 56.0)
			a.cone(o, Vector3.UP * 13.0, 0.06, 0.015, 26.0, "ffce65", 7)
			if r[0] in [1, 2, 4]: art.create(o, "auto_4", Vector3(-1, 0, -3), 0.6)
			if r[0] == 7: art.create(o, "restos_1", Vector3(-1.6, 0, -4), 0.77)
			beacons[-1] = o
func zones(i, pos):
	var style = 0
	if i in [0, 3, 12, 18]: style = 1
	elif i in [1, 2, 5, 8, 14, 17]: style = 2
	elif i in [4, 16, 20, 22]: style = 3
	elif i in [7, 10, 11, 13, 19]: style = 4
	var center = pos + Vector3(26.0, 0, -10.0)
	center = at(center.x, center.z)
	if style == 1:
		var offset = center + Vector3(-15.0, 0, 6.0)
		var plate = art.create(a, "nivel_" + str(i % 3), offset + Vector3.UP * 5.0)
		solid(offset + Vector3.UP * 5.0, Vector3(10, 0.21, 8))
		solid(offset + Vector3(-5.0, 6.35, 0), Vector3(0.2, 2.8, 8))
		solid(offset + Vector3(0, 6.35, -4), Vector3(10, 2.8, 0.18))
		solid(offset + Vector3(0, 6.35, 4), Vector3(10, 2.8, 0.18))
		var fly = offset + Vector3(6.3, 0, 4.2)
		art.create(a, "peldaños_0", fly)
		collision(a, fly + Vector3(0, 2.45, 0), Vector3(2.5, 0.15, 9.82), 0.53)
		spot(4, offset + Vector3(-2.0, 5.16, 0), "Reserva clínica")
	elif style == 2:
		for j in 3:
			var p = pos + Vector3(-8.4 - j * 4, 0, -14)
			art.create(a, "carga_" + str((i + j) % 6), p)
			solid(p + Vector3.UP * 1.4, Vector3(3.0, 2.8, 7.2))
		art.create(a, "tubo_0", center)
		solid(center + Vector3.UP * 5, Vector3(3, 10, 3))
	elif style == 3:
		for x in range(-4, 5):
			for j in 4:
				var q = pos + Vector3(12 + x * 1.32, 0, 12 + j * 1.4)
				spot(2, q, "Semillero")
		art.create(a, "molino_0", pos + Vector3(17, 0, 13))
	elif style == 4:
		for j in 4:
			var q = pos + Vector3(-17 - j * 2, 0, 4 + j * 2)
			q = at(q.x, q.z)
			art.create(a, "pieza_23", q, j * 0.61)
			spot(5, q + Vector3.RIGHT, "Mochila de montaña")
		art.create(a, "pieza_13", pos + Vector3(-12, 0, 5))
	else:
		for j in 4:
			var q = pos + Vector3(17.0 + j * 3.7, 0, 13)
			art.create(a, "auto_" + str((i + j) % 6), at(q.x, q.z), 0.16 * j)
			spot(10, q + Vector3.BACK * 3.0, "Desguace")
	if i in [10, 17]:
		for side in [-1, 1]:
			var portal = pos + Vector3(0, 0, side * 42)
			art.create(a, "tunel_0", portal)
			for k in [-1, 1]: solid(portal + Vector3(k * 4.0, 2.5, 0), Vector3(0.52, 5, 34))
			solid(portal + Vector3(0, 5.0, 0), Vector3(8.5, 0.5, 34))
			spot(7, portal + Vector3.RIGHT * 2.5, "Armario del túnel")
