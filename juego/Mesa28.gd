extends RefCounted
const C = preload("res://Catalogo28.gd")
const Z = preload("res://Comarca28.gd")
const MINT = Color("8ce2b4")
const SAND = Color("ffbc68")
const NIGHT = Color("091c23f6")
const TEXT = Color("deebe8")
const FADE = Color("a6bcbc")
var t
var s
var g
var u
var panel
var content
var overlay
var opts = []
var resume = []
var page = 0
var tab = 0
var pick = -1
var build_id = -1
var last_preview
var turn = 0
var rise = 0
var prompt = []
var timer = 0.0
var report
var next = 0.0
var drag = -1
var zone = []
var actions = []
var icons = { }
var actual = []
var pin = null
var slot_text
var sub
func button(parent, txt, x, y, w, h, cb, accent = false, size = 16):
	var b = u.button(parent, txt, x, y, w, cb, accent)
	b.size.y = h
	b.add_theme_font_size_override("font_size", size)
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	return b
func line(parent, txt, x, y, w, h, size = 16, col = TEXT, bold = false):
	var n = u.label(parent, txt, x, y, w, h, size, col, bold)
	n.clip_text = true
	return n
func box(parent, x, y, w, h, color = NIGHT): return u.panel(parent, Vector2(x, y), Vector2(w, h), color)
func setup(owner):
	t = owner
	s = t.s
	g = t.g
	u = g.ui
	var m = s.view.menu
	overlay = box(m, 40, 28, 1200, 665, Color("07171eef"))
	box(overlay, 0, 0, 1200, 4, MINT)
	line(overlay, "L A   R U P T U R A     /     0 . 6 . 1      +      S U P E R V I V E N C I A", 29, 15, 830, 29, 14, MINT, true)
	line(overlay, "TIERRA DE NADIE", 27, 46, 645, 56, 40, TEXT, true)
	line(overlay, "1 km²    /    33 destinos    /    1 a 4 jugadores", 595, 62, 392, 33, 16, FADE)
	button(overlay, "‹   Volver", 1014, 32, 153, 45, m.hide)
	for j in 3:
		line(overlay, ["01    /    MUNDO", "02    /    SUPERVIVENCIA", "03    /    PATRULLA"][j], 31 + j * 391, 114, 360, 26, 15, SAND, true)
		box(overlay, 31 + j * 391, 145, 355, 1, Color("375557"))
	for ix in 21:
		var i = [0, 1, 2, 16, 3, 4, 5, 6, 7, 8, 9, 10, 11, 18, 14, 15, 20, 12, 13, 17, 19][ix]
		var x = 31 + int(ix / 7) * 391
		var y = 156 + ix % 7 * 47
		line(overlay, C.LABEL[i], x, y, 164, 38, 15, TEXT)
		var select = OptionButton.new()
		for a in C.OPTIONS[i]: select.add_item(a)
		select.position = Vector2(x + 157, y)
		select.size = Vector2(198, 38)
		select.add_theme_font_size_override("font_size", 15)
		select.add_theme_stylebox_override("normal", u.style(Color("193742")))
		select.add_theme_stylebox_override("hover", u.style(Color("28505a")))
		select.select(t.rules[i])
		select.item_selected.connect(config.bind(i))
		overlay.add_child(select)
		opts.append([i, select])
	slot_text = line(overlay, "", 30, 491, 1150, 48, 16, MINT, true)
	button(overlay, "Nueva partida   ·   Solo", 30, 552, 268, 51, s.start.bind(false, false), true)
	button(overlay, "Crear sala LAN", 310, 552, 250, 51, s.start.bind(true, false))
	for i in 2: resume.append(button(overlay, "", 586 + i * 294, 552, 282, 51, s.start.bind(i == 1, true), false, 15))
	line(overlay, "Al guardar se reemplaza el mundo elegido. Usa el mismo número y orden de entrada para reanudar en LAN.", 31, 610, 1140, 41, 15, FADE)
	panel = box(u.hud, 0, 0, 1280, 720, Color("031015c9"))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.hide()
	content = Control.new()
	content.size = panel.size
	panel.add_child(content)
