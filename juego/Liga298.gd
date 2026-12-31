extends RefCounted
const MAPS = ["Doble cierre", "Atajo norte", "Cruce libre"]
const RANKS = ["Recluta", "Operador", "Especialista", "Veterano", "Élite", "Leyenda"]
const LEVELS = [0, 200, 560, 1120, 2000, 3200]
const ZERO = [0, 0, 0, 0]
var g
var fast = false
var quick_menu = false
var layout = 0
var first_layout = true
var next_label
var mvp = -1
var reason = ""
var rounds = ZERO.duplicate()
var titles = ZERO.duplicate()
var series = ZERO.duplicate()
var xp = ZERO.duplicate()
var before = []
var layout_title
var toast
var ribbon
var board
var rank_label
var steps
var bar
var progress
var old_label
var rows = []
var page = 0
var contacts = []
var nav
var quick_button
var history_btn
var mvp_copy = ""
var cache = ""
var delay = 0.0
func setup(game):
	g = game
	var u = g.rival.ui
	layout_title = u.text(g.ui.hud, "", 193, 98, 894, 33, 16, "9df5e7", true, 1)
	layout_title.add_theme_stylebox_override("normal", g.ui.style(Color("05151eeb")))
	toast = u.text(g.ui.hud, "", 150, 557, 980, 47, 19, "ffcb7b", true, 1)
	toast.add_theme_stylebox_override("normal", g.ui.style(Color("071823f8")))
	ribbon = u.text(g.ui.hud, "", 120, 505, 1040, 49, 17, "9df5e7", true, 1)
	ribbon.add_theme_stylebox_override("normal", g.ui.style(Color("102d39f5")))
	next_label = u.text(g.ui.hud, "", 255, 613, 770, 50, 18, "e5fdfb", true, 1)
	next_label.add_theme_stylebox_override("normal", g.ui.style(Color("07242cf9")))
	board = u.block(g.ui.menu, 0, 0, 1280, 720, "071720")
	board.mouse_filter = Control.MOUSE_FILTER_STOP
	u.text(board, "RIVALIDAD     /     CARRERA LOCAL", 64, 26, 840, 38, 16, "81e3d5", true)
	rank_label = u.title(board, "", 60, 62, 940, 71, 55, "f5f4e8")
	g.ui.button(board, "‹    Volver", 1010, 48, 204, board.hide)
	steps = u.text(board, "", 65, 145, 1154, 37, 18, "afc7d5", true)
	u.block(board, 65, 193, 1152, 6, "29424e")
	bar = u.block(board, 65, 193, 0, 6, "78ead3")
	progress = u.text(board, "", 65, 205, 1143, 35, 17, "ffcb84", true)
	u.title(board, "CARA A CARA", 64, 258, 407, 51, 31, "ecf5ff")
	old_label = u.text(board, "", 486, 261, 727, 43, 15, "c4dae0", true, 2)
	for i in 5:
		u.text(board, ["JUGADOR", "BAJAS A FAVOR", "EN CONTRA", "MAPAS GANADOS", "JUNTOS"][i], [81, 381, 588, 792, 1010][i], 318, [291, 182, 182, 191, 179][i], 32, 14, "8dabc0", true, 0 if not i else 1)
	for i in 5:
		var row = u.block(board, 65, 356 + i * 47, 1152, 44, "112e3c" if i % 2 == 0 else "102532")
		var elements = []
		for k in 5:
			elements.append(u.text(row, "", [16, 316, 523, 727, 945][k], 0, [291, 182, 182, 191, 179][k], 44, 18, ["f6fcfd", "7cf5cc", "ffac87", "fbd78d", "bde8ec"][k], true, 0 if not k else 1))
		rows.append(elements)
	nav = g.ui.button(board, "Más rivales   ›", 1008, 603, 209, later)
	u.text(board, "Los mapas con bots suman experiencia. La tabla solo compara personas y se guarda en este PC.", 65, 662, 1150, 36, 16, "b2cdd6")
	board.hide()
	hide()
