extends Control

const ORDEN = [3, 0, 1, 2]
const ACC = ["ffc479", "9cddb4", "7adbe5", "ff8f6b"]
const NAME = ["Campaña", "Supervivencia", "Competitivo", "Historia"]
const SERIES = ["El último vagón", "Tierra de Nadie", "Instinto de Guerra", "El Último Tren"]
const ART = ["res://frentes/foto0.jpg", "res://valle/portada.jpg", "res://frentes/foto4.jpg", "res://tren13/portada.res"]
const TILE = ["res://relato/25_Combate2.png", "res://valle/portada.jpg", "res://frentes/foto4.jpg", "res://tren13/portada.res"]
const ARMOR = ["Glaciar", "Óxido", "Amatista", "Ciprés", "Tripulante", "Centinela"]
const TONE = ["5dd8ef", "f78d48", "d38df0", "9bdf92", "ffae4a", "eaf6ff"]
const BODY = ["1b424f", "622c20", "463259", "243f37", "2b2e30", "0c0d0f"]
const HEAVY = preload("res://OpenSans-CondBold.ttf")
var g
var u
var base
var cover
var chapter
var tag
var headline
var detail
var action
var alt
var express
var extra05
var join05
var express_info
var level
var classic
var resume
var resume_net
var marks = []
var tiles = []
var mode = 0
var profile
var lan
var nick
var status
var pref
var description
var portrait
var stage
var mannequin
var variants = []
var palette = 0
var suit = 0
var close_key
var mix
var old_cover
var title
var label_wake
var alias_name
var next_id
var quiet
var options
var cross
var shake
var color
var assist
var map_card
var summaries
var counter = 0.0
var glow
var hero_angle = 0.0
var previous_mode = 0
var viewing = false
func panel(p, x, y, w, h, c):
	return u.panel(p, Vector2(x, y), Vector2(w, h), Color(c))
func text(p, t, x, y, w, h, z, c, b = false, r = 0):
	var a = u.label(p, t, x, y, w, h, z, Color(c), b, r)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return a
func condensed(p, t, x, y, w, h, z, c):
	var a = text(p, t, x, y, w, h, z, c, true)
	a.add_theme_font_override("font", HEAVY)
	return a
func picture(p, path, x, y, w, h):
	var a = TextureRect.new()
	a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	a.position = Vector2(x, y)
	a.size = Vector2(w, h)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(a)
	if path != "": a.texture = load(path)
	return a
func button(p, t, x, y, w, h, f, primary = false, fs = 16):
	var b = u.button(p, t, x, y, w, f, primary)
	b.size = Vector2(w, h)
	b.add_theme_font_size_override("font_size", fs)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if not primary: b.add_theme_stylebox_override("normal", u.style(Color("152f39d8")))
	b.add_theme_color_override("font_pressed_color", Color("08171d") if primary else Color.WHITE)
	return b
func relocate(a, p, x, y, w, h):
	a.reparent(p, false)
	a.position = Vector2(x, y)
	a.size = Vector2(w, h)
	a.show()
