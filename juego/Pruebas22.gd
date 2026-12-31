extends "res://Ensayo.gd"
func finish():
	g.mode = "menu"
	g.reset_world()
	await delay(0.38)
	get_tree().quit(int(failures > 0))
func start(game, arg):
	g = game
	seed(315)
	var d = g.duel
	var f = d.flag
	if arg.begins_with("qa22-red"):
		var host = arg.contains("host")
		if host:
			d.launch(true, 1)
			await wait_phase(0)
			for i in 220:
				if g.roster.size() == int(arg.right(1)) and not g.pending: break
				await delay(0.1)
			assert_ok(g.roster.size() == int(arg.right(1)), "Sala " + arg)
			g.order(25)
		else:
			g.ui.address.text = "127.0.0.1"
			g.join()
		await wait_phase(5)
		await delay(0.76)
		assert_ok(d.enabled and g.roster.size() == 4 and g.peers.size() == 4 and f.rules == 1, "Cuatro plazas en bandera")
		if host:
			g.timer = 0.03
			await delay(0.36)
			for id in g.peers:
				if id < 0: g.peers[id].body.position = Vector3(2.0, 0.05, float(id + 12) * 20.0)
			g.peers[1].body.position = f.HOME[1] + Vector3.UP * 0.03
			await delay(1.85)
			print("Portador ", f.carrier, " vida ", g.peers[1].hp, " equipo ", g.team, " pos ", g.peers[1].body.position, " fase ", d.phase)
			g.peers[1].body.position = f.HOME[0] + Vector3.UP * 0.03
		else:
			await delay(1.54)
			assert_ok(f.carrier[1] == 0, "Portador replicado")
		for i in 48:
			if d.phase == d.FINAL: break
			await delay(0.1)
		assert_ok(f.victor == 0 and f.caps[0] == 1 and d.phase == d.FINAL, "Captura replicada")
		await delay(1.12 if host else 0.32)
		await finish()
		return
	if arg == "qa22-bosque":
		g.start_solo()
		await wait_phase(1)
		g.set_physics_process(false)
		var p = g.peers[1]
		var origin = g.arena.free_place(g.DOMAINS[0])
		for j in 6:
			g.mob(800 + j, origin, 0, 2)
			g.guard_pack(800 + j, j)
		g.mando.step(g, 0.5)
		for j in 18: g.mando.separate(g)
		assert_ok(g.mobs[800].body.position.distance_to(g.mobs[801].body.position) > 0.89 and g.mobs[804].post == 4, "Separación y distribución de puestos")
		g.mando.damage(g, roundi(g.VIDA * 0.38))
		g.mando.step(g, 0.53)
		assert_ok(g.mando.rest > 4.0, "El director da un respiro")
		for j in g.mobs.keys(): g.remove_mob(j)
		for n in 3:
			var start = g.arena.free_place(Vector3(0, 0, 70))
			print("Jefe ", start, " visible ", g.clear(start, start + Vector3(0, 0, 2.9)))
			g.mob(g.BOSS, start, 1 if n == 1 else 0, 2, n + 1)
			var boss = g.mobs[g.BOSS]
			p.body.position = start + Vector3(0, -1.0, 2.9)
			p.hp = g.VIDA
			p.protect = 0.0
			boss.skill = 0.01
			g.special_attack(boss, p, 0.1)
			assert_ok(boss.warn == 2.5 and boss.skill == 12.0, "Aviso y recuperación " + str(n))
			for i in 23: g.special_attack(boss, p, 0.1)
			assert_ok(p.hp == g.VIDA, "Sin daño antes de tiempo")
			for i in 13: g.special_attack(boss, p, 0.1)
			assert_ok(p.hp == g.VIDA - [68, 63, 79][n], "Daño único de especial " + str(n))
			g.remove_mob(g.BOSS)
		await finish()
		return
	if arg == "qa22-metro":
		g.station()
		await wait_phase(2)
		g.set_physics_process(false)
		var p = g.peers[1]
		for j in 2:
			var pt = g.arena.CACHE22[j]
			var sign_x = signf(pt.x)
			for side in [-1, 1]:
				var a = Vector3(9.0 * sign_x, 1.0, pt.z + 9.0 * side)
				var b = a + Vector3(11.0 * sign_x, 0.0, 0)
				assert_ok(g.clear(a, b), "Paso abierto " + str(a))
				var path = g.arena.path(a, pt - Vector3.RIGHT * 2.0 * sign_x)
				assert_ok(path.size() > 15, "Ruta a la sala " + str(j))
			p.body.position = pt - Vector3.RIGHT * 1.6 * sign_x
			var before = p.stock[1] if j == 0 else p.kit
			g.interact(1, 1)
			g.interact(1, 1)
			assert_ok((p.stock[1] if j == 0 else p.kit) == before + (55 if j == 0 else 1) and g.mobs.has(880 + j), "Hallazgo de un uso y emboscada " + str(j))
		await finish()
		return
	if arg == "qa22-historia":
		g.mode = "solo"
		g.roster = { 1: 0 }
		g.team = [1, 0, 1, 0]
		g.advance(4)
		await wait_phase(4)
		g.timer = 0.03
		await wait_phase(5)
		assert_ok(d.story and f.rules == 1 and g.team[0] == 1, "Campaña con final de bandera")
		g.timer = 0.01
		await delay(0.15)
		g.peers[1].body.position = f.HOME[0] + Vector3.UP * 0.08
		await delay(0.28)
		assert_ok(f.carrier[0] == 0, "Captura desde la otra facción")
		g.peers[1].body.position = f.HOME[1] + Vector3.UP * 0.08
		await delay(0.26)
		assert_ok(f.victor == 1, "Ruptura captura")
		d.finish_clock = 0.02
		await wait_phase(6)
		assert_ok(g.victor == 1 and not d.enabled, "Victoria por captura con igual número de bajas")
		await finish()
		return
	if arg == "qa22-foto":
		await fotos()
		return
	d.launch(false, 1)
	await wait_phase(5)
	var p = g.peers[1]
	var b = g.peers[-11]
	var c = g.peers[-12]
	var a = g.peers[-13]
	if arg == "qa22-bots":
		g.timer = 0.035
		p.body.position = Vector3(-83, 0, 5)
		var closest = 200.0
		for k in 85:
			await delay(0.8)
			closest = minf(closest, minf(c.body.position.distance_to(f.HOME[1]), a.body.position.distance_to(f.HOME[0])))
			if k % 9 == 0: print("t ", k, " ", a.body.position, " ", c.body.position, " ", g.points)
			if f.carrier.max() >= 0 or d.phase == d.FINAL: break
		assert_ok(g.points.max() > 0 or f.carrier.max() >= 0, "Encuentro autónomo")
		print("Distancia mínima ", closest, " banderas ", f.carrier)
		await finish()
		return
	g.set_physics_process(false)
	g.timer = 0.01
	d.tick(0.02)
	assert_ok(g.timer == 600 and d.is_live(), "Diez minutos")
	p.body.position = f.HOME[1] + Vector3.UP * 0.02
	for i in 4: d.tick(0.017)
	assert_ok(f.carrier[1] == 0, "Robo por contacto")
	f.mark(a, p)
	g.hurt(p, g.war.health)
	d.kill(b, p, "Fusil", false)
	assert_ok(f.carrier[1] == -1 and f.expiry[1] > 0 and g.points[1] == 1 and f.saves[1] == 1 and f.assists[3] == 1, "Caída, defensa, asistencia y puntaje")
	b.body.position = f.where[1]
	d.tick(0.02)
	assert_ok(f.at_base(1), "Recuperación por contacto")
	for j in 49: d.tick(0.1)
	assert_ok(p.dead > 0 and p.body.collision_layer == 0, "Cinco segundos fuera")
	d.tick(0.1)
	assert_ok(p.dead == 0 and p.protect > 1.9 and p.body.collision_layer == 8 and p.hp == g.war.health, "Reaparición protegida y colisión")
	g.timer = 0.02
	d.tick(0.04)
	assert_ok(f.victor == 1, "Desempate por bajas")
	d.reset()
	g.timer = 0.01
	d.tick(0.02)
	g.points = [2.0, 2.0]
	g.timer = 0.01
	d.tick(0.02)
	assert_ok(f.overtime, "Prórroga")
	g.hurt(b, g.war.health)
	d.kill(p, b, "Prueba", false)
	assert_ok(f.victor == 0, "Muerte súbita")
	f.rules = 2
	d.reset()
	d.downs = [0, 3, 0, 2]
	g.timer = 0.01
	d.tick(0.02)
	g.hurt(a, g.war.health)
	d.kill(p, a, "Prueba", false)
	d.tick(0.02)
	assert_ok(f.victor == 0, "Tres vidas por jugador")
	await finish()
