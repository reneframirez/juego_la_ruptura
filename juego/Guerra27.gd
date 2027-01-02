extends RefCounted


const SABOTAGE = 0
const TDM = 4
const ZONE = 5
const ELIM = 6
const FFA = 7
const RANGE = 8
const TITLES = ["Sabotaje", "Captura la bandera", "Bandera · Tres vidas", "Última resistencia", "Combate por equipos", "Dominación", "Eliminación", "Todos contra todos", "Campo de tiro"]
const HELP = [
	"Mantén E en A o B durante 2,6 s para plantar la bomba. La defensa tiene 40 s para desactivar con E durante 3,5 s. Gana cinco rondas.",
	"Captura el estandarte y vuelve con el tuyo en casa. E permite el relevo. Al agotar el tiempo, se resuelve la última carrera y cuentan las bajas.",
	"Tres vidas. Vuelve con la bandera rival o elimina a todos tus oponentes. Puedes pasar la bandera con E a menos de 7 m.",
	"Controla el núcleo activo durante 7 s o elimina al otro equipo. Mantén E junto a un aliado para rescatarlo una vez por ronda. Gana cinco rondas.",
	"El primer equipo en sumar 20 bajas gana. Vuelves al combate en 4 s. Al agotarse el tiempo, gana el equipo con más bajas.",
	"Ocupa A y B durante 4 s. Cada zona bajo control suma un punto por segundo. Si hay rivales dentro, se congela. Gana al sumar 100 puntos.",
	"Una vida por ronda. Elimina a todos los rivales. Al cierre cuentan los supervivientes y luego su salud. Gana cinco rondas.",
	"Sin aliados. El primero en conseguir 12 bajas gana. Al agotar el tiempo decide el marcador individual. Reaparición en 4 s.",
	"Sesión individual de 60 s con blancos móviles. Cambia de arma sin límite y supera tu récord de precisión. T para repetir."]
