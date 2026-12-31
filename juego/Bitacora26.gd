extends RefCounted
var s
var g
var u
var bag
var end
var report
var vitals
var meter = []
var selected = -1
var menu
var banner
var focus = 0
var fallen
var info
func setup(owner):
	s = owner
	g = s.g
	u = g.ui
	var card = u.panel(u.menu, Vector2(447, 393), Vector2(316, 267), Color("081915ef"))
	u.panel(card, Vector2.ZERO, Vector2(316, 4), Color("94e8b7"))
	u.label(card, "SUPERVIVENCIA     /     01 — 04", 20, 14, 284, 25, 14, Color("94e8b7"), true)
	u.label(card, "Tierra de Nadie", 19, 46, 285, 51, 30, u.PAPER, true)
	u.label(card, "Supervivencia zombi\nMundo abierto   ·   1 a 4 jugadores", 20, 102, 290, 66, 16, u.GRAY)
	var entry = u.button(card, "Explorar el valle    ›", 20, 190, 276, open)
	entry.add_theme_color_override("font_color", Color("b5f3ca"))
	u.buttons.append(entry)
	menu = u.panel(u.menu, Vector2.ZERO, Vector2(1280, 720), Color("071519"))
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	banner = TextureRect.new()
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	banner.size = Vector2(1280, 720)
	menu.add_child(banner)
	u.panel(menu, Vector2.ZERO, Vector2(1280, 720), Color("06151c67"))
	menu.hide()
	vitals = u.panel(u.strip, Vector2(29, 109), Vector2(236, 83), Color("06171bcf"))
	for i in 2:
		var y = 6 + i * 35
		u.label(vitals, ["COMIDA    H", "AGUA        J"][i], 13, y, 108, 24, 13, u.PAPER, true)
		u.panel(vitals, Vector2(13, y + 24), Vector2(210, 4), Color("435158"))
		meter.append([u.panel(vitals, Vector2(13, y + 24), Vector2(210, 4), Color("f6bc6c" if not i else "69dfeb")), u.label(vitals, "", 107, y, 116, 24, 14, u.PAPER, true, 2)])
	vitals.hide()
	bag = u.panel(u.strip, Vector2(306, 183), Vector2(668, 352), Color("061620f5"))
	u.panel(bag, Vector2.ZERO, Vector2(668, 3), u.AMBER)
	u.label(bag, "MOCHILA     /     VALLE CERO", 31, 15, 591, 38, 19, u.AMBER, true)
	info = u.label(bag, "", 31, 63, 609, 270, 16, u.PAPER)
	bag.hide()
	end = u.panel(u.hud, Vector2.ZERO, Vector2(1280, 720), Color("071619eb"))
	u.label(end, "E V A C U A C I Ó N     /     V A L L E   C E R O", 0, 121, 1280, 43, 16, u.AMBER, true, 1)
	u.label(end, "Volvimos juntos", 0, 180, 1280, 87, 55, u.PAPER, true, 1)
	report = u.label(end, "", 0, 278, 1280, 205, 22, u.GRAY, true, 1)
	u.button(end, "Volver al inicio", 509, 556, 262, g.leave, true)
	end.hide()
func open():
	if not banner.texture:
		var path = "res://valle/portada.jpg"
		banner.texture = load(path) if ResourceLoader.exists(path) else load("res://Umbral10.jpg")
	s.t.ui.config_show()
	menu.move_to_front()
	menu.show()
func reset():
	menu.hide()
	end.hide()
	vitals.visible = not g.noche.on
	selected = -1
	fallen = Label3D.new()
	g.arena.add_child(fallen)
	fallen.text = "◇  TU MOCHILA"
	fallen.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	fallen.pixel_size = 0.007
	fallen.font_size = 34
	fallen.modulate = u.AMBER
	fallen.visibility_range_end = 35.0
	fallen.hide()
func hide():
	vitals.hide()
	bag.hide()
	end.hide()
func objective():
	if s.signal_time >= 90: return "Rescate disponible   ·   E en el helipuerto para terminar"
	if s.signal_time >= 0: return ("Mantén la señal" if s.defended else "Acércate a la antena a menos de 18 m") + "    ·    %d / 90 s" % int(s.signal_time)
	if s.parts == 7: return "Radio completa    ·    Pulsa E en la antena del norte"
	if g.stage_time < 15: return "Armero en la cabaña al noroeste   ·   M para orientarte"
	return "Reúne fusible, módulo y batería    ·    %d / 3" % s.count_parts()
