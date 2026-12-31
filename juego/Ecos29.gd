extends RefCounted

const NAMES = ["Intercambio", "Valle Gris", "Los Vacíos", "Vía muerta", "La guardia de Inés", "El último remolcador", "La mujer de la campana", "El reverso del acta", "Las voces prestadas", "Puente del Ocaso", "Después del trueno"]
const FIELD = [0, 0, 0, 2, 4, 1, 5, 3, 2, 0, 4]
const SIDES = ["Arca", "Ruptura", "Enlace"]
const EPILOGUE = ["La luz encendida", "El primer ruido", "La hora prestada"]
const COLOR = ["6ae3ef", "ff9d5a", "b4f68f"]
const END = [
"El escudo cubre las casas de la ladera. Inés lleva una silla a la cápsula 312. Cada mañana lee en voz alta la fecha y el pronóstico. Hoy Alma le ha pedido que abra la ventana.",
"Simón hace sonar la sirena. Se abren las cápsulas y la luz del valle se corta. En el muelle, una niña pide silencio. Quiere reconocer el paso de su padre entre los que llegan.",
"Se apagan los letreros de Neón y las grúas del puerto. El escudo aguanta una hora. La primera cama cruza el puente con una enfermera a cada lado. Quedan 311 viajes."]
var turn = preload("res://Turno03.gd").new()
var enemy = preload("res://Banda03.gd").new()
var g
var u
var active = false
var unit291 = preload("res://Apoyo291.gd").new()
var d = { }
var relato = preload("res://Relato06.gd").new()
var spots = []
var prev = -1
var menu
var start_lan = false
var main_title
var plan
var last_match = false
var news = { }
var lockout = 0.0
var next_ai = 0.0
var mob_id = 10000
var route = []
var route_eta = 0.0
var mark_step = -1
var sound_id = -1

const WITNESS = [
	["LUCÍA", "Anoche corté la luz del barrio para operar a un chico de Ruptura. Aquí guardo la lista de casas a las que debo una vela."],
	["TOMÁS", "La barrera aguantó el derrumbe. La casa de mi mamá estaba un metro más allá de la última torre."],
	["ROSA", "Me tocó revisar el barco de regreso. Traía doscientos salvavidas y una sola pasajera. Era la médica de Arca."],
	["ELÍAS", "Guardé una cama para mi hermano. Cuando supe que no venía, ya habíamos dejado a otra familia en tierra."]]
var locals29 = []
func near_voice(p):
	for q in locals29:
		if q[0].distance_to(p.body.position) < 3.65: return q[1]
	return -1
func known():
	var total = 0
	for i in 4: total += int(bool(d.tale & (1 << i)))
	return total
var anchors = []
var actors = []
var prop = []
var emergency
var mark
var way
var marktext
var step_time = 0.0
func setup(game):
	g = game
	u = g.ui
	relato.setup(self)
	setup_radio291()
	turn.bind(self); enemy.bind(self)
	if not g.in_test and not str(OS.get_cmdline_user_args()).contains("qa"):
		var f = ConfigFile.new()
		if f.load("user://frente29.cfg") == OK: news = f.get_value("historia", "frentes", { })
	for j in 2:
		var b = u.buttons[j]
		for hook in b.pressed.get_connections(): b.pressed.disconnect(hook.callable)
		b.pressed.connect(show_menu.bind(j == 1))
	for b in u.menu.get_children():
		if b is Button and b.text == "Entrar al metro":
			for hook in b.pressed.get_connections(): b.pressed.disconnect(hook.callable)
			b.pressed.connect(start.bind(false, 2))
	menu = u.panel(u.menu, Vector2.ZERO, Vector2(1280, 720), Color("02111aee"))
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	var inner = u.panel(menu, Vector2(84, 66), Vector2(1112, 591), Color("0a1b25"))
	u.panel(inner, Vector2.ZERO, Vector2(1112, 3), Color("e3b471"))
	main_title = u.label(inner, "", 42, 25, 751, 35, 15, u.AMBER, true)
	var nameplate = u.label(inner, "EL ÚLTIMO VAGÓN", 40, 58, 900, 77, 54, u.PAPER, true)
	nameplate.add_theme_font_override("font", preload("res://OpenSans-CondBold.ttf"))
	u.button(inner, "‹   Volver", 911, 33, 156, menu.hide)
	for j in 3:
		var x = 42 + j * 347
		var bg = u.panel(inner, Vector2(x, 159), Vector2(330, 276), Color("142e39"))
		var img = TextureRect.new()
		img.texture = load(["res://relato/Bosque23.png", "res://relato/Estacion22.png", "res://relato/25_Combate2.png"][j])
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.size = Vector2(330, 127)
		bg.add_child(img)
		u.panel(bg, Vector2(0, 124), Vector2(330, 3), Color(["a2e8ad", "6ae3ef", "ffb66b"][j]))
		u.label(bg, ["01    Valle Gris", "02    El metro", "03    Estación Fantasma"][j], 18, 138, 305, 35, 20, u.PAPER, true)
		u.label(bg, ["Diez capítulos. Averigua quién\ncerró el último vagón.", "Busca las dos piezas del archivo\n312. Alguien las necesitará.", "Elige qué barrio tendrá luz.\nLa patrulla comparte el voto."][j], 18, 178, 307, 69, 16, u.GRAY)
		u.button(inner, ["Desde el principio", "Al metro", "Desde la estación    ›"][j], x, 451, 330, func(): start(start_lan, j + 1), j == 2)
	plan = u.label(inner, "", 43, 515, 1040, 53, 16, u.GRAY, false)
	menu.hide()