const HEALTH = [100, 150, 200, 250, 300, 350, 400, 450, 500]
const POWER = [0.65, 0.8, 1.0]
const TIME = [180, 360, 600]
const BOTS = ["Sin bot", "Recluta", "Regular", "Veterano", "Élite"]
var g
var d
var menu
var preview
var map_title
var options = []
var settings = []
var guide
var tag
var summary
var rule = 0
var health = 250
var power = 0.8
var duration = 600
var skills = [0, 2, 2, 2]
var expected = 4
var owner = [-1, -1]
var influence = [0.0, 0.0]
var blocked = [false, false]
var overtime = false
var winner = -1
var streak = [0, 0, 0, 0]
var headshots = [0, 0, 0, 0]
var hits = [0, 0, 0, 0]
var boxes = []
var count = 0
var models = { }
var score = 0
var targets = []
var last_spawn = [0, 0, 0, 0]
var range_best = 0
var elapsed = 0.0
var last_collect = -1.0
var start_time = 0.0
var max_life = 0.0
var gadget
var lantern
var badge
var inspect_slot = -1
var marks = []
var combat_until = -1.0
var chosen = 4
var capture_goal = 1
var capture_button
var notice27
var last_bag = 0
var count_bag = [0, 0, 0, 0]
var measured = false
func setup(game):
	g = game
	d = g.duel
	var u = g.ui
	var b = d.flag.choice.get_parent()
	d.flag.choice.hide()
	d.flag.info.hide()
	g.maps25.button.hide()
	for c in b.get_children():
		if c is Button or c is Label: c.hide()
	u.label(b, "COMPETITIVO     /     01 — 04", 24, 13, 383, 25, 14, u.AMBER, true)
	u.label(b, "Instinto de Guerra", 22, 44, 396, 46, 32, u.PAPER, true)
	u.label(b, "Cuatro modalidades    ·    Seis escenarios\nAjusta tu salud, el daño y cada bot.", 24, 94, 394, 62, 16, u.GRAY)
	var start = u.button(b, "Preparar batalla     ›", 23, 183, 237, open, true)
	var field = u.button(b, "Campo de tiro", 269, 183, 139, training)
	field.add_theme_font_size_override("font_size", 15)
	u.buttons.append_array([start, field])
	menu = u.panel(u.menu, Vector2.ZERO, Vector2(1280, 720), Color("06131c"))
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	menu.hide()
	u.label(menu, "L A   R U P T U R A      /      0 . 1 0       +       B A T A L L A   L I B R E", 55, 23, 995, 30, 14, Color("75dbd4"), true)
	tag = u.label(menu, "INSTINTO DE GUERRA", 52, 50, 960, 64, 44, u.PAPER, true)
	tag.add_theme_font_override("font", preload("res://OpenSans-CondBold.ttf"))
	u.button(menu, "‹    Volver", 1069, 43, 154, menu.hide)
	u.panel(menu, Vector2(56, 124), Vector2(1168, 1), Color("38545f"))
	u.label(menu, "01    /    MODALIDAD", 56, 139, 315, 32, 15, u.AMBER, true)
	for i in [4, 0, 1]:
		var item = u.button(menu, TITLES[i], 56, 187 + options.size() * 55, 314, select_mode.bind(i))
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item.set_meta("rule", i)
		item.size.y = 47
		options.append(item)
	u.button(menu, "Golpe y fuga    ›", 56, 352, 314, open_heist, false)
	u.panel(menu, Vector2(56, 425), Vector2(314, 185), Color("0e2632"))
	u.label(menu, "SALAS   /   2 A 10", 74, 434, 297, 32, 15, u.AMBER, true)
	u.label(menu, "Los cuatro modos en LAN o por\nInternet. Elige equipos y hasta\nnueve bots.", 74, 472, 292, 79, 16, u.PAPER)
	u.button(menu, "Abrir Salas     ›", 72, 551, 280, open_room, true)
	u.label(menu, "02    /    ESCENARIO", 400, 139, 373, 32, 15, u.AMBER, true)
	preview = TextureRect.new()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.position = Vector2(400, 187)
	preview.size = Vector2(412, 217)
	menu.add_child(preview)
	map_title = u.button(menu, "", 400, 404, 412, g.maps25.open_menu)
	map_title.add_theme_color_override("font_color", Color("86f4e9"))
	guide = u.label(menu, "", 400, 471, 411, 141, 18, u.PAPER)
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	guide.add_theme_constant_override("line_spacing", 4)
	u.label(menu, "03    /    REGLAS Y CUPOS", 844, 139, 374, 32, 15, u.AMBER, true)
	for i in 6:
		var y = 187 + 60 * i
		var labels = ["Salud", "Daño", "Tiempo", "Rival 1", "Aliado", "Rival 2"]
		var list = [HEALTH.map(func(h): return str(h) + " PV"), ["65 %", "80 %", "100 %"], ["3 min", "6 min", "10 min"], BOTS, BOTS, BOTS][i]
		var title = u.label(menu, labels[i], 844, y, 152, 45, 17, u.PAPER, true)
		var field27 = OptionButton.new()
		menu.add_child(field27)
		field27.position = Vector2(986, y)
		field27.size = Vector2(238, 45)
		field27.add_theme_stylebox_override("normal", u.style(Color("16313e")))
		field27.add_theme_font_size_override("font_size", 17)
		for v in list: field27.add_item(v)
		field27.select([3, 1, 2, 2, 2, 2][i])
		field27.item_selected.connect(refresh)
		settings.append([field27, title])
	summary = u.label(menu, "", 845, 547, 392, 73, 15, u.GRAY)
	capture_button = u.button(menu, "Una captura para ganar", 400, 574, 412, switch_capture)
	capture_button.size.y = 42
	notice27 = u.label(u.hud, "", 363, 402, 554, 37, 16, Color("94e8b7"), true, 1)
	notice27.add_theme_stylebox_override("normal", u.style(Color("07151bef")))
	notice27.hide()
	u.button(menu, "Campo de tiro", 56, 636, 314, training)
	u.button(menu, "Jugar en solitario", 400, 636, 412, launch.bind(false), true)
	u.button(menu, "Crear sala LAN", 844, 636, 380, launch.bind(true))
	select_mode(4)
func open_heist():
	menu.hide()
	g.golpe.show_menu()
func open_room():
	menu.hide()
	g.sala.kind = { 4: 2, 0: 1, 1: 3 }.get(chosen, 0)
	g.sala.map = g.maps25.pick
	g.sala.menu.open()
func open():
	menu.show()
	menu.move_to_front()
	refresh()
func switch_capture():
	if chosen == 0:
		if g.liga.quick_menu:
			g.liga.quick_menu = false
			g.rival.preferred = true
		elif g.rival.preferred: g.rival.preferred = false
		else:
			g.liga.quick_menu = true
			g.rival.preferred = true
		select_mode(0)
		return
	capture_goal = 3 if capture_goal == 1 else 1
	capture_button.text = "Tres capturas para ganar" if capture_goal == 3 else "Una captura para ganar"
