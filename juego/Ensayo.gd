extends Node
var g
var failures = 0
func assert_ok(ok, what):
	if not ok:
		printerr("FALLO ", what)
		failures += 1
	else: print("OK ", what)
func wait_phase(n):
	for i in 1100:
		if g.phase == n and not g.busy and not g.pending and not g.ui.loadbox.visible: return true
		await get_tree().create_timer(0.05).timeout
	printerr("TIMEOUT en ", g.phase, " esperando ", n, " roster ", g.roster, " ack ", g.ack)
	get_tree().quit(1)
	return false
func delay(sec = 0.2):
	await get_tree().create_timer(sec).timeout
func snap(file):
	await delay(0.34)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../" + file + ".png"))
func plano(file):
	var ev = InputEventKey.new()
	ev.keycode = KEY_M
	ev.physical_keycode = KEY_M
	ev.pressed = true
	Input.parse_input_event(ev)
	await snap(file)
	ev.pressed = false
	Input.parse_input_event(ev)
	await delay(0.1)
func go(pos):
	for o in g.peers.values():
		o.body.position = pos + Vector3((o.slot - 1) * 0.94, 0.04, 1.46)
		o.body.velocity = Vector3.ZERO
		o.protect = 100
func push_key(code, on):
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = on
	Input.parse_input_event(event)