func show_menu(lan):
	if g.classic:
		if lan: g.start_host()
		else: g.start_solo()
		return
	start_lan = lan
	main_title.text = "CAMPAÑA     /     " + ("PATRULLA LAN   ·   2 A 4" if lan else "INDIVIDUAL") + "     /     0.7.2"
	plan.text = "El anfitrión guarda el avance de toda la patrulla. Entra en el mismo orden para continuar." if lan else "El siguiente punto de control sustituye al anterior de esta modalidad. Para continuar, vuelve a la portada."
	menu.move_to_front()
	menu.show()
func start(lan, c):
	if g.mode != "menu": return
	menu.hide()
	if g.classic:
		g.station()
		return
	active = true
	g.diary.active = true
	d = { "c": c, "n": 1, "first": 0, "rescue": 0, "trust": 0, "covert": true, "proof": false, "step": 0, "fight": false, "hold": 0.0, "grace": 0.0, "line": "", "until": 0.0, "event": 0, "votes": [-1, -1, -1, -1], "result": -1, "pact": false, "route": false, "score": [0, 0], "front": news.duplicate(), "alma": false, "lost": 0, "escort": 100.0, "ambush": false, "tale": 0, "choice": -1, "relay293": -1, "gift293": false }
	turn.ensure()
	if lan:
		g.start_host()
		if g.mode == "menu": disable()
	else:
		g.mode = "solo"
		g.roster = { 1: 0 }
		begin()
func begin():
	d.n = g.roster.size()
	if not g.diary.from_room.is_empty():
		var old = g.diary.from_room
		g.diary.from_room = { }
		g.restore10(old)
		return
	if d.c <= 2: g.advance(d.c)
	else: jump(3)
func count(): return d.n if active else 4
func chapter(): return (4 if d.first == d.c else 5) if d.c in [4, 5] else d.c
func checkpoint():
	var out = d.duplicate(true)
	out.chapter = chapter()
	out.radio291 = archive291.duplicate()
	return out
func restore(v):
	active = true
	d = v.ecos.duplicate(true)
	d.erase("film"); d.erase("clock")
	d.merge({ "relay293": -1, "gift293": false })
	if not d.has("files") and d.c == 6 and d.step >= 2: d.step += 1
	turn.ensure()
	d.vote03 = []; d.end03 = 0.0
	archive291 = d.get("radio291", [])
	d.erase("radio291")
	if v.level == 8: g.maps25.use(map_id())
func pack(): return d if active else { }
func receive(value):
	active = not value.is_empty()
	if active:
		if value.event != d.get("event", 0) and not value.line.is_empty(): remember291(value.line)
		d = value
		if not d.has("files"): turn.ensure()
func lobby():
	u.quote.text = "Visiten las dos ciudades antes de elegir. La patrulla defenderá el puente unida."
	var saved = not g.diary.from_room.is_empty()
	var needed = d.n if saved else 2
	u.confirm.disabled = g.mode != "host" or g.roster.size() < needed or g.pending
	if saved: u.quote.text = "Continúan desde " + g.diary.title(g.diary.from_room) + "   ·   Entren en el mismo orden."
	u.confirm.text = ("Empezar campaña" if not u.confirm.disabled else "Esperando al grupo")
	u.state_line.text = "Ecos   /   %d de %d" % [g.roster.size(), needed if saved else 4] + ("    /    IP    " + g.ips if g.mode == "host" else "")
func disable():
	archive291.clear()
	active = false
	d = { }
	clean()
func clean():
	turn.reset()
	radio291.hide()
	relato.clear()
	unit291.clear()
	spots.clear(); locals29.clear(); anchors.clear(); prop.clear(); actors.clear()
	route.clear(); route_eta = 0.0; mark_step = -1
	sound_id = -1; prev = -1; lockout = 0.0; next_ai = 0.0; mob_id = 10000
	way = null; emergency = null; mark = null
func map_id():
	if d.c == 10: return [4, 1, 0][d.result]
	return FIELD[d.c]
func depart():
	d.files = g.file02
	d.alma = g.keepsake
	jump(3)
func jump(c):
	turn.ensure()
	turn.branch()
	d.c = c
	d.crew = []; d.post = true; d.leader = 0
	if c in [4, 5] and not d.first: d.first = c
	d.step = 0; d.fight = false; d.hold = 0.0; d.grace = 0.0; d.line = ""; d.until = 0.0; d.votes = [-1, -1, -1, -1]; d.ambush = false
	d.choice = -1
	g.diary.active = true
	g.team = [-1, -1, -1, -1]
	g.roles = [0, 0, 0, 0]
	g.duel.enabled = false
	g.duel.story = false
	g.maps25.use(map_id())
	g.advance(8)
func spawn(n):
	var v = Vector3(-g.maps25.map.spawn, 0, (n - (d.n - 1) * 0.5) * 1.4)
	return v + Vector3.UP * 0.1
func equip(p):
	p.unlock |= 7
	p.mags = g.CAP.duplicate()
	p.stock[0] = maxi(p.stock[0], 36)
	p.stock[1] = maxi(p.stock[1], 96)
	p.stock[2] = maxi(p.stock[2], 18)
	p.weapon = 1
	p.kit = maxi(2, p.kit)
	g.grenades[p.slot] = 2
