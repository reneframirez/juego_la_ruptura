extends RefCounted

const TYPES = ["Agua", "Provisiones", "Repuestos", "Botiquín", "Munición", "Armero", "Mochila", "Fusible", "Módulo", "Batería", "Refugio", "Transmisor", "Helipuerto"]
const PLACES = ["Cuartel", "Antena", "Helipuerto", "Posta", "Cruce", "Gasolinera", "Aserradero", "Refugio", "Mercado"]
const ENEMIES = ["Errante", "Corredor", "Coloso", "Aullador", "Acechador", "Trepador", "Reptante", "Blindado", "Demoledor", "Nocturno"]
var t = preload("res://Tierra28.gd").new()
const POS = [Vector3(-100, 0, -100), Vector3(0, 0, -100), Vector3(100, 0, -100), Vector3(-100, 0, 0), Vector3(-15, 0, -12), Vector3(100, 0, -12), Vector3(-100, 0, 100), Vector3(0, 0, 112), Vector3(100, 0, 100)]
const RELICS = [6, 3, 5]
const KEYS = [KEY_H, KEY_J, KEY_B, KEY_N, KEY_G, KEY_V]
var g
var world = preload("res://Cuenca26.gd").new()
var director = preload("res://Horda26.gd").new()
var view = preload("res://Bitacora26.gd").new()
var active = false
var number = 1
var saved = { }
var town294 = false
var ridge295 = false
var seed26 = 0
var elapsed = 0.0
var packs = []
var parts = 0
var signal_time = -1.0
var rescued = false
var defended = false
var stamps = []
var clock = 0.0
var noise = []
var lost = []
var fall_count = 0
var last_note = ""
var reached = 0
func setup(game):
	g = game
	director.s = self
	view.setup(self)
	t.setup(self)
func old_path(lan):
	return "user://" + ("ensayo_" if g.in_test or not OS.get_cmdline_user_args().is_empty() and OS.get_cmdline_user_args()[0].begins_with("qa") else "") + ("patrulla26.cfg" if lan else "solo26.cfg")
func path(lan):
	return "user://" + ("ensayo_" if g.in_test or str(OS.get_cmdline_user_args()).contains("qa") else "") + ("grupo28_" if lan else "solo28_") + str(t.rules[19]) + ".cfg"
func read_save(lan):
	var cfg = ConfigFile.new()
	var file = path(lan)
	if not FileAccess.file_exists(file) and t.rules[19] == 0: file = old_path(lan)
	if not FileAccess.file_exists(file): return { }
	if cfg.load(file) != OK and cfg.load(file + ".prev") != OK: return { }
	var d = cfg.get_value("zona", "refugio", { })
	if not d is Dictionary or d.get("v", 0) not in [26, 28] or not d.get("players", 0) in [1, 2, 3, 4]: return { }
	if d.get("packs", []).size() != 4 or d.get("gear", []).size() != d.players: return { }
	return d
func start(lan, resuming = false):
	if g.mode != "menu": return
	saved = read_save(lan) if resuming else { }
	if resuming and saved.is_empty():
		g.ui.status.text = "El guardado no está disponible"
		return
	number = saved.get("players", 1)
	active = true
	g.diary.active = false
	g.duel.enabled = false
	if lan:
		g.start_host()
		if g.mode == "menu": active = false
	else:
		g.mode = "solo"
		g.roster = { 1: 0 }
		begin()
func begin():
	if not saved.is_empty() and g.roster.size() != number: return
	number = g.roster.size()
	g.team = [0, 0, 0, 0]
	g.settings.clear()
	g.roles = [0, 0, 0, 0]
	g.advance(7)
func lobby():
	var u = g.ui
	var needed = number if not saved.is_empty() else 0
	u.quote.text = "Reúnan las tres piezas de radio. En la antena, una transmisión de 90 segundos avisará al equipo de rescate."
	if needed: u.quote.text = "Reanudación desde el refugio. Únanse en el mismo orden para recuperar sus mochilas."
	u.confirm.disabled = g.mode != "host" or g.pending or (needed > 0 and g.roster.size() != needed)
	u.confirm.text = "Empezar supervivencia" if g.mode == "host" else "Esperando al anfitrión"
	u.state_line.text = "Valle Cero   /   %d de %d   ·   Supervivencia" % [g.roster.size(), needed if needed else 4] + ("    /    IP   " + g.ips if g.mode == "host" else "")
	if g.noche.on:
		u.quote.text = "LA ÚLTIMA NOCHE    /    Defiendan la señal por oleadas. Enter para acortar la preparación."
		u.confirm.text = "Empezar la noche" if g.mode == "host" else "Esperando al anfitrión"