var cup297
var hist297
func setup(game):
	g = game
	u = g.ui
	palette = clampi(g.quality.cfg.get_value("identidad", "traje", 0), 0, 5)
	suit = palette
	g.suits291[0] = palette
	for item in u.menu.get_children():
		if item is OptionButton: level = item
		elif item is CheckBox: classic = item
		if item.visible: item.hide()
	u.menu.add_child(self)
	size = Vector2(1280, 720)
	base = panel(self, 0, 0, 1280, 720, "08171f")
	cover = picture(base, ART[0], 0, 0, 1280, 720)
	cover.material = ShaderMaterial.new()
	cover.material.shader = preload("res://Horizonte291.gdshader")
	glow = panel(base, 0, 0, 1280, 720, "06121a00")
	for j in 3:
		var slash = panel(base, 60 + 9 * j, 31 + (2 - j) * 5, 5, 21 + j * 5, "ffbe6f")
		slash.rotation = 0.38
	condensed(base, "LA RUPTURA", 96, 19, 248, 52, 31, "faf7e9")
	text(base, "0.13", 263, 25, 65, 42, 14, "e4be86", true)
	panel(base, 54, 88, 1172, 1, "cee3df42")
	alias_name = button(base, "Mi perfil", 685, 24, 179, 43, open_profile)
	button(base, "LAN cooperativa", 873, 24, 164, 43, open_lan)
	button(base, "Ajustes    F8", 1046, 24, 129, 43, g.quality.open)
	button(base, "×", 1184, 24, 42, 43, func(): get_tree().quit(), false, 23).tooltip_text = "Salir del juego"
	tag = panel(base, 56, 147, 34, 3, ACC[0])
	chapter = text(base, "", 104, 128, 510, 40, 15, ACC[0], true)
	headline = condensed(base, "", 51, 164, 830, 104, 76, "fff9eb")
	detail = text(base, "", 57, 281, 656, 74, 20, "d3dfdf")
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action = button(base, "", 56, 377, 261, 56, primary_action, true, 18)
	alt = button(base, "", 329, 377, 201, 56, secondary_action, false, 17)
	join05 = button(base, "Unirme a sala", 542, 377, 230, 56, join_direct05, false, 18)
	extra05 = button(base, "Torneos y estadísticas", 785, 377, 263, 56, show_cups, false, 17)
	express = button(base, "Crear 2 vs 2 exprés    ›", 56, 446, 261, 48, g.war.start_cup, false, 17)
	cup297 = button(base, "Copa Rivalidad    ›", 329, 446, 201, 48, g.rival.start, false, 17)
	hist297 = button(base, "Historial", 542, 446, 143, 48, g.rival.ui.open, false, 16)
	g.liga.quick_button = button(base, "Rápida    /    3 victorias", 697, 446, 219, 48, g.liga.quick, false, 16)
	g.liga.history_btn = button(base, "Rangos y duelos", 928, 446, 197, 48, g.liga.show_board, false, 16)
	express_info = text(base, "2 vs 2", 1139, 446, 90, 48, 15, "b2f7ec", true)
	g.noche.buttons(self)
	relocate(level, base, 56, 447, 215, 37)
	relocate(classic, base, 289, 448, 195, 36)
	classic.add_theme_color_override("font_color", Color("d6e2e1"))
	for j in 4:
		var x = 56 + 296 * ORDEN.find(j)
		var b = button(base, "", x, 522, 280, 112, choose.bind(j))
		picture(b, TILE[j], 1, 1, 84, 110)
		var t = panel(b, 0, 0, 280, 4, ACC[j])
		var small = text(b, NAME[j].to_upper(), 97, 22, 180, 26, 13, ACC[j], true)
		var big = condensed(b, SERIES[j], 96, 46, 182, 39, 22, "fff8ee")
		marks.append([b, t, small, big])
		b.mouse_entered.connect(hover.bind(j, true))
		b.mouse_exited.connect(hover.bind(j, false))
	panel(base, 56, 663, 1168, 1, "d3edee38")
	text(base, "01 — 04     /     Cambiar de modo con las flechas", 56, 670, 520, 38, 14, "a4bcbe")
	button(base, "Armas y práctica", 1036, 670, 188, 36, g.train, false, 14)
	relocate(u.status, base, 501, 670, 517, 38)
	u.status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	u.status.text = "En red, usen la misma edición 0.13 en todos los equipos."
	resume = resume_button(false, 351)
	resume_net = resume_button(true, 422)
	make_lan()
	make_profile()
	update_name()
	choose(3)
func resume_button(net, y):
	var state = g.diary.read_slot(net)
	if state.is_empty(): return null
	var b = button(base, "", 865, y, 359, 62, g.continue10.bind(net))
	panel(b, 0, 0, 3, 62, "ffbf70")
	text(b, "REANUDAR EN LAN" if net else "CONTINUAR", 19, 5, 290, 21, 12, "f8c681", true)
	text(b, g.diary.title(state), 18, 24, 307, 31, 18, "ffffff", true)
	text(b, "›", 312, 2, 38, 54, 28, "f9c783", true, 1)
	return b
func hover(j, yes):
	marks[j][1].color.a = 1.0 if yes or mode == j else 0.09
