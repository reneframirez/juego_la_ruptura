extends "res://Pruebas26.gd"
func start(game, arg):
	g = game
	seed(284)
	var s = g.wild
	var t = s.t
	var z = t.ui
	if arg == "qa28-fotos":
		await photo("Inicio28")
		s.view.open()
		await photo("Mundo28")
		s.view.menu.hide()
	t.rules[19] = 2
	s.start(false, arg == "qa28-retomar")
	await wait_phase(7)
	g.set_physics_process(false)
	var p = g.peers[1]
	var b = s.packs[0]
	var d = t.d
	if arg == "qa28-fotos":
		p.body.position = Vector3(-1, 0.06, 128)
		g.pitch = -.11
		z.open(0)
		await snap("Mochila28")
		z.open(2)
		await snap("Obras28")
		z.close()
		await plano("Mapa28")
		s.elapsed = 695.0
		g.stage_time = 60.0
		t.rules[16] = 1
		p.body.position = Vector3(-1, 0.1, 215)
		g.yaw = -.72
		g.pitch = -.014
		d.cars[0][1] = Vector3(6, 0, 208)
		d.cars[0][2] = 0.74
		d.people[46][1] = Vector3(8.8, 0, 210)
		t.map.stream()
		await snap("Taller28")
		p.body.position = Vector3(-5, 0.1, 213.0)
		g.yaw = -.04; g.pitch = 0.013
		await snap("Patio28")
		p.body.position = Vector3(-2, 0.1, 156.0)
		g.yaw = -.23; g.pitch = -.03
		d.cars[0][1] = Vector3(-4.8, 0.0, 148.0)
		for h in [[13, 2, 148], [16, 5, 147], [11, 3, 143], [20, 7, 142], [23, 2, 142], [10, -1, 145], [7, 0, 141], [7, -3, 141], [15, 8, 147], [17, 6, 145], [14, -3, 145]]:
			d.built[d.counter] = [h[0], Vector3(h[1], 0.0, h[2]), 0, 150, true, { }, 125.0, 1]
			d.counter += 1
		t.change()
		t.map.stream()
		s.elapsed = 801.0
		await snap("Base28")
		s.elapsed = 1050.0
		t.map.prevWeather = -1
		for i in 4: g.mob(2840 + i, Vector3(-2 + i * 1.38, 1.06, 146 - i), i % 3, 2, [8, 4, 7, 2][i])
		g.lamps_on = true
		await snap("Asedio28")
		await finish()
		return
	if arg == "qa28-taller":
		await workshop(s, t, z, p, b, d)
		await finish()
		return
	if arg == "qa28-retomar":
		assert_ok(d.built.has(1) and d.built[1][5].get(5, 0) == 1, "Contenido del cofre recuperado")
		assert_ok(s.elapsed >= 930.0 and d.cars[0][9] == 0 and d.cars[0][4] > 30 and d.used.size() > 0, "Hora, coche y recurso saqueado recuperados")
		assert_ok(p.body.position.distance_to(Vector3(6, 0, 207)) < 0.5 and g.mobs.size() == 10, "Posición y diez infectados conservados")
		await finish()
		return
	assert_ok(t.map.spots.size() > 2000 and t.map.fixed.size() >= 48 and g.arena.red.is_in_bounds(491, -491), "Sectores, viviendas y radio jugable")
	assert_ok(z.opts.size() == 21 and s.daylight() == 900 and s.span() == 1320, "Ajustes, día de 15 y noche de 7 minutos")
	var routes = 0
	for j in 24:
		var v = z.location(9 + j)
		if g.arena.path(Vector3(0, 0, 122), v).size() > 3: routes += 1
	assert_ok(routes == 24, "24 nuevos destinos conectados al refugio")
	var spot = t.map.spots.size() - 8
	var before = t.C.weight(b)
	t.search(p, spot)
	var after = t.C.weight(b)
	t.search(p, spot)
	assert_ok(after > before and after == t.C.weight(b), "Saqueo único con peso")
	p.body.position = Vector3(-2, 0, 134.0)
	t.vehicle(p, 0, 0)
	t.vehicle(p, 0, 0)
	p.dir = Vector2(0, -1)
	p.age = 0.0
	for i in 30: t.drive(p, 0, 0.016)
	assert_ok(t.ride(0) == 0 and d.cars[0][1].z < 136.9 and d.cars[0][4] < 32.0, "Reparación, conductor, movimiento y consumo")
	d.cars[0][5] = 0
	t.vehicle(p, 0, 0)
	assert_ok(t.ride(0) == -1, "Descenso del conductor")
	p.body.position = Vector3(0, 0.06, 222.0)
	p.pitch = 0.0; g.yaw = 0.0; p.yaw = 0.0
	for i in range(2, b.size()): b[i] = 12
	var cost = b[5]
	var msg = t.build(p, 10, 0, 0)
	assert_ok(d.built.has(1) and b[5] == cost - 3, "Construcción con coste real " + msg)
	if not d.built.has(1): await finish(); return
	p.body.position = d.built[1][1] + Vector3.BACK * 1.9
	t.transfer(p, 0, 5)
	assert_ok(d.built[1][5][5] == 1 and b[5] == cost - 4, "Transferencia a cofre")
	t.structure(p, 1, 2)
	assert_ok(d.built[1][7] == 2, "Refuerzo de la estructura")
	t.rules[11] = 1
	p.body.position = Vector3(0, 0, 233)
	t.build(p, 12, 0, 0)
	p.body.position = Vector3(0, 0, 230)
	assert_ok(t.craft(p, 7).contains("Preparado"), "Fabricación manual")
	assert_ok(t.craft(p, 3).contains("Preparado"), "Fabricación en estación")
	b[7] = 0
	assert_ok(t.craft(p, 0).contains("Falta"), "La falta de materiales impide fabricar")
	t.rules[11] = 0
	s.elapsed = 899.0
	s.director.step(0.12)
	assert_ok(g.mobs.is_empty(), "Protección de la primera jornada")
	s.elapsed = 930.0
	p.body.position = Vector3(6, 0.1, 207)
	for i in 10:
		g.mob(2900 + i, Vector3(0.0, 1.06, 196 - i * 2), [0, 1, 2, 1, 1, 1, 0, 2, 2, 1][i], 2, i)
		var m = g.mobs[2900 + i]
		m.search = p.body.position; m.anchor = m.body.position
		s.director.chase(2900 + i, m, 0.1)
	assert_ok(g.mobs.size() == 10, "Diez tipos de infectados activos")
	s.store_game(1)
	assert_ok(s.read_save(false).get("v", 0) == 28, "Persistencia de versión 28")
	await finish()
