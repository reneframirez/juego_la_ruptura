extends "res://Panel.gd"
var page = Control.new()
var strip = Control.new()
var task
var prompt
var weapon
var marker
var compass = []
var roster
var clock
var choice = []
var selectors = []
var confirm
var quote
var subtitle
var status22
var fill22
var tip05
var loadbox
var mapname
var game
var meter
var effort
var low
var tab
var story
var card
var rail
var state_line
var action_line
var guard
var plano
var orders
var guard_name
var health_bar
func setup(g):
	game = g
	super.setup(g)
	for child in menu.get_children():
		if child is Label:
			if child.text.begins_with("Campo"): child.text = "Campaña    /    Diez capítulos"
			if child.text.begins_with("ESTACIÓN") or child.text.contains("0.6.1"): child.text = "E C O S   D E   L A   R U P T U R A    /    0 . 6 . 1"
		if child is Button and child.text == "Volver a campaña":
			child.text = "Armas y guerra"
			for c in child.pressed.get_connections(): child.pressed.disconnect(c.callable)
			child.pressed.connect(game.train)
	var level = OptionButton.new()
	level.position = Vector2(52, 211)
	level.size = Vector2(191, 36)
	for text in ["Explorador", "Superviviente", "Veterano", "Pesadilla"]: level.add_item(text)
	level.select(1)
	level.tooltip_text = "Dificultad de campaña. Veterano y Pesadilla reinician la ronda si cae todo el grupo."
	level.item_selected.connect(func(i):
		game.expedition.difficulty = i
		game.veteran = i >= 2)
	menu.add_child(level)
	var ending = CheckBox.new()
	ending.text = "Final clásico"
	ending.position = Vector2(251, 213)
	ending.size = Vector2(167, 35)
	ending.tooltip_text = "Alternativa de campaña con ejércitos y cinco vidas. Desmárcala para jugar los diez capítulos de Ecos."
	ending.toggled.connect(func(active):
		game.classic = active
		buttons[1].text = "Campaña LAN    /    4" if active else "Campaña LAN    /    2 a 4")
	menu.add_child(ending)
	buttons[0].text = "Jugar campaña individual"
	buttons[1].text = "Campaña LAN    /    2 a 4"
	status.text = "Usen la 0.6.1 en la misma red local."
	status.position.y = 490
	status.size.y = 54
	for child in hud.get_children():
		if child is Label and child.text.begins_with("PISTOLA"): weapon = child
		if child is Label and child.text == "SALUD": child.text = "SALUD    +    KITS"
	for child in pause.get_children():
		if child is Label and child.text.begins_with("WASD"):
			child.text = "W ×2   Correr   •   Mayús ×2   Impulso   •   Alt   Esquiva\nClic   Disparar   •   Derecho   Apuntar   •   R   Recargar\nE   Usar   •   Q   Curar   •   F   Cargar golpe   •   Espacio   Trepar\n1–0 y −   Armas   •   Ctrl   Bajar / deslizar   •   F8   Ajustes\nM   Mapa   •   Tab   Equipo   •   Y   Granada   •   U   Luz\nF5 Filo  •  F6 Música  •  G Utilidad  •  Z X Asomarse"
			child.add_theme_font_size_override("font_size", 15)
	hud.add_child(strip)
	guard = panel(strip, Vector2(405, 111), Vector2(470, 48), INK)
	guard_name = label(guard, "", 0, 2, 470, 32, 18, PAPER, true, 1)
	health_bar = panel(guard, Vector2(8, 36), Vector2(454, 6), Color("ff7750"))
	guard.hide()
	orders = label(strip, "", 342, 106, 596, 35, 16, AMBER, true, 1)
	orders.add_theme_constant_override("outline_size", 5)
	orders.add_theme_color_override("font_outline_color", Color("081821"))
	orders.hide()
	rail = panel(strip, Vector2(378, 24), Vector2(524, 78), Color.TRANSPARENT)
	strip.move_child(rail, 0)
	net.reparent(strip)
	net.position = Vector2(380, 62)
	net.size = Vector2(520, 32)
	net.add_theme_font_size_override("font_size", 16)
	for i in 8:
		compass.append(label(strip, ["N", "NE", "E", "SE", "S", "SO", "O", "NO"][i], 0, 28, 38, 28, 15, GRAY, true, 1))
	marker = label(strip, "◆", 0, 25, 24, 35, 21, AMBER, true, 1)
	panel(strip, Vector2(639, 25), Vector2(2, 7), PAPER)
	task = label(strip, "", 200, 486, 880, 34, 18, AMBER, true, 1)
	prompt = label(strip, "", 215, 524, 850, 42, 20, PAPER, true, 1)
	card = panel(strip, Vector2(250, 615), Vector2(780, 69), Color("040d14a1"))
	subtitle = label(strip, "", 260, 612, 760, 74, 17, PAPER, false, 1)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab = label(strip, "", 400, 249, 480, 185, 20, PAPER, true, 1)
	tab.add_theme_stylebox_override("normal", style(INK))
	tab.hide()
	for l in [task, prompt, marker]:
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_outline_color", Color("09151c"))
	title.add_theme_font_size_override("font_size", 14)
	score.add_theme_font_size_override("font_size", 19)
	hint.add_theme_font_size_override("font_size", 15)
	ammo.add_theme_font_size_override("font_size", 24)
	notice.add_theme_font_size_override("font_size", 22)
	panel(strip, Vector2(29, 587), Vector2(195, 6), INK)
	meter = panel(strip, Vector2(29, 587), Vector2(195, 6), Color("78ded4"))
	effort = label(strip, "", 29, 552, 220, 30, 15, AMBER, true)
	effort.add_theme_constant_override("outline_size", 5)
	effort.add_theme_color_override("font_outline_color", INK)
	plano = preload("res://Plano.gd").new()
	plano.game = g
	plano.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(plano)
	plano.hide()
	add_child(page)
	page.hide()
	move_child(pause, -1)
	loadbox = panel(self, Vector2.ZERO, Vector2(1280, 720), Color("0b1b23"))
	var view = TextureRect.new()
	view.texture = preload("res://Umbral10.jpg")
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	view.size = Vector2(1280, 720)
	view.modulate = Color(0.32, 0.39, 0.45)
	loadbox.add_child(view)
	panel(loadbox, Vector2(567, 268), Vector2(146, 2), AMBER)
	mapname = label(loadbox, "", 0, 280, 1280, 65, 33, PAPER, true, 1)
	status22 = label(loadbox, "Preparando la partida…", 0, 365, 1280, 36, 18, AMBER, false, 1)
	panel(loadbox, Vector2(404, 420), Vector2(472, 4), Color("1b3c46"))
	tip05 = label(loadbox, "", 55, 506, 1170, 62, 18, PAPER, false, 1)
	fill22 = panel(loadbox, Vector2(404, 420), Vector2(1, 4), AMBER)
	loadbox.hide()