func hide():
	layout_title.hide(); toast.hide(); ribbon.hide(); next_label.hide()
	cache = ""
func next_layout():
	layout = randi_range(0, 2) if first_layout else (layout + randi_range(1, 2)) % 3
	first_layout = false
func quick():
	quick_menu = true
	g.rival.preferred = true
	g.war.open()
	g.war.select_mode(0)
func pack():
	return [mvp, reason, rounds, titles, series, xp]
func read(v):
	mvp = v[0]; reason = v[1]; rounds = v[2]; titles = v[3]; series = v[4]; xp = v[5]
func new_round():
	var r = g.rival
	cache = ""
	mvp = -1; reason = ""
	if g.duel.round_id == 1:
		titles = g.fill01(0)
		rounds = g.fill01(0)
		xp = g.fill01(0)
		if g.war.cup <= 0: series = g.fill01(0)
	before = []
	for i in g.seats(): before.append([r.kills[i], r.assists[i], r.objects[i], r.comeback[i], g.war.headshots[i]])
func finish(winner):
	var r = g.rival
	var high = -1
	for p in g.peers.values():
		var n = p.slot
		var b = before[n]
		var k = r.kills[n] - b[0]
		var assists = r.assists[n] - b[1]
		var objective = r.objects[n] - b[2]
		var lone = r.comeback[n] - b[3]
		var head = g.war.headshots[n] - b[4]
		var value = 6 * k + 4 * assists + 9 * objective + 13 * lone + head
		var won = g.team[n] == winner
		if won: rounds[n] += 1
		if won and value > high:
			high = value
			mvp = n
			reason = "Plantó el maletín" if g.golpe.on and objective and g.team[n] == g.duel.attack else "Desactivó el maletín" if g.golpe.on and objective else "Ganó el 1 contra 2" if lone else ("Desactivó la bomba" if objective and g.team[n] != g.duel.attack else ("Plantó la bomba" if objective else ("Doble baja" if k > 1 else ("Tiro a la cabeza" if head else ("Baja decisiva" if k else ("Asistencia" if assists else "Defensa"))))))
		xp[n] += 3 + int(won) * 4 + k * 3 + assists * 3 + objective * 6 + lone * 9

	if high <= 0: mvp = -1; reason = "Sin bajas ni objetivos"
	if mvp >= 0:
		titles[mvp] += 1
		series[mvp] += 1
		xp[mvp] += 5
	if g.duel.phase == g.duel.FINAL:
		for p in g.peers.values():
			if g.team[p.slot] == winner: xp[p.slot] += 18
	cache = ""
func rank_at(score):
	var i = 0
	while i < LEVELS.size() - 1 and LEVELS[i + 1] <= score: i += 1
	return i
func profile():
	return g.record23.career.get_value(g.record23.key, "liga298", { })
func save(n, won):
	var a = profile()
	for row in [["xp", xp[n]], ["mvp", titles[n]], ["rondas", rounds[n]], ["mapas", 1]]:
		a[row[0]] = int(a.get(row[0], 0)) + row[1]
	var data = a.get("personas", { })
	for id in g.roster:
		var j = g.roster[id]
		if id <= 0 or n == j: continue
		var nick = g.NAMES[j]
		var key = nick.to_lower()
		var rec = data.get(key, [nick, 0, 0, 0, 0, 0, 0])
		rec[0] = nick
		if g.team[n] == g.team[j]:
			rec[5] += int(won); rec[6] += 1
		else:
			rec[1] += g.rival.vs[n][j]; rec[2] += g.rival.vs[j][n]
			rec[3] += int(won); rec[4] += 1
		data[key] = rec
	a.personas = data
	g.record23.career.set_value(g.record23.key, "liga298", a)
func show_board():
	g.record23.refresh("")
	page = 0
	refresh()
	board.show()
	board.move_to_front()