func fotos():
	var d = g.duel
	g.quality.active = 2
	g.quality.adaptive = false
	await snap("Inicio22")
	d.launch(false, 1)
	await wait_phase(5)
	g.set_physics_process(false)
	var p = g.peers[1]
	await snap("Salida22")
	d.phase = d.VIVA
	g.timer = 542.0
	g.stage_time = 66.0
	p.body.position = Vector3(-81, 0.02, 1.5)
	g.yaw = -1.46
	g.pitch = 0.03
	var rival = g.peers[-11]
	var mate = g.peers[-12]
	mate.body.position = Vector3(-72, 0.01, 3.0)
	rival.body.position = Vector3(-60, 0.02, -3.0)
	rival.yaw = PI / 2
	mate.yaw = -PI / 2
	await snap("Bandera22")
	await plano("Plano22")
	p.body.position = Vector3(-7.4, 0.02, 21.6)
	g.yaw = -1.42
	g.pitch = 0.04
	mate.body.position = Vector3(-3.2, 0.025, 20.56)
	mate.yaw = -1.72
	rival.body.position = Vector3(3.6, 0.02, 22.7)
	d.flag.carrier[0] = 1
	d.flag.where[0] = rival.body.position
	await snap("Robo22")
	d.flag.caps[1] = 1
	d.flag.finish(1, "Bandera capturada")
	await snap("Final22")
	g.set_physics_process(true)
	d.enabled = false
	g.roster = { 1: 0 }
	g.advance(2)
	await wait_phase(2)
	g.set_physics_process(false)
	p = g.peers[1]
	for row in [["Estacion22", Vector3(-8.1, 0.02, 105.5), 0.62, 0.04], ["Taller22", Vector3(-13, 0.02, 99.0), 1.54, 0.04], ["Farmacia22", Vector3(13, 0.02, 61), -1.52, 0.02], ["Recinto22", Vector3(31.3, 0.68, 59.0), -.04, 0.02]]:
		p.body.position = row[1]
		g.yaw = row[2]
		g.pitch = row[3]
		await snap(row[0])
	await plano("Metro22")
	g.set_physics_process(true)
	g.advance(1)
	await wait_phase(1)
	g.set_physics_process(false)
	p = g.peers[1]
	p.body.position = g.arena.tierra(Vector3(0, 0, 77.2)) + Vector3.UP * 0.02
	g.yaw = 0.0
	g.pitch = 0.046
	g.wave = 2
	for i in 3:
		g.mob(g.BOSS, g.arena.free_place(Vector3(0, 0, 70)), 1 if i == 1 else 0, 2, i + 1)
		var m = g.mobs[g.BOSS]
		m.body.rotation.y = PI
		g.pitch = [0.035, 0.04, 0.13][i]
		await snap(["Bren22", "Nara22", "Vark22"][i])
		if i == 2:
			m.skill = 0
			g.special_attack(m, p, 0.1)
			m.warn = 1.3
			await snap("Carga22")
		g.remove_mob(g.BOSS)
	await finish()
