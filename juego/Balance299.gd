extends RefCounted

var g
var current = PackedInt32Array()
var series = PackedInt32Array()
var debt = [-1, -1, -1, -1]
var history = []
var panel
var total
var events
var last_event
var stamp
var summary
var awards
var last_key = ""
var ttl = 0.0
var newest = 0
func setup(game):
	g = game
	clear(true)
	var u = g.rival.ui
	var menu = g.liga.board
	g.ui.button(menu, "Puntería y venganzas    ›", 445, 603, 331, open)
	panel = u.block(menu, 0, 0, 1280, 720, "091c26")
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	u.text(panel, "RIVALIDAD    /    ARCHIVO PERSONAL", 60, 30, 853, 35, 17, "80e5d2", true)
	u.title(panel, "CUENTAS PENDIENTES", 59, 70, 922, 80, 58, "faf4e6")
	g.ui.button(panel, "‹   Rangos y duelos", 969, 48, 247, panel.hide)
	total = u.text(panel, "", 63, 167, 1158, 70, 21, "ffc280", true)
	u.block(panel, 63, 245, 1154, 2, "355362")
	u.text(panel, "ÚLTIMAS VENGANZAS    /    DE LA MÁS RECIENTE A LA MÁS ANTIGUA", 62, 265, 1157, 43, 17, "81e4de", true)
	events = u.text(panel, "", 63, 312, 1153, 280, 20, "e6f6fc")
	u.text(panel, "Una venganza se consigue al eliminar a quien te derribó por última vez en el mismo mapa.", 62, 602, 1147, 35, 17, "a8c7d6")
	u.text(panel, "La precisión cuenta disparos que impactan. Una descarga de escopeta cuenta como un solo disparo.", 62, 642, 1155, 35, 17, "a8c7d6")
	panel.hide()
	last_event = u.text(g.ui.hud, "", 357, 457, 566, 39, 17, "ffc078", true, 1)
	last_event.add_theme_stylebox_override("normal", g.ui.style(Color("081923f2")))
	summary = u.text(g.ui.hud, "", 111, 157, 1058, 50, 18, "bdeef2", true, 1)
	summary.add_theme_stylebox_override("normal", g.ui.style(Color("081923fa")))
	awards = u.text(g.ui.hud, "", 103, 450, 1074, 45, 17, "ffcf88", true, 1)
	awards.add_theme_stylebox_override("normal", g.ui.style(Color("0a2633fa")))
	hide()
func hide():
	last_event.hide(); summary.hide(); awards.hide(); ttl = 0.0; last_key = ""
func clear(all):
	current.resize(g.seats() * 4); current.fill(0)
	if all: series.resize(g.seats() * 4); series.fill(0)
	history = []; newest = 0; ttl = 0.0; debt = g.fill01(-1); last_key = ""
func add(n, k, amount = 1):
	current[n * 4 + k] += amount
	series[n * 4 + k] += amount
func revenge(a, b):
	if g.team[a] == g.team[b]: return
	debt[b] = a
	if debt[a] != b: return
	debt[a] = -1
	add(a, 3)
	history.append([a, b, g.duel.round_id])
	blink()
func blink():
	if history.size() == newest: return
	newest = history.size()
	if newest == 0: ttl = 0.0; return
	var row = history[-1]
	if g.slot in [row[0], row[1]]:
		last_event.text = "VENGANZA    /    " + g.NAMES[row[0]] + "     ›     " + g.NAMES[row[1]]
		ttl = 1.65
func read(row):
	current = row[0]; series = row[1]; history = row[2]
	blink()
func pack():
	return [current, series, history]
func save(n):
	var db = g.record23.career
	var key = g.record23.key
	var logs = db.get_value(key, "desquite299", [])
	var totals = db.get_value(key, "pulso299", [0, 0, 0, 0])
	for k in 4: totals[k] += current[n * 4 + k]
	for row in history:
		if n != row[0] and n != row[1]: continue
		logs.push_front([g.NAMES[row[0]], g.NAMES[row[1]], g.maps25.NAMES[g.maps25.current], row[2]])
		if logs.size() > 8: logs.pop_back()
	db.set_value(key, "pulso299", totals)
	db.set_value(key, "desquite299", logs)
func open():
	var db = g.record23.career
	var key = g.record23.key
	var x = db.get_value(key, "pulso299", [0, 0, 0, 0])
	total.text = "%d disparos      ·      %.1f %% de precisión      ·      %d de daño      ·      Venganzas   %d" % [x[0], 100.0 * x[1] / maxi(1, x[0]), x[2], x[3]]
	var lines = []
	for row in db.get_value(key, "desquite299", []):
		lines.append("%s     ›     %s         /         %s   ·   Ronda %d" % row)
	events.text = "Cuando se cobren la primera revancha, aparecerá aquí." if lines.is_empty() else "\n".join(lines)
	panel.move_to_front()
	panel.show()
func prizes():
	var data = series if g.war.cup >= 0 else current
	var words = []
	for j in [2, 3, 1]:
		var champ = -1
		var score = 0.0
		var count = 0
		for n in g.seats():
			var shots = data[n * 4]
			var value = float(data[n * 4 + j]) if j != 1 else (100.0 * data[n * 4 + 1] / shots if shots >= 4 else 0.0)
			if value > score: score = value; champ = n; count = 1
			elif value == score: count += 1
		if champ < 0: continue
		var amount = ("%.0f %%" % score) if j == 1 else str(int(score))
		var title = ["", "Ojo de águila", "Martillo", "Rencoroso"][j]
		words.append(title + "   " + ("Empate" if count > 1 else g.NAMES[champ].left(11)) + "  " + amount)
	return "       ·       ".join(words)
func draw(p, dt):
	var u = g.ui
	var d = g.duel
	ttl = maxf(0.0, ttl - dt)
	var ok = not (g.pending or u.pause.visible or u.plano.visible)
	last_event.visible = ok and ttl > 0.0 and d.is_live() and not u.tab.visible
	var end = d.phase == d.FINAL
	awards.visible = ok and end and (g.war.cup in [-1, 2])
	summary.visible = ok and ((d.is_live() and u.tab.visible) or end)
	if not (summary.visible or awards.visible): return
	var i = p.slot * 4
	var key = str([current, d.phase, g.war.cup, d.round_id])
	if last_key != key:
		last_key = key
		var x = current
		summary.text = "TU MAPA      /      %d disparos      ·      %.0f %% de precisión      ·      %d de daño      ·      Venganzas   %d" % [x[i], 100.0 * x[i + 1] / maxi(1, x[i]), x[i + 2], x[i + 3]]
		awards.text = prizes()
	awards.visible = awards.visible and not awards.text.is_empty()
	summary.position.y = 105 if end else 152
