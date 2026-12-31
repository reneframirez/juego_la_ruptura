extends RefCounted
var s
var c
var root
var front
var room
var msg
var code
var pw
var create_pw
var picture
var title
var address
var start
var settings = []
var players = []
var copy_btn
var ready
var count
var quit
var again
var link
var notes
var table
var rows = []
var cool = 0.0
var actions61
var next61
var same61
var to_room61
var wait61
var foot
var heading
var choices = []
var config05 = preload("res://Partida05.gd").new()
var career_btn
var edit_btn
var stat_title
var puesto07
var teaser
var career
var stats01 = []
func trajectory():
	var r = s.g.record23
	r.refresh("")
	career.show()
	career.move_to_front()
	for k in 4:
		var a = r.progression01(k)
		var rank01 = r.rank01(a[0])
		var top = rank01 == 4
		var begin = r.STEPS01[rank01]
		var finish = begin + 1 if top else r.STEPS01[rank01 + 1]
		var parts = stats01[k]
		parts[0].text = r.RANKS01[rank01] + "    ·    " + str(a[0]) + (" pts" if top else " / " + str(finish))
		parts[1].size.x = 448.0 * (1.0 if top else clampf(float(a[0] - begin) / (finish - begin), 0.0, 1.0))
		parts[2].text = "Partidas  %d    ·    Victorias  %d    ·    MVP  %d    ·    Récord de bajas  %d" % [a[1], a[2], a[3], a[4]]
func make_career():
	career_btn = c.button(front, "Mi trayectoria", 811, 20, 220, 43, trajectory, false, 16)
	career = c.panel(root, 0, 0, 1280, 720, "08171f")
	career.mouse_filter = Control.MOUSE_FILTER_STOP
	c.text(career, "LA RUPTURA    /    SALAS     +     PERFIL LOCAL", 56, 28, 859, 32, 15, "82e2d3", true)
	c.condensed(career, "MI TRAYECTORIA", 52, 64, 803, 78, 52, "fff3e2")
	c.button(career, "‹    Salas", 1034, 32, 185, 49, career.hide, false, 17)
	c.text(career, "Gana dominio al terminar un mapa. Las victorias y las acciones de equipo suman más. Los rangos son solo visuales.", 57, 143, 1172, 43, 17, "c1dadd")
	for k in 4:
		var x = 56 + 594 * (k % 2)
		var y = 202 + 192 * int(k / 2)
		var b = c.panel(career, x, y, 570, 176, "102b37")
		var ink = "7bded2" if k in [0, 3] else "ffbc6a"
		c.panel(b, 0, 0, 4, 176, ink)
		c.condensed(b, s.MODES[k].to_upper(), 26, 11, 519, 49, 30, "fff3e3")
		var rank01 = c.text(b, "", 28, 64, 509, 32, 18, ink, true)
		c.panel(b, 28, 106, 448, 6, "264958")
		var bar = c.panel(b, 28, 106, 1, 6, ink)
		var info = c.text(b, "", 28, 125, 527, 34, 15, "c5dfe4", true)
		stats01.append([rank01, bar, info])
	c.text(career, "DOMINIO    /    Aspirante     •     Explorador     •     Veterano     •     Especialista     •     Leyenda", 57, 605, 1160, 38, 17, "93dbd5", true)
	c.text(career, "MVP premia bajas y objetivos. Plantar, desactivar, capturar, defender y dar relevos cuentan para el equipo.", 57, 650, 1165, 31, 16, "b6d1d6")
	career.hide()
