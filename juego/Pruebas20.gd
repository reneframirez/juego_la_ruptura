extends "res://Ensayo.gd"
func finish20():
	g.mode = "menu"
	g.reset_world()
	await delay(0.28)
	get_tree().quit(int(failures > 0))
func start(game, arg):
	g = game
	seed(238)
	var d = g.duel
	if arg.begins_with("qa20-enlace"):
		d.flag.preferred = 0
		var lan = arg != "qa20-enlace"
		var host = arg.contains("host") or not lan
		if host:
			if lan:
				g.start_host()
				await wait_phase(0)
				for i in 180:
					if g.roster.size() == 4 and not g.pending: break
					await delay(0.1)
			else:
				g.mode = "solo"
				g.roster = { 1: 0 }
			g.advance(3)
		else:
			g.ui.address.text = "127.0.0.1"
			g.join()
		await wait_phase(3)
		g.order(22 - g.slot % 2)
		await delay(0.41)
		g.order(23)
		await wait_phase(4)
		assert_ok(g.team[g.slot] == 1 - g.slot % 2 and not g.classic and g.timer > 700, "Base del jugador, reloj y desenlace")
		if host:
			var p = g.peers[1]
			var off = Vector3(180, 0, 0)
			p.body.position = off + g.BASE[0]
			g.interact(1, 1)
			assert_ok(not g.flags & 128, "No se abre la radio sin pruebas")
			for j in [1, 2]:
				for k in 2: g.hurt_mob(4 + (j - 1) * 2 + k, 20)
				p.body.position = off + g.BASE[j]
				g.interact(1, 1)
			p.body.position = off + g.BASE[0]
			g.interact(1, 1)
			assert_ok(g.flags & 128, "Se enlazan las dos antenas y el mando")
		await delay(0.49)
		g.order(11)
		await wait_phase(5)
		await delay(0.55)
		assert_ok(d.enabled and d.story and d.rewards == [false, true] and g.peers.size() == 4 and g.team.count(1) == 2, "La campaña abre el puente con dos por bando")
		if host:
			for id in g.peers: d.interact(id, 53)
			assert_ok(d.orders == [-1, 0], "Sólo el bando con radio coordina en la previa")
			g.points = [2.0, 0.0]
			g.timer = 0.01
			await delay(0.19)
			for o in g.peers.values():
				if g.team[o.slot] == 1: g.hurt(o, 200)
		await wait_phase(6)
		await delay(0.3)
		assert_ok(g.victor == 0 and g.points[0] == 3.0 and g.summary10.size() == 4 and not d.enabled, "Desenlace de la campaña tras la tercera victoria")
		await delay(0.44 if host else 0.1)
		await finish20()
		return
	if arg == "qa20-ocaso":
		d.launch(false)
		await wait_phase(5)
		g.set_physics_process(false)
		var p = g.peers[1]
		for n in range(2):
			for site in [Vector3(-4, 0, -20), Vector3(4, 0, 20), Vector3(32, 4, -38), Vector3(-34, -3, 39), Vector3(6, 0, 0)]:
				assert_ok(g.arena.path(d.home(n), site).size() > 12, "Ruta desde " + str(n) + " hasta " + str(site))
		g.timer = 0.01
		d.tick(0.02)
		for id in [-12, -13]: g.peers[id].dead = 999.0
		var other = g.peers[-11]
		p.body.position = Vector3(2.0, 0.01, 20.0)
		p.pitch = 0.0
		p.yaw = 0.0
		d.interact(1, 10)
		d.interact(1, 44)
		d.interact(1, 44)
		assert_ok(d.orders == [1, -1] and d.smoke.size() == 1 and d.used[0], "Señal de B y una sola cortina")
		g.stage_time += 0.62
		var loc = d.smoke[0][0]
		assert_ok(d.obscured(loc + Vector3.LEFT * 6.0, loc + Vector3.RIGHT * 6.0), "El humo corta la visión")
		g.stage_time += 7.0
		assert_ok(not d.obscured(loc + Vector3.LEFT * 6.0, loc + Vector3.RIGHT * 6.0), "Se disipa el humo")
		for j in 170:
			d.interact(1, 90)
			d.tick(1.0 / 60.0)
		assert_ok(d.armed == 1 and d.phase == 2, "Activa B")
		other.body.position = Vector3(-2.0, 0.02, -20.0)
		for j in 15:
			d.interact(-11, 90)
			d.tick(1.0 / 60.0)
		assert_ok(d.action == 0 and d.runner < 0, "No se puede desactivar B desde A")
		g.timer = 0.01
		d.tick(0.03)
		assert_ok(g.points[0] == 1, "Sobrecarga de B")
		d.reset()
		assert_ok(d.smoke.size() == 0 and not d.used[0] and d.armed < 0 and d.orders == [-1, -1], "Reinicio de equipo, órdenes y cargas")
		await finish20()
		return
	if arg == "qa20-accion":
		g.quality.active = 2
		g.quality.adaptive = false
		d.launch(false)
		await wait_phase(5)
		g.set_physics_process(false)
		await snap("Porton")
		d.phase = 1
		g.timer = 65.0
		g.stage_time = 33.0
		var p = g.peers[1]
		p.body.position = Vector3(-9.6, 0.025, -20.0)
		g.yaw = -1.79
		g.pitch = -.03
		for id in [-11, -13]:
			var q = g.peers[id]
			q.body.position = Vector3(4.0, 0.04, -21.0) if id == -11 else Vector3(6.0, 0.04, -18.0)
			q.yaw = PI / 2
		var v = g.peers[-12]
		v.body.position = Vector3(-4.0, 0.025, -17.0)
		v.yaw = -PI * 0.42
		d.orders = [0, 1]
		await snap("Pareja")
		d.phase = 2
		d.armed = 0
		g.timer = 13.3
		d.smoke = [[Vector3(5, 1.42, -22.0), 31.0, 2]]
		d.used[2] = true
		await snap("Humo")
		p.body.position = Vector3(-7.4, 0.02, 21.6)
		g.yaw = -1.42
		v.body.position = Vector3(-3.2, 0.025, 20.56)
		v.yaw = -1.72
		g.peers[-11].body.position = Vector3(3.6, 0.02, 22.7)
		d.armed = 1
		d.orders = [1, 1]
		d.smoke = []
		await snap("ParejaB")
		await finish20()
		return
	if arg in ["qa20-foto", "qa20-vista"]:
		g.quality.active = 2
		g.quality.adaptive = false
		if arg == "qa20-foto": await snap("Inicio21")
		d.launch(false)
		await wait_phase(5)
		g.set_physics_process(false)
		var p = g.peers[1]
		await snap("Porton")
		d.phase = 1
		g.timer = 76
		for x in [-11, -12, -13]:
			g.peers[x].body.position = Vector3(75 * x / -12.0, 0.0, 2.0)
		g.peers[-12].body.position = Vector3(-32.0, 0.04, -13.0)
		for row in [
			["Templo", Vector3(-9.35, 0.02, -22.3), -1.27, 0.06],
			["Central", Vector3(-7, 0.02, 10.5), -2.49, 0.08],
			["Bovedas", Vector3(-42, -3.58, 40.76), -1.41, 0.08],
			["Poniente", Vector3(24, 0.02, 7.56), 1.55, 0.04],
			["Galeria21", Vector3(-31, 4.52, -35.16), -2.04, -.16],
			["Azotea", Vector3(-33, 7.04, 14.0), -1.79, -.19],
			["Mirador", Vector3(-21, 4.22, -39.3), -1.46, 0.085],
			["NucleoB", Vector3(-8.5, 0.01, 18.2), -1.98, 0.19],
			["Palacio", Vector3(6, 0.01, -26.0), -1.34, 0.17],
			["Atardecer", Vector3(-8, 38, 162), -.044, -.108],
			["Panorama", Vector3(-6, 48, 166), -.036, -.201],
			["Vista", Vector3(-45, 24, 101), -.425, -.166],
			["Ocaso", Vector3(43, 23, 93), 0.427, -.14]]:
			if arg == "qa20-vista" and row[0] not in ["Atardecer", "Panorama", "Vista", "Ocaso", "Central", "NucleoB", "Templo"]: continue
			p.body.position = row[1]
			g.yaw = row[2]
			g.pitch = row[3]
			if row[0] in ["Atardecer", "Panorama", "Vista", "Ocaso"]:
				g.gun.hide()
				g.ui.hud.hide()
				g.set_process(false)
				g.cam.position = row[1]
				g.cam.fov = 58 if row[0] == "Atardecer" else 55
				g.cam.rotation = Vector3(g.pitch, g.yaw, 0.0)
			await snap(row[0])
			if row[0] == "Central":
				await plano("Plano21")
		await finish20()
		return
	if arg == "qa20-siege":
		g.start_solo()
		await wait_phase(1)
		g.set_physics_process(false)
		g.wave = 0
		var p = g.peers[1]
		p.body.position = g.LOC[0] + Vector3(0, 0.04, 1.25)
		p.anchor = p.body.position
		p.protect = 0.0
		p.still = 6.0
		g.tick = 1200
		g.mob(505, p.body.position + Vector3(0, 1, 9), 1, 2)
		g.guard_pack(505, 1)
		g.siege20(0.1)
		assert_ok(g.warning20.is_empty(), "Sin visión ni ruido se respeta el escondite")
		p.noise_tick = g.tick
		p.noise_point = p.body.position + Vector3.UP
		g.siege20(0.1)
		assert_ok(not g.warning20.is_empty(), "El ruido fijo provoca cerco")
		p.body.position += Vector3.FORWARD * 3.76
		g.stage_time += 2.21
		g.siege20(0.1)
		assert_ok(p.hp == 200 and g.warning20.is_empty(), "Escapar evita el impacto")
		p.body.position = p.anchor
		p.still = 7.0
		g.tempo20 = -1.0
		g.siege20(0.1)
		g.stage_time += 2.22
		g.siege20(0.1)
		assert_ok(p.hp == 159, "Quedarse en la zona marcada tiene coste")
		p.still = 7.0
		g.tempo20 = -1.0
		g.siege20(0.1)
		g.hurt_mob(505, 999)
		g.stage_time += 2.22
		g.siege20(0.1)
		assert_ok(p.hp == 159 and g.warning20.is_empty(), "Cae el lanzador y se cancela el ataque")
		await finish20()
		return
	if arg in ["qa20-carga", "qa20-bandera"]:
		g.quality.active = 0
		g.quality.limit = 0
		g.quality.adaptive = false
		d.launch(false, 1 if arg == "qa20-bandera" else 0)
		await wait_phase(5)
		g.timer = 0.01
		g.peers[1].body.position = Vector3(18.5, 0.1, -19.0)
		g.peers[1].protect = 100.0
		var ms = []
		var draws = []
		var geom = []
		for i in 88:
			g.yaw = PI / 2.0 + sin(i * 0.108) * 0.53
			g.pitch = -.065
			if i % 8 == 0: g.fire = true
			var begin = Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			if i >= 8:
				ms.append((Time.get_ticks_usec() - begin) / 1000.0)
				draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				geom.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		ms.sort()
		draws.sort()
		geom.sort()
		print("CARGA Ocaso perfil 0 p50 ", ms[39], " p95 ", ms[75], " draw ", draws[39], " prim ", geom[39])
		await finish20()
		return
	if arg == "qa20-dos":
		g.quality.active = 2
		g.quality.adaptive = false
		g.start_solo()
		await wait_phase(1)
		var p = g.peers[1]
		p.protect = 777.0
		g.give(p, 1)
		p.weapon = 1
		p.body.position = g.arena.tierra(Vector3(-12, 0, 51.3)) + Vector3.UP * 0.14
		g.yaw = 0.235
		g.pitch = 0.046
		await snap("Aserradero")
		p.body.position = Vector3(-14, 0.04, 41.4)
		g.yaw = PI
		await snap("Interior")
		g.advance(2)
		await wait_phase(2)
		p = g.peers[1]
		p.protect = 777.0
		p.body.position = Vector3(-.63, 0.02, 104)
		g.yaw = -.12
		g.pitch = 0.018
		await snap("Estacion")
		p.body.position = Vector3(-1.5, 0.02, 98.6)
		g.yaw = -.55
		g.pitch = 0.042
		await snap("Vagon")
		p.body.position = Vector3(-6.9, 0.02, 90)
		g.yaw = 0.18
		await snap("Salida")
		for k in g.mobs.keys(): g.remove_mob(k)
		g.flags = 3
		p.body.position = Vector3(0.1, 0.03, 8.57)
		g.yaw = 0.0
		g.pitch = 0.08
		await snap("Anden")
		p.body.position = Vector3(-.32, 0.05, 0.11)
		g.pitch = 0.042
		g.yaw = -.17
		await snap("Cabina")
		g.flags = 11
		await delay(1.67)
		g.yaw = 0.0
		await snap("Camara")
		await finish20()
		return
	if arg.begins_with("qa20-art"):
		g.quality.active = 2
		g.quality.adaptive = false
		await snap("Portada")
		d.launch(false)
		await wait_phase(5)
		await snap("Seleccion")
		g.timer = 0.05
		await delay(0.3)
		var p = g.peers[1]
		p.protect = 99
		g.pitch = -.06
		p.body.position = Vector3(14, 0.08, -1.8)
		await snap("Bastion")
		await delay(2.6)
		await snap("Asedio")
		p.body.position = Vector3(4, 3.21, 14)
		g.pitch = -.235
		g.yaw = 0.36
		await snap("Galeria")
		p.body.position = Vector3(4, 0.05, 1.0)
		g.pitch = 0.05
		g.yaw = 1.34
		await snap("Pulso")
		await finish20()
		return
	if arg == "qa20-bots":
		d.launch(false)
		await wait_phase(5)
		g.timer = 0.01
		var p = g.peers[1]
		await delay(0.12)
		g.hurt(p, g.war.health)
		for i in 60:
			await delay(1.0)
			if i % 4 == 0:
				for id in g.peers:
					var v = g.peers[id]
					print(i, " ", id, " ", v.body.position, " hp ", v.hp, " balas ", v.mags[v.weapon])
			if d.phase >= 3 or d.round_id > 1: break
		assert_ok(d.phase >= 3 or d.round_id > 1, "Los bots resuelven el objetivo o eliminan al rival sin guion")
		await finish20()
		return
	if arg.begins_with("qa20-red"):
		var host = arg.contains("host")
		if host:
			d.launch(true)
			await wait_phase(0)
			for i in 160:
				if g.roster.size() == int(arg.right(1)) and not g.pending: break
				await delay(0.1)
			assert_ok(g.roster.size() == int(arg.right(1)), "Sala " + arg)
			g.order(25)
		else:
			g.ui.address.text = "127.0.0.1"
			g.join()
		await wait_phase(5)
		await delay(0.43)
		assert_ok(d.enabled and g.roster.size() == 4 and g.peers.size() == 4 and d.round_id == 1, "Cuatro combatientes")
		g.order(70)
		await delay(0.7)
		assert_ok(g.peers[g.local_id].weapon == 3, "Arma replicada")
		if host:
			g.timer = 0.03
			await delay(0.21)
			g.peers[1].body.position = Vector3(2.0, 0.03, 20.0)
			g.order(10)
			g.order(44)
			for i in 31:
				g.order(90)
				await delay(0.09)
				if d.armed == 1: break
		for j in 63:
			if d.phase == 2: break
			await delay(0.09)
		assert_ok(d.armed == 1 and d.phase == 2 and d.used[0] and d.orders[0] == 1, "Alarma de B y humo replicados")
		if host:
			await delay(0.6)
			for id in g.peers:
				if g.team[g.peers[id].slot] == 1: g.hurt(g.peers[id], g.war.health)
		for j in 60:
			if d.phase == 3: break
			await delay(0.1)
		assert_ok(g.points[0] == 1.0 and d.phase == 3, "Punto replicado")
		for j in 80:
			if d.round_id >= 2: break
			await delay(0.1)
		assert_ok(d.attack == 1 and d.round_id == 2 and g.peers[g.local_id].hp == g.war.health, "Cambio de lados y reaparición")
		await delay(0.45 if host else 0.15)
		await finish20()
		return
	d.launch(false)
	await wait_phase(5)
	var p = g.peers[1]
	var rival = g.peers[-11]
	assert_ok(d.phase == 0 and g.peers.size() == 4, "Duelo sin campaña")
	g.order(5)
	await delay(0.13)
	g.timer = 0.02
	await delay(0.08)
	for id in [-11, -12, -13]:
		g.peers[id].dead = 999.0
	g.set_physics_process(false)
	rival.dead = 0.0
	p.body.position = Vector3(-3, 0, 4.5)
	rival.body.position = Vector3(3, 0, 4.5)
	p.yaw = -PI / 2
	p.pitch = 0.0
	await delay(0.12)
	g.fire_weapon(1, p, false)
	assert_ok(rival.hp == g.war.health - roundi(108 * g.war.power), "Daño configurado en el primer disparo a la cabeza")
	for j in 2: g.fire_weapon(1, p, false)
	assert_ok(rival.hp == 0 and p.kills == 1 and d.kills.size() == 1, "Tres disparos precisos a la cabeza")
	d.tick(0.02)
	assert_ok(g.points[0] == 1 and d.phase == 3, "Eliminación cierra la ronda")
	d.reset()
	g.timer = 0.01
	d.tick(0.02)
	for id in [-11, -12, -13]: g.peers[id].dead = 999.0
	rival.dead = 0.0
	rival.body.position = Vector3(-1.85, 0.01, -20.0)
	d.plan = 0
	p.body.position = Vector3(24, 0.01, 2.0)
	d.roles[-11].elapsed = 7.0
	for j in 175: d.tick(0.0167)
	assert_ok(d.phase == 2, "El bot activa el núcleo")
	rival.dead = 999.0
	d.tick(0.01)
	assert_ok(d.phase == 2, "Objetivo armado sigue activo sin atacantes")
	p.body.position = Vector3(1.85, 0.01, -20.0)
	for j in 60:
		d.interact(1, 90)
		d.tick(0.0167)
	assert_ok(d.action > 0 and d.phase == 2, "Mantener E")
	d.interact(1, 91)
	d.tick(0.03)
	assert_ok(d.action == 0.0, "Soltar cancela la operación")
	for j in 212:
		d.interact(1, 90)
		d.tick(0.0167)
	assert_ok(d.phase == 3 and g.points[0] == 2, "Estabilización")
	g.points = [4.0, 0.0]
	d.reset()
	d.phase = 2
	g.timer = 0.01
	d.tick(0.02)
	assert_ok(d.phase == 4 and g.points[0] == 5, "Victoria en cinco puntos")
	d.interact(1, 11)
	assert_ok(d.phase == 0 and g.points == [0.0, 0.0] and p.kills == 0, "Revancha")
	await finish20()
