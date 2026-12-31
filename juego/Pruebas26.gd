extends "res://Pruebas22.gd"
func photo(name):
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://../" + name + ".png"))
func start(game, arg):
	g = game
	seed(26)
	var s = g.wild
	if arg == "qa26-menu":
		await photo("Inicio26")
		s.view.open()
		await photo("Opciones26")
		get_tree().quit()
		return
	s.start(false, arg == "qa26-reanudar")
	await wait_phase(7)
	var p = g.peers[1]
	assert_ok(g.phase == 7 and not g.duel.enabled and s.world.nodes.size() == 56, "Supervivencia y refugio")
	if arg == "qa26-sim":
		p.protect = 500.0
		for i in 8:
			await delay(5.0)
			print(s.elapsed, " población ", g.mobs.size(), " salud ", p.hp, " ubicación ", p.body.position)
			if i == 1: p.body.position = Vector3(0, 0.05, 1)
			if i == 3: s.elapsed = 460.0
			if i == 5:
				s.signal_time = 0.0
				p.body.position = Vector3(0, 0.05, -100)
		assert_ok(g.mobs.size() <= s.director.cap() and g.mobs.size() > 1 and s.signal_time > 7.0, "Población y defensa")
		await finish()
		return
	g.set_physics_process(false)
	if arg == "qa26-contacto":
		g.stage_time = 40.0
		p.protect = 0.0
		p.body.position = Vector3(0, 0.035, 0)
		p.yaw = 0.0
		p.pitch = 0.0
		g.mob(4040, Vector3(0, 1.06, -1.5), 0, 2, 0)
		var m = g.mobs[4040]
		m.cool = 0.0
		var hp = p.hp
		s.director.chase(4040, m, 0.1)
		assert_ok(m.wind > 0.0 and p.hp == hp, "El infectado avisa antes del impacto")
		p.body.position.x = 4.0
		s.director.chase(4040, m, 0.73)
		assert_ok(p.hp == hp, "Salir del alcance evita el ataque")
		p.body.position.x = 0.0
		m.cool = 0.0
		s.director.chase(4040, m, 0.1)
		s.director.chase(4040, m, 0.78)
		assert_ok(p.hp < hp, "Ataque directo con daño")
		await get_tree().physics_frame
		for i in 4: g.fire_weapon(1, p, false)
		assert_ok(p.kills == 1 and not g.mobs.has(4040) and p.mags[0] == 8, "Daño, baja y munición de pistola")
		g.mob(4041, Vector3(0, 1.06, -28), 1, 2, 1)
		var runner = g.mobs[4041]
		runner.dormant = true
		s.director.chase(4041, runner, 0.1)
		assert_ok(not runner.dormant and runner.remember > 0, "Los disparos atraen infectados")
		check_needs(s, p)
		g.remove_mob(4041)
		await finish()
		return
	if arg == "qa26-foto":
		g.quality.active = 2
		g.quality.apply()
		g.lamps_on = false
		await photo("Refugio26")
		push_key(KEY_M, true)
		await photo("Mapa26")
		push_key(KEY_M, false)
		push_key(KEY_TAB, true)
		await photo("Mochila26")
		push_key(KEY_TAB, false)
		g.set_process(false)
		g.ui.hud.hide()
		g.gun.hide()
		g.cam.fov = 76
		for row in [["Paso26", Vector3(-8, 3.84, 63.0), Vector3(17, 2.0, 43.0), 280.0], ["Valle26", Vector3(4.8, 5.2, 139), Vector3(-3, 4, 100), 354.0], ["Posta26", Vector3(-110.0, 2.5, 24), Vector3(-96.0, 3.2, 1.0), 138.0], ["Puerto26", Vector3(-28.0, 7, -77.0), Vector3(8, 9, -112), 398.0], ["Combustible26", Vector3(79.0, 3.7, 23.0), Vector3(101.0, 3.0, 3.0), 409.0]]:
			g.cam.position = row[1]
			g.cam.look_at(row[2])
			s.world.light(row[3])
			await photo(row[0])
		g.set_process(true)
		g.ui.hud.show()
		g.gun.show()
		p.body.position = Vector3(99, 0.04, 22.0)
		g.yaw = -.065
		g.pitch = 0.04
		g.stage_time = 72.0
		s.parts = 3
		p.weapon = 1
		p.stock[1] = 36
		for k in 4:
			g.mob(3030 + k, Vector3(97.5 + 2.16 * k, 1.06, 17.0 - k * 2.12), [0, 1, 2, 1][k], 2, k)
			var m = g.mobs[3030 + k]
			m.body.rotation.y = PI
			m.wind = 0.56 if k == 0 else 0.0
		g.lamps_on = true
		for j in 2:
			s.elapsed = [394.0, 480.0][j]
			await photo("Ataque26" if not j else "Noche26")
		s.rescued = true
		await photo("Rescate26")
		await finish()
		return
	if arg == "qa26-reanudar":
		assert_ok(s.parts == 7 and s.packs[0][4] == 5 and p.weapon == 1 and s.seed26 == 260 and p.kills == 9, "Guardado restaurado")
		await finish()
		return
	for i in s.world.nodes.size():
		var q = s.world.nodes[i].position
		var target = g.arena.cell(q)
		var dist = Vector2(target).distance_to(Vector2(q.x, q.z))
		assert_ok(dist < 2.6 and g.arena.path(p.body.position, q).size() > 1, "Acceso " + str(i) + " en " + str(q))
	var b = s.packs[0]
	for i in [1, 2, 3, 4, 5]:
		p.body.position = s.world.nodes[i].position + Vector3.UP * 0.05
		g.interact(1, 1)
		g.interact(1, 1)
	assert_ok(s.stamps[0].size() == 5 and p.weapon == 1 and b[4] == 7, "Alijos sin duplicar y fusil equipado")
	b[0] = 40.0
	b[1] = 37.0
	g.interact(1, 120)
	g.interact(1, 121)
	assert_ok(b[0] == 94.0 and b[1] == 91.0, "Agua y comida")
	b[4] = 5
	var ammo = p.stock[1]
	g.interact(1, 122)
	g.interact(1, 123)
	assert_ok(b[4] == 0 and p.kit >= 2 and p.stock[1] == ammo + 24, "Fabricación con coste correcto")
	g.interact(1, 123)
	assert_ok(p.stock[1] == ammo + 24, "No crea suministros sin materiales")
	p.body.position = s.POS[1]
	g.interact(1, 1)
	assert_ok(s.signal_time < 0, "Antena bloqueada")
	for j in [3, 5, 6]:
		p.body.position = s.POS[j]
		g.interact(1, 1)
	assert_ok(s.parts == 7, "Tres piezas sin orden de recogida")
	p.body.position = s.POS[7]
	p.kills = 9
	b[4] = 5
	g.interact(1, 1)
	assert_ok(s.read_save(false).get("parts", 0) == 7, "Guardar en el refugio")
	s.elapsed = 599.98
	s.tick(0.033)
	assert_ok(s.stamps[0].is_empty() and s.parts == 7 and s.day() == 2 and not s.night(), "Amanecer y reposición")
	p.protect = 0.0
	g.hurt(p, 999)
	assert_ok(p.dead == 5.0 and s.fall_count == 1, "Derribo en solitario")
	p.dead = 0.01
	s.tick(0.033)
	assert_ok(p.hp == 135 and b[4] == 2 and not s.lost[0].is_empty(), "Pérdida de parte de la mochila")
	p.body.position = s.POS[7]
	g.interact(1, 1)
	assert_ok(b[4] == 5 and s.lost[0].is_empty(), "Recuperación en el punto de caída")
	p.body.position = s.POS[1]
	g.interact(1, 1)
	s.tick(0.1)
	assert_ok(s.signal_time > 0.09 and s.defended, "Inicio de llamada")
	var time = s.signal_time
	p.body.position = s.POS[2]
	s.tick(0.1)
	g.interact(1, 1)
	assert_ok(s.signal_time == time and not s.rescued, "Ausencia detiene la señal y evita evacuación prematura")
	s.signal_time = 89.99
	p.body.position = s.POS[1]
	s.tick(0.1)
	p.body.position = s.POS[2]
	g.interact(1, 1)
	assert_ok(s.signal_time == 90.0 and s.rescued, "Evacuación tras completar la transmisión")
	await finish()

func check_needs(s, p):
	s.packs[0][4] = 1
	g.interact(1, 125)
	assert_ok(s.packs[0][4] == 0 and s.noise.size() == 1, "Señuelo consume material y crea ruido")
	s.packs[0][0] = 0.0
	g.tick = 120
	p.protect = 0.0
	var hp = p.hp
	s.tick(0.02)
	assert_ok(p.hp < hp, "El hambre afecta la salud")