func setup(sala):
	s = sala
	c = s.g.central291
	c.button(c.base, "Competitivo   /   Salas", 462, 24, 214, 43, open, true, 15)
	root = c.panel(s.g.ui, 0, 0, 1280, 720, "08161f")
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.hide()
	front = c.panel(root, 0, 0, 1280, 720, "08171e")
	config05.setup(self)
	room = c.panel(root, 0, 0, 1280, 720, "091b24")
	c.text(room, "LA RUPTURA    /    SALA PRIVADA", 51, 20, 660, 36, 16, "80e6d3", true)
	title = c.condensed(room, "", 49, 56, 344, 62, 36, "fff3e4")
	edit_btn = c.button(room, "Editar partida", 391, 61, 214, 48, config05.reconfigure, true, 16)
	address = c.text(room, "", 624, 61, 396, 47, 17, "fed190", true, 2)
	address.clip_text = true
	copy_btn = c.button(room, "Copiar", 1048, 82, 172, 38, copy, false, 15)
	c.panel(room, 53, 133, 532, 457, "102936")
	picture = c.picture(room, "", 53, 133, 532, 126)
	c.panel(room, 53, 213, 532, 46, "071621db")
	notes = c.text(room, "", 72, 214, 497, 43, 16, "f9ecda", true)
	for i in 7:
		var y = 266 + 45 * i
		c.text(room, ["Modo", "Mapa", "Límite de jugadores", "Bots", "Dificultad", "Equipos", "Reemplazar bots"][i], 72, y, 214, 40, 16, "c2d6db")
		var left = c.button(room, "‹", 278, y, 43, 39, tune.bind(i, -1), false, 18)
		var mid = c.text(room, "", 323, y, 194, 40, 16, "fff3e3", true, 1)
		var right = c.button(room, "›", 519, y, 45, 39, tune.bind(i, 1), false, 18)
		settings.append([left, mid, right])
	c.panel(room, 607, 133, 614, 457, "102936")
	count = c.text(room, "", 629, 141, 575, 40, 17, "c3e6e5", true)
	for i in 10:
		var y = 185 + i * 39
		var bar = c.panel(room, 624, y, 580, 36, "1b3441")
		var stripe = c.panel(bar, 0, 0, 4, 36, "44c4be")
		var n = c.text(bar, "%02d" % (i + 1), 14, 0, 46, 36, 15, "8ea8b4", true)
		var name01 = c.text(bar, "", 61, 0, 226, 36, 16, "f5f4ed", true)
		name01.clip_text = true
		var label = c.text(bar, "", 291, 0, 141, 36, 14, "c2dfe4")
		var btn = c.button(bar, "", 430, 1, 148, 34, s.toggle.bind(i), false, 15)
		players.append([bar, stripe, n, name01, label, btn])
	ready = c.text(room, "", 57, 590, 840, 40, 16, "89e3d2", true)
	link = c.text(room, "", 57, 628, 860, 34, 15, "a1bfc9")
	start = c.button(room, "Iniciar partida", 924, 605, 296, 55, s.start, true, 19)
	msg = c.text(root, "", 45, 673, 1178, 36, 15, "ffcc86", true)
	quit.move_to_front()
	again = c.button(s.g.ui.pause, "F6   /   Volver a la sala", 30, 648, 294, 51, s.lobby, false, 17)
	again.hide()
	table = c.panel(s.g.ui.hud, 276, 122, 728, 475, "071923fa")
	c.panel(table, 0, 0, 728, 3, "7be3cf")
	heading = c.condensed(table, "", 23, 10, 678, 48, 28, "fff4df")
	var hdr = ["EQUIPO", "JUGADOR", "BAJAS", "CAÍDAS", "DAÑO", "PING"]
	for j in 6:
		var field = c.text(table, hdr[j], [26, 154, 365, 452, 547, 632][j], 64, 116, 24, 13, "94c6d2", true)
		if j == 4: stat_title = field
		if j == 0: puesto07 = field
	for i in 10:
		var bg = c.panel(table, 14, 92 + 33 * i, 700, 31, "112d38")
		var line = [bg]
		for j in 6:
			var cell = c.text(bg, "", [12, 140, 351, 438, 533, 618][j], -1, [122, 204, 80, 84, 74, 80][j], 32, 16, "f3f6eb", true)
			cell.clip_text = true
			line.append(cell)
		rows.append(line)
	foot = c.text(table, "", 26, 427, 673, 37, 15, "ffca89", true)
	actions61 = c.panel(table, 0, 474, 728, 66, "071923ff")
	next61 = c.button(actions61, "Continuar", 12, 8, 350, 48, s.request61.bind(true), true, 16)
	same61 = c.button(actions61, "R   ·   Revancha", 372, 8, 182, 48, s.request61.bind(false), false, 16)
	to_room61 = c.button(actions61, "F6   ·   Sala", 564, 8, 152, 48, s.lobby, false, 16)
	for b in [next61, same61, to_room61]: b.focus_mode = Control.FOCUS_NONE
	wait61 = c.text(actions61, "", 8, 10, 712, 44, 16, "87e8dc", true, 1)
	actions61.hide()
	make_career()
	table.hide()
