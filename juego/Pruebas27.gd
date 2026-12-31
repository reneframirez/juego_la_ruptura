extends "res://Pruebas26.gd"
func start(game, arg):
	g = game
	seed(2701)
	var w = g.war
	var d = g.duel
	var mode = int(arg.right(1))
	if arg == "qa27-fotos":
		w.open()
		g.maps25.choose(4)
		w.select_mode(5)
		await photo("Ajustes27")
		w.menu.hide()
		d.launch(false, 5)
		await wait_phase(5)
		g.set_physics_process(false)
		var p = g.peers[1]
		g.timer = 0.01
		d.tick(0.02)
		g.stage_time = 31.0
		await delay(0.18)
		p.body.position = Vector3(-7.4, 0.04, -21.1)
		g.yaw = -1.56
		g.pitch = 0.011
		g.peers[-11].body.position = Vector3(-.12, 0.04, -20.2)
		g.peers[-11].yaw = 1.48
		g.peers[-12].body.position = Vector3(-3.18, 0.04, -23.35)
		g.peers[-12].yaw = -1.72
		g.timer = 281.0
		g.points = [36.0, 28.0]
		w.owner = [0, 1]
		w.influence = [-1.0, 1.0]
		await delay(0.39)
		await photo("Neon27")
		g.peers[-11].body.position = Vector3(-3.52, 0.04, -21.2)
		g.yaw = -1.71
		g.pitch = -.058
		await delay(0.35)
		await photo("Equipo27")
		var o = g.peers[-11]
		g.hurt(o, 500)
		d.kill(p, o, "Fusil", false)
		await delay(0.63)
		await photo("Caida27")
		await finish()
		return
	if arg == "qa27-bosque":
		g.start_solo()
		await wait_phase(1)
		g.set_physics_process(false)
		var p = g.peers[1]
		var at = g.arena.free_place(Vector3(0, 0, 70))
		g.mob(1282, at, 1, 2)
		g.guard_pack(1282, 1)
		var m = g.mobs[1282]
		m.body.rotation.y = 0
		p.body.position = at - Vector3.UP + Vector3.BACK * 15.0
		assert_ok(not g.instinct.sees(m, p, p.body.position, 15), "Un jugador silencioso a la espalda no se ve")
		p.body.position.z -= 30.0
		assert_ok(g.instinct.sees(m, p, p.body.position, 15), "Vista frontal")
		for i in 8: g.instinct.pulse(0.7)
		var strength = g.instinct.difficulty()
		p.hp = 12
		g.mando.strain = 0.5
		for i in 8: g.instinct.pulse(0.7)
		assert_ok(g.instinct.difficulty() < strength, "El director reduce presión tras daños graves")
		g.remove_mob(1282)
		for j in 3:
			g.mob(g.BOSS, at, 1 if j == 1 else 0, 2, j + 1)
			m = g.mobs[g.BOSS]
			m.hp = m.max * 0.23
			m.skill = 0.0
			m.last_stand = true
			g.instinct.boss(m)
			p.body.position = at - Vector3.UP + Vector3.BACK * 4.0
			g.special_attack(m, p, 0.1)
			assert_ok(m.step27 == 3 and m.warn > 1.5 and m.skill < 4.0 and m.chain27, "Tercera fase y aviso del guardián " + str(j))
			g.remove_mob(g.BOSS)
		await finish()
		return
	if arg == "qa27-noche":
		g.wild.start(false)
		await wait_phase(7)
		g.set_physics_process(false)
		var s = g.wild
		for i in 24:
			s.elapsed = 16 * i
			s.director.step(0.2)
		assert_ok(g.mobs.is_empty(), "Primer día sin apariciones ordinarias")
		s.elapsed = 421.0
		for i in 48: s.director.step(0.1)
		assert_ok(g.mobs.size() > 0, "Primera noche activa la horda")
		var keys = g.mobs.keys()
		s.elapsed = 605.0
		s.director.step(0.1)
		assert_ok(g.mobs.has(keys[0]), "El amanecer conserva los infectados cercanos")
		await finish()
		return
	var map = int(arg[-3]) if arg.contains("-m") else 0
	g.maps25.choose(map)
	if arg == "qa27-foto8": g.maps25.choose(3)
	if arg == "qa27-m0-1": w.switch_capture()
	if arg == "qa27-duelo4":
		w.settings[0][0].select(8)
		w.settings[1][0].select(0)
		w.settings[4][0].select(0)
		w.settings[5][0].select(0)
		w.settings[3][0].select(4)
	if arg == "qa27-foto0": g.maps25.choose(3)
	d.launch(false, mode)
	await wait_phase(5)
	g.set_physics_process(false)
	var p = g.peers[1]
	g.timer = 0.001
	d.tick(0.02)
	await delay(0.08)
	assert_ok(d.is_live() and w.rule == mode and p.hp == w.health, "Entrada " + w.TITLES[mode] + " / " + g.maps25.NAMES[g.maps25.current])
	if arg == "qa27-duelo4":
		assert_ok(p.hp == 500 and w.power == 0.65 and g.peers.size() == 2 and d.roles[-11].rank27 == 4, "Partida 1 contra 1 con vida, daño y bot independientes")
	if arg.begins_with("qa27-auto"):
		p.protect = 300.0
		var first = -1
		for i in 3600:
			g.tick += 1
			g.update_phase(1.0 / 60.0)
			if i % 45 == 0: await get_tree().physics_frame
			if d.downs.max() > 0 and first == -1: first = i
			if d.phase == d.FINAL: break
		print("Primer contacto con baja ", first, " / bajas por plaza ", d.downs, " / puntos ", g.points, " / percepciones ", g.instinct.scans, " / rutas ", g.instinct.routes, " / acciones ", g.instinct.actions)
		assert_ok(first >= 0 or g.points.max() > 0, "Progreso autónomo en 60 s")
	elif mode == 1:
		for i in 3:
			p.body.position = d.flag.HOME[1] + Vector3.UP * 0.012
			p.air = false
			d.tick(0.017)
			p.body.position = d.flag.HOME[0] + Vector3.UP * 0.012
			d.tick(0.017)
			assert_ok(d.flag.scores()[0] == i + 1 and (d.phase == 4) == (i == 2), "Serie de bandera " + str(i + 1))
	elif mode == 8:
		assert_ok(g.peers.size() == 1 and w.targets.size() == 3 and p.unlock == 2047, "Campo independiente con todos los modelos")
		g.burst27 = true
		g.fire = true
		g.trigger27(p, 0.017)
		g.fire = false
		var repeats = 0
		for i in 26:
			if g.trigger27(p, 0.017): repeats += 1
		assert_ok(repeats == 2, "La ráfaga completa exactamente tres tiros aunque se suelte el gatillo")
		g.burst27 = false
		for j in 3: w.range_tick(1.0 / 60.0)
		g.yaw = 0
		g.pitch = -.036
		await delay(0.16)
		if arg == "qa27-foto8": await photo("Campo27")
		var q = w.targets[0][0].position + Vector3.UP * 0.12
		var dir = (q - (p.body.position + Vector3.UP * 1.55)).normalized()
		p.yaw = atan2(-dir.x, -dir.z)
		p.pitch = asin(dir.y)
		await get_tree().physics_frame
		g.fire_weapon(1, p, false)
		assert_ok(w.score == 1 and g.points[0] == 3, "Disparo al centro con balística real")
		g.timer = 0.001
		d.tick(0.02)
		assert_ok(d.phase == d.FINAL and w.range_best == 3, "Récord independiente")
		g.interact(1, 11)
		assert_ok(d.phase == 0 and w.targets.size() == 3 and w.score == 0, "Repetición de campo")
	elif mode == 0:
		p.body.position = d.SITES[0] + Vector3.UP * 0.05
		p.air = false
		p.hold = 3.0
		for i in 170:
			g.tick += 1
			d.tick(1.0 / 60.0)
		assert_ok(d.phase == d.CARGA and g.timer > 39.0 and d.armed == 0, "Bomba instalada en A con 40 s")
		p.body.position += Vector3(-3.0, 0.0, 4.0)
		g.yaw = -.8
		g.pitch = -.08
		await delay(0.13)
		if arg == "qa27-foto0": await photo("Bomba27")
		var b = g.peers[-11]
		b.body.position = d.SITES[0] + Vector3.UP * 0.04
		b.body.velocity = Vector3.ZERO
		b.air = false
		b.hold = 4.0
		b.act = 0
		b.load = 0.0
		b.protect = 6.0
		for i in 221:
			b.hold = 4.0
			g.tick += 1
			d.tick(1.0 / 60.0)
		assert_ok(d.phase == d.CORTE and g.points[1] == 1, "Desactivación por la defensa")
	elif mode == 5:
		p.body.position = d.SITES[0] + Vector3.UP * 0.02
		p.air = false
		for i in 43: w.zone_step(0.1)
		assert_ok(w.owner[0] == 0 and g.points[0] > 0.0, "Captura y puntos")
		var old = g.points[0]
		g.peers[-11].body.position = d.SITES[0]
		g.peers[-11].air = false
		w.zone_step(0.5)
		assert_ok(w.blocked[0] and g.points[0] == old, "Disputa detiene el reloj de zona")
		g.peers[-11].body.position = d.home(1)
		g.points[0] = 99.999
		d.tick(0.017)
		assert_ok(d.phase == 4 and w.won(0), "Victoria a 100 puntos")
	elif mode == 6:
		for j in 5:
			if j:
				d.reset()
				g.timer = 0.01
				d.tick(0.02)
			for o in g.peers.values():
				if g.team[o.slot] == 1: g.hurt(o, 500)
			d.tick(0.017)
		assert_ok(d.phase == 4 and g.points[0] == 5, "Eliminación a cinco rondas")
	elif mode in [4, 7]:
		var b = g.peers[-12 if mode == 7 else -11]
		p.body.position = Vector3(-3, 0, 4.5)
		b.body.position = Vector3(3, 0, 4.5)
		p.yaw = -PI / 2
		p.pitch = -.045
		b.protect = 0.0
		assert_ok(w.enemy(0, b.slot), "Rivalidad individual o de equipos")
		await get_tree().physics_frame
		await delay(0.133)
		print("Línea ", g.clear(p.body.position + Vector3.UP, b.body.position + Vector3.UP), " ", p.body.position, " a ", b.body.position, " hitbox ", b.body.collision_layer, " yaw ", p.yaw)
		var rounds = 0


		for i in 48:
			if p.mags[p.weapon] == 0:
				var prior = p.stock[p.weapon]
				p.reload = true
				g.simulate(1, p, 1.0 / 60.0)
				for j in 240:
					if p.load <= 0: break
					g.simulate(1, p, 1.0 / 60.0)
				assert_ok(p.mags[p.weapon] == g.CAP[p.weapon] and p.stock[p.weapon] == prior - g.CAP[p.weapon], "Recarga en duelo de resistencia")
				if p.mags[p.weapon] <= 0: break
			g.fire_weapon(1, p, false)
			rounds += 1
			if b.dead > 0: break
		print("Contacto ", g.last_contact, " Impactos ", rounds, " salud restante ", b.hp)
		assert_ok(rounds >= 5 and p.kills == 1 and b.dead > 0 and w.boxes.size() == 1, "Tiempo de reacción y munición al caer")
		p.body.position = b.body.position
		var stock = p.stock[1]
		w.supplies()
		w.supplies()
		assert_ok(p.stock[1] == stock + 24 and w.boxes.is_empty(), "Se recoge un único cargador al cruzar")
		b.dead = 0.01
		d.tick(0.016)
		assert_ok(b.hp == w.health and b.protect > 0.0, "Reaparición con protección")
		if mode == 4: g.points = [20.0, 8.0]
		else: p.kills = 12
		d.tick(0.016)
		assert_ok(d.phase == 4 and w.won(0) and not w.won(b.slot), "Victoria válida por marcador")
		g.record23.complete()
		assert_ok(g.record23.career.get_value(g.record23.key, "wins", 0) == 1, "Historial registra al ganador correcto")
	await finish()