func config(v, i):
	t.rules[i] = v
	if i == 0:
		var a = [[0, 2, 0, 0, 0, 0, 2, 4, 1, 0, 0, 1, 0, 0, 1, 0, 0, 2, 0, 0, 0], C.DEFAULT, [2, 1, 2, 2, 1, 1, 0, 2, 2, 1, 1, 0, 2, 0, 1, 0, 0, 2, 1, 0, 0], [3, 0, 2, 3, 2, 2, 0, 0, 2, 1, 1, 0, 3, 1, 1, 0, 0, 2, 1, 0, 0]][v].duplicate()
		for j in [15, 19, 20]: a[j] = t.rules[j]
		t.rules = a
		for o in opts: o[1].select(a[o[0]])
	config_show()
func config_show():
	var labels = []
	for i in 2:
		var cfg = s.read_save(i == 1)
		resume[i].disabled = cfg.is_empty()
		var txt = "LAN" if i else "solo"
		resume[i].text = ("Sin guardado    /    " + txt) if cfg.is_empty() else ("Reanudar " + txt + "   ·   " + str(cfg.players) + " jug.")
		labels.append(txt + "  " + ("libre" if cfg.is_empty() else ("2.7" if not cfg.has("tierra") else "guardado")))
	slot_text.text = "VALLE " + str(t.rules[19] + 1) + "      /      " + "      ·      ".join(labels) + "         /         " + ("Muerte permanente activada" if t.rules[12] == 3 else "Tab abre tu mochila. F9 guarda la partida.")
func reset():
	panel.hide()
	page = 0; pick = -1; build_id = -1; turn = 0; rise = 0; last_preview = null; pin = null
	timer = 0.0; next = 0.0
func close():
	panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	g.trigger = false; g.fire = false; g.jump = false
	drag = -1
func open(k = 0):
	t.red293.close_radio()
	tab = k; page = 0; pick = -1
	panel.show()
	panel.move_to_front()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	g.trigger = false; g.fire = false; g.jump = false
	redraw()
func change_page(offset):
	page += offset
	pick = -1
	redraw()
func choose(id):
	pick = id
	redraw()
func send(k):
	g.order(k)
	next = 0.16
func start_build(k):
	close()
	build_id = k
	turn = 0; rise = 0
	t.preview(g.peers[g.local_id])
func item_list(p):
	var list = []
	var bag = s.packs[p.slot]
	match tab:
		0:
			for j in range(2, bag.size()):
				if bag[j] > 0: list.append([j, C.ITEM[j], "× " + str(bag[j]), j])
		1:
			for j in C.REC.size():
				var a = C.REC[j]
				list.append([j, C.ITEM[a[0]], C.WORK[a[3]] + "   ×" + str(a[1]), a[0]])
		2:
			for j in C.STRUCT.size(): list.append([j, C.STRUCT[j], "Construcción", 100 + j])
		3:
			var storage = t.storage(p)
			for k in storage[0]: list.append([k, C.ITEM[k], "× " + str(storage[0][k]), k])
		4:
			for i in 10: list.append([i, C.SKILL[i], "Nivel  " + str(t.level(p.slot, i)), i + 20])
	return list