func spawn(n):
	return Vector3((n - 1.5) * 1.63, 0.12, 126.0)
func boot():
	elapsed = 0.0
	parts = 0
	reached = 0
	seed26 = 260 if g.in_test else randi_range(1, 9000000)
	signal_time = -1.0
	rescued = false
	defended = false
	fall_count = 0
	stamps = [[], [], [], []]
	lost = [[], [], [], []]
	noise = []
	packs = []
	last_note = ""
	clock = 0.0
	for j in 4: packs.append([87.0, 86.0, 1, 1, 0])
	for p in g.peers.values():
		p.stock[0] = 24
		p.kit = 1
		p.grace = 0.0
		p.fallen26 = false
		g.grenades[p.slot] = 1
	if not saved.is_empty() and g.mode != "client":
		parts = saved.parts
		reached = saved.reached
		packs = saved.packs.duplicate(true)
		elapsed = saved.time
		seed26 = saved.seed
		stamps = saved.stamps.duplicate(true)
		signal_time = saved.relay
		fall_count = saved.falls
		lost = saved.lost.duplicate(true)
		for p in g.peers.values():
			var v = saved.gear[p.slot]
			p.hp = v[0]
			p.mags = v[1].duplicate()
			p.stock = v[2].duplicate()
			p.weapon = v[3]
			p.unlock = v[4]
			p.kills = v[5]
			p.kit = v[6]
			g.grenades[p.slot] = v[7]
			g.pack_blade[p.slot] = v[8]
		last_note = "Partida recuperada"

	director.reset()
	t.init_world(saved)
	saved = { }
	view.reset()
	for o in g.peers.values(): o.body.collision_mask = 17; o.body.floor_max_angle = 1.0
	if g.noche.on: g.noche.boot()
	world.light(scaled())
func store_game(id, final_fall = false):
	if g.war.measured or g.noche.on: return
	if id != 1:
		g.inform(id, "El anfitrión guarda la partida en el refugio")
		return
	if not final_fall and signal_time >= 0 and signal_time < 90:
		g.inform(id, "Terminen la transmisión antes de guardar")
		return
	var gear = []
	for j in number:
		var p = g.teammate(j)
		if not p or (p.dead > 0 and not t.d.perma[j]):
			g.inform(id, "Reanima a tu equipo antes de guardar")
			return
		gear.append([p.hp, p.mags, p.stock, p.weapon, p.unlock, p.kills, p.kit, g.grenades[j], g.pack_blade[j]])
	var positions = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	for p in g.peers.values(): positions[p.slot] = p.body.position if t.ride(p.slot) < 0 else p.body.position + Vector3.RIGHT * 3.0
	var cfg = ConfigFile.new()
	cfg.set_value("zona", "refugio", { "v": 28, "town294": town294, "ridge295": ridge295, "tierra": t.d, "positions": positions, "near": t.save_rows(), "players": number, "gear": gear, "parts": parts, "reached": reached, "packs": packs, "time": elapsed, "seed": seed26, "stamps": stamps, "relay": signal_time, "falls": fall_count, "lost": lost })
	var file = path(g.mode == "host")
	var ok = cfg.save(file + ".tmp") == OK
	if ok:
		var dir = DirAccess.open("user://")
		if FileAccess.file_exists(file):
			if FileAccess.file_exists(file + ".prev"): dir.remove(file + ".prev")
			ok = dir.rename(file, file + ".prev") == OK
		if ok: ok = dir.rename(file + ".tmp", file) == OK
		if not ok and not FileAccess.file_exists(file): dir.rename(file + ".prev", file)
	last_note = "Guardado   ·   Día %d   %s" % [day(), hour()] if ok else "No se pudo guardar"
	g.announce(last_note)
func pack():
	if not active or g.phase != 7 or t.d.is_empty(): return []
	return [number, elapsed, packs, parts, signal_time, rescued, stamps, seed26, lost, fall_count, reached, defended, t.pack(), g.noche.pack()]