func pos(x, z):
	return g.arena.free_place(Vector3(x, 0, z)) - Vector3.UP * 1.06
func add(loc, label, action, kind, style = 2):
	spots.append([loc, label, action, kind, style])
func points():
	var m = g.maps25.map
	var home = pos(-m.home, 0)
	var north = pos(0, m.z[0])
	var south = pos(0, m.z[1])
	var base = pos(m.home, 0)
	var mid = pos(0, 0)
	var left = pos(-m.w * 0.47, -2)
	var right = pos(m.w * 0.43, 2)
	if d.c in [4, 5]:
		var start_idx = 0 if d.c == 4 else 2
		locals29 = [[pos(-m.w * 0.43, m.z[0] * 0.61), start_idx], [pos(m.w * 0.43, m.z[1] * 0.61), start_idx + 1]]
	match d.c:
		3:
			add(home, "Vidal", "Hablar con Vidal", "talk")
			add(north, "Grabadora 04", "Reproducir la caja negra", "tape")
			add(mid, "Desvío", "Dar corriente al cambio de vía", "guard")
			add(south, "Cabina de Mara", "Escuchar el turno de las seis", "archive293")
			add(pos(m.w * 0.23, m.z[1] * 0.42), "Último circuito", "E   Clínica de Arca     /     J   Agua de Ruptura", "relay293")
			add(base, "Dos destinos", "E   Neón     /     J   Puerto", "fork")
		4:
			add(home, "Inés", "Conocer a la médica de Arca", "talk", 0)
			add(north, "Reactor", "Reactivar el circuito de la clínica", "guard", 0)
			add(south, "Clínica", "E   Sacar a Inés     /     J   Llevar medicinas", "rescue", 0)
			add(base, "Transporte", "Salir de Neón", "exit", 0)
		5:
			add(home, "Simón", "Hablar con el piloto de Ruptura", "talk", 1)
			add(south, "Aduana", "Abrir el depósito confiscado", "cache", 1)
			add(north, "Astillero", "E   Cubrir a Simón     /     J   Salvar la carga", "rescue", 1)
			add(base, "Convoy", "Dejar el puerto", "exit", 1)
		6:
			add(home, "Vidal", "Localizar las dos antenas", "talk")
			add(south, "Ribera", "Silenciar la primera antena", "stealth")
			add(mid, "Celda 06", "E   Rescatar a Mara     /     J   Pasar de largo", "jail")
			add(north, "Aserradero", "Intervenir la segunda antena", "stealth")
			add(base, "Camión 04", "Recuperar la batería de reserva", "exit")
		7:
			add(home, "Mensajero", "Pedir acceso al archivo", "talk")
			add(north, "Oráculo", "Reproducir la orden original", "tape")
			add(south, "Ágora", "E   Difundir el acta     /     J   Borrarla", "proof")
			add(base, "Ascensor", "Volver a la estación", "exit")
		8:
			add(home, "Vidal", "Escuchar la última propuesta", "talk")
			add(pos(-m.w * 0.2, -10), "Arca", "Conservar el escudo", "vote", 0)
			add(pos(-m.w * 0.2, 10), "Ruptura", "Abrir las cápsulas", "vote", 1)
			if eligible(): add(mid, "Enlace", "Unir las dos redes", "vote", 2)
		9:
			add(home, "Puente oeste", "Abrir el corredor de evacuación", "talk")
			add(north, "Compuerta A", "Asegurar la primera compuerta", "guard", 0)
			add(south, "Último vagón", "E   Los heridos     /     J   La cuadrilla", "train", 1)
			add(base, "Transmisor", "Confirmar el destino del valle", "exit")
		10:
			add(home, ["Inés" if d.rescue & 1 else "El relevo", "Simón" if d.rescue & 2 else "El muelle", "La primera camilla"][d.result], "Escuchar la radio de Alma", "talk", d.result)
			add(left, "Frecuencia 312", "E   Dos golpes    /    J   Tres golpes", "reply", d.result)
func eligible(): return d.rescue == 3 and d.proof
func build():
	turn.ensure()
	if g.phase not in [1, 2, 8]: return
	if g.phase == 8:
		points()
		for pillar in g.arena.puente.pillars: pillar.hide()
		for p in g.peers.values(): p.yaw = -PI * 0.5
		g.yaw = -PI * 0.5
		u.net.show(); u.marker.show(); u.rail.show()
		for h in u.hud.get_children():
			if h is Label and h.text == "SALUD": h.text = "SALUD    +    KITS"
		if d.c == 6 and d.step < 4 and g.mode != "client": patrol()
	relato.build()
	turn.build()
	if g.mode != "client" and d.step == 0:
		for p in g.peers.values(): p.protect = maxf(p.protect, 2.0)
func speak(text, duration = 6.0):
	remember291(text)
	d.line = text; d.until = g.stage_time + duration; d.event += 1
func handle(ev):
	if not g or not menu: return false
	if menu.visible and g.mode == "menu" and ev is InputEventKey and ev.pressed:
		if ev.keycode == KEY_ESCAPE: menu.hide()
		return true
	if not active or g.busy or g.pending or (not g.ui.hud.visible) or g.ui.pause.visible: return false
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if g.phase == 8 and ev.physical_keycode == KEY_V: g.order(812); return true
		if g.phase == 8 and d.fight and ev.physical_keycode == KEY_B: g.order(813); return true
		if g.phase == 8 and ev.physical_keycode == KEY_J: g.order(811); return true
	return false