func choose(k):
	if not headline: return
	mode = k
	var ink = Color(ACC[mode])
	chapter.text = ["C A M P A Ñ A     /     1 A 4 JUGADORES", "S U P E R V I V E N C I A     /     1 A 4 JUGADORES", "C O M P E T I T I V O     /     1 A 10 JUGADORES", "H I S T O R I A   Y   S U P E R V I V E N C I A     /     1 A 4 JUGADORES"][k]
	headline.text = SERIES[k].to_upper()
	chapter.add_theme_color_override("font_color", ink)
	tag.color = ink
	detail.text = ["Once años después del último convoy, alguien sigue\ntocando la campana. Encuentra la cápsula 312.", "Construye en Valle Cero y responde a las llamadas de\nArca y Ruptura. Evacúa o quédate a vivir en el valle.", "Cinco modos y ocho mapas. Elige tu equipo, invita\na tus amigos o completa la sala con bots.", "El Consejo los envió a salvar su mundo. Exploren, fabriquen,\naguanten la noche y vuelvan al tren.   NIVEL 1: BOSQUE ROJO"][k]
	action.text = ["Jugar campaña     ›", "Explorar el valle     ›", "Configurar partida     ›", "Jugar solo     ›"][k]
	action.add_theme_stylebox_override("normal", u.style(ink))
	action.add_theme_stylebox_override("hover", u.style(ink.lightened(0.22)))
	alt.text = ["Campaña LAN", "Ver controles", "Campo de tiro", "Jugar en LAN"][k]
	cover.texture = load(ART[k])
	cover.material.set_shader_parameter("tint", 0.32 if k else 0.0)
	if mix: mix.kill()
	glow.color.a = 0.36
	mix = create_tween()
	mix.tween_property(glow, "color:a", 0.0, 0.32)
	join05.visible = k == 2
	extra05.visible = k == 2
	show_cups(false)
	g.noche.show_buttons(k == 1)
	level.visible = k == 0
	classic.visible = k == 0
	for b in [resume, resume_net]:
		if b: b.visible = k == 0
	for j in 4:
		marks[j][0].add_theme_stylebox_override("normal", u.style(Color("1c3b45" if j == mode else "0e222bf2")))
		marks[j][3].modulate.a = 1.0 if j == mode else 0.8
		hover(j, false)
func join_direct05():
	g.sala.menu.open()
	g.sala.menu.config05.show_dialog(0)
func show_cups(toggle = true):
	var visible05 = toggle and not express.visible and mode == 2
	for b in [express, cup297, hist297, g.liga.quick_button, g.liga.history_btn, express_info]: b.visible = visible05
	if g.golpe.trigger: g.golpe.trigger.visible = visible05
	extra05.text = "Ocultar torneos" if visible05 else "Torneos y estadísticas"
func primary_action():
	if g.mode != "menu": return
	match mode:
		0: g.ecos.show_menu(false)
		1: g.wild.view.open()
		2: g.sala.menu.open()
		3: g.tren.abrir(false)
func secondary_action():
	if g.mode != "menu": return
	if mode == 0: g.ecos.show_menu(true)
	if mode == 1:
		options.move_to_front()
		options.show()
	if mode == 2: g.war.training()
	if mode == 3: g.tren.abrir(true)
func open_lan():
	if g.mode != "menu": return
	u.status.text = "Todos deben usar 0.13."
	lan.show()
	u.address.grab_focus()
	u.address.select_all()