func select_mode(k):
	chosen = k
	capture_button.visible = k in [0, 1]
	if k == 1: capture_button.text = "Tres capturas para ganar" if capture_goal == 3 else "Una captura para ganar"
	if k in [0, 1, 2, 3]: d.flag.preferred = k
	for node in options:
		var on = node.get_meta("rule") == k
		node.add_theme_stylebox_override("normal", g.ui.style(Color("26535a" if on else "0e2632")))
		node.add_theme_color_override("font_color", Color("9ffff2") if on else g.ui.PAPER)
		node.text = ("›    " if on else "    ") + TITLES[node.get_meta("rule")]
	guide.text = HELP[k]
	if k == 0:
		capture_button.text = "Rápida    /    Cambiar a Rivalidad" if g.liga.quick_menu else ("Rivalidad    /    Cambiar a clásico" if g.rival.preferred else "Clásico    /    Cambiar a rápida")
		if g.rival.preferred: guide.text = ("Rápida    ·    Gana 3 de hasta 5 rondas." if g.liga.quick_menu else "Rivalidad    ·    Gana 5 rondas.") + "\n100 s para atacar. Planta en 3 s. La bomba dura 35 s. Desactiva en 5 s o 3,5 s con kit."
	settings[2][0].disabled = k in [0, 3, 6]
	settings[2][1].text = "Por rondas" if k in [0, 3, 6] else "Tiempo"
	settings[2][0].visible = k not in [0, 3, 6]
	for i in 3: settings[3 + i][1].text = "Bot " + str(i + 1) if k == FFA else ["Rival 1", "Aliado", "Rival 2"][i]
	refresh()
func refresh(_item = 0):
	var m = g.maps25.pick
	map_title.text = g.maps25.NAMES[m] + "      /      Cambiar   ›"
	preview.texture = load("res://frentes/foto%d.jpg" % m)
	summary.text = "En LAN cada persona ocupa una plaza.\nLos bots completan los cupos habilitados."
func training():
	if g.mode != "menu": return
	menu.hide()
	d.launch(false, RANGE)
func launch(lan):
	var ok = settings[3][0].selected or settings[5][0].selected or (chosen == FFA and settings[4][0].selected)
	if not lan and not ok:
		summary.text = "Activa al menos un rival para jugar solo.\nTambién puedes abrir una sala LAN."
		return
	menu.hide()
	d.launch(lan, chosen, chosen == 0 and g.rival.preferred)
	if g.mode == "menu": open()
func prepare(k, story = false):
	g.golpe.configure(false)
	g.rival.on = false
	cup = -1
	rule = k
	g.carrera.empezar(false)
	if story or rule != 1:
		capture_goal = 1
		capture_button.text = "Una captura para ganar"
	health = HEALTH[settings[0][0].selected] if not story else 200
	power = POWER[settings[1][0].selected] if not story else 0.8
	duration = TIME[settings[2][0].selected] if not story else 600
	for j in 3: skills[j + 1] = 2 if story else settings[j + 3][0].selected
	if rule == RANGE: skills = [0, 0, 0, 0]
	expected = 4

const PAIRS = [[0, 1, 0, 1], [1, 1, 0, 0], [0, 1, 1, 0]]
const ROTATION = [2, 1, 4, 5, 3, 0]
var cup = -1
var series = 0
var totals = [0, 0, 0, 0]
func start_cup():
	if g.mode != "menu": return
	prepare(TDM)
	health = 150
	power = 1.0
	duration = 150
	skills = [0, 0, 0, 0]
	cup = 0
	series = 0
	totals = [0, 0, 0, 0]
	g.maps25.use(ROTATION[0])
	d.flag.rules = 0
	d.enabled = true
	d.story = false
	g.start_host()
	if g.mode == "menu":
		cup = -1
		d.enabled = false
func next_cup():
	if g.mode != "host" or d.phase != d.FINAL or cup < 0 or g.roster.size() != 4: return
	cup += 1
	if cup == 3:
		cup = 0
		series = 1 - series
		totals = [0, 0, 0, 0]
	g.maps25.use(ROTATION[3 * series + cup])
	g.ecos.last_match = false
	d.begin()
func cup_hud(p):
	var u = g.ui
	var partner = 0
	for i in 4:
		if i != p.slot and g.team[i] == g.team[p.slot]: partner = i
	u.title.text = "2 vs 2 EXPRÉS    /    %d de 3" % (cup + 1)
	u.score.text = "Con " + g.NAMES[partner].left(10) + "   ·   %d pts" % totals[p.slot]
	if d.phase == d.PREVIA:
		u.subtitle.text = "Juegas con " + g.NAMES[partner] + ". Ganan con 10 bajas o por ventaja a los 2:30."
	elif d.is_live(): d.result.text = "10 BAJAS    /    " + g.maps25.NAMES[g.maps25.current].to_upper()
	if d.phase == d.FINAL:
		var order = [0, 1, 2, 3]
		order.sort_custom(func(a, b): return totals[a] > totals[b] if totals[a] != totals[b] else a < b)
		var rows = ["TABLA FINAL" if cup == 2 else "PUNTOS DE LA SERIE"]
		for n in order: rows.append(("›  " if n == p.slot else "") + g.NAMES[n].left(16) + "     /     %d pts" % totals[n])
		u.tab.visible = not u.plano.visible and not u.pause.visible
		u.tab.text = "\n".join(rows)
		u.notice.text = "EMPATE    +1" if winner < 0 else ("VICTORIA    +3" if won(p.slot) else "DERROTA    +0")
		d.result.text = ("SERIE COMPLETA" if cup == 2 else "SIGUE   /   " + g.maps25.NAMES[ROTATION[series * 3 + cup + 1]].to_upper())
		u.prompt.text = ("T    /    " + ("Otra serie" if cup == 2 else "Cambiar parejas") + "       Esc    /    Salir") if g.mode == "host" else "El anfitrión continúa la serie" if cup < 2 else "El anfitrión puede iniciar otra serie"