func later():
	page = (page + 1) % maxi(1, ceili(contacts.size() / 5.0))
	refresh()
func refresh():
	var stats = profile()
	var score = stats.get("xp", 0)
	var rank = rank_at(score)
	rank_label.text = RANKS[rank].to_upper() + "     /     " + g.record23.title(g.record23.nick.text, g.record23.clan.text, 0).to_upper()
	steps.text = "        ·        ".join(RANKS)
	var top = rank == RANKS.size() - 1
	bar.size.x = 1152.0 * (1.0 if top else float(score - LEVELS[rank]) / (LEVELS[rank + 1] - LEVELS[rank]))
	progress.text = "%d XP    /    %s          ·          %d MVP          ·          %d rondas ganadas" % [score, "Rango máximo" if top else "Faltan %d para %s" % [LEVELS[rank + 1] - score, RANKS[rank + 1]], stats.get("mvp", 0), stats.get("rondas", 0)]
	contacts = stats.get("personas", { }).values()
	contacts.sort_custom(func(a, b): return a[4] + a[6] > b[4] + b[6] if a[4] + a[6] != b[4] + b[6] else a[0] < b[0])
	nav.visible = contacts.size() > 5
	old_label.text = "Mapas ganados / jugados    ·    Solo Rivalidad desde 2.9.8"
	for j in 5:
		var i = page * 5 + j
		var words = ["", "", "", "", ""]
		if i < contacts.size():
			var o = contacts[i]
			words = [o[0], str(o[1]), str(o[2]), "%d / %d" % [o[3], o[4]], "%d / %d" % [o[5], o[6]]]
		elif i == 0: words[0] = "Juega un mapa en LAN"
		for k in 5: rows[j][k].text = words[k]
func awards():
	var lines = []
	var stats = g.rival.series_stats
	for j in 3:
		var best = 0
		var names = []
		for n in g.seats():
			var v = series[n] if j == 0 else stats[n][j - 1]
			if v > best: best = v; names = []
			if v == best and best > 0: names.append(g.NAMES[n])
		if best > 0: lines.append(["MVP", "Objetivos", "Asistencias"][j] + "   " + (" / ".join(names) if names.size() < 3 else "Empate") + "  ×" + str(best))
	return "        ·        ".join(lines)
func draw(p, dt):
	var d = g.duel
	var hud = g.ui
	var ready = not hud.pause.visible and not g.pending and not hud.plano.visible
	var end = d.phase == d.FINAL
	layout_title.visible = ready and d.phase == d.PREVIA and not hud.tab.visible
	if layout_title.visible:
		layout_title.text = ("RÁPIDA   /   Primero en ganar 3" if fast else "RIVALIDAD   /   Primero en ganar 5") + "      ·      " + MAPS[layout] + "      ·      " + ["Pasos cubiertos", "Lateral abierto", "Centro despejado"][layout]
	var post = ready and d.phase >= d.CORTE
	toast.visible = post
	ribbon.visible = post and end
	next_label.visible = ribbon.visible
	if not post: return
	if cache == "":
		if mvp >= 0: g.play("sello298", -9.0)
		cache = "MVP    /    " + g.NAMES[mvp] + "    ·    " + reason if mvp >= 0 else "RONDA    /    " + reason
		toast.text = cache + ("      ·      +%d XP" % xp[p.slot] if end else "")
		ribbon.text = awards() if g.war.cup == 2 else "Tu mapa     /     %d rondas ganadas     ·     %d MVP     ·     %d asistencias     ·     %d objetivos" % [rounds[p.slot], titles[p.slot], g.rival.assists[p.slot], g.rival.objects[p.slot]]
	if not end: return
	if g.mode != "client" and g.war.cup in [-1, 2]:
		hud.prompt.text = "R    /    Revancha rápida        T    /    " + ("Otra copa" if g.war.cup == 2 else "Repetir") + "        Esc    /    Salir"
	next_label.text = hud.prompt.text
	hud.prompt.text = ""