func draw(p, dt):
	if s.rescued:
		if not end.visible:
			u.pause.hide()
			end.move_to_front()
			end.show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			var lines = ["Día %d    ·    %s    ·    %d lugares visitados de 9" % [s.day(), s.hour(), visited()], " "]
			for o in g.peers.values(): lines.append(g.NAMES[o.slot] + "     /     %d bajas     ·     %d de salud" % [o.kills, o.hp])
			report.text = "\n".join(lines)
		return
	var n = p.slot
	var b = s.packs[n]
	s.world.light(s.scaled())
	g.lamp.visible = g.lamps_on and p.dead <= 0
	var m = Input.is_physical_key_pressed(KEY_M) and not u.pause.visible
	u.plano.visible = m
	if m: u.plano.queue_redraw()
	u.tab.hide()
	u.trim10(p)
	bag.visible = false
	u.hint.visible = true
	u.hint.text = "M   Mapa     T   Destino     Tab   Mochila\nE   Usar     Q   Curar     U   Linterna"
	u.title.text = "DÍA %02d    /    %s    ·    %s" % [s.day(), s.hour(), "NOCHE" if s.night() else "VALLE CERO"]
	u.score.text = "%d bajas    ·    Radio %d/3" % [p.kills, s.count_parts()]
	for j in (0 if g.noche.on else 2):
		meter[j][0].size.x = b[j] * 2.1
		meter[j][1].text = "%d %%    × %d" % [ceili(b[j]), b[j + 2]]
		meter[j][1].modulate = Color("ff7251") if b[j] < 22.0 else Color.WHITE
	var idx = (7 if g.noche.on else s.priority(p)) if selected < 0 else selected
	u.orient(g.yaw, s.t.ui.location(idx) - p.body.position, ("◆  " if selected >= 0 else "") + s.t.ui.place_name(idx))
	var near = s.focus(p)
	u.prompt.text = ""
	if near >= 0:
		var t = int(s.world.data.boxes[near][2])
		u.prompt.text = "E    /    " + (["Guardar en el refugio", "Activar transmisión", "Pedir evacuación"][t - 10] if t >= 10 else "Recoger   ·   " + s.TYPES[t])
		if t == 11 and s.signal_time >= 0: u.prompt.text = "Transmisión completa" if s.signal_time >= 90 else "Mantén protegida la antena"
	if s.can_recover(p): u.prompt.text = "E   /   Recuperar mochila"
	for o in g.peers.values():
		if o.dead > 0 and s.close_to(p, o): u.prompt.text = "Q   /   Reanimar a " + g.NAMES[o.slot]
	if p.dead > 0:
		u.prompt.text = "Un compañero puede reanimarte con Q" if s.number > 1 else "Regresando al refugio"
	u.task.text = objective()
	if g.stage_time < 15.0 and p.body.position.distance_to(s.POS[7]) > 35.0: u.task.text = "Reúne las piezas de la radio   ·   M para orientarte"
	if b[0] <= 0.0 or b[1] <= 0.0: u.task.text = "Estás perdiendo salud   ·   " + ("H para comer" if b[0] <= 0.0 else "J para beber")
	u.subtitle.text = "B   Botiquín  (3)      N   Munición  (2)      V   Señuelo  (1)      ·      %d repuestos\nG   Dar provisiones      C   Señalar      F   Golpear      Y   Granada  × %d" % [b[4], g.grenades[n]]
	if u.pause.visible: u.end10.text = "Guarda con E en el refugio   /   " + (s.last_note if s.last_note else "Cada modo tiene su propio guardado")
	if bag.visible:
		var rows = ["H    Ración   × %d         J    Agua   × %d         Q    Botiquín   × %d" % [b[2], b[3], p.kit],
			"Repuestos   × %d       /       B    Curación (3)    N    Cargador (2)    V    Ruido (1)" % b[4],
			"Equipo    ·    G comparte una provisión con alguien cercano",
			"Radio    ·    " + "     ".join(pieces()),
			"Armas    ·    " + ", ".join(weapons(p))]
		for o in g.peers.values(): rows.append(g.NAMES[o.slot] + "     ·     %d salud      /      %d bajas" % [o.hp, o.kills])
		info.text = "\n".join(rows)
	if focus != s.stamps[n].size() + 100 * s.parts or g.tick % 24 == 0:
		focus = s.stamps[n].size() + 100 * s.parts
		for j in s.world.nodes.size(): s.world.nodes[j].visible = not s.owned(j, n)
	fallen.visible = not s.lost[n].is_empty()
	if fallen.visible: fallen.position = s.lost[n][0] + Vector3.UP * 1.33
	s.world.rods[0].visible = s.parts == 7 and s.signal_time < 90.0
	s.world.rods[1].visible = s.signal_time >= 90.0
func pieces():
	var names = []
	for i in 3: names.append(("✓ " if s.parts & (1 << i) else "– ") + s.TYPES[7 + i])
	return names
func weapons(p):
	var list = []
	for j in 11:
		if p.unlock & (1 << j): list.append(g.arsenal.KEYCAP[j])
	return list
func visited():
	var count = 0
	for j in 9: count += int(bool(s.reached & (1 << j)))
	return count
func chart(c, me):
	s.t.ui.chart(c, me)
