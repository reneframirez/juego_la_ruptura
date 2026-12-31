extends RefCounted
const DEFAULT = ["Cielo", "Ámbar", "Menta", "Lila"]
const TITLES = ["Doble baja", "Centinela", "Relevo", "Sin caer", "Conquista", "Puntería", "Racha de 4"]
var g
var nick
var clan
var stats
var career = ConfigFile.new()
var path = "user://familia23.cfg"
var key = ""
var recent = [-50.0, -50.0, -50.0, -50.0]
var medals = [0, 0, 0, 0]
var final_saved = false
var last01 = ""
const RANKS01 = ["Aspirante", "Explorador", "Veterano", "Especialista", "Leyenda"]
const STEPS01 = [0, 100, 250, 500, 1000]
func progression01(mode):
	var data = career.get_value(key, "frente01_" + str(mode), [0, 0, 0, 0, 0])
	return data.duplicate() if data is Array and data.size() == 5 else [0, 0, 0, 0, 0]
func rank01(score):
	var r = 0
	for idx in STEPS01.size():
		if score >= STEPS01[idx]: r = idx
	return r
func objective01(n):
	match g.sala.kind:
		0: return g.rival.objects[n] * 2 + mini(3, g.golpe.baton[n]) + g.rival.assists[n]
		1: return g.rival.objects[n] * 2 + g.rival.assists[n]
		2: return g.war.headshots[n]
		4: return g.carrera.nivel[n] if n < g.carrera.nivel.size() else 0
		_: return g.duel.flag.caps[n] * 3 + g.duel.flag.saves[n] + mini(3, g.squad.relays[n]) + g.duel.flag.assists[n]
func mvp01():
	var highest = -1
	var best = -1
	for q in g.peers.values():
		var n = q.slot
		var points = q.kills * 3 + objective01(n) * (5 if g.sala.kind != 2 else 1)
		if points > highest or (points == highest and n < best):
			highest = points; best = n
	return best if highest > 0 else -1
func award01(p, won):
	var mode = g.sala.kind
	var info = progression01(mode)
	var plus = mini(5, objective01(p.slot))
	var star = int(mvp01() == p.slot)
	var gain = 15 + int(won) * 15 + plus * 4 + star * 5
	info[0] += gain
	info[1] += 1
	info[2] += int(won)
	info[3] += star
	info[4] = maxi(info[4], p.kills)
	career.set_value(key, "frente01_" + str(mode), info)
	last01 = "+%d en dominio   ·   %s" % [gain, RANKS01[rank01(info[0])]]
	return plus * 5 + star * 10
var award
var old = 0
var popup = 0.0
func new_game():
	medals = g.fill01(0)
	old = 0
	popup = 0.0
	recent = g.fill01(-50.0)
	final_saved = false
	last01 = ""
	award.hide()
func setup(game):
	g = game
	var u = g.ui
	if not g.in_test: career.load(path)
	var box = u.panel(u.menu, Vector2(793, 188), Vector2(431, 195), Color("071419ee"))
	u.panel(box, Vector2.ZERO, Vector2(4, 195), Color("78e8e6"))
	u.label(box, "MI PERFIL     /     BATALLA", 24, 10, 295, 27, 15, Color("78e8e6"), true)
	u.label(box, "CLAN", 304, 10, 110, 27, 15, u.GRAY, true)
	nick = field(box, 24, 264, 9, "Tu nombre")
	clan = field(box, 304, 103, 4, "Sigla")
	nick.text = career.get_value("local", "nick", "")
	clan.text = career.get_value("local", "clan", "")
	stats = u.label(box, "", 24, 96, 390, 89, 16, u.PAPER)
	nick.text_changed.connect(refresh)
	clan.text_changed.connect(refresh)
	award = u.label(u.hud, "", 406, 107, 468, 34, 18, u.AMBER, true, 1)
	award.add_theme_stylebox_override("normal", u.style(Color("101a20ed")))
	award.hide()
	taller24()
	refresh("")
func field(box, x, w, limit, placeholder):
	var e = LineEdit.new()
	box.add_child(e)
	e.position = Vector2(x, 44)
	e.size = Vector2(w, 44)
	e.placeholder_text = placeholder
	e.max_length = limit
	e.add_theme_font_size_override("font_size", 19)
	e.add_theme_stylebox_override("normal", g.ui.style(Color("193242")))
	return e
func clean(raw, limit):
	var out = ""
	for ch in raw.strip_edges().left(limit):
		if ch.to_lower() in "abcdefghijklmnñopqrstuvwxyzáéíóúü0123456789_-": out += ch
	return out
func title(n, c, slot):
	var name23 = clean(n, 9)
	var fam = clean(c, 4).to_upper()
	if name23.is_empty(): name23 = DEFAULT[slot % 4]
	return (fam + "·" if fam != "" else "") + name23