func redraw():
	if not panel.visible or not g.peers.has(g.local_id): return
	for c in content.get_children(): content.remove_child(c); c.queue_free()
	var p = g.peers[g.local_id]
	var n = p.slot
	var b = s.packs[n]
	var st = t.d.states[n]
	var mass = C.weight(b)
	var store = t.storage(p)
	box(content, 43, 35, 1194, 647, Color("071820fb"))
	box(content, 43, 35, 1194, 3, MINT)
	line(content, "TIERRA DE NADIE    /    DÍA %02d" % s.day(), 72, 49, 500, 33, 16, MINT, true)
	line(content, "Equipo de expedición", 70, 79, 468, 56, 32, TEXT, true)
	line(content, "%.1f / %.0f kg    ·    %d PV    ·    %d kits" % [mass, t.limit(n), p.hp, p.kit], 594, 78, 434, 44, 19, SAND if mass > t.limit(n) else TEXT, true)
	button(content, "Cerrar  ·  Tab", 1052, 68, 148, 44, close)
	for j in 5: button(content, ["Mochila", "Fabricar", "Construir", "Almacén", "Personaje"][j], 72 + j * 227, 146, 216, 44, open.bind(j), tab == j, 17)
	var items = item_list(p)
	actual = items
	page = clampi(page, 0, maxi(0, ceili(items.size() / 12.0) - 1))
	var ids = items.map(func(a): return a[0])
	if not items.is_empty() and not pick in ids: pick = items[page * 12][0]
	if items.is_empty(): pick = -1
	zone.clear()
	actions.clear()
	for i in mini(items.size() - page * 12, 12):
		var item = items[page * 12 + i]
		var x = 72 + (i % 3) * 239
		var y = 210 + int(i / 3) * 86
		var here = item[0] == pick
		box(content, x, y, 228, 77, Color("25484b" if here else "122d38"))
		box(content, x, y, 3, 77, MINT if here else Color("3f6065"))
		var icon = preload("res://Icono28.gd").new()
		icon.position = Vector2(x + 10, y + 16)
		icon.index = item[3]
		content.add_child(icon)
		line(content, item[1], x + 57, y + 9, 166, 30, 16, TEXT, true)
		line(content, item[2], x + 57, y + 39, 166, 27, 14, MINT if here else FADE)
		zone.append([Rect2(x, y, 228, 77), item[0]])
	if items.is_empty(): line(content, "Acércate a un cofre, armario o vehículo y guarda algo desde Mochila." if tab == 3 else "Sin objetos", 78, 241, 725, 51, 17, FADE)
	button(content, "‹", 72, 565, 60, 42, change_page.bind(-1))
	line(content, "Pág. %d / %d    ·    %d entradas" % [page + 1, maxi(1, ceili(items.size() / 12.0)), items.size()], 153, 565, 369, 42, 15, FADE)
	button(content, "›", 718, 565, 60, 42, change_page.bind(1))
	box(content, 801, 210, 400, 397, Color("0e2730"))
	var title = "Sin selección"
	var lines = []
	if pick >= 0:
		title = items[ids.find(pick)][1]
		match tab:
			0:
				lines = ["Unidad   ·   %.2f kg" % C.kg(pick), "Contenedor   ·   " + store[2], ("Durabilidad   ·   %d/55" % t.d.dur[n].get(pick, 55)) if pick in [25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 80] else "Puedes soltar una unidad con clic."]
				action("Usar o equipar", 3000 + pick, 0, true)
				action("Guardar una unidad", 4000 + pick, 1)
				action("Dar a compañero", 4200 + pick, 2)
				action("Dejar en el suelo", 4300 + pick, 3)
			1, 2:
				var cost = C.COST[pick] if tab == 2 else C.REC[pick][2]
				lines.append("Coloca con E    ·    Gira con R" if tab == 2 else "Estación   ·   " + C.WORK[C.REC[pick][3]])
				for j in cost: lines.append("%s   %d / %d" % [C.ITEM[j], b[j], cost[j]])
				if tab == 1: action("Fabricar", 2000 + pick, 0, true)
				else: button(content, "Vista previa", 825, 403, 350, 39, start_build.bind(pick), true)
			3:
				lines = [store[2], "Ocupación   ·   %d / %d" % [t.total(store[0]), store[1]]]
				action("Retirar una unidad", 4100 + pick, 0, true)
			4:
				lines = ["Experiencia   ·   %d / 150" % t.d.xp[n][pick], "Fatiga   ·   %d %%" % (100 - st[0]), "Sueño   ·   %d %%" % (100 - st[7]), "Infección   ·   %d %%" % st[3], "Frío   ·   %d" % st[4], "Reputación   ·   %d" % t.d.rep[n], C.PROF[t.rules[15]]]
				action("Guardar partida   ·   F9", 590, 3)
	if tab == 2:
		action("Reparar cercana", 501, 1)
		action("Reforzar cercana", 502, 2)
		action("Desmontar cercana", 503, 3)
	if tab == 3:
		action("Recargar combustible", 504, 1)
		action("Reparar vehículo", 505, 2)
		action("Reparar herramienta", 521, 3)
	line(content, title, 825, 222, 350, 39, 22, SAND, true)
	line(content, "\n".join(lines), 825, 263, 356, 132 if tab != 4 else 263, 16, TEXT)
	line(content, "Río   ·   P recoge agua o pesca       /       F9 guarda       /       F2 vuelve al arma       /       E interactúa", 73, 616, 1122, 39, 16, FADE)
	report = line(content, "", 73, 648, 1111, 26, 15, SAND, true)