func edit(parent, x, y, w, hint, hide_text):
	var node = LineEdit.new()
	parent.add_child(node)
	node.placeholder_text = hint
	node.secret = hide_text
	node.max_length = 48 if hide_text else 110
	node.size = Vector2(w, 49); node.position = Vector2(x, y)
	node.add_theme_stylebox_override("normal", c.u.style(Color("071720")))
	node.add_theme_font_size_override("font_size", 18)
	node.context_menu_enabled = not hide_text
	return node
func choose(k):
	if not s.active: config05.choose(k)
func open():
	if s.active: return
	root.move_to_front()
	root.show(); front.show(); room.hide(); career.hide()
	quit.move_to_front()
	config05.select_first()
func cancel():
	if career.visible: career.hide(); return
	if config05.modal.visible: config05.back(); return
	if config05.edit_mode: config05.rollback(); return
	s.cancel_retry()
	if s.active:
		s.stop()
		open()
	else: root.hide()
func host(web):
	s.host(create_pw.text, web)
func join():
	s.join(code.text, pw.text)
func copy():
	DisplayServer.clipboard_set(("LR-" + s.net.oid) if s.online else s.address)
	message("Invitación copiada. Comparte la clave por separado.")
func paste():
	code.text = DisplayServer.clipboard_get().strip_edges().left(110)
	pw.grab_focus()
func message(t):
	if config05.modal.visible: config05.modal_msg.text = t; return
	if front.visible and t != "": teaser.text = ""
	msg.text = t
func tune(i, delta):
	if s.g.mode != "host" or s.waiting: return
	match i:
		0: s.kind = posmod(s.kind + delta, s.MODES.size())
		1: s.map = posmod(s.map + delta, s.g.maps25.NAMES.size())
		2: s.cap = clampi(s.cap + delta, maxi(2, s.humans.size()), 10)
		3:
			s.bots = clampi(s.bots + delta, 0, 10 - s.humans.size())
			s.cap = maxi(s.cap, s.humans.size() + s.bots)
		4: s.skill = 1 + posmod(s.skill - 1 + delta, 4)
		5: s.balance = posmod(s.balance + delta, 3)
		6: s.replace = not s.replace
	s.change(-1)