func order(id, k):
	if g.phase == 0:
		if k == 25 and id == 1 and g.roster.size() >= 2 and (g.diary.from_room.is_empty() or g.roster.size() == d.n): begin()
		return true
	if g.phase != 8: return false
	if turn.vote(id, k): return true
	if k == 2 and g.peers.has(id) and g.peers[id].dead <= 0 and turn.assist(g.peers[id]): return true
	if k not in [1, 811, 812, 813]: return k in [99, 98, 55, 54, 53]
	if not g.peers.has(id) or g.peers[id].dead > 0 or lockout > g.stage_time: return true
	var p = g.peers[id]
	if k == 813:
		unit291.signal_order(self, id)
		return true
	if k == 812:
		var b = near_voice(p)
		if b < 0 or d.fight: return true
		if not g.clear(p.body.position + Vector3.UP * 1.26, locals29[b % 2][0] + Vector3.UP * 1.21): return true
		speak(WITNESS[b][0] + "   /   " + WITNESS[b][1], 9.0)
		lockout = g.stage_time + 0.4
		if not d.tale & (1 << b):
			d.tale |= 1 << b
			if known() == 4:
				for mate in g.peers.values(): mate.kit += 1
				g.announce("Los vecinos reunieron un botiquín extra para cada integrante.")
		return true
	var j = objective(p)
	var r = spots[j]
	if r[0].distance_to(p.body.position) > 3.45 or not g.clear(p.body.position + Vector3.UP * 1.26, r[0] + Vector3.UP * 1.21):
		g.inform(id, "Acércate al marcador   ·   M muestra la ruta")
		return true
	if d.fight:
		g.inform(id, "Protege el perímetro y elimina a los atacantes")
		return true
	var alt = k == 811
	if alt and r[3] not in ["rescue", "fork", "proof", "relay293", "train", "jail", "reply"]: return true
	if r[3] == "vote":
		vote(p, r[4])
		return true
	if turn.choice(r, p, alt): return true
	apply_action(r, alt)
	return true
func apply_action(r, alt):
	lockout = g.stage_time + 0.38
	g.cue("relay", r[0], -9)
	match r[3]:
		"jail":
			turn.free_mara(alt)
		"train":
			d.lastcar = int(alt)
			speak("MUELLE   /   La cuadrilla llegó a las bombas. El Interventor ya no tiene escudo." if alt else "CLÍNICA   /   Cerramos el vagón. Busquen la espalda del Interventor cuando alce el escudo.", 5.0)
			defend()
		"reply":
			d.knock03 = 3 if alt else 2
			finish()
		"archive293":
			step()
			speak("MARA   /   Queda corriente para una línea. Elijan entre la clínica y las bombas del puerto.", 6.0)
		"relay293":
			if d.relay293 != -1: return true
			d.relay293 = int(alt)
			step()
			speak("MARA   /   Corriente para " + ("las bombas del puerto." if alt else "la clínica."))
			store293()
			g.diary.save(g, true)
		"talk":
			if d.c in [4, 5] and d.relay293 == d.c - 4 and not d.gift293:
				d.gift293 = true
				for mate in g.peers.values():
					if d.c == 4: mate.kit += 2
					else: mate.stock[1] += 72
				g.announce("+2 botiquines por persona" if d.c == 4 else "+72 cartuchos por persona")
			if d.c == 8:
				speak("ALMA   /   ¡No respondas si oyes tu voz! El Consejo copió nuestras señales.", 5.0)
				defend()
			else:
				speak(turn.echo() if d.c == 10 else relato.words(), 7.0)
				step()
		"tape":
			step()
			speak("ARCHIVO   /   El Consejo reservó la segunda batería para la ciudad alta. Vidal tenía la llave." if d.c == 3 else "ARCHIVO   /   Vidal guardó la llave. La orden de cerrar la vía vino del Consejo.", 7.0)
		"fork": jump(5 if alt else 4)
		"guard": defend()
		"cache":
			speak("SIMÓN   /   Aquí están las pilas de los respiradores. Las robamos para sacar un barco con cuarenta familias.")
			for q in g.peers.values(): q.stock[1] += 48
			defend()
		"rescue":
			var bit = 1 if d.c == 4 else 2
			if alt:
				d.lost |= bit
				for q in g.peers.values(): q.kit += 2; q.stock[1] += 72
				speak("VIDAL   /   Las medicinas van al refugio. Ya no oigo a Inés." if bit == 1 else "VIDAL   /   Llegaron las baterías a la clínica. Simón no está con ellas.")
				step()
			else:
				d.rescue |= bit
				speak("VIDAL   /   ¡Cúbranme! Voy a sacar a " + ("Inés de la clínica." if bit == 1 else "Simón del barco."))
				defend()
		"stealth":
			if d.step == 1: speak("VIDAL   /   Una menos. Agáchense cerca de los vigías. Si oyen un disparo, pedirán ayuda.")
			else:
				d.route = d.covert
				speak("VIDAL   /   Los vigías no nos vieron. Tenemos el código del puente." if d.covert else "VIDAL   /   Las dos antenas están apagadas. Ya podemos ir al camión.")
				for key in g.mobs.keys(): g.remove_mob(key)
			step()
		"proof":
			d.proof = not alt
			if alt: speak("VIDAL   /   Nadie verá mi firma. Ni las direcciones de esas familias."); step()
			else: speak("INÉS   /   La ciudad está escuchando. No dejen caer el transmisor." if d.rescue & 1 else "RADIO   /   Transmisión en curso. Defiendan la consola."); defend()
		"exit":
			if d.c == 5: turn.departed()
			if d.c == 10: finish()
			elif d.c == 9: jump(10)
			elif d.c == 7: jump(8)
			elif d.c == 6: jump(7)
			elif chapter() == 4: jump(9 - d.c)
			else: jump(6)
	return true