func read(v):
	if v.is_empty(): return
	number = v[0]
	elapsed = v[1]
	packs = v[2]
	parts = v[3]
	signal_time = v[4]
	rescued = v[5]
	stamps = v[6]
	seed26 = v[7]
	lost = v[8]
	fall_count = v[9]
	reached = v[10]
	defended = v[11]
	if v.size() > 12: t.read(v[12])
	if g.noche.on and v.size() > 13: g.noche.read(v[13])
func daylight(): return [420.0, 900.0, 1800.0, 3600.0][t.rules[1]]
func span(): return daylight() + [180.0, 420.0, 900.0, 1800.0][t.rules[2]]
func day(): return 1 + floori(elapsed / span())
func night(): return g.noche.mode != 0 if g.noche.on else fposmod(elapsed, span()) >= daylight()
func scaled():
	if g.noche.on: return 388.0 if not night() else (517.0 if g.noche.wave % 5 == 3 else 431.0)
	var tm = fposmod(elapsed, span())
	return 420.0 * tm / daylight() if tm < daylight() else 420.0 + 180.0 * (tm - daylight()) / (span() - daylight())
func hour():
	var tm = scaled()
	var mins = int(360.0 + tm * 720.0 / 420.0 if tm < 420 else 1080.0 + (tm - 420.0) * 4.0) % 1440
	return "%02d:%02d" % [int(mins / 60), mins % 60]
func owned(i, n):
	var t = int(world.data.boxes[i][2])
	if g.noche.on and t >= 7: return true
	if t < 7: return i in stamps[n]
	if t <= 9: return bool(parts & (1 << (t - 7)))
	return false
func focus(p):
	var near = -1
	var d = 3.1
	var pt = p.body.position
	for i in world.nodes.size():
		var q = world.nodes[i].position
		var m = pt.distance_to(q)
		if m < d and not owned(i, p.slot) and g.clear(pt + Vector3.UP, q + Vector3.UP * 0.68):
			near = i
			d = m
	return near
func priority(p):
	if parts == 7: return 2 if signal_time >= 90.0 else 1
	var r = 6
	var closest = INF
	for j in 3:
		if parts & (1 << j): continue
		var d = p.body.position.distance_squared_to(POS[RELICS[j]])
		if d < closest:
			r = RELICS[j]
			closest = d
	return r
func collect(id, p, i):
	var n = p.slot
	var b = packs[n]
	var t = int(world.data.boxes[i][2])
	if t >= 7 and t <= 9:
		parts |= 1 << (t - 7)
		g.announce(g.NAMES[n] + " encontró " + TYPES[t].to_lower() + "   ·   " + str(count_parts()) + "/3")
		call_noise(p.body.position, 35.0, 5.0)
		return
	if t == 10:
		store_game(id)
		return
	if t == 11:
		if parts != 7: g.inform(id, "Faltan piezas   ·   Consulta el mapa con M")
		elif signal_time < 0:
			signal_time = 0.0
			g.announce("Señal abierta   ·   Protejan la antena durante 90 segundos")
			director.due = 0.0
		elif signal_time >= 90.0: g.inform(id, "Rescate confirmado en el helipuerto")
		return
	if t == 12:
		if signal_time < 90.0:
			g.inform(id, "Hace falta contactar al rescate desde la antena")
			return
		for o in g.peers.values():
			if self.t.d.perma[o.slot]: continue
			if o.dead > 0 or o.body.position.distance_to(POS[2]) > 10.0:
				g.inform(id, "Reúnanse todos en el helipuerto   ·   Radio de 10 m")
				return
		rescued = true
		g.announce("Rescate confirmado")
		return
	if i in stamps[n]: return
	stamps[n].append(i)
	var msg = ""
	var roll = absi(hash("%d/%d/%d" % [seed26, i, day()]))
	match t:
		0:
			b[3] += 2
			msg = "Dos botellas de agua"
		1:
			b[2] += 2
			msg = "Dos raciones"
		2:
			b[4] += 3
			msg = "Tres repuestos   ·   B botiquín   /   N munición"
		3:
			p.kit += 2
			msg = "Dos botiquines"
		4:
			p.stock[p.weapon] += g.CAP[p.weapon] * 2
			g.grenades[n] = mini(3, g.grenades[n] + 1)
			msg = "Munición de " + g.TYPE[p.weapon] + " y granada"
		5:
			var w = 1 + roll % 10
			if world.nodes[i].position.z > 90 and world.nodes[i].position.x > -60: w = 1 if day() == 1 else w
			elif world.nodes[i].position.x <= -90 and world.nodes[i].position.z > 60: w = 2
			if p.unlock & (1 << w):
				for j in range(1, 11):
					var a = 1 + (w - 1 + j) % 10
					if not p.unlock & (1 << a):
						w = a
						break
			p.unlock |= 1 << w
			p.stock[w] += g.CAP[w] * 2
			p.load = 0.0
			p.weapon = w
			msg = "Arma equipada   ·   " + g.TYPE[w]
		6:
			b[2] += 1
			b[3] += 1
			b[4] += 2
			p.stock[p.weapon] += g.CAP[p.weapon]
			if roll % 2: p.kit += 1
			msg = "Ración, agua, munición y dos repuestos"
	g.inform(id, msg)