func workshop(s, t, z, p, b, d):
	var i = 0
	var C = t.C
	var test = 0
	for k in C.STRUCT.size():
		d.built[d.counter] = [k, Vector3(-145 + k * 9, 0, 300), k % 4, 100, false, { }, 0.0, 1]
		d.counter += 1
	t.change()
	await delay(0.12)
	for k in C.STRUCT.size():
		if t.map.rendered.has(k + 1): test += 1
	assert_ok(test == 32, "Se cargaron las 32 piezas de construcción")
	for j in C.REC.size():
		var r = C.REC[j]
		for k in range(2, b.size()): b[k] = 20
		var id = [0, 12, 13, 27][r[3]] + 1
		p.body.position = d.built[id][1] + Vector3.UP * 0.3
		var msg = t.craft(p, j)
		if msg.begins_with("Preparado"): i += 1
		else: print(msg)
	assert_ok(i == C.REC.size(), "Recetas disponibles con estación y recursos correctos " + str(i))
	for j in 5:
		z.open(j)
		z.change_page(1)
		await delay(0.033)
		z.close()
	assert_ok(not z.panel.visible, "Cinco páginas de inventario, selección y cierre")
	t.structure(p, 15, 0)
	s.elapsed += 181.0
	var food = b[2]
	t.structure(p, 15, 0)
	assert_ok(b[2] > food, "Siembra y cosecha")
	t.structure(p, 17, 0)
	var lamp = d.built[18]
	assert_ok(t.powered(lamp[1]), "Energía de generador cerca del foco")
	t.structure(p, 17, 0)
	assert_ok(not t.powered(lamp[1]), "Corte del generador")
	t.rules[16] = 3
	d.built[16][6] = 0.0
	s.elapsed += 1.0
	t.update(20.0)
	assert_ok(d.built[16][6] >= 1.0, "Recolector durante lluvia")
	t.rules[9] = 1
	d.states[0][3] = 21.0
	t.use(p, 21)
	assert_ok(d.states[0][3] == 0.0, "Tratamiento de infección")
	p.body.position = Vector3(12, 0.08, 52)
	var fish = b[52]
	t.perform(1, p, 520)
	assert_ok(b[52] > fish, "Pesca y uso de caña")
	var n = d.people[47]
	p.body.position = n[1]
	t.act(1, p, 1)
	assert_ok(n[4] == 0, "Reclutar vigía")
	p.body.position = Vector3(5, 0, 128)
	var rep = d.rep[0]
	t.act(1, p, 1)
	assert_ok(d.rep[0] > rep, "Comercio con superviviente")
	for x in range(1, 12):
		var r = d.cars[x]
		p.body.position = r[1] + Vector3.RIGHT * 2.0
		if r[9]: t.vehicle(p, x, 5)
		if not r[4] and r[0] != 2: t.vehicle(p, x, 4)
		t.vehicle(p, x, 0)
		assert_ok(t.ride(0) == x, "Entrar en " + C.CARS[r[0]])
		t.vehicle(p, x, 0)
		assert_ok(t.ride(0) < 0, "Bajar de " + C.CARS[r[0]])
	p.body.position = Vector3(0, 0.15, 125)
	for j in range(5):
		var loc = Vector3(-225 + j * 3, 1.06, 399)
		g.mob(3000 + j, loc, 0, 2, j)
		var mob = g.mobs[3000 + j]
		mob.anchor = loc; mob.search = loc
	s.director.step(0.1)
	assert_ok(d.dormant.size() >= 5, "Registro de amenaza fuera de radio")
	p.body.position = Vector3(-225, 0, 400)
	t.update(1.1)
	assert_ok(g.mobs.size() >= 5, "Reactivación de amenaza al regresar")
	p.body.position = Vector3(0, 0.06, 124)
	s.elapsed = 2 * s.span() + s.daylight() + 1.0
	assert_ok(t.assault(), "Asedio de la tercera noche")
	t.update(1.3)
	assert_ok(not d.event.is_empty(), "Evento dinámico con informe de radio")
	var min_bag = b[4]
	p.body.position = d.event[1]
	t.act(1, p, 1)
	assert_ok(b[4] > min_bag and d.event.is_empty(), "Recompensa de evento una sola vez")
	t.rules[12] = 3
	d.rules[12] = 3
	p.protect = 0
	g.hurt(p, 1000)
	assert_ok(d.perma[0] and p.dead > 99, "Muerte permanente activa")
	var recorded = s.read_save(false)
	assert_ok(recorded.has("tierra") and recorded.tierra.perma[0] and recorded.gear[0][0] == 0, "Pérdida permanente guardada en disco")