func store293():
	if g.mode == "client" or d.get("relay293", -1) not in [0, 1]: return
	g.quality.cfg.set_value("mundo293", "derivacion", d.relay293)
	if not g.in_test and not g.diary.sandbox:
		if g.quality.cfg.save("user://ajustes10.cfg") != OK: g.announce("No se pudo guardar el último circuito en el perfil")
func step():
	d.step = mini(d.step + 1, spots.size() - 1)
	d.hold = 0.0
	d.fight = false
	route_eta = 0.0
	if d.c == 5 and d.step == 3: turn.launch()
	if d.c == 8 and d.step == 1:
		speak("VIDAL   /   Cada uno debe elegir su consola. Si cambias de opinión, vuelve a pulsar E antes del cierre.", 8.0)
	if d.c in [4, 7] and d.step == 3: turn.save_once()
	if d.c == 6 and d.step == 4: turn.save_once()
	if d.c == 9 and d.step == 3: turn.save_once()
func vote(p, side):
	if d.grace > 0 and d.votes[p.slot] != -1 and d.votes[p.slot] != side: d.grace = 0.0
	d.votes[p.slot] = side if d.votes[p.slot] != side else -1
	for q in g.peers.values():
		if d.votes[q.slot] < 0:
			d.grace = 0.0
			return
	d.grace = 5.0
func resolve():
	var a = d.votes.count(0)
	var b = d.votes.count(1)
	var truce = d.votes.count(2)
	if truce > 0 and truce != d.n:
		d.votes = [-1, -1, -1, -1]
		speak("VIDAL   /   El enlace requiere unanimidad. Vuelvan a elegir juntos antes de cruzar.", 8.0)
		return
	d.pact = true
	d.result = 2 if truce else (d.votes[0] if a == b else int(b > a))
	jump(9)
func after_duel():
	d.result = g.victor
	d.score = g.points.duplicate()
	g.settings.clear()
	g.open_center = false
	g.squad.reset()
	g.duel.smoke.clear()
	jump(10)
func finish():
	g.victor = 0 if d.result == 2 else d.result
	g.advance(6)
func objective(p):
	if d.c != 8 or d.step != 1: return d.step
	var nearest = 1
	var dist = INF
	for j in range(1, spots.size()):
		var delta = p.body.position.distance_squared_to(spots[j][0])
		if delta < dist: dist = delta; nearest = j
	return nearest
func spawn_foe(point, shooter = false):
	mob_id += 1
	var v = g.arena.free_place(point)
	g.mob(mob_id, v, 1 if shooter else 0, 2, 1 if shooter else 0)
	var m = g.mobs[mob_id]
	m.max = (105 if shooter else 89) + g.expedition.difficulty * 8
	m.hp = m.max
	m.cool = 1.4
	m.remember = 0.0
	m.anchor = v
	m.mark = v
	enemy.tune(m)
func patrol():
	for i in 4:
		var q = spots[1 + int(i / 2)][0]
		spawn_foe(q + Vector3(-10 if i % 2 else 11, 0, -5 if i % 2 else 7), true)
func defend():
	g.tactics292.reset()
	d.fight = true
	d.hold = 0.0
	unit291.begin(self)
	var center = spots[d.step][0]
	var count03 = (5 if d.c == 9 else 3) + d.n
	if d.c == 8: count03 = d.n + 2
	if d.c == 9 and d.step == 2: count03 = d.n + 2
	for i in range(count03):
		var v = Vector3(13.0 + i % 3 * 3.0, 0, 0).rotated(Vector3.UP, i * 2.4)
		var shooter = (i % 3 == 1 and d.c in [5, 7, 9]) or (i == 2 and d.c in [5, 9]) or (i == 0 and d.c == 9) or (i in [0, 4] and d.c == 4)
		if d.c == 9 and d.step == 2 and i == count03 - 1:
			mob_id = 10989; shooter = true
		spawn_foe(center + v, shooter)
func tick(dt):
	if d.c == 5: turn.escape_tick()
	if d.grace > 0.0:
		d.grace = maxf(0.0, d.grace - dt)
		if d.grace == 0.0: resolve(); return
	if d.fight:
		var close = false
		for p in g.peers.values():
			if p.dead <= 0 and p.body.position.distance_to(spots[d.step][0]) < 11.0: close = true
		if close: d.hold += dt
		turn.double_hold(dt)
		if d.hold >= duration() and g.mobs.is_empty():
			if spots[d.step][3] == "rescue":
				speak("INÉS   /   No me voy sin la lista de pacientes. Dame un minuto." if d.c == 4 else "SIMÓN   /   Me salvaste la vida. Mi motor es tuyo.")
			else: speak("VIDAL   /   Sector asegurado. La ruta está despejada.", 3.0)
			for p in g.peers.values(): p.stock[1] += 36
			step()
	if d.c == 6 and d.step in [1, 2, 3] and d.covert:
		for p in g.peers.values():
			if p.loud > 0.76: alarm(); break
	next_ai += dt
	if next_ai < 0.083: return
	var delta = next_ai
	next_ai = 0.0
	g.tactics292.role_update()
	unit291.tick(self, delta)
	for id in g.mobs.keys():
		if g.mobs.has(id): hunt(g.mobs[id], delta)
