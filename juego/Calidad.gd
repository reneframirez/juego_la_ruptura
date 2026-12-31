extends Control
const LEVEL = ["Mínimo", "Bajo", "Medio", "Alto", "Ultra"]
const LIMIT = [30, 45, 60, 90, 120, 0]
const HEIGHT = [540, 720, 900, 1080, 0]
var cfg = ConfigFile.new()
var g
var root_panel
var data = { }
var integrada = false
var fps
var start = 0
var frames = 0
var auto_next = false
var active = 2
var preferred = 2
var fov = 76
var limit = 60
var resolution = 4
var adaptive = false
var readout
var clean = false
func setup(owner_game):
	g = owner_game
	g.ui.add_child(self)
	var u = g.ui
	cfg.load("user://ajustes10.cfg")
	var device = RenderingServer.get_video_adapter_name().to_lower()
	var integrated = ("intel" in device and ("uhd" in device or "hd graphics" in device)) or "10110u" in OS.get_processor_name().to_lower()
	integrada = integrated
	preferred = clampi(int(cfg.get_value("video", "perfil", 1 if integrated else 2)), 0, 4)
	active = preferred
	fov = clampi(cfg.get_value("video", "fov", 76), 65, 99)
	limit = cfg.get_value("video", "fps", 60)
	# La 0.6.1 guardaba 30 por defecto en graficas integradas: se sube una sola vez
	if integrated and limit == 30 and not cfg.get_value("video", "rev07", false): limit = 60
	if limit not in LIMIT: limit = 60
	resolution = clampi(cfg.get_value("video", "res", 4), 0, 4)
	adaptive = cfg.get_value("video", "auto", integrated)
	g.sensitivity = clampf(cfg.get_value("video", "sens", 1.0), 0.3, 2.0)
	fps = u.label(self, "", 1050, 101, 202, 31, 15, Color("efffff"), true, 2)
	fps.add_theme_constant_override("outline_size", 5)
	fps.add_theme_color_override("font_outline_color", Color("081925"))
	fps.visible = cfg.get_value("video", "contador", false)
	root_panel = u.panel(self, Vector2.ZERO, Vector2(1280, 720), Color("030e16f9"))
	root_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	u.label(root_panel, "L A   R U P T U R A      /      0 . 1 0", 234, 45, 800, 32, 15, u.AMBER, true)
	u.label(root_panel, "Rendimiento y controles", 232, 77, 810, 61, 38, u.PAPER, true)
	var options = [
		["Calidad 3D", LEVEL, preferred],
		["Altura máxima del render", ["540 px", "720 px", "900 px", "1080 px", "Según el perfil"], resolution],
		["Límite de cuadros", ["30 FPS", "45 FPS", "60 FPS", "90 FPS", "120 FPS", "Sin límite"], LIMIT.find(limit)],
		["Campo de visión", ["68°", "72°", "76°", "82°", "90°", "96°"], [68, 72, 76, 82, 90, 96].find(fov)],
		["Contador   /   F7", ["Oculto", "Visible"], int(fps.visible)],
		["Ajuste automático", ["Manual", "Adaptativo"], int(adaptive)]]
	for i in options.size():
		var y = 157 + 57 * i
		u.label(root_panel, options[i][0], 235, y, 400, 42, 19, u.PAPER, true)
		var choice = OptionButton.new()
		choice.position = Vector2(662, y)
		choice.size = Vector2(379, 42)
		choice.add_theme_font_size_override("font_size", 18)
		choice.add_theme_stylebox_override("normal", u.style(Color("1c3944")))
		for item in options[i][1]: choice.add_item(item)
		choice.select(maxi(0, options[i][2]))
		root_panel.add_child(choice)
		data[i] = choice
	readout = u.label(root_panel, "", 234, 495, 822, 72, 16, u.GRAY, false)
	u.button(root_panel, "Cancelar", 236, 588, 237, close)
	u.button(root_panel, "Aplicar y guardar", 676, 588, 365, save, true)
	u.button(u.menu, "Ajustes · F8", 54, 550, 148, open)
	var visit = u.button(u.menu, "Entrar al metro", 213, 550, 203, g.station)
	u.buttons.append(visit)
	visit.tooltip_text = "Capítulo 2 en solitario. Contiene revelaciones de la historia."
	u.button(u.pause, "Ajustes   ·   F8", 465, 584, 350, open)
	root_panel.hide()
	apply()
func open():
	readout.text = "Adaptativo baja el detalle si hay tirones. Con altura según perfil puede ajustar la resolución.\nComa y punto ajustan la sensibilidad durante el juego. F11 alterna pantalla completa."
	data[0].select(preferred)
	data[1].select(resolution)
	data[2].select(LIMIT.find(limit))
	data[3].select(maxi(0, [68, 72, 76, 82, 90, 96].find(fov)))
	data[4].select(int(fps.visible))
	data[5].select(int(adaptive))
	fps.text = ""
	root_panel.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func close():
	root_panel.hide()
	if g.ui.hud.visible and not g.ui.pause.visible: g.resume()
func save():
	preferred = data[0].selected
	active = preferred
	resolution = data[1].selected
	limit = LIMIT[data[2].selected]
	fov = [68, 72, 76, 82, 90, 96][data[3].selected]
	fps.visible = data[4].selected == 1
	adaptive = data[5].selected == 1
	write()
	close()
	apply()
	calibrate()
func write():
	for key in ["perfil", "res", "fps", "fov", "contador", "auto", "sens"]:
		cfg.set_value("video", key, { "perfil": preferred, "res": resolution, "fps": limit, "fov": fov, "contador": fps.visible, "auto": adaptive, "sens": g.sensitivity }[key])
	cfg.set_value("video", "rev07", true)
	cfg.save("user://ajustes10.cfg")