func refresh(_ignore):
	key = "p_" + title(nick.text, clan.text, 0).to_lower()
	finish = clampi(int(career.get_value(key, "finish", 0)), 0, 4)
	var xp = int(career.get_value(key, "xp", 0))
	access.text = "Nivel %02d     /     Historial y acabados    ›" % (1 + int(xp / 250))
	var tally = []
	for n in ["games", "wins", "kills", "deaths", "captures", "awards"]: tally.append(int(career.get_value(key, n, 0)))
	stats.text = "%d partidas    ·    %d victorias\n%d bajas    ·    %d caídas    ·    %d capturas\n%d medallas    /    Historial local" % tally
func remember():
	refresh("")
	career.set_value("local", "nick", clean(nick.text, 9))
	career.set_value("local", "clan", clean(clan.text, 4))
	if not g.in_test and not g.war.measured: career.save(path)
	g.NAMES = DEFAULT.duplicate()
	g.NAMES[0] = title(nick.text, clan.text, 0)
	nick.release_focus()
	clan.release_focus()
func record(a, _victim):
	var i = a.slot
	if g.stage_time - recent[i] <= 4.0: medals[i] |= 1
	recent[i] = g.stage_time
	if g.duel.flag.rules and g.duel.flag.saves[i] >= 2: medals[i] |= 2
func complete():
	if final_saved or g.war.measured: return
	var d = g.duel
	var f = d.flag
	var i = g.slot
	var p = g.peers[g.local_id]
	var won = g.war.won(i)
	if won and d.downs[i] == 0: medals[i] |= 8
	if f.rules and f.caps[i] > 0: medals[i] |= 16
	if f.rules and g.squad.relays[i] > 0: medals[i] |= 4
	var count = 0
	for j in TITLES.size():
		if medals[i] & (1 << j): count += 1
	for entry in [["games", 1], ["wins", int(won)], ["kills", p.kills], ["deaths", d.downs[i]], ["captures", f.caps[i] if f.rules else 0], ["awards", count]]:
		career.set_value(key, entry[0], career.get_value(key, entry[0], 0) + entry[1])
	log24(p, won, count)
	if g.rival.on: g.rival.record(i, won)
	if not g.in_test and not g.war.measured: career.save(path)
	final_saved = true
	refresh("")
func view(p):
	var d = g.duel
	if g.war.rule == 8 or g.war.measured: return
	if d.phase == d.FINAL: complete()
	var n = p.slot
	if d.flag.rules:
		if g.squad.relays[n] > 0: medals[n] |= 4
		if d.flag.caps[n] > 0: medals[n] |= 16
	var earned = medals[n]
	if d.phase == d.FINAL and d.downs[n] == 0 and g.war.won(n): earned |= 8
	if earned != old:
		popup = g.stage_time + 2.1
		old = earned
		if earned > 0: g.play("pick", -12)
	award.visible = earned > 0 and (d.phase == d.FINAL or popup > g.stage_time) and not g.ui.plano.visible and not g.ui.pause.visible
	if award.visible:
		var list = PackedStringArray()
		for j in TITLES.size():
			if earned & (1 << j): list.append(TITLES[j])
		award.position.y = 132 if d.phase == d.FINAL else 261
		award.text = "★   " + "   ·   ".join(list)

const PAINT = ["394953", "cc7648", "51bdb0", "bb83df", "dec364"]
var access
var finish = 0
var window
var summary24
var weapons24
var record24
var family
var options = []
var meter
func taller24():
	var u = g.ui
	access = u.button(u.menu, "Historial", 793, 128, 431, open24)
	window = u.panel(u.menu, Vector2.ZERO, Vector2(1280, 720), Color("030e16df"))
	window.mouse_filter = Control.MOUSE_FILTER_STOP
	var box = u.panel(window, Vector2(116, 56), Vector2(1048, 608), Color("0b2029"))
	u.panel(box, Vector2.ZERO, Vector2(1048, 4), Color("69ddd6"))
	summary24 = u.label(box, "", 32, 20, 809, 50, 24, u.PAPER, true)
	u.button(box, "Volver", 870, 21, 143, window.hide)
	u.panel(box, Vector2(33, 84), Vector2(980, 5), Color("22424e"))
	meter = u.panel(box, Vector2(33, 84), Vector2(1, 5), Color("61e0cf"))
	u.label(box, "ARSENAL     /     BAJAS Y DISPAROS", 34, 104, 409, 41, 17, u.AMBER, true)
	weapons24 = u.label(box, "", 38, 145, 376, 321, 17, u.PAPER)
	u.label(box, "ÚLTIMOS CINCO ENCUENTROS", 460, 104, 501, 41, 17, u.AMBER, true)
	record24 = u.label(box, "", 461, 145, 552, 153, 16, u.PAPER)
	u.label(box, "RÉCORDS DE FAMILIA     /     EN ESTE PC", 460, 305, 534, 36, 17, u.AMBER, true)
	family = u.label(box, "", 461, 349, 545, 116, 16, u.PAPER)
	for l in [weapons24, record24, family]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		l.add_theme_constant_override("line_spacing", 5)
	u.panel(box, Vector2(34, 478), Vector2(980, 1), Color("26434a"))
	u.label(box, "ACABADO DEL ARMA     /     SOLO VISUAL", 34, 487, 717, 35, 15, Color("83dad7"), true)
	for i in 5:
		var b = u.button(box, "", 34 + 198 * i, 528, 187, select24.bind(i))
		b.add_theme_font_size_override("font_size", 14)
		options.append(b)
		u.panel(box, Vector2(34 + 198 * i, 528), Vector2(6, 49), Color(PAINT[i]))
	window.hide()