func start(game, arg):
	g = game
	g.classic = true
	if arg.begins_with("check-carga"):
		g.quality.active = int(arg.right(1))
		g.quality.adaptive = false
		g.quality.limit = 0
		g.quality.resolution = 4
		seed(94001)
		g.start_solo()
		await wait_phase(1)
		for n in [1, 2, 5]:
			if n != 1:
				if n == 5: g.team[0] = 0
				g.advance(n)
				await wait_phase(n)
			var p = g.peers[1]
			p.protect = 600
			if n == 1:
				p.body.position = Vector3(-14, 0.04, 53)
				g.give(p, 1)
				for j in 13:
					g.mob(70 + j, Vector3(-23 + j * 1.5, 1.06, 45.4 + j % 2), [0, 1, 0][j % 3], 2)
					g.guard_pack(70 + j, [2, 1, 3][j % 3])
			if n == 2:
				p.body.position = Vector3(0, 0.04, 94)
				g.outbreak(0)
			var costs = []
			var draws = []
			var primitives = []
			for i in 68:
				g.yaw = (PI / 2.0 if n == 5 else 0.0) + 0.36 * sin(i * 0.106)
				g.pitch = -.081
				if i % 15 == 0: g.fire = true
				var start = Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				if i >= 8:
					costs.append((Time.get_ticks_usec() - start) / 1000.0)
					draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
					primitives.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			costs.sort()
			draws.sort()
			primitives.sort()
			print("CARGA zona ", n, " perfil ", g.quality.active, " p50 ", costs[29], " p95 ", costs[56], " draw ", draws[29], " prim ", primitives[29])
		g.mode = "menu"
		g.reset_world()
		await delay(0.55)
		get_tree().quit()
		return
	if arg.begins_with("check-bench"):
		g.quality.active = int(arg.right(1))
		g.quality.limit = 0
		g.quality.resolution = 4
		g.start_solo()
		await wait_phase(1)
		for n in [1, 5]:
			if n == 5:
				g.team[0] = 0
				g.advance(5)
				await wait_phase(5)
			g.ui.pause.show()
			for i in 6: await RenderingServer.frame_post_draw
			var start_us = Time.get_ticks_usec()
			for i in 12: await RenderingServer.frame_post_draw
			var us = Time.get_ticks_usec() - start_us
			print("BENCH ", n, " ", get_viewport().size, " draw=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " primitives=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " ms=", snappedf(us / 12000.0, 0.01))
		g.mode = "menu"
		g.reset_world()
		await delay(0.5)
		get_tree().quit()
		return
	if arg == "check-viaje":
		g.diary.sandbox = true
		g.start_solo()
		await wait_phase(1)
		var p = g.peers[1]
		go(g.site10())
		g.interact(1, 1)
		assert_ok(p.kit == 2 and p.stock[1] == 48 and p.loot & (1 << 15), "Recogida de radio")
		g.interact(1, 1)
		assert_ok(p.kit == 2, "Radio de uso único")
		g.roles[0] = 3
		p.kills = 8
		g.take_shard(1)
		var save = g.diary.read_slot(false)
		assert_ok(not save.is_empty() and save.flags == 1 and save.items[0][5] == 8, "Escritura del primer fragmento")
		g.reset_world()
		g.mode = "menu"
		g.roles[0] = 0
		g.continue10(false)
		await wait_phase(1)
		p = g.peers[1]
		assert_ok(g.number() == 1 and g.roles[0] == 3 and p.kills == 8 and p.kit == 3 and p.stock[1] == 84 and p.loot & (1 << 15), "Restauración de rol, inventario, botín y progreso")
		g.advance(2)
		await wait_phase(2)
		var rounds = g.peers[1].stock[1]
		g.reset_world()
		g.mode = "menu"
		g.continue10(false)
		await wait_phase(2)
		p = g.peers[1]
		assert_ok(p.stock[1] == rounds, "Reanudar no multiplica munición")
		go(Vector3(0, 0.05, 104))
		p.yaw = 0.0
		g.interact(1, 78)
		assert_ok(g.contract10[0] == 1 and g.ringing10 > 4.0 and g.mobs[500].remember > 4.0, "Distracción en el andén")
		g.interact(1, 78)
		assert_ok(g.contract10[0] == 1, "No consume dos veces el señuelo")
		g.circuit = 0
		g.seal = 0.02
		go(g.MET[0])
		g.metro_state(0.056)
		assert_ok(g.mobs.has(613), "Rastreador al cruzar la primera compuerta")
		g.team[0] = 1
		g.keepsake = true
		g.advance(4)
		await wait_phase(4)
		go(g.DELIVERY + Vector3.RIGHT * 180)
		g.interact(1, 1)
		assert_ok(g.contract10[0] == 1, "Recibe la misión en la base")
		go(g.DEPOT + Vector3.RIGHT * 180)
		g.interact(1, 1)
		g.interact(1, 1)
		assert_ok(g.wallets[1] == 8 and g.contract10[0] == 2, "Entrega y créditos sin duplicación")
		g.troops[1] = [1, 2, 2]
		g.advance(5)
		await wait_phase(5)
		g.reset_world()
		g.mode = "menu"
		g.continue10(false)
		await wait_phase(5)
		assert_ok(g.team[0] == 1 and g.troops[1] == [1, 2, 2] and g.keepsake and g.lives[0] == 5, "Conserva facción, tropas y recuerdo")
		g.victor = 1
		g.advance(6)
		await wait_phase(6)
		await delay(0.15)
		assert_ok(g.summary10.size() == 1 and g.summary10[0][1] == 8 and g.ui.roster.text.contains("8 bajas"), "Epílogo y balance")
		g.mode = "menu"
		g.reset_world()
		await delay(0.72)
		get_tree().quit(failures)
		return
	if arg == "check-retomar":
		g.diary.sandbox = true
		g.continue10(true)
		while g.roster.size() < 4 or g.pending: await delay(0.075)
		g.order(25)
		await wait_phase(5)
		await delay(1.0)
		assert_ok(g.peers.size() == 4 and g.team.count(0) == 2 and g.team.count(1) == 2, "Reanudar LAN en ciudadela con cuatro plazas")
		for actor in g.peers.values():
			assert_ok(actor.kills == g.settings[actor.slot][5] and g.roles[actor.slot] == actor.slot + 1, "Equipo y rol por plaza " + str(actor.slot))
		g.mode = "menu"
		g.reset_world()
		await delay(0.65)
		get_tree().quit(failures)
		return
	if arg == "check-volver":
		g.ui.address.text = "127.0.0.1"
		g.join()
		await wait_phase(5)
		await delay(0.44)
		assert_ok(g.team[g.slot] >= 0 and g.roles[g.slot] == g.slot + 1 and g.lives[g.slot] == 5, "Cliente recupera rol y facción")
		g.mode = "menu"
		g.reset_world()
		await delay(0.8)
		get_tree().quit(failures)
		return
	if arg == "check-agility":
		g.start_solo()
		await wait_phase(1)
		var p = g.peers[1]
		await delay(0.25)
		assert_ok(p.model.bones.get_bone_count() >= 60 and p.model.anim.has_animation("Slide") and p.model.anim.has_animation("Sword_Attack"), "Esqueleto compartido y las dos bibliotecas")
		for i in 5:
			g.quality.active = i
			g.quality.apply()
			await delay(0.07)
			assert_ok(g.arena.active_detail == i, "Perfil " + str(i))
		g.quality.active = 2
		g.quality.apply()
		p.body.position = Vector3(0, 0.02, 77)
		await delay(0.2)
		push_key(KEY_W, true)
		push_key(KEY_SHIFT, true)
		await delay(0.25)
		push_key(KEY_CTRL, true)
		await delay(0.14)
		assert_ok(p.low and p.act == 1 and p.vigor < 100, "Deslizamiento en carrera")
		for keycode in [KEY_W, KEY_SHIFT, KEY_CTRL]: push_key(keycode, false)
		await delay(0.84)
		p.body.position = Vector3(0, 0.02, 77)
		await delay(0.2)
		push_key(KEY_D, true)
		push_key(KEY_ALT, true)
		await delay(0.17)
		assert_ok(p.act == 2 and p.body.position.x > 1.0, "Esquiva con dirección")
		push_key(KEY_ALT, false)
		push_key(KEY_D, false)
		await delay(0.72)
		p.body.position = Vector3(0, 0.02, 77)
		push_key(KEY_W, true)
		push_key(KEY_SHIFT, true)
		await delay(0.08)
		push_key(KEY_SHIFT, false)
		await delay(0.06)
		push_key(KEY_SHIFT, true)
		await delay(0.14)
		assert_ok(p.act == 4 and absf(p.body.velocity.z) > 13.0, "Impulso de carrera")
		push_key(KEY_SHIFT, false)
		push_key(KEY_W, false)
		await delay(1.0)
		push_key(KEY_X, true)
		await delay(0.23)
		assert_ok(p.lean > 0.9 and g.cam.position.x > p.body.position.x + 0.28, "Asomarse a la derecha")
		push_key(KEY_X, false)
		await delay(0.2)
		p.body.position = Vector3(-4, 0.05, 70.88)
		p.vigor = 100
		p.body.velocity = Vector3.ZERO
		await delay(0.2)
		push_key(KEY_W, true)
		push_key(KEY_SPACE, true)
		await delay(0.13)
		assert_ok(p.act == 3, "Trepa sobre caja con espacio")
		push_key(KEY_SPACE, false)
		push_key(KEY_W, false)
		await delay(0.5)
		assert_ok(p.body.position.y > 1.1 and p.body.position.z < 70.0, "Apoyo sobre la superficie")
		p.body.position = Vector3(0, 0.04, 77)
		p.body.velocity = Vector3.ZERO
		g.mob(70, Vector3(0, 1.06, 74.8), 0, 2)
		g.guard_pack(70, 6)
		g.mobs[70].stun = 4.0
		await delay(0.2)
		push_key(KEY_F, true)
		await delay(0.51)
		push_key(KEY_F, false)
		assert_ok(not g.mobs.has(70), "Golpe cargado contra enemigo pesado")
		await delay(0.24)
		p.vigor = 1.0
		p.recover = 1.0
		g.order(62)
		await delay(0.11)
		assert_ok(p.act == 0, "La resistencia limita la esquiva")
		p.vigor = 100.0
		p.protect = 0.0
		g.fire_arrow(Vector3(0, 1.1, 73), Vector3(0, 1.1, 77), 18)
		await delay(0.33)
		assert_ok(p.hp == 182, "Colisión física de flecha")
		g.fire_arrow(Vector3(0, 1.1, 65), Vector3(0, 1.1, 77), 25)
		p.protect = 0
		push_key(KEY_D, true)
		g.order(62)
		await delay(0.5)
		push_key(KEY_D, false)
		assert_ok(p.hp == 182, "Esquiva de flecha en vuelo")
		p.body.position = Vector3(-14, 0.06, 39.6)
		p.body.velocity = Vector3.ZERO
		p.vigor = 100.0
		await delay(0.22)
		push_key(KEY_W, true)
		push_key(KEY_SPACE, true)
		await delay(0.13)
		assert_ok(p.act == 3, "Trepa por la ventana trasera")
		await delay(0.31)
		push_key(KEY_W, false)
		push_key(KEY_SPACE, false)
		await delay(0.16)
		assert_ok(p.body.position.z < 38.26, "Paso al exterior de la cabaña")
		push_key(KEY_W, true)
		await delay(0.05)
		push_key(KEY_W, false)
		await delay(0.052)
		push_key(KEY_W, true)
		await delay(0.17)
		assert_ok(p.sprint and p.body.velocity.length() > 9.0, "Doble W inicia carrera sin Shift")
		push_key(KEY_W, false)
		await delay(0.12)
		assert_ok(not p.sprint, "Soltar W termina carrera")
		for h in g.arena.REFUGIOS:
			p.body.position = h + Vector3(5.3, 0.06, 1.35)
			p.body.velocity = Vector3.ZERO
			p.vigor = 100.0
			await delay(0.12)
			g.order(1)
			await delay(1.63)
			assert_ok(p.body.is_on_floor() and p.body.position.y > 3.5 and p.body.position.y < 4.1, "Subida y apoyo en tejado " + str(h))
		var rooftop = g.arena.REFUGIOS[-1]
		g.mob(81, rooftop + Vector3(9, 1.06, 1.35), 0, 2)
		g.guard_pack(81, 0)
		g.mobs[81].cool = 0.0
		await delay(0.17)
		assert_ok(g.mobs[81].wind > 0 and g.mobs[81].get("throwing", false), "Aviso de proyectil contra el tirador en el tejado")
		g.remove_mob(81)
		push_key(KEY_A, true)
		await delay(0.49)
		push_key(KEY_A, false)
		await delay(0.2)
		assert_ok(p.body.position.y > 4.65, "Caminar hasta la cumbrera")
		for j in range(8, 14):
			p.body.position = g.arena.tierra(g.LOC[j]) + Vector3.UP * 0.06
			g.order(1)
			await delay(0.11)
			assert_ok(p.weapon == g.ARMORY[j - 8] and p.loot & (1 << j), "Arma exterior " + str(j))
		g.order(73)
		g.order(60)
		await delay(0.19)
		assert_ok(g.pack_blade[0] == 1 and g.melee_models[1].visible, "Hacha equipada y visible")
		g.order(61)
		await delay(0.51)
		assert_ok(g.extra.visible, "Regreso al arma de fuego")
		g.order(74)
		await delay(0.21)
		assert_ok(g.grenades[0] == 7, "Una granada consumida después de seis hallazgos")
		await delay(2.2)
		for house in g.arena.REFUGIOS:
			for side in [-1, 1]:
				var pos = house + Vector3(side * 4.5, 1.06, -1.56)
				var cell = g.arena.cell(pos)
				assert_ok(side * (cell.x - house.x) > 4 and g.clear(pos, Vector3(cell.x, pos.y, cell.y)), "Ruta por el exterior de la pared " + str(cell))
		var nav = g.arena.route_for(g.DOMAINS[0], g.LOC[0])
		assert_ok(nav.size() > 1 and g.arena.nav_count > 0, "Ruta con NavigationServer3D")
		g.mode = "menu"
		g.reset_world()
		await delay(0.3)
		get_tree().quit(failures)
		return
	if arg == "check-tactics":
		g.veteran = true
		g.start_solo()
		await wait_phase(1)
		var p = g.peers[1]
		var site = g.LOC[4 + g.field_seed % 3]
		p.body.position = site + Vector3(0, 0.04, 1.2)
		g.order(1)
		await delay(0.18)
		var inv = p.kit
		assert_ok(g.convoy and p.stock[1] >= 24 and inv >= 3, "Convoy localizado")
		g.order(1)
		await delay(0.18)
		assert_ok(p.kit == inv, "Recompensa sin duplicar")
		g.flags = 1
		p.body.position = g.LOC[1] + Vector3(0, 0.04, 1.2)
		g.order(1)
		await delay(0.25)
		p.protect = 0
		g.hurt(p, 500)
		await delay(0.16)
		assert_ok(g.wipe > 0, "Reinicio de la brigada")
		g.wipe = 0.04
		await delay(0.28)
		assert_ok(g.wave == -1 and g.mobs.is_empty() and p.hp == 200 and p.kit == inv and g.flags == 1 and g.convoy, "Ronda recuperada, sin perder recursos ni el fragmento anterior")
		g.team[0] = 0
		g.advance(5)
		await wait_phase(5)
		p = g.peers[1]
		for i in [1, 2, 3, 4, 5, 0]:
			g.order(50 + i)
			await delay(0.44)
			assert_ok(g.commands[0] == i, "Orden " + str(i))
		assert_ok(not g.open_center and g.enemies_at(0) == 3, "Fase exterior con centinelas")
		p.body.position = Vector3(-40, 0.04, 0)
		await delay(0.13)
		assert_ok(p.body.position.x >= 8.0, "Separación antes de encender los núcleos")
		for k in g.mobs.keys():
			if g.mobs[k].team == 2: g.hurt_mob(k, 999)
		p.body.position = g.ZONES[2] + Vector3.UP * 0.04
		g.mobs[10].body.position = g.ZONES[1] + Vector3.UP * 1.06
		g.occupation = [4.92, 4.92]
		await delay(0.25)
		assert_ok(g.open_center and g.ownership == [1, 0], "Ambos núcleos desbloquean el centro")
		for i in 5:
			p.protect = 0.0
			g.hurt(p, 999)
			assert_ok(g.lives[0] == 4 - i, "Quedan " + str(4 - i) + " vidas")
			if i < 4:
				p.dead = 0.03
				await delay(0.14)
		await wait_phase(6)
		assert_ok(g.elimination and g.victor == 1, "Victoria rival por eliminación")
		g.mode = "menu"
		g.reset_world()
		await delay(0.45)
		get_tree().quit(failures)
		return
	if arg == "check-station":
		g.station()
		await wait_phase(2)
		assert_ok(g.mobs.size() == 3 and g.flags == 0 and g.arena.cells.size() == 8, "Acceso directo al metro con Vacíos")
		var p = g.peers[1]
		assert_ok(g.lamp.visible and g.mobs[500].body.get_meta("rig").gait != null, "Linterna y AnimationTree")
		push_key(KEY_U, true)
		await delay(0.2)
		push_key(KEY_U, false)
		assert_ok(not g.lamp.visible, "Apagado de linterna")
		g.mobs[500].body.position = p.body.position + Vector3(0, 1.06, -1.54)
		g.mobs[500].cool = 0.0
		p.protect = 0.0
		await delay(1.1)
		assert_ok(p.hp < 200, "El infectado detecta y hiere al jugador")
		for q in g.MET: assert_ok(g.arena.path(g.spawnpoint(0), q).size() > 1, "Ruta por el metro " + str(q))
		for i in [0, 1]:
			go(g.MET[i])
			g.order(1)
			await delay(0.26)
			assert_ok(g.seal > 10.0 and g.mobs.size() > 3, "Defensa activa " + str(i))
			go(Vector3(0, 0, 100))
			var t = g.seal
			await delay(0.12)
			assert_ok(absf(g.seal - t) < 0.03, "El relé se pausa al abandonar el área")
			go(g.MET[i])
			g.seal = 0.03
			await delay(0.38)
		assert_ok(g.flags == 3 and g.arena.relay_mask == 3, "Ambos sectores alimentados")
		assert_ok(g.mobs.has(562), "Aparece el Primer Despierto")
		for k in g.mobs.keys(): g.hurt_mob(k, 9000)
		assert_ok(g.arena.open20 == 0.0, "Puerta cerrada en cabina")
		go(g.arena.CABINA)
		g.order(1)
		await delay(1.84)
		assert_ok(g.flags & 8 and g.arena.open20 > 0.99, "Panel abre la puerta de la cámara")
		go(g.MET[2])
		g.order(1)
		await delay(0.2)
		assert_ok(g.wave == 0, "Revelación tras eliminar la horda")
		await delay(2.0)
		g.mode = "menu"
		g.reset_world()
		await delay(0.34)
		get_tree().quit(failures)
		return
	if arg == "check-training":
		g.train()
		await wait_phase(3)
		g.order(22)
		await delay()
		g.order(23)
		await wait_phase(4)
		var p = g.peers[1]
		assert_ok(g.team[0] == 1 and g.mobs.size() == 4, "Acceso directo al patio Ruptura")
		var base = g.BASE[1] + Vector3.RIGHT * 180
		p.body.position = base + Vector3(-1.5, 0.01, 5.0)
		await delay(0.3)
		for w in g.CAP.size():
			g.order(4 + w if w < 3 else (67 + w if w < 6 else 100 + w))
			await delay()
			var ammo = p.mags[w]
			g.fire = true
			await delay(0.28)
			assert_ok(p.weapon == w and p.mags[w] < ammo and g.mobs[4].dead > 0, "Tiro real contra blanco con " + g.TYPE[w])
			await delay(2.6)
			assert_ok(g.mobs[4].dead <= 0 and g.mobs[4].trial == 0, "Reaparición del blanco")
		assert_ok(p.hp == g.VIDA and p.kills == 0, "Sin daño ni bajas falsas tras practicar")
		var ctrl = InputEventKey.new()
		ctrl.keycode = KEY_CTRL
		ctrl.physical_keycode = KEY_CTRL
		ctrl.pressed = true
		Input.parse_input_event(ctrl)
		await delay(0.35)
		assert_ok(p.low and g.eye < 1.06, "Ctrl baja la cámara")
		ctrl.pressed = false
		Input.parse_input_event(ctrl)
		await delay(0.3)
		assert_ok(not p.low and g.eye > 1.48, "Soltar Ctrl restaura la altura")
		for code in [KEY_W, KEY_SHIFT]:
			var ev = InputEventKey.new()
			ev.keycode = code
			ev.physical_keycode = code
			ev.pressed = true
			Input.parse_input_event(ev)
		var initial = p.body.position
		await delay(0.42)
		assert_ok(p.body.position.distance_to(initial) > 3.7, "Carrera con Mayús")
		var aim = InputEventMouseButton.new()
		aim.button_index = MOUSE_BUTTON_RIGHT
		aim.pressed = true
		Input.parse_input_event(aim)
		await delay(0.32)
		assert_ok(g.ads > 0.96 and g.cam.fov < 61, "Apuntado con botón derecho")
		aim.pressed = false
		Input.parse_input_event(aim)
		for code in [KEY_W, KEY_SHIFT]:
			var release = InputEventKey.new()
			release.keycode = code
			release.physical_keycode = code
			release.pressed = false
			Input.parse_input_event(release)
		g.mode = "menu"
		g.reset_world()
		await delay(0.4)
		get_tree().quit(failures)
		return
	if arg == "check-wings":
		g.mode = "solo"
		g.roster = { 1: 0 }
		g.team[0] = 0
		g.advance(5)
		await wait_phase(5)
		var p = g.peers[1]
		p.protect = 200
		p.body.position = g.ZONES[2] + Vector3.UP * 0.04
		for k in g.mobs.keys():
			if g.mobs[k].team == 2 and g.mobs[k].trial == 0: g.hurt_mob(k, 999)
		while g.stage_time < 110.0 and not g.open_center: await delay(0.25)
		assert_ok(g.open_center, "La IA libera su distrito y habilita el centro")
		if g.open_center:
			var t = g.stage_time
			while g.stage_time - t < 78.0 and g.points[1] == 0.0: await delay(0.25)
			assert_ok(g.points[1] > 0, "El rival puede tomar el centro sin intervención")
		print("Tiempo ", g.stage_time, " puntos ", g.points)
		for k in g.mobs: print(k, " / ", g.mobs[k].body.position, " hp ", g.mobs[k].hp)
		g.mode = "menu"
		g.reset_world()
		await delay(0.6)
		get_tree().quit(failures)
		return
	if arg == "check-firefight":
		g.start_solo()
		await wait_phase(1)
		var actor = g.peers[1]
		for i in 3:
			actor.body.position = g.LOC[i] + Vector3(0, 0.04, 1.2)
			g.order(1)
			await delay(0.23)
			g.order(5)
			actor.body.position = g.LOC[i] + Vector3(0, 0.04, 4.6)
			var seconds = g.stage_time
			var previous = actor.dead
			while g.wave != 3 and g.stage_time - seconds < 82.0:
				if previous > 0 and actor.dead <= 0: actor.body.position = g.LOC[i] + Vector3(0, 0.04, 4.6)
				previous = actor.dead
				if actor.hp < 100 and actor.hp > 0 and actor.kit > 0: g.order(2)
				var best = null
				var near = 1000.0
				var a = actor.body.position + Vector3.UP * 1.55
				for m in g.mobs.values():
					var b = m.body.position + Vector3.UP * 0.28
					var cost = a.distance_to(b) + (70.0 if g.cubierta() and m.body.get_meta("bot") == g.BOSS else 0.0)
					if cost < near and g.clear(a, b):
						near = cost
						best = b
				if best != null:
					var dir = (best - a).normalized()
					g.yaw = atan2(-dir.x, -dir.z)
					g.pitch = asin(dir.y)
					g.fire = true
				elif actor.mags[1] < 20: g.reload_now = true
				await delay(0.052)
			print("Ronda ", i + 1, " bajas ", actor.kills, " salud ", actor.hp, " tiempo de simulación ", g.stage_time - seconds)
			assert_ok(g.wave == 3, "Guardias y jefe derrotados con fusil en ronda " + str(i + 1))
			if g.wave != 3:
				for key in g.mobs:
					var m = g.mobs[key]
					print("Enemigo restante ", key, " ", m.body.position, " hp ", m.hp, " ruta ", m.route.slice(0, 3), " meta ", m.search, " municion ", actor.mags, actor.stock)
				break
			actor.body.position = g.shard + Vector3.UP * 0.08
			g.order(1)
			await delay(0.15)
			assert_ok(g.number() == i + 1, "Fragmento recuperado")
		g.mode = "menu"
		g.reset_world()
		await delay(0.6)
		get_tree().quit(failures)
		return
	if arg == "check-pressure":
		g.start_solo()
		await wait_phase(1)
		var actor = g.peers[1]
		for i in 3:
			g.flags = (1 << i) - 1
			actor.hp = 200
			actor.protect = 0.0
			actor.body.position = g.LOC[i] + Vector3(0, 0.04, 1.2)
			g.order(1)
			await delay(4.76)
			assert_ok(g.preparing and g.mobs.is_empty() and actor.hp == 200 and g.timer > 0, "Sin enemigos durante la cuenta atrás")
			await delay(0.47)
			assert_ok(not g.preparing and not g.mobs.is_empty(), "Aparecen tras los cinco segundos")
			await delay(5.77)
			print("Ronda ", i + 1, " salud tras 6 segundos de ataque ", actor.hp)
			assert_ok(actor.hp < 200, "Hostiles encuentran al jugador dentro de la cabaña")
			assert_ok(actor.hp > 0, "Jugador sobrevive los primeros seis segundos")
			g.wave = -1
			for key in g.mobs.keys(): g.remove_mob(key)
		g.mode = "menu"
		g.reset_world()
		await delay(0.5)
		get_tree().quit(failures)
		return
	if arg in ["check-burst-host", "check-burst-client", "check-audio"]:
		var net = arg != "check-audio"
		var master = arg != "check-burst-client"
		if not net: g.start_solo()
		elif master:
			g.start_host()
			while g.roster.size() < 4 or g.pending: await delay(0.08)
			g.order(25)
		else:
			g.ui.address.text = "127.0.0.1"
			g.join()
		await wait_phase(1)
		if master:
			for p in g.peers.values():
				g.give(p, 1)
				p.stock[1] = 96
				p.mags[1] = 24
		await delay(0.72)
		var p = g.peers[g.local_id]
		assert_ok(p.mags[1] == 24 and p.weapon == 1, "Fusil sincronizado")
		g.yaw = 0.0
		g.pitch = 0.25
		g.trigger = true
		var end = g.stage_time + 6.0
		while g.stage_time < end and g.confirmed < 24: await delay(0.018)
		g.trigger = false
		await delay(0.15)
		print("Confirmaciones ", g.confirmed, " cargador ", p.mags[1], " reserva ", p.stock[1], " pendientes ", g.pending_shots.size())
		assert_ok(g.confirmed == 24 and p.mags[1] == 0, "24 disparos consumen exactamente el cargador")
		assert_ok(g.pending_shots.is_empty(), "Confirmación sin eco local")
		g.shot_fx(g.serial, g.local_id, 24, 0, Vector3.ZERO, Vector3.UP, 0, false, 1, "", Vector3.ZERO)
		g.shot_fx(g.serial - 1, g.local_id, 29, 0, Vector3.ZERO, Vector3.UP, 0, false, 1, "", Vector3.ZERO)
		assert_ok(g.confirmed == 24, "Rechaza duplicados y eventos de capítulos anteriores")
		g.reload_now = true
		await delay(1.55)
		assert_ok(p.mags[1] == 24 and p.stock[1] == 72, "Recarga sin duplicación")
		if net:
			assert_ok(g.seen_shots.size() == 4, "Se recibieron las cuatro fuentes")
			if master: await delay(1.3)
		else:
			g.cue("tension", p.body.position + Vector3.LEFT * 4, -9.0)
			await delay(0.08)
			print("Audio ", g.mix09.tracks.size(), " activas ", g.mix09.tracks[0].playing, " atenuación ", g.mix09.duck, " tiempo ", g.mix09.tracks[0].get_playback_position())
			assert_ok(g.mix09.tracks.size() == 3 and g.mix09.tracks[0].playing and g.mix09.duck > 0.0, "Música activa y atenuación para aviso")
			assert_ok(g.mix09.spatial[17].position.x < p.body.position.x, "El aviso se emite desde la izquierda")
			g.fire = true
			await delay(0.16)
			g.reload_now = true
			await delay(0.22)
			g.order(4)
			await delay(1.2)
			assert_ok(p.weapon == 0 and p.mags[1] == 23 and p.stock[1] == 72, "Cambiar arma cancela una recarga incompleta")
			assert_ok(g.reserve_flank(1, 0, 3), "Reserva de flanco")
			g.mob(1, Vector3(-2, 1.06, 67), 0, 2)
			assert_ok(not g.reserve_flank(2, 0, 3), "Un flanco reservado por objetivo")
			var test = { "remember": 0.0 }
			g.intel[0] = { "source": Vector3.ZERO, "point": p.body.position, "at": g.stage_time, "caller": 1 }
			assert_ok(not g.nearby_report(test, Vector3.RIGHT * 19, 2), "La patrulla lejana no oye la alerta")
			assert_ok(g.nearby_report(test, Vector3.RIGHT * 4, 2) and test.search == p.body.position, "Última posición comunicada entre compañeros")
			test.remember = 0.0
			g.intel[0].at = g.stage_time - 1.0
			test.last_news = -99.0
			assert_ok(not g.nearby_report(test, Vector3.ZERO, 2), "Expiración de alerta")
			g.remove_mob(1)
			g.advance(2)
			await wait_phase(2)
			assert_ok(g.mix09.room.wet > 0.25 and g.confirmed == 0, "Acústica de estación y reinicio de eventos")
			for t in g.mix09.tracks: t.stop()
			g.mix09.zone(0)
		g.mode = "menu"
		g.reset_world()
		await delay(0.55)
		get_tree().quit(failures)
		return
	if arg in ["check-art", "check-menu"]:
		await snap("Inicio")
		g.quality.open()
		await snap("Ajustes")
		if arg == "check-menu":
			get_tree().quit()
			return
		g.quality.close()
		g.start_solo()
		await wait_phase(1)
		await snap("Bosque")
		await plano("PlanoBosque")
		g.give(g.peers[1], 1)
		g.peers[1].body.position = Vector3(-1.8, 0.04, 77)
		g.yaw = 0.196
		await snap("Ruta")
		g.peers[1].body.position = Vector3(-14, 0.04, 44.75)
		g.yaw = 0.35
		await snap("Cabana")
		g.peers[1].body.position = g.arena.REFUGIOS[0] + Vector3(9.75, 0.04, 7.0)
		g.yaw = 0.83
		g.pitch = 0.027
		await snap("Escalera")
		g.peers[1].body.position = g.arena.REFUGIOS[0] + Vector3(5.34, 0.02, 1.35)
		g.yaw = PI / 2
		await delay(0.24)
		g.order(1)
		await delay(1.74)
		g.yaw = -2.76
		g.roles[0] = 2
		g.pitch = -.38
		await snap("Tejado")
		g.pitch = 0.0
		g.yaw = 0.0
		g.peers[1].body.position = Vector3(0, 0.04, 76)
		g.yaw = 0
		g.mob(73, Vector3(-1.55, 1.06, 71.6), 0, 2)
		g.mob(74, Vector3(0.22, 1.06, 71.35), 1, 2)
		g.mob(75, Vector3(1.98, 1.06, 71.6), 2, 2)
		for j in 3:
			g.guard_pack(73 + j, [2, 1, 4][j])
			g.mobs[73 + j].stun = 4.0
			g.mobs[73 + j].body.rotation.y = PI
		g.pitch = -.115
		await snap("Patrulla")
		for j in 3: g.remove_mob(73 + j)
		g.peers[1].body.position = Vector3(-7, 0.12, 21.8)
		g.yaw = -1.37
		g.pitch = -.13
		await snap("Arroyo")
		g.pitch = 0
		var actor = g.peers[1]
		actor.body.position = Vector3(-14, 0.04, 46)
		actor.protect = 999
		g.yaw = PI
		g.pitch = 0.02
		g.wave = 2
		g.mob(g.BOSS, Vector3(-14, 1.06, 56), 0, 2, 1)
		g.mobs[g.BOSS].skill = 30.0
		await snap("Guardian")
		g.hurt_mob(g.BOSS, 9999)
		await snap("Fragmento")
		g.flags = 1
		g.wave = -1
		g.yaw = 0.196
		actor.body.position = Vector3(-1.8, 0.04, 77)
		await delay(2.7)
		await snap("Tormenta")
		g.advance(2)
		await wait_phase(2)
		g.peers[1].body.position = Vector3(0, 0.02, -8)
		g.peers[1].body.position = Vector3(-.53, 0.04, 105.0)
		g.pitch = 0.049
		await snap("Tren")
		g.peers[1].body.position = Vector3(-.1, 0.02, 94.6)
		g.pitch = -.073
		g.mobs[500].body.position = Vector3(-.39, 1.06, 89.8)
		g.mobs[500].cool = 5.0
		await snap("Vacio")
		for k in g.mobs.keys(): g.remove_mob(k)
		g.peers[1].body.position = Vector3(0, 0.02, -8)
		g.flags = 3
		g.wave = 1
		g.timer = 6.5
		await delay(1.4)
		g.pitch = 0.092
		await snap("Metro")
		g.peers[1].body.position = Vector3(2.4, 0.03, -16.64)
		g.pitch = 0.01
		await snap("Alma")
		g.advance(3)
		await wait_phase(3)
		await snap("Eleccion")
		for f in 2:
			g.team[0] = f
			g.advance(4)
			await wait_phase(4)
			g.peers[1].body.position = Vector3(180 * f, 0.04, 21)
			g.pitch = 0.12
			await snap("Base" + str(f))
			g.peers[1].body.position = Vector3(180 * f - 3.1, 0.01, 17.25)
			g.pitch = -.195
			await snap("Tropa" + str(f))
		g.advance(5)
		await wait_phase(5)
		await snap("Distrito")
		for k in g.mobs.keys():
			if g.mobs[k].team == 2: g.remove_mob(k)
		g.open_center = true
		g.ownership = [1, 0]
		g.peers[1].body.position = Vector3(0, 0.04, -55)
		g.yaw = PI
		await snap("Guerra")
		await plano("Plano")
		g.peers[1].body.position = Vector3(38, 0.05, -54)
		g.yaw = -2.07
		await snap("Bazar")
		g.peers[1].body.position = Vector3(-16, 0.05, 14)
		g.yaw = -.89
		await snap("Plaza")
		g.victor = 1
		g.advance(6)
		await wait_phase(6)
		await snap("Despertar")
		g.victor = 0
		g.advance(6)
		await wait_phase(6)
		await snap("Escudo")
		g.mode = "menu"
		g.reset_world()
		await delay(0.6)
		get_tree().quit()
		return
	var solo = arg == "check-solo"
	var host = arg == "check-host" or solo
	if solo: g.start_solo()
	elif host:
		g.diary.sandbox = true
		g.veteran = true
		g.start_host()
		while g.roster.size() < 4 or g.pending: await delay(0.08)
		g.order(25)
	else:
		g.ui.address.text = "127.0.0.1"
		g.join()
	await wait_phase(1)
	assert_ok(g.peers.size() == (1 if solo else 4), "Supervivencia")
	g.order(30 + g.slot)
	await delay(0.55)
	if not solo: assert_ok(g.veteran, "Modo de dificultad sincronizado")
	assert_ok(g.roles[g.slot] == g.slot + 1, "Rol guardado")
	if not solo and g.slot == 1:
		push_key(KEY_X, true)
		await delay(0.31)
		assert_ok(g.peers[g.local_id].lean > 0.5, "Inclinación confirmada por la sala")
		push_key(KEY_X, false)
		g.order(62)
		await delay(0.39)
		assert_ok(g.peers[g.local_id].vigor < 100.0, "Esquiva y gasto de resistencia replicados")
	if not solo and g.slot == 3:
		await delay(0.82)
		g.failure()
		await delay(0.4)
		g.ui.address.text = "127.0.0.1"
		g.join()
		await wait_phase(1)
		assert_ok(g.slot == 3 and g.roles[3] == 4, "Reconexión con el mismo rol")
	if host:
		await delay(2.7)
		for step in 140:
			if not g.pending and g.peers.size() == (1 if solo else 4): break
			await delay(0.08)
		assert_ok(g.peers.size() == (1 if solo else 4) and not g.pending, "Equipo completo")
		var p = g.peers[1]
		assert_ok(p.hp == 200, "Salud ampliada")
		g.stance(p, true)
		assert_ok(p.low and p.body.get_child(0).shape.height < 1.2, "Agacharse reduce la cápsula")
		g.stance(p, false)
		p.protect = 0
		g.hurt(p, 30)
		assert_ok(p.hp == 170, "Daño de combate")
		p.rest = 0.02
		await delay(0.28)
		assert_ok(p.hp == 170, "Una herida requiere asistencia por encima de 78")
		p.hp = 200
		g.fire = true
		await delay(0.34)
		assert_ok(p.mags[0] == 11, "Disparo de pistola")
		g.reload_now = true
		await delay(1.5)
		assert_ok(p.mags[0] == 12 and p.stock[0] == 23, "Reserva de munición")
		g.jump = true
		await delay(0.24)
		assert_ok(p.body.position.y > 0.4, "Salto")
		await delay(0.6)
		if not solo:
			var friend = g.peers.values()[1]
			friend.body.position = p.body.position + Vector3.RIGHT * 2
			for person in g.peers.values():
				if person != friend and person != p: person.body.position = p.body.position + Vector3.LEFT * 6
			var initial = friend.stock[0]
			g.order(44)
			await delay(0.2)
			assert_ok(p.stock[0] == 11 and friend.stock[0] == initial + 12, "Entrega de munición al aliado")
			friend.protect = 0
			g.hurt(friend, 500)
			assert_ok(friend.dead == 30, "Ventana de rescate en LAN")
			g.order(2)
			await delay()
			assert_ok(friend.hp == 100 and p.kit == 0, "Reanimación")
		g.mob(99, p.body.position + Vector3(0, 1.06, -2), 1, 2)
		g.order(3)
		await delay(0.61)
		assert_ok(not g.mobs.has(99), "Golpe contra elfo")
		g.mob(98, p.body.position + Vector3(0, 1.06, -6), 1, 2)
		for i in 2:
			g.fire = true
			await delay(0.32)
		assert_ok(not g.mobs.has(98), "Disparos contra elfo")
		go(g.LOC[1])
		g.order(1)
		await delay()
		assert_ok(g.wave == -1 and g.mobs.is_empty(), "Respeta el orden de las rondas")
		for i in 3:
			go(g.LOC[3])
			g.order(1)
			await delay(0.12)
			assert_ok(g.phase == 1, "Cierre de la presa con %d fragmentos" % i)
			go(g.LOC[i])
			g.order(1)
			await delay(0.25)
			assert_ok(g.preparing and g.timer > 4.0 and g.mobs.is_empty(), "Cuenta previa en ronda " + str(i + 1))
			g.timer = 0.04
			await delay(0.21)
			assert_ok(g.wave == 0 and g.mobs.size() >= 3 + i, "Primera patrulla %d" % (i + 1))
			for j in 2:
				var total = g.mobs.size() + g.reserves
				assert_ok(total >= ([5, 7, 10] if solo else [16, 23, 30])[i], "Tamaño de oleada según jugadores")
				for cycle in 10:
					for k in g.mobs.keys(): g.hurt_mob(k, 9999)
					if g.reserves <= 0: break
					await delay(0.12)
				await delay(0.12)
				g.timer = 0.03
				await delay(0.19)
				assert_ok(not g.mobs.is_empty() and g.wave == j + 1, "Refuerzo %d de la ronda %d" % [j + 1, i + 1])
			var boss = g.mobs[g.BOSS]
			assert_ok(boss.trial == i + 1 and boss.max > 500, "Guardián correcto y con vida adicional")
			go(boss.body.position - Vector3.UP * 1.06)
			boss.skill = 0.01
			await delay(0.27)
			assert_ok(boss.warn > 0, "Ataque anunciado")
			g.hurt_mob(g.BOSS, roundi(boss.max * 0.5))
			var before = boss.hp
			g.hurt_mob(g.BOSS, 50)
			assert_ok(g.cubierta() and before - boss.hp == 6, "Escudo y escoltas a media vida")
			g.hurt_mob(g.ESCOLTA_A, 9999)
			g.hurt_mob(g.ESCOLTA_B, 9999)
			assert_ok(not g.cubierta(), "Escudo retirado")
			g.hurt_mob(g.BOSS, 9999)
			await delay(0.15)
			assert_ok(g.wave == 3 and g.number() == i and g.prism.visible, "Cristal sin recogida automática")
			go(g.shard)
			g.order(1)
			g.order(1)
			await delay(0.24)
			assert_ok(g.wave == -1 and g.number() == i + 1 and g.mobs.is_empty(), "Un único fragmento compartido")
		assert_ok(p.unlock == 7 and g.flags == 7, "Arsenal y los tres fragmentos")
		go(g.LOC[3])
		g.order(1)
	await wait_phase(2)
	assert_ok(g.peers[g.local_id].unlock == 7, "Inventario conservado")
	if host:
		for i in 2:
			go(g.MET[i])
			g.order(1)
			await delay(0.22)
			g.seal = 0.01
			await delay(0.21)
		go(g.arena.CABINA)
		g.order(1)
		await delay(1.78)
		assert_ok(g.flags & 8, "Cabina energizada en campaña")
		go(g.MET[2])
		g.order(1)
		await delay(0.19)
		assert_ok(g.wave < 0 and not g.mobs.is_empty(), "Infectados bloquean el núcleo")
		for k in g.mobs.keys(): g.hurt_mob(k, 9999)
		g.order(1)
		await delay(0.24)
		assert_ok(g.wave == 0, "Núcleo encendido")
		for i in 2:
			g.timer = 0.03
			await delay()
		assert_ok(g.wave == 2 and g.mobs.is_empty(), "Revelación del núcleo sin oleadas")
		g.peers[1].body.position = g.arena.ALMA + Vector3(0, 0.04, 1.48)
		g.order(1)
		await delay(0.19)
		assert_ok(g.flags & 4 and g.phase == 2, "Mensaje opcional de Alma")
		for uid in g.peers:
			var actor = g.peers[uid]
			actor.body.position = Vector3(-8 if actor.slot < 2 else 8, 0.09, -12)
			g.interact(uid, 1)
		assert_ok(g.team[0] == 0 and (solo or g.team[3] == 1), "Elección física en los corredores")
		go(g.MET[2])
		g.order(1)
	await wait_phase(3)
	await delay(0.34)
	await delay(0.4)
	assert_ok(g.team[g.slot] == (0 if g.slot < 2 else 1), "Facción elegida")
	g.order(23)
	await wait_phase(4)
	await delay(0.45)
	assert_ok(g.timer > 895 and g.timer <= 900, "Reloj sincronizado")
	if not solo: assert_ok(g.team.count(0) == 2 and g.team.count(1) == 2, "Dos por bando")
	if host:
		var p = g.peers[1]
		assert_ok(p.unlock == (1 << g.CAP.size()) - 1 and p.hp == 200, "Todas las armas disponibles")
		p.protect = 0
		g.hurt(p, 500)
		assert_ok(p.hp == 200, "Sin daño en la base")
		p.body.position = g.BASE[1] + Vector3(0, 0.04, 1.2)
		g.order(1)
		await delay(0.21)
		assert_ok(g.wallets[0] == 6, "Prueba bloqueada con blancos pendientes")
		for key in g.mobs.keys():
			if g.mobs[key].trial == 1: g.hurt_mob(key, 999)
		g.order(1)
		await delay(0.2)
		assert_ok(g.wallets[0] == 8, "Recompensa por superar prueba")
		for o in g.peers.values():
			o.body.position = g.locations(o.slot)[0] + Vector3(0, 0.04, 2)
	await delay(1.1)
	g.order(7 + g.slot % 2)
	await delay(1.1)
	assert_ok(g.troops[g.team[g.slot]].size() == (1 if solo else 2), "Reclutamiento compartido")
	if solo: g.timer = 0.1
	else: g.order(11)
	await wait_phase(5)
	for tick in 30:
		if g.mobs.size() == (10 if solo else 14): break
		await delay(0.06)
	assert_ok(g.mobs.size() == (10 if solo else 14), "Ejércitos y centinelas en la ciudadela")
	if host and not solo: await delay(1.65)
	if host:
		var p = g.peers[1]
		for f in [0, 1]:
			for q in g.CACHES:
				var path = g.arena.path(g.spawnpoint(0 if f == 0 else 3) if not solo else Vector3(0, 0, 55 - 110 * f), q)
				assert_ok(path.size() > 1 and g.arena.path(q, Vector3.ZERO).size() > 1, "Acceso a reserva desde bando " + str(f))
		for k in g.mobs.keys():
			if g.mobs[k].team == 2: g.hurt_mob(k, 999)
		for o in g.peers.values(): o.body.position = g.ZONES[2 - g.team[o.slot]] + Vector3.UP * 0.08
		if solo: g.mobs[10].body.position = g.ZONES[1] + Vector3.UP * 1.06
		g.occupation = [4.94, 4.94]
		await delay(0.32)
		assert_ok(g.open_center, "Desbloqueo de la guerra")
		if not solo:
			var friend = g.teammate(1)
			friend.protect = 0.0
			g.hurt(friend, 999)
			assert_ok(friend.dead == 15.0 and g.lives[1] == 5, "Derribado conserva su vida")
			p.kit = 1
			g.order(2)
			await delay(0.13)
			assert_ok(friend.dead <= 0 and g.lives[1] == 5, "Rescate en la guerra")
			friend.protect = 0.0
			g.hurt(friend, 999)
			friend.dead = 0.035
			await delay(0.19)
			assert_ok(g.lives[1] == 4 and friend.dead > 9.0, "Descuento tras vencer plazo de rescate")
		p.body.position = Vector3(0, 0.03, 2)
		p.protect = 100
		if not solo:
			for o in g.peers.values():
				if g.team[o.slot] == 1: o.body.position = Vector3(2, 0.04, -1)
			await delay(0.35)
			assert_ok(g.points[0] < 0.1 and g.points[1] < 0.1, "Captura en disputa")
			for o in g.peers.values():
				if g.team[o.slot] == 1: o.body.position = g.spawnpoint(o.slot)
		g.points[0] = 89.5
	await wait_phase(6)
	assert_ok(g.victor == 0 and g.points[0] == 90, "Victoria compartida")
	await delay(0.86)
	if host: g.replay20()
	await wait_phase(5)
	await delay(0.45)
	assert_ok(g.duel.enabled and g.peers.size() == 4 and g.duel.phase == 0, "Duelo de revancha después del epílogo")
	if not solo: assert_ok(g.team == [0, 0, 1, 1], "Se conservan los equipos de la campaña")
	await delay(0.59 if host else 0.13)
	get_tree().quit(failures)