var recovery = 0.0
var rescue01 = false
func calibrate():
	sample_count = 0
	healthy = 0
	sample_time = 0.0
	recovery = 0.0
	start = 0
	frames = 0
	rescue01 = g.sala.active and g.roster.size() >= 6 and active == 0 and resolution == 4 and (adaptive or "ajuste01" in OS.get_cmdline_user_args())
	auto_next = adaptive and not rescue01 and not g.in_test and is_instance_valid(g.arena)
	if auto_next and integrada and resolution == 4 and g.phase == 7:
		active = 0
		recovery = 18.0
		apply()
func toggle():
	active = preferred if active == 0 and preferred != 0 else (2 if active == 0 else 0)
	auto_next = false
	apply()
	g.tell("Perfil   /   " + LEVEL[active], 2)
# Con la sincronizacion del monitor activa, no llegar a 60 significa caer de golpe a 30. Si el equipo no alcanza,
# el modo adaptativo la suelta antes de bajar el detalle.
var suelta10 = false
func sincronia():
	var hz = DisplayServer.screen_get_refresh_rate()
	if hz <= 0.0: hz = 60.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if suelta10 else DisplayServer.VSYNC_ENABLED)
	# Dos limites a la vez (monitor y juego) se estorban: con el monitor mandando, el juego no limita
	Engine.max_fps = 0 if not suelta10 and limit > 0 and absf(limit - hz) < 3.0 else limit
func apply():
	sincronia()
	var vp = get_viewport()
	if not vp: return
	vp.mesh_lod_threshold = [4.5, 3.0, 1.65, 1.35, 1.0][active]
	vp.msaa_3d = Viewport.MSAA_2X if active >= 3 else Viewport.MSAA_DISABLED
	var cap = [540, 648, 900, 1080, 1440][active] if resolution == 4 else HEIGHT[resolution]
	vp.scaling_3d_scale = clampf(float(cap) / maxf(1.0, vp.size.y), 0.3, 1.0)
	if is_instance_valid(g.arena):
		g.arena.set_detail(active)
func _process(_dt):
	if not is_instance_valid(g) or g.busy: return
	if root_panel.visible or not g.ui.hud.visible or g.pending or g.ui.pause.visible:
		start = 0
		frames = 0
		slow299 = 0
		sample_time = 0.0
		sample_count = 0
		healthy = 0
		fps.text = ""
		return
	if fps.visible:
		fps.text = "%d FPS  ·  %s  ·  %dp" % [Engine.get_frames_per_second(), LEVEL[active], roundi(get_viewport().size.y * get_viewport().scaling_3d_scale)]
	var large01 = g.sala.active and g.roster.size() >= 6
	if (adaptive or (rescue01 and large01 and active == 0)) and not auto_next and not g.in_test and resolution == 4:
		recovery = maxf(0.0, recovery - _dt)
		sample_time += _dt
		sample_count += 1
		if _dt > 0.044: slow299 += 1
		var emergency = sample_time >= 0.91 and slow299 >= 6 and slow299 * 4 >= sample_count
		if emergency or sample_time > (1.67 if g.phase == 7 and recovery < 1.0 else 2.65):
			var rate = sample_count / sample_time
			var vp = get_viewport()
			var base = clampf(float([540, 648, 900, 1080, 1440][active]) / maxf(vp.size.y, 1.0), 0.3, 1.0)
			var scale3d = vp.scaling_3d_scale
			var uneven = slow299 * 8 >= sample_count and rate < 33.0
			slow299 = 0



			var fast05 = g.sala.active and adaptive and limit != 30
			var goal05 = (45.0 if limit == 45 else 60.0) if fast05 else 30.0
			if not suelta10 and adaptive and rate < 57.0 and limit != 30 and limit != 45:
				suelta10 = true
				sincronia()
			elif rate < 28.4 or emergency or uneven or (fast05 and rate < goal05 * 0.82):
				recovery = 28.0
				healthy = 0
				if active > 0:
					active -= 1
					apply()
				else:
					var minimum = (360.0 if large01 else (396.0 if g.phase == 7 else 432.0)) / vp.size.y
					vp.scaling_3d_scale = maxf(minf(base, minimum), scale3d * (0.83 if emergency else 0.89))
			elif rate >= (goal05 * 0.965 if fast05 else 29.0):
				healthy += 1
				if healthy >= 4 and scale3d < base - .01 and recovery < 16.0:
					vp.scaling_3d_scale = minf(base, scale3d + 0.065)
					healthy = 0
				elif adaptive and healthy >= 5 and active < preferred and rate >= goal05 * 0.985 and recovery <= 0.0:
					active += 1
					healthy = 0
					recovery = 20.0
					apply()
			else: healthy = 0
			sample_count = 0
			sample_time = 0.0
	if auto_next:
		frames += 1
		if frames <= 6:
			start = Time.get_ticks_msec()
			return
		var time = Time.get_ticks_msec() - start
		if time > 4300:
			auto_next = false
			var rate = (frames - 6) * 1000.0 / time
			if rate < 21: active = 0
			elif rate < 29: active = maxi(0, active - 1)
			elif rate > 53: active = mini(preferred, active + 1)
			apply()
			g.tell("Calibración   ·   %d FPS medidos   /   %s" % [roundi(rate), LEVEL[active]], 3.0)

var slow299 = 0
var sample_time = 0.0
var sample_count = 0
var healthy = 0