func action(label, k, j, active = false):
	button(content, label, 825, 403 + j * 48, 350, 39, send.bind(k), active)
	actions.append([Rect2(825, 403 + j * 48, 350, 39), k])
func handle(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k = ev.physical_keycode
		if k == KEY_TAB or (panel.visible and k == KEY_ESCAPE):
			if panel.visible: close()
			else: open()
			g.get_viewport().set_input_as_handled()
			return true
		if panel.visible: return true
		if build_id < 0 and not s.rescued and not u.plano.visible and g.peers.has(g.local_id) and g.peers[g.local_id].dead <= 0 and t.red293.handle(k): return true
		if k == KEY_F9: send(590); return true
		if k == KEY_F2: send(592); return true
		if k == KEY_P: send(520); return true
		if k == KEY_T:
			s.view.selected = posmod(s.view.selected + 1 + (-1 if ev.shift_pressed else 1), 34) - 1
			return true
		if build_id >= 0:
			match k:
				KEY_E: send(1000 + 16 * build_id + turn + 4 * rise); return true
				KEY_R: turn = (turn + 1) % 4; return true
				KEY_X: rise = (rise + 1) % 3; return true
				KEY_ESCAPE: build_id = -1; t.preview(null); return true
		if t.ride(g.slot) >= 0:
			if k == KEY_X: t.first = not t.first; return true
			if k == KEY_U: send(506); return true
		if k in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS] and t.d.tools[g.slot]: send(592)
	if panel.visible:
		if ev is InputEventMouseButton:
			if ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: change_page(1 if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
			if ev.button_index == MOUSE_BUTTON_LEFT:
				if ev.pressed:
					for z in zone:
						if z[0].has_point(ev.position): drag = z[1]; choose(z[1]); break
				elif drag >= 0:
					for a in actions:
						if a[0].has_point(ev.position): send(a[1]); break
					drag = -1
		return true
	return false
func place_name(id): return s.PLACES[id] if id < 9 else Z.NAMES[id - 9]
func location(id):
	if id < 9: return s.POS[id]
	var v = Z.LOC[id - 9]
	return Vector3(v[0], 0, v[1])
func draw(p, dt):
	timer -= dt
	if timer <= 0.0:
		timer = 0.16
		prompt = t.target(p)
	if panel.visible:
		if p.dead > 0: close()
		else:
			if next > 0.0:
				next -= dt
				if next <= 0.0: redraw()
			if report: report.text = g.news if g.news_time > 0 else ""
		return
	var ride = t.ride(p.slot)
	var st = t.d.states[p.slot]
	var warn = []
	if st[1] > 0: warn.append("Sangrado")
	if st[2] > 0: warn.append("Lesión")
	if st[3] > 0: warn.append("Infección")
	if st[8] > 0: warn.append("Enfermedad")
	if st[4] > 30.0: warn.append("Frío")
	if st[7] < 22.0: warn.append("Sueño")
	if C.weight(s.packs[p.slot]) > t.limit(p.slot): warn.append("Sobrecarga")
	u.hint.text = "Tab    Mochila y construcción     M    Mapa\nE   Usar    O   Radio    Q   Curar    F9   Guardar"
	u.score.text = C.WEATHER[t.weather()] + "   ·   " + str(p.kills) + " bajas"
	if not warn.is_empty(): u.task.text = "   /   ".join(warn)
	elif t.d.event.size(): u.task.text = t.event_list[t.d.event[0]] + "    ·    " + Z.NAMES[t.d.event[3]]
	if ride >= 0:
		var r = t.d.cars[ride]
		u.prompt.text = "E    Bajar     /     X    Cámara     /     U    Luces"
		u.task.text = C.CARS[r[0]] + "   ·   %d km/h    /    Estado %d %%    /    Depósito %d %%" % [absf(r[5]) * 3.6, r[3], r[4]]
		u.subtitle.text = "W S   Acelerar y retroceder     A D   Girar     Espacio   Frenar"
	elif p.dead <= 0 and not prompt.is_empty() and not u.prompt.text: u.prompt.text = "E    /    " + prompt[2]
	if t.d.tools[p.slot] and ride < 0:
		var k = t.d.tools[p.slot]
		u.weapon.text = C.ITEM[k].to_upper()
		u.ammo.text = ("Flechas × " + str(s.packs[p.slot][39])) if k in [37, 38] else ("F2   /   Arma")
	if build_id >= 0 and is_instance_valid(t.map.ghost):
		var pt = t.place_at(p, build_id, turn, rise)
		var o = t.map.ghost
		o.position = pt
		o.rotation.y = turn * PI * 0.5
		var reason = t.build_issue(p, build_id, turn, pt)
		o.material_override.albedo_color = Color("f0604d98" if reason else "7afeb4a8")
		u.prompt.text = C.STRUCT[build_id] + "   ·   " + (reason if reason else "E   Colocar")
		u.subtitle.text = "R   Rotar     /     X   Altura " + str(rise) + "     /     Esc   Terminar"
	if t.d.perma[p.slot]: u.notice.text = "Fin de la expedición   ·   Esc para volver"
func chart(c, me):
	var base = Vector2(391, 350)
	var ratio = 0.616
	c.draw_rect(Rect2(0, 0, 1280, 720), Color("041116f5"))
	c.draw_rect(Rect2(61, 26, 1156, 669), Color("0b2128"))
	c.draw_rect(Rect2(61, 26, 1156, 4), MINT)
	c.draw_rect(Rect2(83, 42, 616, 616), Color("213c36"))
	for j in t.map.spots.size():
		var point = t.map.spots[j]
		if point[0] != 0 or t.d.used.has(j): continue
		var v = point[1]
		c.draw_circle(base + Vector2(v.x, v.z) * ratio, 1.85, Color("345445"))
	for tree in s.world.data.trees:
		c.draw_circle(base + Vector2(tree[0], tree[1]) * ratio, 1.46, Color("345445"))
	for i in range(-5, 6):
		var x = i * 61.6
		for v in [Vector2.RIGHT, Vector2.DOWN]:
			var org = base + v * x
			var arm = v.orthogonal() * 308
			c.draw_line(org - arm, org + arm, Color("746f58"), 2.0)
	var river = PackedVector2Array()
	for j in range(-500, 501, 5): river.append(base + Vector2(j, 50.0 + 4.0 * sin(j * PI / 50.0)) * ratio)
	c.draw_polyline(river, Color("4199ac"), 6.0)
	var dest = -1 if g.noche.on else (s.view.selected if s.view.selected >= 0 else s.priority(me))
	for i in 33:
		var p = location(i)
		var q = base + Vector2(p.x, p.z) * ratio
		var known = t.d.known[me.slot] & (1 << i)
		var color = SAND if i == dest else (MINT if known else FADE)
		if i == dest: c.draw_arc(q, 13.0, 0, TAU, 30, SAND, 2.0)
		c.draw_circle(q, 5 if known else 3, color)
		var txt = place_name(i) if (known or i < 9 or i == dest) else str(i + 1)
		c.words(txt, q + Vector2(-minf(43, txt.length() * 2.8), -9 if i in [4, 7] else 18), 11, color)
	for r in t.d.cars:
		var p = r[1]
		c.draw_rect(Rect2(base + Vector2(p.x, p.z) * ratio - Vector2(2, 3), Vector2(4, 6)), Color("ffca6c"))
	for k in t.d.built:
		if k < 0: continue
		var q = t.d.built[k][1]
		c.draw_circle(base + Vector2(q.x, q.z) * ratio, 3, Color("9af3b7"))
	if t.d.event.size():
		var q = t.d.event[1]
		c.draw_arc(base + Vector2(q.x, q.z) * ratio, 15, 0, TAU, 24, Color("fd6848"), 2.3)
	for o in g.peers.values():
		var p = o.body.position
		var pt = base + Vector2(p.x, p.z) * ratio
		c.draw_circle(pt, 7, Color("07171f"))
		c.draw_circle(pt, 4, Color.WHITE if o == me else Color.CYAN)
		c.draw_line(pt, pt + Vector2.UP.rotated(-g.yaw if o == me else -o.yaw) * 12, Color.WHITE, 2)
	if g.noche.on and not g.noche.stations.is_empty():
		var point = g.noche.stations[g.noche.site]
		var icon = base + Vector2(point.x, point.z) * ratio
		c.draw_arc(icon, 12.0, 0, TAU, 24, Color("6ef1c2"), 2.8)
		c.words("SEÑAL", icon + Vector2(18, -7), 16, Color("95ffde"))
	if not s.lost[me.slot].is_empty():
		var q = s.lost[me.slot][0]
		c.words("MOCHILA", base + Vector2(q.x, q.z) * ratio, 14, SAND)
	t.red293.chart(c, base, ratio)
	if s.ridge295:
		for i in 2:
			var m = base + preload("res://Altura295.gd").MINAS[i] * ratio
			c.draw_circle(m, 8, Color("04161b"))
			c.draw_arc(m, 6, PI, TAU, 9, Color("ffe6b4"), 3.0)
			c.draw_line(m + Vector2(-6, 0), m + Vector2(6, 0), Color("ffe6b4"), 2.0)
			c.words("C%d" % [i + 1], m + Vector2(10, 3), 12, SAND)
		c.words("C1  Paso del Cobre     /     C2  Gruta Azul", Vector2(742, 412), 14, MINT)
	c.words("N   ↑     TIERRA DE NADIE    /    1.000 × 1.000 m", Vector2(89, 682), 14, TEXT)
	c.words("DIARIO DE RUTA   /   DÍA %02d    ·    %s" % [s.day(), s.hour()], Vector2(743, 87), 17, MINT)
	c.words(place_name(dest), Vector2(742, 140), 31, TEXT)
	c.words("T   Siguiente     /     Mayús + T   Anterior", Vector2(742, 177), 16, SAND)
	c.words("RADIO DE VIDAL", Vector2(742, 236), 16, MINT)
	for i in 3: c.words(s.view.pieces()[i] + "   ·   " + s.PLACES[s.RELICS[i]], Vector2(742, 270 + 32 * i), 16, TEXT)
	c.words("Transmite 90 s y evacúa en el helipuerto.", Vector2(742, 382), 16, TEXT)
	c.words("INFORMES", Vector2(742, 449), 16, MINT)
	var lines = t.d.log.duplicate()
	if t.d.event.size(): lines.push_front(t.event_list[t.d.event[0]] + "  ·  " + Z.NAMES[t.d.event[3]])
	if lines.is_empty(): lines.append("Aún no hay señales de radio.")
	for i in mini(lines.size(), 4): c.words(lines[i].left(53), Vector2(742, 485 + 31 * i), 14, TEXT)
	c.words("Ámbar   Vehículo     /     Rojo   Señal activa", Vector2(742, 638), 16, SAND)