func make_lan():
	lan = panel(self, 0, 0, 1280, 720, "020b11da")
	lan.mouse_filter = Control.MOUSE_FILTER_STOP
	var b = panel(lan, 335, 160, 610, 394, "0c2029")
	panel(b, 0, 0, 610, 3, "84dad8")
	text(b, "RED LOCAL     /     0.13", 41, 29, 450, 38, 15, "83dbd9", true)
	condensed(b, "Unirme a la patrulla", 39, 66, 511, 65, 45, "fff7ee")
	text(b, "Escribe la IPv4 de la sala o usa la última y pulsa Enter.", 41, 132, 540, 38, 16, "bed5d6")
	relocate(u.address, b, 41, 200, 330, 52)
	var previous = str(g.quality.cfg.get_value("lan293", "ultima_ip", ""))
	if previous.is_valid_ip_address() and not previous.contains(":"): u.address.text = previous
	u.address.text_submitted.connect(func(_ip): g.join())
	var connect_b = button(b, "Unirme    ›", 381, 200, 186, 52, g.join, true)
	u.buttons.append(connect_b)
	status = text(b, "", 41, 258, 532, 48, 15, "f6cb8d")
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(b, "Volver", 41, 317, 139, 44, close_lan)
	lan.hide()
	options = panel(self, 0, 0, 1280, 720, "041018ea")
	options.mouse_filter = Control.MOUSE_FILTER_STOP
	b = panel(options, 280, 98, 720, 518, "0c232b")
	panel(b, 0, 0, 720, 3, "94e3ae")
	condensed(b, "Primera noche", 42, 24, 575, 63, 43, "f4f2e7")
	var guide = [["E    /    O", "Interactuar o abrir la radio de encargos"], ["M", "Consultar el mapa de Valle Cero"], ["H   /   J", "Comer o beber"], ["Q", "Usar un botiquín"], ["Ctrl", "Agacharte y evitar que te detecten"], ["F9", "Guardar el mundo si eres el anfitrión"]]
	for j in guide.size():
		text(b, guide[j][0], 45, 102 + j * 49, 104, 46, 17, "9bdfb2", true)
		text(b, guide[j][1], 161, 102 + j * 49, 531, 46, 17, "e3edee")
	button(b, "Volver", 43, 432, 132, 47, options.hide)
	button(b, "Explorar el valle   ›", 395, 432, 275, 47, func(): options.hide(); g.wild.view.open(), true)
	options.hide()
func close_lan():
	if g.mode == "connecting": g.leave()
	else: lan.hide()
func update_name():
	var s = g.record23
	alias_name.text = "Mi perfil     ›" if s.nick.text.strip_edges() == "" else s.clean(s.nick.text, 9) + "     ›"
func _process(dt):
	if not is_visible_in_tree(): return
	if lan.visible: status.text = u.status.text
	if base.is_visible_in_tree() and not profile.visible and not (g.tren.menu.visible or g.ecos.menu.visible or g.wild.view.menu.visible or g.war.menu.visible or lan.visible or options.visible):
		var x = get_viewport().get_mouse_position().x / 640.0 - 1.0
		cover.material.set_shader_parameter("shift", clampf(x, -1.0, 1.0))
	if viewing and stage:
		if not profile.visible or g.record23.window.visible or g.quality.root_panel.visible:
			stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
		else:
			counter += dt
			if counter > 0.05:
				counter = 0.0
				stage.render_target_update_mode = SubViewport.UPDATE_ONCE
func handle(ev):
	if g.mode not in ["menu", "connecting"] or not is_visible_in_tree(): return false
	if not (ev is InputEventKey and ev.pressed and not ev.echo): return false
	if g.quality.root_panel.visible: return false
	if g.golpe.menu and g.golpe.menu.visible:
		if ev.keycode == KEY_ESCAPE: g.golpe.menu.hide()
		return true
	if g.liga.board.visible:
		if ev.keycode == KEY_ESCAPE:
			if g.balance.panel.visible: g.balance.panel.hide()
			else: g.liga.board.hide()
		return true
	if g.rival.ui.history.visible:
		if ev.keycode == KEY_ESCAPE: g.rival.ui.history.hide(); return true
		return false
	if g.record23.window.visible:
		if ev.keycode == KEY_ESCAPE: g.record23.window.hide(); return true
		return false
	if g.tren.menu.visible or g.wild.view.menu.visible or g.war.menu.visible or g.maps25.box.visible or g.ecos.menu.visible: return false
	if ev.keycode == KEY_ESCAPE:
		if profile.visible: close_profile(); return true
		if lan.visible: close_lan(); return true
		if options.visible: options.hide(); return true
	if lan.visible or profile.visible or options.visible: return false
	if ev.keycode in [KEY_LEFT, KEY_RIGHT]:
		choose(ORDEN[posmod(ORDEN.find(mode) + (1 if ev.keycode == KEY_RIGHT else -1), 4)])
		get_viewport().set_input_as_handled()
		return true
	return false