func config(): return [rule, health, power, duration, skills, expected, capture_goal, cup, series, totals, g.rival.on, g.liga.fast, g.liga.layout, g.noche.on, g.golpe.on, g.golpe.circuit, g.carrera.on]
func configure(a):
	g.golpe.configure(a.size() > 15 and a[14], a.size() > 15 and a[15])
	rule = a[0]
	var carrera07 = a.size() > 16 and a[16]
	if carrera07 != g.carrera.on: g.carrera.empezar(carrera07)
	g.rival.on = a.size() > 10 and a[10]
	if a.size() > 13:
		g.liga.fast = a[11]
		g.liga.layout = a[12]
		g.noche.on = a[13]
	health = a[1]
	power = a[2]
	duration = a[3]
	skills = a[4]
	expected = a[5]
	capture_goal = a[6]
	cup = a[7] if a.size() > 9 else -1
	if cup >= 0: series = a[8]; totals = a[9]
func pack(): return [config(), owner, influence, blocked, overtime, winner, boxes, headshots, hits, last_spawn, combat_until, count_bag, g.carrera.nivel]
func read(v):
	configure(v[0])
	owner = v[1]
	influence = v[2]
	blocked = v[3]
	overtime = v[4]
	winner = v[5]
	boxes = v[6]
	headshots = v[7]
	hits = v[8]
	last_spawn = v[9]
	combat_until = v[10]
	count_bag = v[11]
	if v.size() > 12: g.carrera.nivel = v[12]
func enemy(a, b):
	return a != b and ((d.enabled and rule == FFA) or g.team[a] != g.team[b])
func life():
	if cup >= 0 and rule == TDM: return 2.5
	return 5.0 if d.flag.rules == 1 or (d.flag.rules == 2 and d.downs.size() > 0) else (4.0 if rule in [TDM, ZONE, FFA] else 999.0)
func rounds(): return 3 if d.story or (g.rival.on and g.liga.fast) else 5
func limit_time(): return g.golpe.RONDA if g.golpe.on else 60.0 if rule == RANGE else (120.0 if rule in [3, ELIM] else ((100.0 if g.rival.on else 110.0) if rule == 0 else float(duration)))
func clear_visuals():
	if notice27: notice27.hide()
	last_collect = -1.0
	last_bag = 0
	count_bag = g.fill01(0)
	for m in models.values():
		if is_instance_valid(m): m.queue_free()
	models.clear()
	if is_instance_valid(gadget): gadget.queue_free()
	gadget = null
	marks.clear()
	targets.clear()
	boxes = []
	combat_until = -1.0
func reset():
	boxes = []
	owner = [-1, -1]
	influence = [0.0, 0.0]
	blocked = [false, false]
	overtime = false
	winner = -1
	score = 0
	elapsed = 0.0
	inspect_slot = -1
	if d.round_id == 1:
		streak = g.fill01(0)
		headshots = g.fill01(0)
		hits = g.fill01(0)
		last_spawn = g.fill01(0)
	if rule == RANGE:
		range_best = g.record23.career.get_value(g.record23.key, "blancos", 0)
		if targets.is_empty(): build_range()
func home(n):
	if g.rival.on: return g.rival.home(n)
	if rule == RANGE: return Vector3(0, 32.05, 15)
	if rule != FFA: return null
	var side = 1 if n % 2 else -1
	var m = g.maps25.map
	var q = g.maps25.safe_point(Vector3(side * (m.spawn - 2), 0, (-1 if n < 2 else 1) * m.h * 0.56))
	q.y = g.maps25.suelo(q) + 0.05
	return q
func safe_spawn(p, base):
	if rule != FFA: return g.squad.spawn(p, base)
	if g.carrera.on: return g.carrera.reaparecer(p)
	var high = -INF
	for i in 4:
		var q = home(i)
		var rank = 200.0
		for o in g.peers.values():
			if o == p or o.dead > 0: continue
			var w = o.body.position
			rank = minf(rank, q.distance_to(w) - (16.0 if g.clear(q + Vector3.UP, w + Vector3.UP) else 0.0))
		if rank > high:
			high = rank
			base = q
	return base
func credit(a, b, crit):
	combat_until = g.stage_time + 4.0
	var i = a.slot
	streak[b.slot] = 0
	streak[i] += 1
	if crit: headshots[i] += 1
	if headshots[i] >= 3: g.record23.medals[i] |= 32
	if streak[i] >= 4: g.record23.medals[i] |= 64
	count += 1
	if g.rival.on: return
	boxes.append([count, b.body.position, g.stage_time + 19.0, b.slot])
	if boxes.size() > 8: boxes.pop_front()
	if rule == TDM: g.points[g.team[i]] += 1