func count_parts(): return int(bool(parts & 1)) + int(bool(parts & 2)) + int(bool(parts & 4))
func call_noise(pt, radius, seconds):
	noise.append([pt, radius, elapsed + seconds])
	if noise.size() > 6: noise.pop_front()
func close_to(p, o):
	return o != p and p.body.position.distance_to(o.body.position) < 3.6 and g.clear(p.body.position + Vector3.UP, o.body.position + Vector3.UP)
func interact(id, p, k):
	if g.noche.on and g.noche.action(id, p, k): return true
	if p.dead > 0: return true
	if rescued or p.dead > 0: return true
	var n = p.slot
	var b = packs[n]
	if k >= 500:
		if p.dead <= 0: t.act(id, p, k)
		return true
	if k == 1:
		if t.ride(n) >= 0:
			t.act(id, p, k)
			return true
		if can_recover(p):
			var v = lost[n]
			b[2] += v[1]
			b[3] += v[2]
			b[4] += v[3]
			lost[n] = []
			g.inform(id, "Recuperaste tus provisiones")
			return true
		var i = focus(p)
		if i >= 0: collect(id, p, i)
		else: t.act(id, p, k)
		return true
	if k == 2:
		if t.d.perma[n]: return true
		var best = p
		for o in g.peers.values():
			if t.d.perma[o.slot]: continue
			if close_to(p, o) and o.dead > 0:
				best = o
				break
			if close_to(p, o) and o.hp < best.hp: best = o
		if best.hp >= g.VIDA: g.inform(id, "Salud completa")
		elif p.kit < 1: g.inform(id, "Sin botiquines   ·   Fabrica uno con B")
		else:
			p.kit -= 1
			best.hp = mini(g.VIDA, best.hp + 100)
			best.dead = 0.0
			best.fallen26 = false
			best.protect = 2.0
			best.body.collision_layer = 8
			g.inform(id, "Atendiste a " + g.NAMES[best.slot])
		return true
	if k == 44: return true
	if k not in range(120, 126): return false
	var msg = ""
	match k:
		120, 121:
			var j = k - 120
			if b[j] >= 99.0: msg = "Reserva completa"
			elif b[j + 2] < 1: msg = "Busca " + ("comida" if j == 0 else "agua")
			else:
				b[j + 2] -= 1
				b[j] = minf(100.0, b[j] + 54.0)
				msg = "Usaste una ración" if not j else "Bebiste agua"
		122, 123:
			var cost = 3 if k == 122 else 2
			if b[4] < cost: msg = "Necesitas %d repuestos" % cost
			else:
				b[4] -= cost
				if k == 122:
					p.kit += 1
					msg = "Botiquín fabricado"
				else:
					p.stock[p.weapon] += g.CAP[p.weapon]
					msg = "Un cargador de " + g.TYPE[p.weapon]
		124:
			msg = "Acércate a un compañero para darle agua o comida"
			for o in g.peers.values():
				if not close_to(p, o) or o.dead > 0: continue
				var dest = packs[o.slot]
				var j = 3 if dest[1] <= dest[0] else 2
				if b[j] <= 0: j = 5 - j
				if b[j] <= 0: msg = "No tienes provisiones"
				else:
					b[j] -= 1
					dest[j] += 1
					msg = "Entregaste " + ("agua" if j == 3 else "comida") + " a " + g.NAMES[o.slot]
					g.inform(g.roster.find_key(o.slot), "Recibiste provisiones de " + g.NAMES[n])
				break
		125:
			if b[4] < 1: msg = "Necesitas un repuesto para el señuelo"
			else:
				b[4] -= 1
				var a = p.body.position + Vector3.UP
				var dest = a + Vector3.FORWARD.rotated(Vector3.UP, p.yaw) * 17.0
				var hit = g.trace_wall(a, dest)
				if hit: dest = hit.position + (a - dest).normalized() * 0.6
				call_noise(dest, 35.0, 7.0)
				g.cue("steel", dest, -4)
				msg = "Señuelo lanzado   ·   7 s"
	g.inform(id, msg)
	return true