func draw():
	if config05.edit_mode and s.g.mode == "host" and s.active and not s.waiting:
		config05.form[2] = mini(config05.form[2], 10 - s.humans.size())
		config05.form[4] = maxi(config05.form[4], s.humans.size())
		config05.refresh()
		return
	config05.edit_mode = false
	config05.modal.hide()
	root.show(); front.hide(); room.show()
	var host01 = s.g.mode == "host"
	var edit_ok = host01 and not s.waiting
	quit.text = "Cancelar" if s.waiting else ("Cerrar sala" if host01 else "Salir")
	title.text = "SOLO CON BOTS" if s.local05 else "CONECTANDO…" if s.waiting else ("INTERNET  /  BETA" if s.online else "RED LOCAL")
	edit_btn.visible = edit_ok
	copy_btn.visible = edit_ok and not s.local05
	address.text = (("LR-" + s.net.oid) if s.online else s.address) if copy_btn.visible else ""
	address.tooltip_text = address.text
	var names = s.g.maps25.NAMES
	picture.texture = load("res://frentes/foto%d.jpg" % s.map)
	notes.text = ["Planta y defiende 30 s   /   Primero en ganar 3", "Dos objetivos   /   100 s   /   Primero en ganar 3", "20 bajas   /   3 min   /   Vuelves en 4 s", "3 capturas   /   6 min   /   E para el relevo", "Todos contra todos   /   11 armas   /   6 min"][s.kind]
	var fields = [s.MODES[s.kind], names[s.map], str(s.cap), str(s.bots), s.LEVEL[s.skill - 1], s.SIDES[s.balance], "Sí" if s.replace else "No"]
	for i in settings.size():
		settings[i][1].text = fields[i]
		if i == 3 and s.count_ai() < s.bots: settings[i][1].text = "%d de %d activos" % [s.count_ai(), s.bots]
		settings[i][0].disabled = not edit_ok
		settings[i][2].disabled = not edit_ok
	var ids = s.seats_list()
	var arca = 0
	for i in players.size():
		var row = players[i]
		row[0].visible = i < s.cap
		var taken = i < ids.size() and not s.waiting
		var who = ids[i] if taken else 0
		var f = s.side(who, i) if taken else 0
		if taken and not f: arca += 1
		row[1].color = Color(("65ded8" if not f else "ffb260") if taken else "314656")
		row[0].color = Color("244450" if who == s.g.local_id else ("162e3a" if i % 2 else "122935"))
		row[3].text = (s.labels.get(who, "Jugador") if who > 0 else s.NICKS[-who - 1]) if taken else "Libre"
		row[4].text = ("Anfitrión" if who == 1 else ("Invitado" if who > 0 else "Bot · " + s.LEVEL[s.skill - 1])) if taken else ""
		row[5].visible = taken
		row[5].text = ("Arca" if not f else "Ruptura") + "   ⇄"
		row[5].disabled = not (edit_ok or (who == s.g.local_id and s.balance == 2))
		row[5].add_theme_color_override("font_color", row[1].color)
	count.text = "EQUIPOS     /     %d vs. %d             %d personas     ·     %d bots" % [arca, ids.size() - arca, s.humans.size(), s.count_ai()] if not s.waiting else "PREPARANDO LA SALA"
	ready.text = ("Pulsa un equipo para cambiarlo. F6 en pausa o al final permite elegir otro mapa." if host01 else "El anfitrión elige el mapa. En Manual puedes cambiar de equipo.") if s.valid() else "Se necesita al menos un jugador o bot en cada equipo."
	count.text = count.text.replace(" 1 personas", " 1 persona").replace(" 1 bots", " 1 bot")
	link.text = ("En la misma red también puedes compartir la IP local   " + s.address if s.online and host01 else ("Salen bots si faltan plazas para las personas." if s.replace else "Las plazas de bots se mantienen reservadas."))
	if s.local05: link.text = "Partida privada en este PC. Para invitar amigos, vuelve a Competitivo y crea una sala LAN o por Internet."
	start.disabled = not edit_ok or not s.valid()
	start.text = "Iniciar partida    ›" if host01 else "Esperando al anfitrión"
	message(s.last_result)
	if s.online and host01 and s.net.warning != "": message(s.net.warning)
	again.visible = host01
