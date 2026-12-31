extends "res://Pruebas22.gd"
func shot(file):
	await delay(0.122)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../" + file + ".png"))
func start(game, arg):
	g = game
	seed(523)
	var d = g.duel
	var f = d.flag
	var s = g.squad
	var photo = arg == "qa23-foto"
	if not photo:
		var first = PackedByteArray()
		first.resize(g.LIMIT23)
		first.fill(17)
		var second = PackedByteArray([19, 21, 23])
		for seq in range(1, 6): g.assemble23(seq, 2900, 1, 2, second)
		assert_ok(g.fragments23.size() == 3 and not g.fragments23.has(1), "Ventana acotada frente a paquetes incompletos")
		assert_ok(g.assemble23(5, 2900, 1, 2, second) == null, "El duplicado no completa un estado")
		assert_ok(g.assemble23(5, 2900, 0, 2, first) == first + second, "Recomposición con entrega fuera de orden")
		g.fragments23.clear()
	if photo:
		g.quality.active = 1
		g.quality.limit = 0
		g.quality.adaptive = false
		await shot("Inicio23")
	d.launch(false, 1)
	await wait_phase(5)
	g.set_physics_process(false)
	g.timer = 0.01
	d.tick(0.02)
	var p = g.peers[1]
	var mate = g.peers[-12]
	var rival = g.peers[-11]
	if photo:
		g.timer = 496.0
		g.stage_time = 68.0
		p.body.position = Vector3(-66.94, 0.03, 22.36)
		g.yaw = -1.57
		g.pitch = 0.186
		mate.body.position = Vector3(-60.0, 2.17, 22.1)
		mate.yaw = -PI / 2
		await shot("Rampa23")
		p.body.position = Vector3(-49.86, 3.24, 21.1)
		mate.body.position = Vector3(-49.26, 3.24, 23.8)
		g.pitch = 0.008
		g.yaw = -1.47
		f.carrier[1] = 0
		s.last_run = 2
		g.timer = 0.0
		await shot("Mirador23")
	else:
		for side in [-1, 1]:
			for z in [-1, 1]:
				p.body.position = Vector3(side * 67.25, 0.02, z * 22.4)
				p.body.velocity = Vector3.ZERO
				p.yaw = 0.0
				p.dir = Vector2(-side, 0)
				for i in 149: g.move_actor(p, 1.0 / 60.0)
				print("Rampa ", side, " ", z, " ", p.body.position)
				assert_ok(p.body.position.y > 3.1 and absf(p.body.position.x) < 56.2, "Subida al mirador")
		p.body.position = Vector3(-80, 0.02, 1)
		p.dir = Vector2.ZERO
		p.air = false
		mate.body.position = p.body.position + Vector3.RIGHT * 2.0
		mate.air = false
		p.protect = 0.0
		mate.protect = 0.0
		g.stage_time = 48.0
		s.mark(p)
		assert_ok(s.active(s.local_mark) and s.marks[1].is_empty(), "Señal de patrulla privada")
		g.stage_time += 6.0
		assert_ok(not s.active(s.local_mark), "Caducidad de la señal")
		f.carrier[1] = 0
		f.where[1] = p.body.position
		s.handoff(1, p)
		assert_ok(f.carrier[1] == 2 and s.relays[0] == 1, "Relevo a compañero")
		s.handoff(1, p)
		assert_ok(f.carrier[1] == 2, "Relevo bloqueado temporalmente")
		g.timer = 0.0
		g.points = [24.0, 17.0]
		s.check_clock()
		assert_ok(s.last_run == 2 and f.victor < 0, "Último cruce incluso si el portador va ganando")
		f.drop(mate)
		s.check_clock()
		assert_ok(f.victor < 0, "Bandera aún en disputa tras la baja")
		f.restore(1)
		s.check_clock()
		assert_ok(f.victor == 0, "Recuperación cierra el partido")
		g.record23.view(p)
		g.record23.view(p)
		assert_ok(g.record23.career.get_value(g.record23.key, "games", 0) == 1, "Estadísticas guardadas una sola vez")
		d.reset()
		g.timer = 0.01
		d.tick(0.02)
		g.points = [17.0, 24.0]
		p.body.position = f.HOME[0]
		f.carrier[1] = 0
		g.timer = 0.0
		s.check_clock()
		d.tick(0.02)
		assert_ok(f.victor == 0 and f.caps[0] == 1, "Victoria por captura en último cruce")
		g.record23.record(p, rival)
		g.record23.record(p, mate)
		assert_ok(g.record23.medals[0] & 1, "Doble baja")
	g.set_physics_process(true)
	d.enabled = false
	g.roster = { 1: 0 }
	g.advance(2)
	await wait_phase(2)
	g.set_physics_process(false)
	p = g.peers[1]
	var env = g.amb23
	if photo:
		p.body.position = Vector3(3.32, 0.02, 95.7)
		g.yaw = -.15
		g.pitch = -.081
		g.stage_time = 24.0
		g.seal = 10.0
		env.listen(0)
		await shot("Vagon23")
	else:
		var m = g.mobs[500]
		p.body.position = m.body.position + Vector3(0, -1.0, 3.0)
		p.low = true
		p.noise_tick = -1000
		m.remember = 0.0
		g.hollow(500, m, 0.01)
		assert_ok(m.dormant, "Sigilo frente al dormido")
		p.noise_tick = g.tick
		p.noise_point = p.body.position
		g.hollow(500, m, 0.01)
		assert_ok(not m.dormant, "Despertar por ruido")
		for j in 3:
			g.stage_time += 15.0
			p.body.position = env.TAPES[j] - Vector3(sign(env.TAPES[j].x) * 1.22, env.TAPES[j].y, 0)
			g.interact(1, 1)
			assert_ok(env.track == j and env.tape.stream.get_length() > 6.0, "Cinta " + str(j + 1))
		g.lamps_on = true
		env.energy = 1.0
		g.seal = 5.0
		env.metro(p, 1.0)
		assert_ok(env.outage and env.exhausted and not g.lamps_on, "Apagón y batería agotada")
		g.seal = 0.0
		env.metro(p, 3.0)
		assert_ok(not env.outage and not env.exhausted, "Recarga y corriente restablecida")
		g.flags = 3
		p.body.position = g.arena.CABINA
		g.mode = "host"
		assert_ok(not g.paired23(g.arena.CABINA, 3.9), "Cierre de dos personas en LAN")
		g.mode = "solo"
		g.interact(1, 1)
		assert_ok(g.flags & 8, "Acceso individual en solitario")
	g.set_physics_process(true)
	g.advance(1)
	await wait_phase(1)
	g.set_physics_process(false)
	p = g.peers[1]
	p.body.position = g.arena.tierra(Vector3(0, 0, 77.2)) + Vector3.UP * 0.02
	g.yaw = 0.0
	g.pitch = 0.06
	if photo:
		g.flags = 3
		g.wave = 1
		g.stage_time = 78.0
		for j in 3:
			g.mob(1200 + j, g.arena.free_place(Vector3(j * 3 - 3, 0, 69 + j)), [0, 1, 0][j], 2)
			g.guard_pack(1200 + j, [6, 5, 3][j])
			g.mobs[1200 + j].body.rotation.y = PI
		await delay(2.5)
		await shot("Bosque23")
	else:
		for j in 7:
			g.mob(1200 + j, g.arena.free_place(Vector3(j - 3, 0, 69 + j % 2)), [0, 1, 0, 0, 2, 1, 0][j], 2)
			g.guard_pack(1200 + j, j)
		var commander = g.mobs[1205]
		commander.search = p.body.position
		g.mando.rally23(g, commander)
		assert_ok(g.mobs[1200].rage > 0, "Orden del comandante")
		g.hurt_mob(1205, 500)
		assert_ok(g.mobs[1200].delay_move > 0 and g.mobs[1201].rage > 0, "Retirada y furia al caer el mando")
		var shaman = g.mobs[1204]
		shaman.warcry = 0.0
		shaman.delay_move = 0.0
		g.mobs[1202].hp = 80
		g.hunt(1204, shaman, 0.016)
		assert_ok(g.mobs[1202].hp == 99 and g.mobs[1202].ward > 0, "Curación y protección")
		var heavy = g.mobs[1206]
		heavy.body.position = p.body.position + Vector3(0, 1.0, -2.2)
		heavy.wind = 0.002
		heavy.aimpoint = g.watch(heavy, p)
		p.protect = 0.0
		g.hunt(1206, heavy, 0.016)
		assert_ok(p.stagger23 > 0 and p.hp < 200, "Impacto de orco pesado")
		env.startled(p.body.position)
		assert_ok(env.birds.is_empty() and not env.leaves, "Sin bandadas ni partículas de hojas")
		for j in 4: g.arena.weather(j)
		assert_ok(g.arena.climate == 3, "Cuatro climas sin recargar escenario")
	await finish()