func can_recover(p):
	var v = lost[p.slot]
	return not v.is_empty() and v[0].distance_to(p.body.position) < 3.0 and g.clear(v[0] + Vector3.UP, p.body.position + Vector3.UP)
func fallen(p):
	if g.noche.on:
		g.noche.dead(p)
		return
	if p.fallen26: return
	for row in t.d.cars: row[6].erase(p.slot)
	if t.rules[12] == 3:
		t.d.perma[p.slot] = true
		p.dead = 999999.0
		p.fallen26 = true
		fall_count += 1
		t.change()
		store_game(1, true)
		g.announce(g.NAMES[p.slot] + " cayó definitivamente")
		return
	p.fallen26 = true
	p.drop_point26 = p.body.position
	p.dead = 22.0 if number > 1 else 5.0
	fall_count += 1
func return_home(p):
	var n = p.slot
	var b = packs[n]
	var pct = [0.0, 0.5, 1.0, 1.0][t.rules[12]]
	var v = [p.drop_point26, ceili(b[2] * pct), ceili(b[3] * pct), ceili(b[4] * pct)]
	if v[1] + v[2] + v[3] > 0:
		lost[n] = v
		for i in 3: b[i + 2] -= v[i + 1]
	b[0] = maxf(b[0], 52.0)
	b[1] = maxf(b[1], 52.0)
	p.fallen26 = false
	p.protect = 5.0
	p.hp = 135
	t.return_base(p)
	p.mags[0] = maxi(p.mags[0], 6)
func tick(dt):
	if rescued: return
	if g.noche.on:
		if g.noche.mode == g.noche.END: return
		elapsed += dt
		t.broadcast(dt)
		for j in 4: g.gear_timer[j] -= dt
		for id in g.peers:
			var p = g.peers[id]
			var car = t.ride(p.slot)
			if car >= 0: t.drive(p, car, dt)
			else: g.simulate(id, p, dt)
		g.noche.advance(dt)
		return
	var was_day = day()
	var dark = night()
	elapsed += dt
	if was_day != day():
		var refresh = [0, 3, 7, 14, 1][t.rules[7]]
		if refresh > 0 and (day() - 1) % refresh == 0:
			stamps = [[], [], [], []]
			g.announce("Día %d   ·   Nuevos suministros" % day())
		else: g.announce("Día %d   ·   Amanece en el valle" % day())
	elif not dark and night():
		g.announce("¡Asedio!   ·   Protege tu refugio" if t.assault() else "Anochece   ·   Los infectados salen a cazar")
	elif not dark and fposmod(elapsed, span()) >= daylight() - 50 and fposmod(elapsed - dt, span()) < daylight() - 50: g.announce("Faltan 50 segundos para la noche")
	t.update(dt)
	for j in 4: g.gear_timer[j] -= dt
	defended = false
	for id in g.peers:
		var p = g.peers[id]
		var car = t.ride(p.slot)
		if car >= 0: t.drive(p, car, dt)
		else: g.simulate(id, p, dt)
		if p.dead > 0: continue
		if p.body.position.distance_to(POS[1]) < 18.0: defended = true
		for j in 9:
			if p.body.position.distance_squared_to(POS[j]) < 484.0: reached |= 1 << j
		var b = packs[p.slot]
		b[0] = maxf(0.0, b[0] - dt * t.supply_rate() * (0.19 if p.sprint else 0.133))
		b[1] = maxf(0.0, b[1] - dt * t.supply_rate() * (0.27 if p.sprint else 0.181))
		if (b[0] <= 0.0 or b[1] <= 0.0) and g.tick % 120 == 0: g.hurt(p, 6)
	if signal_time >= 0.0 and signal_time < 90.0 and defended:
		signal_time = minf(90.0, signal_time + dt)
		if signal_time >= 90.0: g.announce("Vidal al habla. Los esperamos al este, en el helipuerto.")
	clock += dt
	if clock >= 0.083:
		director.step(clock)
		clock = 0.0