func duration():
	if d.c == 8: return 4.5
	if d.c == 9: return 11.0 if d.route else 14.0
	return 7.0 if d.c in [4, 5] and d.relay293 == d.c - 4 else 9.0
func alarm():
	if not d.covert: return
	d.covert = false
	d.ambush = true
	speak("VIDAL   /   ¡Nos vieron! Llegan refuerzos. Corta las antenas aunque te sigan.", 6.0)
	g.cue("alarm", spots[d.step][0], -7)
	for j in 3: spawn_foe(spots[d.step][0] + Vector3(11, 0, 7 - j * 6), j == 0)
func choose02(m, q):
	var previous = g.peers.get(m.get("track02", -1))
	if previous and previous.dead <= 0.0 and (m.warn > 0 or m.wind > 0 or g.stage_time < m.get("select02", 0.0)):
		return previous
	if m.warn > 0 or m.wind > 0:
		m.warn = 0.0
		m.wind = 0.0
		m.cool = maxf(0.5, m.cool)
	var best = INF
	var pick = null
	for id in g.peers:
		var actor = g.peers[id]
		if actor.dead > 0: continue
		var goal = actor.body.position + Vector3.UP
		var value = q.distance_squared_to(goal)
		if previous == actor: value *= 0.84
		if g.peers.size() > 1 and value < 441.0 and not g.clear(q, goal): value += 475.0
		if m.trial and d.fight:
			for other in g.mobs.values():
				if other.warn > 0 and other.get("track02", -1) == id: value += 185.0
		if value < best:
			best = value
			pick = actor
			m.track02 = id
	m.select02 = g.stage_time + 0.27 + 0.03 * (int(m.body.get_meta("bot")) % 5)
	return pick
func hunt(m, dt):
	var q = m.body.position
	var nearest = choose02(m, q)
	if not nearest: return
	var target = nearest.body.position + Vector3.UP
	var dist = q.distance_to(target)
	var visible = g.clear(q, target)
	m.cool -= dt
	m.wind = maxf(0.0, m.wind - dt)
	m.swing = maxf(0.0, m.swing - dt)
	if d.c == 6 and d.covert:
		var phase = g.stage_time * 0.52 + int(m.body.get_meta("bot")) * 2.04
		var vec = Vector3(cos(phase), 0, sin(phase))
		var direction = Vector3.FORWARD.rotated(Vector3.UP, m.body.rotation.y)
		var cone = direction.dot(q.direction_to(target))
		var pulse = m.get("type03", 0) == 6 and fposmod(g.stage_time, 6.0) > 4.5 and dist < 10.0 and not nearest.low
		if visible and (pulse or dist < 3.1 or (cone > 0.26 and dist < (6.8 if nearest.low else 17.0)) or (nearest.sprint and dist < 10.0)) and d.step in [1, 2, 3]: alarm()
		else: g.travel(m, m.origin + vec * 3.4, dt, 1.52); return
	if d.fight and not visible and d.hold > 21.0 and m.has("type03"):
		var stalled = q.distance_squared_to(m.get("safety03", q)) < 2.0
		if not m.has("check03") or g.stage_time >= m.check03:
			if m.has("check03") and stalled:
				var route03 = g.arena.path(spots[d.step][0], q)
				if route03.size() > 6:
					var v = route03[5]
					var dest = Vector3(v.x, 1.06, v.y)
					var hidden = true
					for person in g.peers.values():
						if person.dead <= 0 and g.clear(q, person.body.position + Vector3.UP): hidden = false
					if hidden: m.body.position = dest; m.repath = 0.0; return
			m.safety03 = q
			m.check03 = g.stage_time + 4.0
	if enemy.behavior(m, nearest, visible, dist, dt): return
	if m.warn <= 0 and m.trial == 1 and g.tactics292.guard(m, target, visible, dist, dt): return
	if m.warn <= 0 and unit291.maneuver(self, m, nearest, visible, dist, dt): return
	var reach = 19.0 if m.trial == 1 else 2.22
	if dist <= reach and visible:
		m.body.rotation.y = atan2(q.x - target.x, q.z - target.z)
		if m.warn <= 0 and m.cool <= 0 and m.wind == 0.0:
			m.wind = 0.68 if m.trial else 0.44
			m.mark = target
			m.cool = 1.6
			m.swing = 0.35
			m.warn = 1.0
		elif m.warn > 0 and m.wind <= 0.0:
			m.warn = 0.0
			if m.trial:
				g.cue("w1", q, -9)
				g.tracer(q + Vector3.UP * 0.26, m.mark, "ffab55")
			else: g.cue("growl", q, -11)
			if (not m.trial or m.mark.distance_to(target) < 1.14) and visible: g.hurt(nearest, 11 + g.expedition.difficulty * 4 if m.trial else 20 + g.expedition.difficulty * 5)
	else:
		m.warn = 0.0
		g.travel(m, target, dt, 3.75 if m.trial else 4.75)

		if d.fight and d.hold > 23 and dist > 7.0:
			var center = spots[d.step][0]
			var path = g.arena.path(center, q)
			if path.size() > 6:
				var at = path[5]
				m.body.position = Vector3(at.x, 1.06, at.y)
				m.repath = 0.0