func draw_page(phase):
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()
	page.show()
	choice.clear()
	var bg = TextureRect.new()
	bg.texture = load("res://ValleGris.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.size = Vector2(1280, 720)
	page.add_child(bg)
	selectors.clear()
	if phase == 6 and game.ecos.active:
		game.ecos.final_card(bg)
		return
	if phase == 6:
		bg.texture = load("res://Destinos.jpg")
		bg.stretch_mode = TextureRect.STRETCH_SCALE
		bg.size = Vector2(1312, 738)
		bg.position = Vector2(-8 if game.victor == 0 else -664, -9)
		var panel_bg = panel(page, Vector2(648, 0), Vector2(632, 720), Color("07151c"))
		var finale_color = Color("7ce4ef" if game.victor == 0 else "ffb160")
		panel(panel_bg, Vector2.ZERO, Vector2(3, 720), finale_color)
		label(page, "E P Í L O G O    /    " + ("A R C A" if game.victor == 0 else "R U P T U R A"), 711, 61, 535, 31, 15, finale_color, true)
		label(page, "Otro invierno" if game.victor == 0 else "El primer amanecer", 707, 98, 556, 70, 40, PAPER, true)
		quote = label(page, "", 711, 168, 500, 153, 18, GRAY)
		quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel(page, Vector2(711, 336), Vector2(470, 2), finale_color)
		state_line = label(page, "", 711, 346, 526, 49, 17, finale_color, true)
		roster = label(page, "", 711, 403, 519, 153, 19, PAPER)
		button(page, "Volver al valle", 711, 599, 231, game.leave)
		if game.mode != "client": button(page, "Duelo extra  2 vs 2", 955, 599, 256, game.replay20, true)
		else: label(page, "El anfitrión puede iniciar otro duelo", 960, 583, 300, 77, 15, AMBER, true, 1)
		return
	if phase == 3:
		bg.texture = load("res://Concilio.png")
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.material = ShaderMaterial.new()
		bg.material.shader = preload("res://Umbral.gdshader")
		label(page, "P R Á C T I C A    /    0 3" if game.practice else "A N D É N    0 4     /     L A    R U P T U R A", 0, 18, 1280, 27, 14, AMBER, true, 1)
		label(page, "Elige tu campo de tiro" if game.practice else "¿A quién vas a proteger?", 0, 44, 1280, 50, 34, PAPER, true, 1)
		for i in 2:
			var x = 640 * i
			var col = Color("80efff" if i == 0 else "ffc176")
			var desc = ["El escudo resiste. Los 312 siguen dormidos.", "Las cápsulas se abren. La tormenta cruza la presa."][i]
			if game.practice: desc = "Prueba las armas y practica sin recibir daño."
			label(page, ["A R C A", "R U P T U R A"][i], x, 345, 640, 51, 35, col, true, 1)
			label(page, desc, x, 398, 640, 33, 18, PAPER, true, 1)
			label(page, ["Custodios, tiradores y médicos", "Guerreros, arqueros y hechiceros"][i] if game.classic else ["Bastión de Arca   /   Restablece el escudo", "Fortaleza   /   Libera las cápsulas"][i], x, 431, 640, 24, 16, GRAY, false, 1)
			panel(page, Vector2(x + 188, 469), Vector2(264, 2), col)
			var pick = button(page, "Elegir", x + 188, 471, 264, game.order.bind(21 + i))
			pick.add_theme_stylebox_override("normal", style(Color("104352" if i == 0 else "663723")))
			pick.add_theme_stylebox_override("hover", style(Color("196e83" if i == 0 else "96542e")))
			selectors.append(pick)
			choice.append(label(page, "", x, 525, 640, 37, 18, col, true, 1))
		state_line = label(page, "", 20, 571, 1240, 39, 17, PAPER, false, 1)
		confirm = button(page, "Confirmar", 513, 625, 254, game.order.bind(23), true)
		button(page, "Volver al inicio", 35, 625, 195, game.leave)
		return
	panel(page, Vector2.ZERO, Vector2(1280, 720), Color("07151cde"))
	label(page, "L A   R U P T U R A     /     V A L L E   G R I S", 0, 46, 1280, 26, 14, AMBER, true, 1)
	var heading = { 0: "Valle Cero   /   Supervivencia" if game.wild.active else ((("Copa Rivalidad" if game.rival.on else "2 vs 2 exprés") if game.war.cup >= 0 else "Duelo LAN") if game.duel.enabled else "La expedición"), 3: "Dos maneras de salvar el valle", 6: "El destino del núcleo" }
	label(page, "Práctica libre" if phase == 3 and game.practice else heading[phase], 0, 85, 1280, 64, 42, PAPER, true, 1)
	quote = label(page, "", 112, 150, 1056, 78, 19, GRAY, false, 1)
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if phase == 0:
		quote.text = "Una niña transmite desde una presa abandonada. Reúnan los tres fragmentos y averigüen quién sigue vivo allí abajo."
		roster = label(page, "", 200, 243, 880, 152, 23, PAPER, true, 1)
		confirm = button(page, "Empezar expedición", 466, 535, 348, game.order.bind(25), true)
	else:
		roster = label(page, "", 200, 244, 880, 190, 24, PAPER, true, 1)
		button(page, "Volver al inicio", 466, 535, 348, game.leave, true)
	state_line = label(page, "", 67, 472, 1146, 50, 17, AMBER, true, 1)
	if phase != 6: button(page, "Salir de la partida", 520, 625, 240, game.leave)
func orient(yaw, vec, txt):
	var a = atan2(vec.x, -vec.z)
	var diff = wrapf(a + yaw, -PI, PI)
	for i in 8:
		var x = wrapf(i * PI / 4 + yaw, -PI, PI) * 141
		compass[i].visible = abs(x) < 233 and abs(x - clampf(diff * 141, -242, 242)) > 21
		compass[i].position.x = 621 + x
	marker.position.x = 628 + clampf(diff * 141, -242, 242)
	marker.text = "◆" if abs(diff) < 1.72 else ("◀" if diff < 0 else "▶")
	net.text = txt + "   ·   %d m" % roundi(vec.length())

var life10
var context10
var cue10
var end10
func home10():
	for l in compass + [subtitle, title, score, hint, hp, ammo, weapon]:
		l.add_theme_color_override("font_outline_color", Color("061017e8"))
		l.add_theme_constant_override("outline_size", 4)
	for j in 23:
		var tick = panel(rail, Vector2(20 + j * 22, 35), Vector2(1, 6 if j % 2 == 1 else 3), Color("faf2dc8b"))
		if j == 11: tick.hide()
	rail.position.y = 22
	panel(strip, Vector2(46, 679), Vector2(163, 4), Color("ffffff38"))
	life10 = panel(strip, Vector2(46, 679), Vector2(163, 4), Color("84e4bf"))
	hint.add_theme_font_size_override("font_size", 15)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cue10 = label(strip, "", 335, 444, 610, 33, 16, AMBER, true, 1)
	cue10.add_theme_color_override("font_outline_color", Color("041012"))
	cue10.add_theme_constant_override("outline_size", 5)
	end10 = label(pause, "", 235, 642, 810, 50, 15, GRAY, true, 1)
	context10 = label(strip, "", 900, 112, 347, 122, 15, PAPER, true, 2)
	context10.add_theme_constant_override("outline_size", 5)
	context10.add_theme_color_override("font_outline_color", Color("061219"))
	for lan in [false, true]:
		var d = game.diary.read_slot(lan)
		if d.is_empty(): continue
		var b = button(menu, ("Reanudar LAN" if lan else "Continuar") + "    ·    " + game.diary.title(d), 54 if not lan else 440, 667, 362, game.continue10.bind(lan))
		b.add_theme_color_override("font_color", AMBER)
		buttons.append(b)
func trim10(p):
	life10.size.x = clampf(float(p.hp) / game.VIDA, 0.0, 1.0) * 163.0
	life10.color = Color("ff7657" if p.hp < 65 else "8ce3c2")
	hint.visible = game.stage_time < 12 or tab.visible or game.phase == 4
	var members = PackedStringArray()
	if game.mode != "solo":
		for o in game.peers.values():
			if o.slot != game.slot and (game.phase < 4 or not game.war.enemy(o.slot, game.slot)):
				members.append(game.NAMES[o.slot] + (("    ·  CAÍDO" if game.duel.enabled else "    +  AUXILIO") if o.dead > 0 else "    " + str(o.hp) + " HP"))
	context10.text = "\n".join(members)
	if pause.visible and game.duel.enabled and game.war.rule >= 4:
		end10.text = game.war.TITLES[game.war.rule] + "    /    " + game.maps25.NAMES[game.maps25.current]
	elif pause.visible and game.duel.enabled:
		end10.text = "Toca la bandera rival y vuelve a casa    ·    V / B   Marcar rutas    ·    G   Humo" if game.duel.flag.rules else "V / B   Marcar A o B      ·      G   Humo      ·      E   Activar o estabilizar"
	elif pause.visible:
		end10.text = "Punto de control   /   " + game.diary.stamp if game.diary.stamp != "" else ("El anfitrión conserva la partida" if game.mode == "client" else "Se guarda al recoger fragmentos y al entrar al metro, las bases y la guerra." if game.diary.active else "Práctica sin guardado")
