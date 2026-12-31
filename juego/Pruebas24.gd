extends "res://Pruebas22.gd"
func shot(file):
	await delay(0.16)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../" + file + ".png"))
func start(game, arg):
	g = game
	seed(241)
	var d = g.duel
	var c = g.crossing
	var x = g.expedition
	var l = g.last24
	var a = g.arsenal
	var photo = arg == "qa24-foto"
	if photo:
		g.quality.active = 1
		g.quality.limit = 0
		g.quality.adaptive = false
		await shot("Inicio24")
		if g.record23.has_method("open24"):
			g.record23.open24()
			await shot("Perfil24")
			g.record23.window.hide()
	d.launch(false, 3)
	await wait_phase(5)
	g.set_physics_process(false)
	var p = g.peers[1]
	var o = g.peers[-12]
	var b = g.peers[-11]
	if photo:
		g.interact(1, 106)
		await shot("Preparacion24")
	else:
		for w in range(6, 11):
			g.interact(1, 100 + w)
			g.outfit(w)
			g.fire_weapon(1, p, false)
			g.extra.cycle_reload(0.46, 0.03)
			assert_ok(p.weapon == w and d.main[0] == w and a.fired[0][w] == 1 and p.mags[w] == g.CAP[w] - 1, "Equipar, animar y disparar " + g.TYPE[w])
	g.timer = 0.01
	d.tick(0.02)
	assert_ok(l.active and d.is_live() and g.timer == 120.0 and l.site == 0, "Resistencia, dos minutos y núcleo A")
	if photo:
		push_key(KEY_M, true)
		await shot("Plano24")
		push_key(KEY_M, false)
		g.stage_time = 28.0
		p.body.position = Vector3(-15, 0.04, 4)
		g.yaw = -1.38
		g.pitch = 0.07
		o.body.position = Vector3(-11.5, 0.04, 1.7)
		o.yaw = -PI / 2
		await shot("Resistencia24")
		p.body.position = Vector3(-8.0, -3.51, 27.85)
		g.yaw = -1.56
		g.pitch = 0.02
		await shot("Paso24")
		p.body.position = Vector3(-29.0, 7.12, 13.44)
		g.yaw = -1.16
		g.pitch = -.13
		await shot("Altura24")
	else:
		assert_ok(c.ready and c.glass.size() >= 12 and c.lift.size() == 4, "Obstáculos y ascensores del puente")
		var w = 0
		var glass = 0
		for row in c.glass:
			var i = row[1].get_meta("break24")
			var v = c.punch({ "collider": row[1] }, 6, false)
			if row[2] and v > 0.8 and c.hp[i] == 0 and row[1].collision_layer == 0: glass += 1
			if not row[2] and v > 0.5 and c.hp[i] == 2: w += 1
		assert_ok(glass > 0 and w > 0 and glass + w == c.glass.size(), "Vidrio quebradizo y madera penetrable")
		for s in [-1, 1]:
			assert_ok(g.clear(Vector3(s * 28.4, -2.36, 34.0), Vector3(s * 28.4, -2.36, 27.85)) and g.clear(Vector3(s * 28.4, -2.36, 27.85), Vector3(s * 1.4, -2.36, 27.85)), "Paso inferior transitable " + str(s))
		for s in [-1, 1]:
			p.body.position = Vector3(s * 28.4, -3.55, 34.6)
			p.body.velocity = Vector3.ZERO
			p.dir = Vector2(0, -1)
			p.yaw = 0.0
			for i in 62: g.move_actor(p, 1.0 / 60.0)
			print("Llegada a la pasarela ", p.body.position)
			assert_ok(p.body.position.z < 29.6 and absf(p.body.position.y + 3.6) < 0.3, "Acceso real a pie " + str(s))
		p.dir = Vector2.ZERO
		p.body.velocity = Vector3.ZERO
		p.body.position = c.GATE + Vector3(-2, 0.08, 0)
		var q = p.body.position + Vector3.UP * 1.42
		assert_ok(not g.clear(q, q + Vector3.RIGHT * 4), "Compuerta cerrada")
		g.interact(1, 99)
		g.stage_time += 2.0
		c.update_gate()
		await get_tree().physics_frame
		assert_ok(c.open >= 0 and g.clear(q, q + Vector3.RIGHT * 4), "Compuerta liberada")
		p.dir = Vector2.RIGHT
		for i in 42: g.move_actor(p, 1.0 / 60.0)
		assert_ok(p.body.position.x > 1.0 and p.body.position.y < -3.0, "Cruce real de la compuerta")
		p.dir = Vector2.ZERO
		for j in c.lift.size():
			p.body.position = c.lift[j][0]
			g.interact(1, 99)
			g.stage_time += 1.79
			assert_ok(c.ride(p) and p.body.position.y > 7.0, "Ascensor " + str(j))
			g.stage_time += 0.4
			c.ride(p)
		p.air = false
		p.body.position = Vector3(-11.0, 0.05, 0.0)
		g.interact(1, 98)
		assert_ok(a.fuse.size() == 1 and a.ammo[0] == 0, "Cegadora consumida")
		a.fuse[0][1] = p.body.position + Vector3.UP * 1.49 + Vector3.FORWARD
		g.stage_time += 1.1
		a.tick(0.016)
		assert_ok(a.dazzled[0] > 0, "Exposición a la luz")
		o.protect = 0.0
		g.hurt(o, 500)
		o.body.position = p.body.position + Vector3.LEFT * 1.65
		p.hold = 3.2
		p.act = 0
		p.body.velocity = Vector3.ZERO
		for j in 156: l.tick(1.0 / 60.0)
		assert_ok(o.hp == roundi(g.war.health * 0.48) and o.dead == 0 and l.spent[0], "Una reanimación de 2,5 s por patrulla")
		o.protect = 0.0
		g.hurt(o, 500)
		assert_ok(not l.can_help(p, o), "Segunda reanimación bloqueada")
		p.body.position = d.SITES[0] + Vector3.UP * 0.02
		p.air = false
		p.body.velocity = Vector3.ZERO
		l.progress[0] = 0.999
		l.tick(0.016)
		assert_ok(d.phase == d.CORTE and g.points[0] == 1, "Victoria por control")
		d.reset()
		assert_ok(l.site == 1 and not l.spent[0] and c.open < 0, "Rotación al B y reposición de compuerta")
		g.points = [4.0, 3.0]
		g.timer = 0.01
		d.tick(0.02)
		for id in [-11, -13]:
			g.peers[id].protect = 0.0
			g.hurt(g.peers[id], 500)
		l.tick(0.016)
		assert_ok(d.phase == d.FINAL and g.points[0] == 5, "Eliminación y quinta victoria")
		g.record23.complete()
		var r = g.record23
		var xp = r.career.get_value(r.key, "xp", 0)
		r.complete()
		assert_ok(xp > 0 and r.career.get_value(r.key, "xp", 0) == xp and r.career.get_value(r.key, "w10", [0, 0])[1] == 1, "XP y disparos sin duplicar")
		r.career.set_value(r.key, "xp", 750)
		r.open24()
		r.select24(2)
		r.window.hide()
		g.outfit(6)
		assert_ok(r.finish == 2 and not r.options[2].disabled, "Acabado local desbloqueado")
	g.set_physics_process(true)
	d.enabled = false
	g.roster = { 1: 0 }
	g.advance(2)
	await wait_phase(2)
	g.set_physics_process(false)
	p = g.peers[1]
	g.mob(614, Vector3(0, 1.1, 57), 2, 2, 3)
	var m = g.mobs[614]
	if photo:
		p.body.position = Vector3(0.36, 0.02, 61.47)
		m.body.rotation.y = PI
		g.yaw = 0.0
		g.pitch = 0.01
		g.lamps_on = true
		await shot("Ciego24")
	else:
		p.body.position = Vector3(0, 0.02, 61)
		p.low = true
		p.body.velocity = Vector3.RIGHT * 2.0
		x.blind(m, 0.05)
		assert_ok(m.remember <= 0, "Se puede pasar agachado")
		p.low = false
		p.noise_point = p.body.position + Vector3.UP
		p.noise_tick = g.tick
		x.blind(m, 0.05)
		assert_ok(m.remember > 6.0 and m.search == p.noise_point, "El Ciego oyó el disparo")
		m.body.position = x.DOOR + Vector3.BACK * 1.68
		x.blind(m, 0.05)
		assert_ok(x.broken and x.slab.collision_layer == 0, "El Ciego derriba la barrera")
		p.body.position = g.MET[1]
		g.circuit = 1
		g.seal = 0.01
		g.metro_state(0.02)
		assert_ok(not g.mobs.has(614), "El segundo relé permite escapar de El Ciego")
	g.set_physics_process(true)
	g.advance(1)
	await wait_phase(1)
	g.set_physics_process(false)
	p = g.peers[1]
	g.yaw = 0.0
	g.pitch = 0.12
	if photo:
		p.body.position = x.SITES[0] + Vector3(0.06, 0.1, 10.4)
		await shot("Torre24")
		p.body.position = x.SITES[4] + Vector3(-2.5, 0.18, 7.6)
		g.yaw = -.19
		await shot("Capilla24")
		push_key(KEY_M, true)
		await shot("Mapa24")
		push_key(KEY_M, false)
	else:
		for j in 5:
			p.body.position = x.SITES[j] + Vector3(0, 0.05, 2)
			g.interact(1, 1)
			var stock = p.stock[j + 6]
			p.pitch = 1.05
			g.fire_weapon(1, p, false)
			assert_ok(p.mags[j + 6] == g.CAP[j + 6] - 1, "Disparo en campaña " + str(j + 6))
			g.interact(1, 1)
			assert_ok(p.weapon == j + 6 and stock == p.stock[j + 6] and stock >= 2 * g.CAP[j + 6], "Alijo único en " + x.SHORT[j])
		p.body.position = x.SITES[2] + Vector3.UP * 5.2
		for i in 6: x.track()
		assert_ok(x.choose(0, 1) == 4, "Respuesta a la altura")
		g.field_seed = 1
		x.tick(0.97)
		assert_ok(x.event == 2 and is_instance_valid(x.survivor), "Encuentro en el bosque")
		p.body.position = x.SITES[2] + Vector3.BACK * 1.49
		x.search(p, 1)
		assert_ok(x.rescued, "Rescate de la médica")
		for kind in [0, 2, 3, 4]:
			x.event = -1
			g.field_seed = kind
			x.tick(1.1)
			if kind >= 2:
				assert_ok(x.event < 0 and g.mobs.is_empty(), "Exploración sin emboscadas " + str(kind))
				g.wave = 0
				g.preparing = false
				g.mob(1000, g.arena.free_place(x.SITES[2] + Vector3(7, 0, 3)), 0, 2)
				x.tick(1.1)
				g.wave = -1
			assert_ok(x.event == 2 and (x.storm > g.stage_time if kind == 0 else g.mobs.size() > 1), "Variación de la expedición " + str(kind))
			g.think(0.06)
			for k in g.mobs.keys(): g.remove_mob(k)
		for j in 4:
			p.hp = 200
			p.protect = 0.0
			x.difficulty = j
			g.hurt(p, 100)
			assert_ok(p.hp == [132, 100, 87, 68][j], "Escala de daño " + str(j))
	await finish()