func destination(p):
	if d.fight and d.hold >= duration() and g.mobs.size():
		var best = INF
		var q = Vector3.ZERO
		for m in g.mobs.values():
			var l = m.body.position.distance_squared_to(p.body.position)
			if l < best: q = m.body.position; best = l
		return q
	return spots[objective(p)][0]
func guide():
	if d.fight: return "Defiende la señal en un radio de 11 m. Elimina a los atacantes."
	if d.c == 8 and d.step == 1 and d.n > 1: return "Mayoría entre Arca y Ruptura. Desempata el anfitrión. Enlace exige unanimidad." if eligible() else "La mayoría decide. Desempata el anfitrión. Todos defienden el puente."
	if d.c == 8 and d.step == 1: return "Azul protege las casas. Naranja libera las cápsulas." + (" Verde une ambas redes si todos aceptan." if eligible() else "")
	if d.c == 6 and d.step == 2: return "Mara está en el puesto central. La cerradura está enlazada con las dos antenas."
	if d.c == 6 and d.step in [1, 2, 3]: return "Ctrl para agacharte. Evita los conos de luz y el ruido de los disparos." if d.covert else "El Consejo ha dado la alarma. Aún puedes apagar los transmisores."
	var goal = spots[d.step]
	if goal[3] == "reply": return "Dos golpes para pedir ayuda. Tres para decir que sigues aquí."
	if goal[3] == "train": return "El tren admite una sola carga. Acérquense al andén para dar la orden."
	if goal[3] == "rescue": return "El rescate exige defender la posición. Si eliges la carga, pierdes al compañero y ganas equipo."
	if goal[3] == "proof": return "Revelar la orden alertará a los guardias. Borrarla protege a Vidal."
	if goal[3] == "archive293": return "El reloj se paró a las 05:59. Busca la grabación de la cabina 06."
	if goal[3] == "relay293": return "Solo queda un circuito. La patrulla decide qué barrio recibirá corriente."
	if goal[3] == "fork": return "Visitarás ambos lugares. Solo estás eligiendo a quién conocer primero."
	if goal[3] == "exit" and d.c in [4, 5]: return "Sigue al transporte para viajar a " + (("Puerto de Ceniza." if d.c == 4 else "Distrito Neón.") if chapter() == 4 else "Bosque Rojo.")
	return ["", "", "", "La grabadora del andén conserva el último intercambio entre las dos brigadas.", "En la clínica de Arca la corriente se agota. Reactiva el circuito de reserva.", "El puerto de Ruptura guarda el manifiesto del último convoy.", "Sigue el cable rojo hasta el camión que nunca llegó al andén.", "Los documentos del Consejo guardan la orden que separó a las brigadas.", "Reúne al grupo. Esta vez cada persona decidirá por sí misma.", "Defiendan las dos compuertas para abrir el corredor del puente.", "Recorre el último tramo y escucha lo que queda al otro lado."][d.c]
func hud(p):
	if not d or spots.is_empty(): return
	var idx = objective(p)
	var r = spots[idx]
	u.plano.visible = Input.is_physical_key_pressed(KEY_M) and not u.pause.visible
	if u.plano.visible: u.plano.queue_redraw()
	u.trim10(p)
	u.title.text = "%02d    /    %s" % [chapter(), g.maps25.NAMES[map_id()].to_upper()]
	u.score.text = NAMES[d.c] if d.c != 10 else EPILOGUE[d.result]
	u.hint.text = "M   Plano     E   Interactuar\nO   Radio     Q   Auxilio" if d.n > 1 else "M   Plano     E   Interactuar\nO   Radio     V   Testigos"
	u.hint.visible = true
	u.cue10.text = ""
	u.card.show(); u.subtitle.show()
	var dest = destination(p)
	u.orient(g.yaw, dest - p.body.position, "Atacante" if d.fight and d.hold >= duration() else r[1])
	u.prompt.text = ""
	u.task.text = ("%02d   /   %02d     ·     " % [d.step + 1, spots.size()]) + r[2] if not r[2].begins_with("E   ") else r[1] + "   ·   Elige una opción"
	u.subtitle.text = d.line if d.until > g.stage_time else guide()
	if d.fight:
		u.cue10.text = "B    ·    " + ("Reagrupar al equipo" if d.get("post", true) else "Cubrir la consola")
		u.task.text = "Defensa   %d / %d s      ·      %d enemigos" % [mini(int(d.hold), int(duration())), int(duration()), g.mobs.size()]
		if p.body.position.distance_to(r[0]) > 11.0 and d.hold < duration(): u.prompt.text = "Vuelve al perímetro"
	elif d.c == 8 and d.step:
		var v = d.votes[g.slot]
		u.task.text = "Arca   %d     ·     Ruptura   %d" % [d.votes.count(0), d.votes.count(1)] + ("     ·     Enlace   %d" % d.votes.count(2) if eligible() else "")
		u.cue10.text = ("Tu elección   /   " + SIDES[v] if v >= 0 else "Elige una consola") + ("   ·   Cierre en %d s" % ceili(d.grace) if d.grace > 0 else "")
	if not d.fight and r[0].distance_to(p.body.position) <= 3.45:
		u.prompt.text = r[2] if r[2].begins_with("E   ") else ("E    ·    Cancelar elección" if d.c == 8 and d.step and d.votes[g.slot] == r[4] else "E    ·    " + r[2])
	if not d.fight and not locals29.is_empty():
		var who = near_voice(p)
		if who >= 0: u.cue10.text = "V    ·    Escuchar a " + WITNESS[who][0].capitalize()
		elif d.step > 0 and d.until < g.stage_time: u.cue10.text = "M    ·    Vecinos del valle    /    %d de 4" % known()
	if prev != d.step or route_eta <= g.stage_time:
		route = g.arena.path(p.body.position, dest)
		route_eta = g.stage_time + 0.6
		prev = d.step
	relato.markers(p)
	show_radio291(Input.is_physical_key_pressed(KEY_O) and not u.pause.visible and not u.plano.visible)