func supplies():
	for j in range(boxes.size() - 1, -1, -1):
		var row = boxes[j]
		if row[2] <= g.stage_time:
			boxes.remove_at(j)
			continue
		for id in g.peers:
			var p = g.peers[id]
			if p.dead > 0 or p.slot == row[3] or p.body.position.distance_squared_to(row[1]) > 3.24: continue
			if not g.clear(row[1] + Vector3.UP * 0.36, p.body.position + Vector3.UP * 0.7): continue
			var w = d.main[p.slot]
			var amount = mini(g.CAP[w], g.CAP[w] * 6 - p.stock[w])
			if amount <= 0: continue
			p.stock[w] += amount
			p.stock[0] = mini(72, p.stock[0] + 6)
			count_bag[p.slot] += 1
			boxes.remove_at(j)
			break
func finalize(f):
	if d.phase == d.FINAL: return
	winner = f
	if cup >= 0:
		for n in 4: totals[n] += 1 if f < 0 else (3 if g.team[n] == f else 0)
	d.phase = d.FINAL
	d.msg = "Empate" if f < 0 else (g.NAMES[f] if rule == FFA else g.TEAM[f]) + "   ·   " + ("Objetivo cumplido" if g.timer > 0 else "Tiempo agotado")
	g.timer = 0.0
	d.smoke.clear()
	for p in g.peers.values(): p.body.velocity = Vector3.ZERO
func zone_step(dt):
	for i in 2:
		var live = [0, 0]
		for o in g.peers.values():
			if o.dead <= 0 and d.site(o) == i: live[g.team[o.slot]] += 1
		blocked[i] = live.min() > 0
		if blocked[i]: continue
		if live.max() > 0:
			var side = int(live[1] > 0)
			var sign27 = -1.0 if side == 0 else 1.0
			influence[i] = clampf(influence[i] + sign27 * dt * 0.25, -1.0, 1.0)
			if owner[i] != -1 and influence[i] * sign27 >= 0 and owner[i] != side: owner[i] = -1
			if influence[i] * sign27 >= 1.0: owner[i] = side
		if owner[i] >= 0: g.points[owner[i]] += dt
func custom_tick(dt):
	if rule == RANGE:
		range_tick(dt)
		return
	var alive = [0, 0]
	var hp = [0, 0]
	for id in g.peers:
		var o = g.peers[id]
		if o.dead > 0:
			if rule == ELIM: continue
			o.dead -= dt
			if o.dead <= 0:
				d.equip(id, false)
				o.protect = 1.85
				o.unlock = 1 | (1 << d.main[o.slot])
				if g.carrera.on: g.carrera.dar(o)
				last_spawn[o.slot] += 1
				d.used[o.slot] = false
				g.gear_timer[o.slot] = 0.0
				g.grenades[o.slot] = 1
			continue
		if g.carrera.on: g.carrera.paso(o)
		if id < 0: d.bot(id, o, dt)
		if o.shoot or o.bash: o.protect = 0.0
		g.simulate(id, o, dt)
	if rule == ELIM:
		for p in g.peers.values():
			if p.dead <= 0:
				alive[g.team[p.slot]] += 1
				hp[g.team[p.slot]] += p.hp
		if alive.min() == 0 or g.timer <= 0:
			if alive[0] != alive[1]: d.win(int(alive[1] > alive[0]), "Supervivientes")
			elif hp[0] != hp[1]: d.win(int(hp[1] > hp[0]), "Salud restante")
			else: overtime = true
		return
	if rule == ZONE: zone_step(dt)
	var tally = g.points.duplicate()
	if rule == FFA:
		tally = g.fill01(-1)
		for p in g.peers.values(): tally[p.slot] = g.carrera.nivel[p.slot] if g.carrera.on else p.kills
	var top = tally.max()
	if cup >= 0:
		if top >= 10 or g.timer <= 0.0: finalize(tally.find(top) if tally.count(top) == 1 else -1)
		return
	if top >= ((g.carrera.META if g.carrera.on else 12) if rule == FFA else (100 if rule == ZONE else 20)) or g.timer <= 0:
		if tally.count(top) == 1: finalize(tally.find(top))
		else: overtime = true
func won(slot):
	if rule == FFA: return winner == slot
	if d.flag.rules: return d.flag.victor == g.team[slot]
	if rule in [ZONE, TDM]: return winner == g.team[slot]
	return g.points[g.team[slot]] > g.points[1 - g.team[slot]]
