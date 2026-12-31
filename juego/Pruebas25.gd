extends "res://Pruebas22.gd"
const SHOTS = [
	[Vector3(-31.0, 13.0, 14.0), Vector3(6, 1, -8)],
	[Vector3(-8, 8, 6), Vector3(7, 4, -35)],
	[Vector3(6, 2.19, -19.95), Vector3(21, 2.21, -15)],
	[Vector3(-4.0, 4.23, -14.0), Vector3(2, 4.8, -35)],
	[Vector3(-2, 5.92, -6), Vector3(29, 9, 3)],
	[Vector3(-10, 3.9, 30.5), Vector3(22, 2, 40)]]
func photo(name):
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://../" + name + ".png"))
	if name.begins_with("Toma"):
		img.resize(592, 333, Image.INTERPOLATE_LANCZOS)
		img.save_jpg(ProjectSettings.globalize_path("res://../foto" + name.right(1) + ".jpg"), 0.91)
func start(game, arg):
	g = game
	seed(25)
	var d = g.duel
	var m = g.maps25
	var i = int(arg.right(1))
	if arg == "qa25-menu":
		await photo("Inicio25")
		m.open_menu()
		m.highlight(3)
		await photo("Selector25")
		get_tree().quit()
		return
	m.choose(i)
	var rule = int(arg[6]) if arg.begins_with("qa25-m") else 3
	d.launch(false, rule)
	await wait_phase(5)
	g.set_physics_process(false)
	var p = g.peers[1]
	g.timer = 0.01
	d.tick(0.02)
	assert_ok(m.current == i and g.last24.active == (rule == 3) and d.flag.rules == (0 if rule == 3 else rule), "Carga " + m.NAMES[i] + " / " + m.MODES[rule])
	if arg.begins_with("qa25-foto"):
		g.quality.active = 2
		g.quality.apply()
		g.set_process(false)
		g.ui.hud.hide()
		g.gun.hide()
		g.cam.fov = 79
		g.cam.position = SHOTS[i][0]
		g.cam.look_at(SHOTS[i][1])
		await photo("Toma" + str(i))
		g.set_process(true)
		g.ui.hud.show()
		g.gun.show()
		p.body.position = [Vector3(-33, 7.06, 14), Vector3(-19, 0.1, -26), Vector3(-10, 0.12, -21), Vector3(-12, 0.03, -30), Vector3(-23, 5.35, -18), Vector3(-13, 0.04, 36)][i]
		g.cam.position = p.body.position + Vector3.UP * 1.52
		g.yaw = [-1.19, -1.19, -1.86, -1.43, -1.83, -1.51][i]
		g.pitch = [-.08, 0.08, 0.04, 0.18, 0.1, 0.11][i]
		await photo("Combate" + str(i))
		push_key(KEY_M, true)
		await photo("Plano" + str(i))
		push_key(KEY_M, false)
	else:
		for t in 4:
			var start = d.home(t)
			assert_ok(not g.arena.red.is_point_solid(Vector2i(roundi(start.x), roundi(start.z))), "Salida " + str(t))
			for q in d.SITES + d.flag.HOME:
				var v = g.arena.cell(q)
				var range2 = 3.6 if q in d.SITES else 2.12
				assert_ok(Vector2(v).distance_to(Vector2(q.x, q.z)) < range2 and not g.arena.red.is_point_solid(v) and g.arena.path(start, q).size() > 1, "Ruta " + str(t) + " a " + str(q))
		var f = d.flag
		p.air = false
		p.act = 0
		p.body.velocity = Vector3.ZERO
		if arg.begins_with("qa25-bot"):
			var contact = false
			for j in 2400:
				g.stage_time += 1.0 / 60.0
				g.tick += 1
				d.tick(1.0 / 60.0)
				if g.last24.progress.max() > 0.05 or g.points.max() > 0 or d.downs.max() > 0:
					contact = true
					print("Contacto ", j, " fotogramas")
					break
				if j % 30 == 0: await get_tree().physics_frame
			for o in g.peers.values(): print(o.slot, " ", o.body.position)
			assert_ok(contact, "Los bots disputan el objetivo o consiguen una baja")
		elif rule == 3:
			p.body.position = d.SITES[g.last24.site] + Vector3.UP * 0.02
			g.last24.progress[0] = 0.999
			d.tick(0.016)
			assert_ok(d.phase == d.CORTE and g.points[0] == 1, "Victoria por control")
			d.reset()
			assert_ok(g.last24.site == 1, "Alternancia de núcleos")
		elif rule == 0:
			p.body.position = d.SITES[1] + Vector3.UP * 0.03
			p.hold = 3.0
			for j in 174:
				g.tick += 1
				d.tick(1.0 / 60.0)
			assert_ok(d.phase == d.CARGA and d.armed == 1, "Carga en B")
		else:
			assert_ok(g.timer == 600.0, "Reloj de bandera")
			p.body.position = f.HOME[1] + Vector3.UP * 0.02
			for j in 6: d.tick(0.017)
			assert_ok(f.carrier[1] == 0, "Robo en base rival")
			p.body.position = f.HOME[0] + Vector3.UP * 0.02
			for j in 6: d.tick(0.017)
			assert_ok(f.caps[0] == 1 and f.victor == 0 and d.phase == d.FINAL, "Entrega y victoria")
	await finish()