func make_profile():
	profile = panel(self, 0, 0, 1280, 720, "04111a")
	profile.mouse_filter = Control.MOUSE_FILTER_STOP
	panel(profile, 54, 93, 1172, 1, "45626a")
	condensed(profile, "MI BRIGADA", 54, 17, 520, 65, 42, "f1f4eb")
	text(profile, "IDENTIDAD     /     0.13", 329, 30, 414, 44, 15, "ffcd8a", true)
	button(profile, "Volver", 1085, 25, 141, 43, close_profile)
	var r = g.record23
	text(profile, "NOMBRE", 56, 118, 366, 32, 14, "93cecf", true)
	text(profile, "CLAN", 429, 118, 165, 32, 14, "93cecf", true)
	relocate(r.nick, profile, 56, 155, 356, 48)
	relocate(r.clan, profile, 429, 155, 204, 48)
	relocate(r.stats, profile, 57, 217, 590, 90)
	relocate(r.access, profile, 56, 322, 577, 44)
	text(profile, "UNIFORME DE CAMPAÑA Y SUPERVIVENCIA", 56, 395, 565, 35, 15, "93cecf", true)
	for j in 6:
		var x = 56 + (j % 3) * 196
		var b = button(profile, ARMOR[j], x, 430 + int(j / 3) * 45, 184, 39, select_suit.bind(j), false, 15)
		panel(b, 0, 0, 184, 3, TONE[j])
		variants.append(b)
	text(profile, "Retícula", 56, 528, 112, 43, 16, "e2e9ea", true)
	cross = OptionButton.new()
	cross.position = Vector2(153, 528)
	cross.size = Vector2(169, 43)
	cross.add_theme_font_size_override("font_size", 16)
	for opt in ["Dinámica", "Punto", "Clásica"]: cross.add_item(opt)
	profile.add_child(cross)
	shake = CheckBox.new()
	shake.text = "Movimiento reducido"
	shake.position = Vector2(348, 530)
	shake.size = Vector2(293, 40)
	shake.add_theme_font_size_override("font_size", 16)
	profile.add_child(shake)
	button(profile, "Guardar perfil    ›", 56, 613, 271, 54, save_profile, true, 18)
	text(profile, "El combate por equipos conserva\nlos colores de cada facción.", 351, 611, 316, 59, 15, "a9c4c8")
	var box = panel(profile, 689, 115, 537, 552, "102836")
	panel(box, 0, 0, 537, 3, "81cccd")
	text(box, "VISTA PREVIA     /     EQUIPO", 26, 13, 398, 47, 14, "9dced0", true)
	portrait = picture(box, "", 20, 57, 497, 421)
	portrait.stretch_mode = TextureRect.STRETCH_SCALE
	next_id = condensed(box, "", 164, 472, 224, 61, 34, "faf3de")
	next_id.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(box, "‹", 28, 479, 68, 43, rotate_model.bind(-1), false, 22)
	button(box, "›", 441, 479, 68, 43, rotate_model.bind(1), false, 22)
	profile.hide()
func save_profile():
	palette = suit
	g.suits291[0] = palette
	pref = null
	g.quality.cfg.set_value("identidad", "traje", palette)
	g.quality.cfg.set_value("identidad", "mira", cross.selected)
	g.quality.cfg.set_value("identidad", "movimiento", shake.button_pressed)
	if not g.in_test: g.quality.write()
	g.record23.remember()
	u.status.text = "Perfil guardado    /    " + ARMOR[suit]
	close_profile()
