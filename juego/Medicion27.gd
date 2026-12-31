extends Node

var g
var meter
var started = 0
var prev = 0
var times = []
var measuring = false
var length = 30.0
var done = false
var survival = false
var scene_name = ""
var selection = 5
const POSITIONS = [Vector2(-21, 1), Vector2(-19, -21), Vector2(-26, 0), Vector2(-15, 0), Vector2(-33, 0), Vector2(-13, 36), Vector2(-23, 1)]
func run(owner):
	g = owner
	g.war.measured = true
	var args = OS.get_cmdline_user_args()
	if "ensayo27" in args: length = 1.0
	g.quality.active = 0
	g.quality.adaptive = false
	g.quality.limit = 0
	g.quality.resolution = 4
	g.quality.apply()
	g.quality.fps.hide()
	var night = "medir298" in args
	survival = "medir28" in args or night
	for option in args:
		if option.begins_with("mapa=") and option.substr(5).is_valid_int():
			selection = clampi(int(option.substr(5)) - 1, 0, 6)
	scene_name = "Valle Cero" if survival else g.maps25.NAMES[selection]
	if night:
		scene_name = "Noche · 13 enemigos"
		g.noche.start(false)
	elif survival:
		g.wild.t.rules[17] = 0
		g.wild.start(false)
	else: g.maps25.choose(selection)
	if "medir01" in args:
		var room = g.sala
		room.map = selection
		room.bots = 9 if not "cuatro01" in args else 3
		room.skill = 2
		room.kind = 2
		room.host("", false)
		if g.mode != "host":
			room.menu.message("Cierra la otra sala antes de iniciar la prueba.")
			return
		room.start()
		scene_name += " · %d jugadores" % room.total()
	elif not survival: g.duel.launch(false, 4)
	while g.busy or g.pending or not g.ui.hud.visible: await get_tree().process_frame
	g.timer = 0.04
	var p = g.peers[1]
	p.body.position = Vector3(POSITIONS[selection].x, 0.13, POSITIONS[selection].y)
	if survival:
		p.body.position = Vector3(-1, 0.06, 136)
		g.wild.elapsed = 931.0
		g.lamps_on = true
		g.wild.t.rules[16] = 3
	if night:
		p.body.position = g.noche.stations[0] + Vector3(-1.3, 0.1, 6.0)
		p.protect = 600.0
		g.noche.wave = 8
		g.noche.begin()
		for i in 13: g.noche.summon()
		print("NOCHE298   /   Oleada ", g.noche.wave, "    ·    Enemigos ", g.mobs.size())
	g.yaw = 0.0 if survival else -1.54
	g.pitch = 0.024
	p.protect = 600.0

	meter = g.ui.label(g.ui, "Preparando el recorrido…", 271, 558, 738, 47, 18, g.ui.PAPER, true, 1)
	meter.add_theme_stylebox_override("normal", g.ui.style(Color("05131ef0")))
	await get_tree().create_timer(0.2 if length < 3 else 3.0).timeout
	started = Time.get_ticks_usec()
	prev = started
	measuring = true
func _process(_dt):
	if not measuring or done: return
	var now = Time.get_ticks_usec()
	var elapsed = (now - started) * 1e-06
	times.append((now - prev) / 1000.0)
	prev = now
	g.yaw = (0.0 if survival else (0.73 if selection == 1 else -1.58)) + 0.81 * sin(elapsed * 0.48)
	g.pitch = -.025 + 0.086 * sin(elapsed * 0.63)
	meter.text = "PRUEBA LOCAL    /    %s    ·    %d s restantes    ·    %d FPS" % [scene_name, ceili(maxf(0.0, length - elapsed)), Engine.get_frames_per_second()]
	if elapsed < length: return
	done = true
	var fps = times.size() / elapsed
	times.sort()
	var p95 = times[clampi(ceili(times.size() * 0.95) - 1, 0, times.size() - 1)]
	var slow = 0
	for v in times:
		if v > 35.0: slow += 1
	if "medir01" in OS.get_cmdline_user_args():
		print("SALA01  jugadores=", g.peers.size(), " altura final=", roundi(get_viewport().size.y * get_viewport().scaling_3d_scale), " vistas=", g.instinct.scans)
	var result = "%.1f FPS de media    ·    P95 %.1f ms    ·    %d de %d cuadros sobre 35 ms" % [fps, p95, slow, times.size()]
	print("MEDICION27 ", result)
	var u = g.ui
	g.set_physics_process(false)
	g.set_process(false)
	g.mix09.tracks06(false)
	g.ui.hud.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	meter.hide()
	var pane = u.panel(u, Vector2(153, 168), Vector2(974, 372), Color("081922fa"))
	u.panel(pane, Vector2.ZERO, Vector2(974, 4), u.AMBER)
	u.label(pane, ("TIERRA DE NADIE" if survival else "INSTINTO DE GUERRA") + "     /     PRUEBA LOCAL", 46, 31, 874, 33, 17, u.AMBER, true)
	var detail01 = "    ·    %dp finales" % roundi(get_viewport().size.y * get_viewport().scaling_3d_scale) if "medir01" in OS.get_cmdline_user_args() else ""
	u.label(pane, scene_name + "    ·    Mínimo    ·    " + str(int(length)) + " s" + detail01, 46, 75, 885, 57, 25, u.PAPER, true)
	u.label(pane, result, 46, 146, 881, 38, 18, u.PAPER, true)
	var rec = "Puedes probar Bajo con ajuste automático." if fps > 42 and p95 < 30 else ("Empieza en Mínimo con límite de 30 FPS." if fps >= 30 else "Este equipo quedó bajo 30 FPS en la escena de prueba.")
	u.label(pane, rec + "\nEl P95 indica el tiempo que no superó el 95 % de los cuadros.", 46, 195, 880, 70, 18, u.GRAY)
	u.button(pane, "Cerrar prueba", 650, 282, 276, get_tree().quit, true)
	g.ui.pause.hide()
	g.set_process_input(false)
	Engine.max_fps = 30
	if length < 3 or "ensayo_largo27" in OS.get_cmdline_user_args():
		await get_tree().create_timer(0.85).timeout
		if DisplayServer.get_name() != "headless":
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../Prueba27.png"))
		g.reset_world()
		if "medir01" in OS.get_cmdline_user_args(): g.sala.stop()
		g.mode = "menu"
		for j in 8: await get_tree().process_frame
		get_tree().quit()