func chart(map, p):
	unit291.draw_map(self, map)
	turn.chart(map)
	var pts = PackedVector2Array()
	for q in route: pts.append(map.at(Vector3(q.x, 0, q.y)))
	if pts.size() > 1: map.draw_polyline(pts, Color("ffe2a588"), 2.0, true)
	for q in g.peers.values():
		var xy = map.at(q.body.position)
		map.draw_circle(xy, 8.0, Color("6eeadd"))
		if q == p: map.draw_line(xy, xy + Vector2.UP.rotated(-g.yaw) * 23, Color.WHITE, 3.0)
	for local in locals29:
		var xy = map.at(local[0])
		var ink = Color("81a795") if d.tale & (1 << local[1]) else Color("ffe5a4")
		map.draw_arc(xy, 8.0, 0.0, TAU, 16, ink, 2.0)
		map.words("V    " + WITNESS[local[1]][0].capitalize(), xy + Vector2(-21, -14), 14, ink)
	for j in spots.size():
		var r = spots[j]
		var xy = map.at(r[0])
		var highlighted = j == objective(p) or (d.step and d.c == 8 and j > 0)
		var color = Color(COLOR[r[4]]) if highlighted else Color("708690")
		map.draw_circle(xy, 9.0, color)
		map.words(r[1], xy + Vector2(-16, -14), 14, color)
	map.words("RUTA    /    " + spots[objective(p)][1].to_upper() + "     ·     E   Interactuar", Vector2(190, 647), 16, Color("ffe2a5"))
func draw(p, dt):
	if g.phase in [1, 2, 8]:
		relato.draw(p, dt)
		if g.phase == 8:
			unit291.render(self, dt)
			turn.field(p)
		elif not u.pause.visible and not u.plano.visible and g.stage_time > 4.0 and g.stage_time < 13.0:
			turn.note("EXPLORACIÓN LIBRE\nPulsa E en el puesto para iniciar la ronda." if g.phase == 1 and g.wave < 0 else "BATIDORES\nVienen en pareja. Vigila los flancos." if g.phase == 1 else "OYENTES\nAgáchate. Corren al último ruido.")
		else: turn.notice.hide()
	if g.phase == 5 and not g.ui.pause.visible and g.duel.phase == g.duel.PREVIA:
		u.cue10.text = "09    /    " + ("Arca protege el escudo" if g.team[g.slot] == 0 else "Ruptura abre las cápsulas") + "    ·    Gana tres rondas"
func final_card(bg):
	relato.ending(bg)
func remember_match():
	if last_match or g.war.measured or g.in_test or g.duel.story or g.war.rule == 8 or g.duel.phase != g.duel.FINAL: return
	var side = g.war.winner if g.war.rule >= 4 else (g.duel.flag.victor if g.duel.flag.rules else (0 if g.points[0] > g.points[1] else 1))
	if side not in [0, 1] or g.war.rule == 7: return
	last_match = true
	news[g.maps25.current] = [side, int(g.points[0]), int(g.points[1])]
	var f = ConfigFile.new()
	f.set_value("historia", "frentes", news)
	f.save("user://frente29.cfg")



var radio291
var archive291 = []
var rows291 = []
var state291
var channel291
func setup_radio291():
	radio291 = u.panel(u.hud, Vector2(54, 154), Vector2(522, 417), Color("071823f9"))
	u.panel(radio291, Vector2.ZERO, Vector2(4, 417), Color("ffa864"))
	channel291 = u.label(radio291, "", 24, 13, 476, 35, 15, u.AMBER, true)
	state291 = u.label(radio291, "", 24, 51, 480, 29, 16, Color("99dcd9"), true)
	for i in 4:
		u.panel(radio291, Vector2(24, 88 + i * 80), Vector2(470, 1), Color("264253"))
		var row = u.label(radio291, "", 24, 89 + i * 80, 473, 78, 15, u.PAPER, i == 0)
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.clip_text = true
		rows291.append(row)
	radio291.hide()
func remember291(line):
	archive291.push_front(line)
	if archive291.size() > 4: archive291.pop_back()
func show_radio291(open):
	radio291.visible = open
	if not open: return
	channel291.text = "RADIO   /   %02d     ·     %s" % [chapter(), NAMES[d.c].to_upper()]
	var names = []
	if d.rescue & 1: names.append("Inés")
	if d.rescue & 2: names.append("Simón")
	state291.text = "Voces   %d / 4     ·     Rescates   %s" % [known(), "Pendientes" if names.is_empty() else " y ".join(names)]
	for i in 4:
		rows291[i].text = archive291[i] if archive291.size() > i else ("Sin mensajes de radio." if i == 0 else "")