func open_profile():
	if g.mode != "menu": return
	profile.show()
	viewing = true
	cross.select(clampi(g.quality.cfg.get_value("identidad", "mira", 0), 0, 2))
	shake.button_pressed = g.quality.cfg.get_value("identidad", "movimiento", false)
	if not stage:
		stage = SubViewport.new()
		stage.size = Vector2i(497, 421)
		stage.own_world_3d = true
		stage.transparent_bg = true
		stage.render_target_update_mode = SubViewport.UPDATE_ONCE
		profile.add_child(stage)
		portrait.texture = stage.get_texture()
		var camera = Camera3D.new()
		stage.add_child(camera)
		camera.position = Vector3(0, 1.39, 3.38)
		camera.look_at(Vector3(0, 0.978, 0))
		camera.fov = 38.0
		for j in 3:
			var l = DirectionalLight3D.new()
			l.light_color = Color(["fff3d5", "67c7ff", "ffa978"][j])
			l.light_energy = [1.16, 0.78, 1.3][j]
			l.rotation_degrees = Vector3([-32, -17, -5][j], [34, -57, 148][j], 0)
			stage.add_child(l)
	hero_angle = PI - .35
	select_suit(palette)
func rotate_model(signum):
	hero_angle += signum * 0.61
	mannequin.rotation.y = hero_angle
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
func close_profile():
	profile.hide()
	viewing = false
	if stage:
		portrait.texture = null
		stage.queue_free()
		stage = null
		mannequin = null
	var r = g.record23
	r.nick.text = r.career.get_value("local", "nick", "")
	r.clan.text = r.career.get_value("local", "clan", "")
	r.refresh("")
	update_name()
func select_suit(n):
	suit = n
	if mannequin: mannequin.queue_free()
	mannequin = preload("res://Figura.gd").new()
	stage.add_child(mannequin)
	mannequin.dress({ }, 3, 0, TONE[n])
	mannequin.set_process(false)
	mannequin.rotation.y = hero_angle
	mannequin.weapon.hide()
	mannequin.support.active = false
	mannequin.pose("Idle_FoldArms")
	mannequin.anim.advance(0.6)
	uniform(mannequin, n)
	mannequin.gear292(n, g.bench292.presets[11])
	next_id.text = ARMOR[n].to_upper()
	next_id.add_theme_color_override("font_color", Color(TONE[n]))
	for i in variants.size():
		variants[i].add_theme_stylebox_override("normal", u.style(Color(TONE[n]).darkened(0.58) if n == i else Color("142632")))
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
static func uniform(model, n):
	if n >= 4:
		model.disfraz(["soldado", "centinela"][n - 4], TONE[n])
		return
	var body = model.bones.get_node("SuperHero_Male").material_override
	body.set_shader_parameter("cloth", Color(BODY[n]))
	var armor = model.bones.get_node("Arca").material_override
	armor.set_shader_parameter("uniforme", true)
	armor.set_shader_parameter("accent", Color(TONE[n]))
	armor.set_shader_parameter("trama", n + 1)
	model.harness(n)
	var kit = BoneAttachment3D.new()
	kit.bone_name = "spine_03"
	model.bones.add_child(kit)
	match n:
		0:
			for s in [-1, 1]:
				model.tube(kit, Vector3(s * 0.111, -.16, -.214), Vector3(s * 0.111, 0.13, -.214), 0.047, 0.046, "304758")
				model.tube(kit, Vector3(s * 0.111, 0.1, -.214), Vector3(s * 0.111, 0.126, -.214), 0.048, 0.048, TONE[n])
		1:
			for i in 5:
				var q = Vector3(-.17 + i * 0.068, 0.17 - i * 0.052, 0.175)
				model.tube(kit, q, q + Vector3(0.04, 0.053, 0.01), 0.025, 0.019, "dfb16f")
		2:
			for j in 3:
				model.tube(kit, Vector3(-.158, 0.146 - j * 0.054, 0.171), Vector3(0.158, 0.146 - j * 0.054, 0.171), 0.024, 0.024, "7a568e")
		3:
			for j in 4:
				model.tube(kit, Vector3(-.15 + j * 0.1, 0.07, 0.179), Vector3(-.15 + j * 0.1, -.094, 0.193), 0.047, 0.047, "485c34")
				model.tube(kit, Vector3(-.15 + j * 0.1, 0.03, 0.179), Vector3(-.15 + j * 0.1, 0.061, 0.179), 0.048, 0.048, "9ba272")
	model.weld(kit, "291accesorio" + str(n))