func build_range():
	var a = g.arena
	for wall in [[Vector3(0, 31.84, 0), Vector3(27, 0.32, 39)], [Vector3(0, 34, -19), Vector3(27, 5, 0.45)], [Vector3(0, 34, 19), Vector3(27, 5, 0.45)], [Vector3(0, 34, 11), Vector3(27, 4, 0.12)]]:
		a.wall(wall[0], wall[1])
		if wall[0].z == 11: a.get_child(-1).collision_layer = 4
		else:
			var plane = a.block(a, wall[0], wall[1], "25323c")
			if wall[0].y < 32: plane.material_override = a.pbr(preload("res://MetalPlates006_1K-JPG_Color.jpg"), preload("res://MetalPlates006_1K-JPG_NormalGL.jpg"), 0.36, Vector3(0.65, 0.74, 0.79))
	for s in [-1, 1]:
		a.wall(Vector3(s * 13.45, 34, 0), Vector3(0.32, 5, 39))
		a.block(a, Vector3(s * 13.45, 34, 0), Vector3(0.32, 5, 39), "34464c")
		a.block(a, Vector3(s * 13.21, 35.97, 0), Vector3(0.15, 0.11, 38), "55f3ff")
	for s in [-1, 1]:
		for i in 7:
			var z = i * 5.7 - 17.0
			a.block(a, Vector3(13.12 * s, 34, z), Vector3(0.48, 5.0, 0.32), "1c2833")
			a.block(a, Vector3(12.84 * s, 34.1, z), Vector3(0.12, 2.45, 0.34), "ffce65" if i % 2 else "8fffee")
		a.block(a, Vector3(13.1 * s, 32.55, 0), Vector3(0.38, 1.09, 38), "1d323e")
	for i in 9:
		var x = 3.0 * i - 12.0
		a.block(a, Vector3(x, 34.14, -18.73), Vector3(2.89, 4.23, 0.12), "15252c" if i % 2 else "263740")
		for m in 3: a.block(a, Vector3(x, 33.02 + m * 0.33, -18.63), Vector3(1.65, 0.051, 0.05), "506775")
	a.sign3("L A   R U P T U R A        /        G U E R R A     T O T A L", Vector3(0, 35.34, -18.43), 0, 0.013, "ffce65")
	for i in 7:
		a.block(a, Vector3(i * 4 - 12, 32.01, 0), Vector3(0.045, 0.02, 38), "699299")
	for j in 3:
		var z = [6.0, -2.0, -14.0][j]
		a.block(a, Vector3(0, 32.03, z), Vector3(26, 0.06, 0.22), "ffbf61")
		for side in [-1, 1]: a.sign3(str(int(15 - z)) + " m", Vector3(side * 10, 32.58, z), 0, 0.008, "ffcb72")
		var body = StaticBody3D.new()
		body.set_meta("blanco27", j)
		body.collision_layer = 2
		a.add_child(body)
		var col = CollisionShape3D.new()
		col.shape = BoxShape3D.new()
		col.shape.size = Vector3(1.12, 1.65, 0.19)
		body.add_child(col)
		a.block(body, Vector3(0, -.94, 0), Vector3(0.091, 0.61, 0.1), "172728")
		a.block(body, Vector3.ZERO, col.shape.size, "172728")
		a.block(body, Vector3(0, 0, 0.1), Vector3(1.03, 1.56, 0.02), "f6c579")
		for k in 3:
			var r = 0.44 - k * 0.15
			var ring = a.cone(body, Vector3(0, 0.12, 0.13 + 0.017 * k), r, r, 0.02, ["273a40", "fff3d1", "e94732"][k], 24)
			ring.rotation.x = PI / 2
		body.position = Vector3(j * 5.0 - 5.0, 33.2, z)
		targets.append([body, 0.0])
func range_hit(obj, pt):
	var row = targets[obj.get_meta("blanco27")]
	if row[1] > elapsed: return
	row[1] = elapsed + 0.6
	obj.hide()
	obj.collision_layer = 0
	score += 1
	var core = pt.distance_to(obj.position + Vector3(0, 0.12, 0.17)) < 0.195
	g.points[0] += 3 if core else 1
	g.play("acierto27", -10)
func range_tick(dt):
	elapsed += dt
	var p = g.peers[1]
	p.stock[p.weapon] = g.CAP[p.weapon] * 8
	if p.body.position.z <= 11.55 and p.dir.length_squared() > 0.0:
		var local = Vector3(p.dir.x, 0, p.dir.y).rotated(Vector3.UP, p.yaw)
		local.z = maxf(local.z, 0.0)
		local = local.rotated(Vector3.UP, -p.yaw)
		p.dir = Vector2(local.x, local.z)
		p.body.velocity.z = maxf(0.0, p.body.velocity.z)
	g.simulate(1, p, dt)
	if p.body.position.y < 31.0 or p.body.position.z < 11.0:
		p.body.position = home(0)
		p.body.velocity = Vector3.ZERO
	for i in 3:
		var obj = targets[i][0]
		obj.position.x = sin(elapsed * (0.81 - i * 0.11) + i * 2.08) * (3.65 + 2.2 * i)
		if elapsed >= targets[i][1]:
			obj.show()
			obj.collision_layer = 2
	if g.timer <= 0:
		d.phase = d.FINAL
		range_best = maxi(range_best, int(g.points[0]))
		if not g.in_test:
			g.record23.career.set_value(g.record23.key, "blancos", range_best)
			g.record23.career.save(g.record23.path)