func board(dt):
	var g = s.g
	var d = g.duel
	var u = g.ui
	var final61 = d.phase == d.FINAL
	var show = (u.tab.visible or final61) and not u.pause.visible and not u.plano.visible
	if u.tab.modulate.a != 0.0: u.tab.modulate.a = 0.0
	if g.rival.on and d.phase == d.PREVIA: u.context10.text = ""
	if not show:
		if table.visible: table.hide()
		cool = 0.0
		return
	if final61:
		u.prompt.text = ""
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if actions61.visible != final61:
		actions61.visible = final61
		cool = 0.0
	if final61 and cool <= dt:
		var host = g.mode == "host"
		var full = host and s.vacancies.is_empty() and s.valid()
		next61.visible = full
		same61.visible = full
		to_room61.visible = host
		wait61.visible = not full
		wait61.size.x = 540 if host else 712
		wait61.text = "Falta un jugador. Vuelve a la sala para ajustar los equipos." if host else "El anfitrión elige entre revancha, otro mapa o volver a la sala."
		next61.text = "Enter  ·  Continuar en " + g.maps25.NAMES[s.next_map61()]
	g.balance.summary.hide(); g.balance.awards.hide()
	cool -= dt
	if cool > 0.0: return
	cool = 0.38 if final61 else 0.18
	if not table.visible:
		table.show()
		table.move_to_front()
	puesto07.text = "PUESTO" if s.kind == 4 else "EQUIPO"
	stat_title.text = "CAPT." if s.kind == 3 else ("ARMA" if s.kind == 4 else ("CAB." if s.kind == 2 else "DAÑO"))
	heading.text = s.MODES[s.kind].to_upper() + "     /     " + g.maps25.NAMES[g.maps25.current].to_upper()
	var index = 0
	var connected = g.multiplayer.get_peers() if g.mode == "host" else PackedInt32Array()
	var orden07 = g.carrera.tabla() if s.kind == 4 else g.peers.values()
	for f in (1 if s.kind == 4 else 2):
		for o in orden07:
			var id = g.roster.find_key(o.slot)
			if id == null: continue
			var k = o.slot
			if g.team[k] != f and s.kind != 4: continue
			var line = rows[index]
			index += 1
			line[0].show()
			line[0].color = Color("24505a" if id == g.local_id else ("12323d" if not f else "302931"))
			line[1].text = g.TEAM[f].to_upper() if s.kind != 4 else str(index) + "."
			line[1].add_theme_color_override("font_color", Color("ffba80" if f else "87e8dc"))
			line[2].text = ("›  " if id == g.local_id else "") + g.NAMES[k]
			line[3].text = str(o.kills)
			line[4].text = str(d.downs[k])
			line[5].text = str(g.balance.current[k * 4 + 2]) if g.rival.on else (str(d.flag.caps[k]) if s.kind == 3 else (("%d/11" % mini(g.carrera.nivel[k] + 1, 11)) if s.kind == 4 else str(g.war.headshots[k])))
			var lag = "—" if id > 0 else "IA"
			if id == 1: lag = "Host"
			elif id > 0 and ((g.mode == "host" and id in connected) or (g.mode == "client" and id == g.local_id)):
				var peer = g.multiplayer.multiplayer_peer.get_peer(id if g.mode == "host" else 1)
				if peer: lag = str(roundi(peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))) + " ms"
			line[6].text = lag
	for j in range(index, 10): rows[j][0].hide()
	var height = 145 + 33 * index
	table.size.y = height
	table.position.y = 122 + floori((475 - height) * 0.5)
	foot.position.y = height - 48
	actions61.position.y = height - 1
	if g.rival.on:
		var q = g.slot * 4
		var cur = g.balance.current
		foot.text = "Tu precisión   %.0f %%      ·      Daño   %d      ·      Venganzas   %d" % [100.0 * cur[q + 1] / maxi(cur[q], 1), cur[q + 2], cur[q + 3]]
	elif s.kind == 3:
		var score = d.flag.scores()
		foot.text = "Arca %d  /  %d Ruptura     ·     Tus relevos %d     ·     Defensas %d" % [score[0], score[1], g.squad.relays[g.slot], d.flag.saves[g.slot]]
	elif s.kind == 4: foot.text = "Una baja, un arma nueva. Una baja con el filo hace retroceder al rival."
	else: foot.text = "20 bajas o el mejor marcador a los 3 min. Si empatan, decide la próxima baja."
	if d.phase == d.FINAL:
		var best = g.record23.mvp01()
		var winner01 = (d.flag.victor if s.kind == 3 else (g.war.winner if s.kind == 2 else int(g.points[1] > g.points[0])))
		var name01 = "MVP  " + g.NAMES[best] if best >= 0 else "Fin del mapa"
		heading.text = ("VICTORIA" if winner01 == g.team[g.slot] else "DERROTA") + "    /    " + s.MODES[s.kind].to_upper()
		var totals = d.flag.scores() if s.kind == 3 else g.points
		foot.text = "Arca %d – %d Ruptura   ·   %s   ·   %s" % [int(totals[0]), int(totals[1]), name01, g.record23.last01]
		if s.kind == 4:
			heading.text = ("VICTORIA" if g.war.winner == g.slot else "GANA " + (g.NAMES[g.war.winner].to_upper() if g.war.winner >= 0 else "NADIE")) + "    /    CARRERA DE ARMAS"
			foot.text = "%s   ·   %s" % [name01, g.record23.last01]