func open24():
	refresh("")
	window.show()
	window.move_to_front()
	var xp = int(career.get_value(key, "xp", 0))
	var level = 1 + int(xp / 250)
	summary24.text = "%s     /     Nivel %02d      ·      %d / 250 XP" % [title(nick.text, clan.text, 0), level, xp % 250]
	summary24.text += "    ·    %d bajas críticas" % int(career.get_value(key, "criticas", 0))
	meter.size.x = 980.0 * float(xp % 250) / 250.0
	weapons24.text = ""
	for j in 11:
		var record = career.get_value(key, "w" + str(j), [0, 0])
		weapons24.text += "%s    %s     ·     %d  /  %d\n" % [g.arsenal.KEYCAP[j], g.TYPE[j], record[0], record[1]]
	var entries = career.get_value(key, "hist", [])
	record24.text = "\n".join(entries) if entries.size() > 0 else "Termina una batalla para ver tu historial."
	var leaders = []
	for section in career.get_sections():
		if section.begins_with("p_") and career.get_value(section, "games", 0) > 0:
			leaders.append([int(career.get_value(section, "best", 0)), str(career.get_value(section, "name", section.substr(2))), int(career.get_value(section, "wins", 0))])
	leaders.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[2] > b[2]))
	family.text = "Aquí aparecerá la mejor partida de cada perfil local." if leaders.is_empty() else ""
	for j in mini(4, leaders.size()):
		var r = leaders[j]
		family.text += "%02d    %s    ·    %d bajas en una partida    ·    %d victorias\n" % [j + 1, r[1], r[0], r[2]]
	for i in 5:
		options[i].disabled = level < [1, 2, 4, 6, 9][i]
		options[i].text = ["Grafito", "Cobre", "Jade", "Iris", "Oro"][i] + ("    ·    Nivel " + str([1, 2, 4, 6, 9][i]) if options[i].disabled else ("    ✓" if i == finish else ""))
func select24(i):
	career.set_value(key, "finish", i)
	if not g.in_test and not g.war.measured: career.save(path)
	open24()
func log24(p, won, count):
	var i = p.slot
	var f = g.duel.flag
	var mode = ["Sabotaje", "Bandera", "Tres vidas", "Resistencia", "Equipos", "Dominio", "Eliminación", "Individual"][g.war.rule]
	for stat in [["criticas", g.war.headshots[i]], ["impactos", g.war.hits[i]]]: career.set_value(key, stat[0], career.get_value(key, stat[0], 0) + stat[1])
	if g.rival.on: mode = "Rivalidad"
	var xp = 70 + p.kills * 6 + count * 15 + int(won) * 40
	if g.sala.active:
		mode = ["Maletín", "Sabotaje", "Equipos", "Bandera", "Carrera"][g.sala.kind]
		xp += award01(p, won)
	if f.rules: xp += f.caps[i] * 40 + g.squad.relays[i] * 15
	elif g.last24.active: xp += g.last24.revived[i] * 15
	career.set_value(key, "xp", int(career.get_value(key, "xp", 0)) + xp)
	career.set_value(key, "name", title(nick.text, clan.text, 0))
	career.set_value(key, "best", maxi(p.kills, int(career.get_value(key, "best", 0))))
	var best = ""
	var high = 0
	for j in 11:
		var name24 = "w" + str(j)
		var totals = career.get_value(key, name24, [0, 0])
		var wins = g.arsenal.score[i][j]
		totals[0] += wins
		totals[1] += g.arsenal.fired[i][j]
		career.set_value(key, name24, totals)
		if wins > high:
			high = wins
			best = g.TYPE[j]
	for j in TITLES.size():
		if medals[i] & (1 << j): best = TITLES[j]
	if g.last24.active and g.last24.revived[i] > 0: best = "Rescate ×" + str(g.last24.revived[i])
	var hist = career.get_value(key, "hist", [])
	hist.push_front("%s   ·   %s   ·   %d bajas   ·   +%d XP    %s" % ["Victoria" if won else "Derrota", mode, p.kills, xp, best])
	career.set_value(key, "hist", hist.slice(0, 5))