func display_drops():
	var show = []
	for row in boxes:
		if g.cam.position.distance_squared_to(row[1]) > 1600.0: continue
		var id = row[0]
		show.append(id)
		if not models.has(id):
			var m = Node3D.new()
			g.arena.add_child(m)
			m.position = row[1]
			g.arena.block(m, Vector3.UP * 0.13, Vector3(0.48, 0.25, 0.32), "31444c")
			g.arena.block(m, Vector3.UP * 0.23, Vector3(0.49, 0.06, 0.33), "ffce65")
			for j in [-1, 0, 1]:
				g.arena.cone(m, Vector3(0.084 * j, 0.51, 0), 0.027, 0.021, 0.18, "ffce65", 6)
			models[id] = m
		models[id].rotation.y = 0.92 * g.stage_time
	for i in models.keys():
		if i not in show:
			models[i].queue_free()
			models.erase(i)
func bomb():
	if d.phase != d.CARGA:
		if is_instance_valid(gadget): gadget.hide()
		return
	if not is_instance_valid(gadget):
		gadget = Node3D.new()
		g.arena.add_child(gadget)
		g.arena.block(gadget, Vector3.UP * 0.25, Vector3(0.82, 0.49, 0.55), "253035")
		for i in [-1, 1]:
			g.arena.block(gadget, Vector3(i * 0.312, 0.25, 0), Vector3(0.068, 0.53, 0.59), "cf6b35")
		lantern = g.arena.cone(gadget, Vector3.UP * 0.55, 0.12, 0.1, 0.15, "ffce65", 8)
		badge = Label3D.new()
		gadget.add_child(badge)
		badge.pixel_size = 0.004
		badge.font_size = 62
		badge.modulate = Color("ff7c55")
		badge.outline_size = 10
		badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		badge.position.y = 1.0
		badge.visibility_range_end = 18.0
	gadget.show()
	gadget.position = d.SITES[d.armed]
	lantern.visible = sin(g.stage_time * (17.0 if g.timer < 8 else 8.0)) > 0.1
	badge.text = "%02d:%02d" % [ceili(g.timer) / 60, ceili(g.timer) % 60]
func draw(p):
	var u = g.ui
	if count_bag[p.slot] != last_bag:
		last_bag = count_bag[p.slot]
		last_collect = g.stage_time + 1.36
		g.play("toma27", -10.0)
	notice27.visible = d.is_live() and last_collect > g.stage_time and not u.plano.visible and not u.pause.visible and p.dead <= 0
	if notice27.visible: notice27.text = "Munición recuperada    /    " + g.TYPE[d.main[p.slot]] + " y pistola"
	if d.flag.rules == 1 and capture_goal > 1:
		var caps = d.flag.scores()
		d.result.text = "CAPTURAS     %d    /    %d      ·      META   %d" % [caps[0], caps[1], capture_goal]
	if p.dead > 0 and d.is_live():
		var buddy = g.squad.get_member(d.observando06) if d.observando06 >= 0 and rule != FFA else null
		if buddy and buddy.dead <= 0:
			u.weapon.text = "ESPECTADOR"
			u.ammo.text = g.TYPE[buddy.weapon]
			u.hp.text = str(buddy.hp)
			u.life10.size.x = 163.0 * buddy.hp / health
			d.log_text.text = "VISTA DE   " + g.NAMES[buddy.slot].to_upper()
		else:
			g.cam.position = p.body.position + Vector3.UP * 0.64
			g.cam.rotation.x = clampf(g.cam.rotation.x, -.44, 0.44)
	if rule in [4, 6, 7, 8] and not (g.arena.ocaso08 and g.maps25.current == 0):  # en el puente nuevo quedan como decorado
		for node in g.arena.puente.pillars: node.hide()
	display_drops()
	if rule == 0: bomb()
	if rule == 0 and d.is_live() and not g.golpe.on and (not g.rival.on or cup < 0):
		d.result.text = "BOMBA EN " + ("A" if d.armed == 0 else "B") if d.armed >= 0 else "SABOTAJE    /    RONDA " + str(d.round_id)
	if rule == 0 and d.phase == 0 and not g.rival.on: u.subtitle.text = "Planta con E en A o B y protege la bomba 40 s." if g.team[g.slot] == d.attack else "Defiende A y B. Mantén E durante 3,5 s para desactivar la bomba."
	if d.phase == 0 and not g.rival.on: u.task.text += "    ·    %d PV    /    Daño %d %%" % [health, roundi(power * 100)]
	if rule < 4: return
	for j in 2:
		if rule != ZONE: d.badges[j][0].hide()
	u.title.text = TITLES[rule].to_upper()
	u.score.text = ("%s   ·   " % g.TEAM[g.team[g.slot]] if rule not in [FFA, RANGE] else "") + ("%d bajas   ·   %d caídas" % [p.kills, d.downs[p.slot]])
	u.task.text = ""
	d.log_text.text = ""
	d.bar.hide()
	u.prompt.text = ""
	if d.phase == 0:
		u.subtitle.text = { 4: "Suma 20 bajas con tu compañero. Reapareces en 4 s.", 5: "Toma A y B. Alcanza 100 puntos. En disputa, la zona deja de puntuar.", 6: "Una vida. Elimina al otro equipo. Gana cinco rondas.", 7: "No tienes aliados. Gana con 12 bajas.", 8: "Acierta en el centro para sumar tres puntos." }[rule]
		u.task.text = "%s     /     %d PV     ·     Daño %d %%" % [g.TYPE[d.main[g.slot]], health, roundi(power * 100)]
	var clock = "%02d:%02d" % [ceili(g.timer) / 60, ceili(g.timer) % 60]
	if rule == FFA:
		var high = 0
		var rows = []
		for o in g.peers.values():
			high = maxi(high, o.kills)
			rows.append(g.NAMES[o.slot] + "     /     %d bajas    ·    %d caídas" % [o.kills, d.downs[o.slot]])
		u.tab.text = "\n".join(rows)
		d.sight.text = "TÚ   %d       %s       LÍDER   %d" % [p.kills, clock, high]
	if d.is_live():
		d.result.text = { 4: "OBJETIVO    /    20 BAJAS", 5: "CONTROL    /    100 PUNTOS", 6: "ELIMINACIÓN    /    RONDA %d" % d.round_id, 7: "OBJETIVO    /    12 BAJAS", 8: "CAMPO DE TIRO" }[rule]
		if overtime: d.result.text = "EMPATE    /    PRÓXIMA VENTAJA"
		if p.dead > 0 and rule != ELIM:
			u.notice.text = "Regresas en %d s" % ceili(p.dead)
			u.task.text = "Próxima arma    /    " + g.TYPE[d.main[g.slot]]
		elif p.protect > 0: d.log_text.text = "PROTECCIÓN   %.1f s" % p.protect
		if rule == ZONE:
			var report = []
			for j in 2:
				g.arena.puente.colors[j].albedo_color = Color("ffce65" if blocked[j] else (["55f3ff", "ff9036"][owner[j]] if owner[j] >= 0 else "e6e2d8"))
				var state = "EN DISPUTA" if blocked[j] else (g.TEAM[owner[j]].to_upper() if owner[j] >= 0 else "NEUTRAL")
				var ink = ["137487", "ac4c2a"][owner[j]] if owner[j] >= 0 else "13262e"
				d.badges[j][0].color = Color("865f24" if blocked[j] else ink)
				report.append("%s   %s   %d %%" % [["A", "B"][j], state, roundi(absf(influence[j]) * 100)])
			u.task.text = "      /      ".join(report)
			if d.site(p) >= 0 and p.dead <= 0: u.prompt.text = "Punto " + ["A", "B"][d.site(p)] + "    ·    " + ("En disputa" if blocked[d.site(p)] else ("En tu poder" if owner[d.site(p)] == g.team[p.slot] else "Mantén tu posición"))
		if rule == FFA: u.hint.text = "M   Plano    ·    I   Inspección\nN   Cegadora    Y   Granada    G   Humo"
	if d.phase == d.FINAL:
		u.notice.text = ("VICTORIA    /    " if won(p.slot) else "DERROTA    /    ") + d.msg
		u.prompt.text = "T    /    Revancha       Esc    /    Salir" if g.mode != "client" else "El anfitrión decide la revancha"
	elif d.phase == d.CORTE: u.prompt.text = "Siguiente ronda"
	if g.carrera.on: g.carrera.hud(p, clock)
	if cup >= 0: cup_hud(p)
	if rule == RANGE:
		d.radar.hide()
		u.plano.hide()
		u.tab.hide()
		var shots = 0
		for n in g.arsenal.fired[0]: shots += n
		d.sight.text = "%03d  PTS       %s       %02d  BLANCOS" % [g.points[0], clock, score]
		d.result.text = "RÉCORD   %d      /      %d DISPAROS" % [range_best, shots]
		u.hint.text = "1 a 0 y −    Cambiar arma\nR    Recargar     ·     I    Inspección"
		u.score.text = "Centro   +3     /     Exterior   +1"
		u.task.text = "Reserva ilimitada    ·    " + g.TYPE[p.weapon]
		if d.phase == d.FINAL:
			u.notice.text = "%d puntos   ·   %d blancos en 60 s" % [g.points[0], score]
