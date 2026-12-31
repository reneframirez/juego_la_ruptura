extends RefCounted

const PREP = 0
const LIVE = 1
const REST = 2
const END = 3
const SITES = [Vector3(0, 0, 99), Vector3(-32, 0, 101), Vector3(-4, 0, 151), Vector3(34, 0, 99), Vector3(1, 0, 64)]
const NAMES = ["Cruce del refugio", "Retén oeste", "Salida sur", "Retén este", "Ribera"]
const MUT = ["Primer contacto", "La estampida", "Apagón", "El coloso", "Voces en la niebla"]
const KITS = ["Fusil", "Escopeta", "Subfusil"]
var g
var on = false
var mode = PREP
var wave = 0
var timer = 300.0
var ready = 0
var jobs = [0, 0, 0, 0]
var fuses = 3
var site = 0
var stations = []
var nodes = []
var icons = []
var rings = []
var loaded = -1
var relay02 = -1
var stay02 = 0.0
var won02 = false
func echo_open():
	return mode == LIVE and relay02 >= 0 and charge >= need and not won02 and not over
func distant02(dt):
	if not echo_open(): return
	var dusk = stations[relay02]
	var in_ring = false
	var fallen = null
	for p in g.peers.values():
		if p.dead > 0:
			if not fallen or p.slot < fallen.slot: fallen = p
		elif g.wild.t.ride(p.slot) < 0 and p.body.position.distance_squared_to(dusk) < 42.25: in_ring = true
	stay02 = stay02 + dt if in_ring else 0.0
	if stay02 < 4.0: return
	won02 = true
	timer = maxf(0.0, timer - 12.0)
	pulse = maxf(pulse, 4.0)
	for enemy in g.mobs.values():
		enemy.stun = maxf(enemy.stun, 4.0)
		enemy.wind = 0.0
	if fallen:
		fallen.dead = 0.0; fallen.hp = 85; fallen.fallen26 = false; fallen.protect = 4.0
		fallen.body.position = g.arena.free_place(dusk + Vector3(1.25, 0, 1.5)) - Vector3.UP * 0.96
		fallen.body.velocity = Vector3.ZERO
		fallen.body.collision_layer = 8
	g.announce("ECO 312   /   −12 s   ·   " + ("Regresa " + g.NAMES[fallen.slot] if fallen else "Horda aturdida"))

var charge = 0.0
var need = 12.0
var extra = 0.0
var over = false
var hold = 0
var wins = 0
var kills = 0
var total = 0.0
var cool = 0.0
var due = 0.0
var pulse = 0.0
var sent = 0
var sound_wave = 0
var prev_over = false
var cursor = 0
var boss = false
var why = ""
var reg = false
var best = 0
var picks = []
var finish
var details
var summary
var record
var meter
var label
var line
var surge
var key = ""
var cooldown = 0.0
var area
var alt = false
var theme = -1
func setup(game):
	g = game
	var u = g.rival.ui
	meter = u.block(g.ui.hud, 363, 98, 554, 63, "071924ed")
	label = u.text(meter, "", 16, 4, 522, 35, 17, "eef6ed", true, 1)
	u.block(meter, 20, 44, 514, 6, "36505b")
	line = u.block(meter, 20, 44, 0, 6, "82e4cf")
	surge = u.block(meter, 20, 52, 0, 4, "ffc367")
	finish = u.block(g.ui.hud, 0, 0, 1280, 720, "040d18dd")
	var box = u.block(finish, 192, 126, 896, 463, "0b222cfa")
	u.block(box, 0, 0, 896, 4, "ffab62")
	u.text(box, "VALLE CERO      /      LA ÚLTIMA NOCHE", 49, 37, 789, 32, 16, "84eadd", true)
	summary = u.title(box, "", 46, 68, 801, 76, 53, "f5f5eb")
	record = u.text(box, "", 49, 150, 803, 41, 20, "ffca80", true)
	details = u.text(box, "", 49, 199, 806, 175, 19, "dbeaf0")
	u.block(box, 49, 380, 795, 1, "36535c")
	u.text(box, "Esc     /     Volver al menú        ·        El valle original queda intacto.", 49, 395, 812, 45, 17, "a7d6ce", true)
	hide()
func buttons(c):
	picks.append(c.button(c.base, "Última noche    /    Solo", 56, 446, 261, 48, start.bind(false), false, 17))
	picks.append(c.button(c.base, "Última noche LAN", 329, 446, 201, 48, start.bind(true), false, 17))
	picks.append(c.text(c.base, "Defiendan la señal    ·    Oleadas    /    1 a 4 jugadores", 550, 446, 650, 48, 16, "92efe0", true))
func show_buttons(v):
	for b in picks: b.visible = v
func start(lan):
	if g.mode != "menu": return
	on = true; mode = PREP
	g.wild.start(lan)
	if g.mode == "menu": on = false
func close():
	on = false; hide()
func hide():
	if meter: meter.hide()
	if finish: finish.hide()
	for node in nodes:
		if is_instance_valid(node): node.hide()
	nodes = []
func boot():
	mode = PREP; timer = 300.0; wave = 0; wins = 0; fuses = 3; total = 0.0; reg = false; ready = 0; site = 0
	jobs = [0, 0, 0, 0]; charge = 0.0; extra = 0.0; over = false; hold = 0; loaded = -1; kills = 0
	why = ""; key = ""; pulse = 0.0; sent = 0; theme = -1; sound_wave = 0; prev_over = false
	relay02 = -1; stay02 = 0.0; won02 = false
	nodes = []; stations = []; icons = []; rings = []
	var s = g.wild
	s.elapsed = 0.0
	for p in g.peers.values():
		p.kit = 2
		p.stock[0] = 60
		s.packs[p.slot][4] = 3
		g.grenades[p.slot] = 2
		p.protect = 3.0
	g.record23.refresh("")
	best = g.record23.career.get_value(g.record23.key, "mejor_noche_" + str(s.number), 0)

	for point in SITES:
		var foot = g.arena.free_place(point) - Vector3.UP * 1.06
		stations.append(foot)
		var root = Node3D.new()
		g.arena.add_child(root)
		root.position = foot
		nodes.append(root)
		var inst = MultiMeshInstance3D.new()
		var parts = MultiMesh.new()
		var box = BoxMesh.new()
		box.size = Vector3(1.23, 0.085, 0.17)
		parts.transform_format = MultiMesh.TRANSFORM_3D
		parts.mesh = box
		parts.instance_count = 20
		inst.multimesh = parts
		inst.material_override = g.arena.mat("8fffee")
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(inst)
		rings.append(inst)
		for i in 20:
			var angle = i * TAU / 20.0
			var v = Vector3(sin(angle), 0, cos(angle))
			var center = g.arena.tierra(foot + v * 6.4) - foot + Vector3.UP * 0.1
			parts.set_instance_transform(i, Transform3D(Basis(Vector3.UP, angle), center))
		for h in [0.0, 0.62, 1.24]:
			var rim = g.arena.block(root, Vector3(0, 0.32 + h, 0), Vector3(0.27, 0.32, 0.27), "ffae54")
			rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var icon = Label3D.new()
		root.add_child(icon)
		icons.append(icon)
		icon.position = Vector3.UP * 3.55
		icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED; icon.pixel_size = 0.008; icon.font_size = 52
		icon.text = "◆   SEÑAL   " + str(nodes.size())
		icon.modulate = Color("9cfff1")
		icon.visibility_range_end = 54.0
		root.visible = nodes.size() - 1 == 0
func pack():
	if not on: return []
	return [mode, wave, timer, ready, jobs, fuses, site, charge, need, extra, over, hold, wins, kills, total, why, sent, pulse, relay02, stay02, won02]
func read(v):
	if v.size() != 21: return
	relay02 = v[18]; stay02 = v[19]; won02 = v[20]
	mode = v[0]; wave = v[1]; timer = v[2]; ready = v[3]; jobs = v[4]; fuses = v[5]; site = v[6]; charge = v[7]
	need = v[8]; extra = v[9]; over = v[10]; hold = v[11]; wins = v[12]; kills = v[13]; total = v[14]; why = v[15]; sent = v[16]; pulse = v[17]
func cap():
	if g.war.measured: return 13
	return mini(5 + g.wild.number * 2, 3 + g.wild.number + wave)
func input(ev):
	if not on or g.phase != 7 or g.ui.pause.visible: return false
	if mode == END:
		if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE: g.leave()
		return true
	if ev is InputEventKey and ev.pressed and not ev.echo and not g.wild.t.ui.panel.visible:
		if ev.physical_keycode == KEY_ENTER:
			if mode in [PREP, REST]: g.order(850); return true
			if g.peers.has(g.local_id) and g.peers[g.local_id].dead > 0: g.order(854); return true
		if mode == PREP and ev.physical_keycode in [KEY_F1, KEY_F3, KEY_F4]:
			g.order(851 + [KEY_F1, KEY_F3, KEY_F4].find(ev.physical_keycode))
			return true
	return false
func action(id, p, k):
	if mode == END: return true
	if k == 590:
		g.inform(id, "Partida de oleadas    ·    El valle se conserva aparte")
		return true
	if k == 854:
		if mode != LIVE or p.dead <= 0 or sent & (1 << p.slot) or pulse > 0.0: return true
		sent |= 1 << p.slot
		pulse = 2.4
		for m in g.mobs.values():
			m.stun = maxf(m.stun, 2.4)
			m.wind = 0.0
		g.announce(g.NAMES[p.slot] + " activó interferencia    /    Horda aturdida")
		return true
	if k == 850:
		if mode in [PREP, REST]: ready ^= 1 << p.slot
		return true
	if k in [851, 852, 853]:
		if mode == PREP and jobs[p.slot] == 0 and p.dead <= 0:
			jobs[p.slot] = k - 850
			g.give(p, k - 850)
			g.wild.t.d.tools[p.slot] = 0
			g.inform(id, "Equipo   /   " + KITS[k - 851])
		return true
	return false
func votes():
	var count = 0
	for p in g.peers.values():
		if ready & (1 << p.slot): count += 1
	return count
func begin():
	var s = g.wild
	if wave == 0:
		for p in g.peers.values():
			if jobs[p.slot] == 0:
				if p.unlock == 1: g.give(p, 1)
				jobs[p.slot] = 1
	wave += 1
	relay02 = -1; stay02 = 0.0; won02 = false
	if wave >= 2:
		var list = []
		for j in stations.size():
			if j != site and stations[site].distance_squared_to(stations[j]) < 3721.0: list.append(j)
		if list.size(): relay02 = list[(wave + site) % list.size()]
	ready = 0; charge = 0.0; extra = 0.0; over = false; hold = 0; due = 0.0; cool = 0.0; sent = 0; pulse = 0.0
	mode = LIVE; timer = maxf(49.0, 67.0 - wave)
	need = minf(26.0, 11.0 + wave * 1.35)
	boss = wave % 5 == 4
	g.announce("Oleada %d    /    %s    ·    %s" % [wave, MUT[(wave - 1) % 5], NAMES[site]])
	s.call_noise(stations[site], 72.0, 5.0)
func summon():
	var s = g.wild
	var h = s.director
	var origin = stations[site]
	var rng = h.rng
	for attempt in 10:
		var angle = float(cursor) * 2.39996 + rng.randf_range(-.35, 0.35)
		cursor += 1
		var pos = g.arena.free_place(origin + Vector3(sin(angle), 0, cos(angle)) * rng.randf_range(19.0, 30.0))
		if h.distance2(pos) < 196.0: continue
		var kind = 0
		if boss: kind = 2; boss = false
		elif wave % 5 == 2 and cursor % 3 != 0: kind = 1
		elif wave % 5 == 3 and cursor % 2: kind = 4 if wave < 7 else 9
		elif wave % 5 == 0 and cursor % 3 == 1: kind = 3
		elif wave > 1:
			var pool = [0, 0, 1, 1, 6, 4, 3, 7, 2, 8, 9]
			kind = pool[rng.randi_range(0, mini(wave + 1, pool.size() - 1))]
		h.serial += 1
		g.mob(h.serial, pos, [0, 1, 2, 1, 1, 1, 0, 2, 2, 1][kind], 2, kind)
		var m = g.mobs[h.serial]
		m.dormant = false; m.anchor = pos; m.search = origin + Vector3.UP; m.remember = 15.0; m.born298 = g.stage_time
		m.max = roundi(m.max * (1.0 + minf(0.72, 0.047 * (wave - 1))) * (1.6 if wave % 5 == 4 and kind == 2 else 1.0))
		m.hp = m.max
		break
func dead(p):
	p.dead = 99999.0
	p.fallen26 = true
	g.wild.fall_count += 1
	for row in g.wild.t.d.cars: row[6].erase(p.slot)
func end(cause):
	why = cause
	mode = END
	g.announce(cause)
	for p in g.peers.values():
		p.shoot = false; p.bash = false; p.body.velocity = Vector3.ZERO
	keep()
func keep():
	if reg: return
	reg = true
	var logbook = g.record23.career
	var name = "mejor_noche_" + str(g.wild.number)
	var slot = g.record23.key
	best = maxi(wins, int(logbook.get_value(slot, name, 0)))
	logbook.set_value(slot, name, best)
	if not g.in_test and not g.war.measured: logbook.save(g.record23.path)
func rest():
	for id in g.mobs.keys(): g.remove_mob(id)
	if charge >= need:
		wins += 1
		why = "Eco 312   ·   Rescate" if won02 else "Señal completa"
		if over:
			fuses = mini(3, fuses + 1)
			why = "Sobrecarga   ·   Refuerzo y munición"
	else:
		fuses -= 1
		why = "Señal perdida   ·   −1 fusible"
		if fuses <= 0: end("Se agotaron los fusibles"); return
	for p in g.peers.values():
		if p.dead > 0:
			p.dead = 0.0; p.hp = 105; p.fallen26 = false; p.protect = 6.0
			p.body.position = g.arena.free_place(stations[site] + Vector3(p.slot * 1.2, 0, 1.5)) - Vector3.UP * 0.96
			p.body.collision_layer = 8
		p.hp = mini(g.VIDA, p.hp + (58 if over else 21))
		p.kit = mini(4, p.kit + (1 if over or wave % 2 == 0 else 0))
		for w in 11:
			if p.unlock & (1 << w): p.stock[w] = mini(g.CAP[w] * 10, p.stock[w] + g.CAP[w] * (3 if over else 1))
		g.grenades[p.slot] = mini(3, g.grenades[p.slot] + 1)
	mode = REST; timer = 19.0; ready = 0
	site = (site + g.wild.director.rng.randi_range(1, stations.size() - 1)) % stations.size()
	g.announce(why + "    /    " + NAMES[site])
func advance(dt):
	if mode == END: return
	var s = g.wild
	timer = maxf(0.0, timer - dt)
	var live = 0
	hold = 0
	kills = 0
	for p in g.peers.values():
		kills += p.kills
		if p.dead > 0: continue
		live += 1
		if p.body.position.distance_squared_to(stations[site]) < 42.25 and s.t.ride(p.slot) < 0: hold += 1
	if live == 0: end("Cayó todo el equipo"); return
	if mode in [PREP, REST]:
		if timer <= 0.0 or votes() == g.peers.size(): begin()
		return
	total += dt
	pulse = maxf(0.0, pulse - dt)
	if hold > 0:
		var gain = dt * (1.0 + 0.24 * (hold - 1))
		if charge < need:
			charge = minf(need, charge + gain)
			if echo_open(): g.announce("ECO 312    /    Una segunda señal en " + NAMES[relay02])
		elif not over and not won02:
			extra = minf(10.0, extra + gain)
			if extra >= 10.0:
				over = true
				g.announce("Sobrecarga lista    ·    Resistan hasta el cierre")
	if timer <= 0.0: rest(); return
	distant02(dt)
	if timer <= 0.0: rest(); return
	cool += dt
	if cool < 0.092: return
	due -= cool
	if pulse <= 0.0 and due <= 0 and g.mobs.size() < cap():
		summon()
		due = maxf(0.52, 2.25 - .17 * wave - .17 * s.number)
	var h = s.director
	for i in range(s.noise.size() - 1, -1, -1):
		if s.noise[i][2] < s.elapsed: s.noise.remove_at(i)
	h.slots = 2
	h.roar -= cool
	for k in g.mobs.keys():
		if not g.mobs.has(k): continue
		var m = g.mobs[k]
		if h.distance2(m.body.position) > 115.0 * 115.0 or (g.stage_time - m.born298 > 29.0 and h.distance2(m.body.position) > 23.0 * 23.0):
			g.remove_mob(k)
			continue
		if m.remember <= 0.0:
			m.remember = 5.0
			m.search = stations[site] + Vector3.UP
		h.chase(k, m, cool)
	cool = 0.0
func draw(p, dt):
	var u = g.ui
	if mode == END:
		u.notice.text = ""
		u.task.text = ""
		u.prompt.text = ""
		u.subtitle.text = ""
		keep()
		if not finish.visible:
			meter.hide(); finish.show(); finish.move_to_front()
			u.pause.hide(); u.plano.hide()
			if g.wild.t.ui.panel.visible: g.wild.t.ui.close()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			summary.text = "1 SEÑAL DEFENDIDA" if wins == 1 else "%d SEÑALES DEFENDIDAS" % wins
			record.text = why + "     ·     " + ("Récord individual" if g.wild.number == 1 else "Récord con %d jugadores" % g.wild.number) + "    /    " + str(best)
			var rows = ["Oleada %d      ·      %d bajas en equipo      ·      %02d:%02d en combate" % [wave, kills, int(total) / 60, int(total) % 60]]
			for o in g.peers.values(): rows.append(g.NAMES[o.slot] + "     /     " + str(o.kills) + " bajas")
			details.text = "\n".join(rows)
		return
	if mode == LIVE and sound_wave != wave:
		sound_wave = wave; prev_over = false
		g.play("faro298", 2.0)
	if mode == LIVE and over and not prev_over:
		prev_over = true
		g.play("sello298", -10.0)
	var echo = echo_open()
	var view = site + 10 * (1 + relay02) if echo else site
	if loaded != view:
		loaded = view
		for i in nodes.size():
			var second = echo and i == relay02
			nodes[i].visible = i == site or second
			icons[i].text = "ECO 312" if second else "◆   SEÑAL   " + str(i + 1)
			if second:
				icons[i].visible = true
				rings[i].material_override = g.arena.mat("ff7ecb")
	if echo: icons[relay02].visible = meter.visible
	meter.visible = not u.pause.visible and not u.plano.visible and not g.wild.t.ui.panel.visible
	if u.pause.visible: u.end10.text = "La última noche   ·   Salir finaliza el intento. Tu valle queda intacto."
	var loc = stations[site]
	icons[site].visible = meter.visible and g.news_time <= 0.0 and p.body.position.distance_squared_to(loc) > 44.0
	var ring_mat = g.arena.mat("ffce65" if mode == LIVE and charge >= need else "8fffee")
	if rings[site].material_override != ring_mat: rings[site].material_override = ring_mat
	if not meter.visible: return
	if echo: u.orient(g.yaw, stations[relay02] - p.body.position, "Eco 312")
	else: u.orient(g.yaw, loc - p.body.position, NAMES[site])
	var sec = ceili(timer)
	u.title.text = ("PREPARACIÓN" if mode == PREP else ("OLEADA %02d" % wave if mode == LIVE else "REAGRUPARSE")) + "    /    %02d:%02d" % [sec / 60, sec % 60]
	u.score.text = "%d fusibles    ·    %d señales    ·    %d bajas" % [fuses, wins, kills]
	u.hint.text = "M   Mapa     Tab   Mochila     U   Linterna\nQ   Curar o revivir       E   Interactuar"
	u.card.show()
	u.subtitle.show()
	u.notice.text = g.news if g.news_time > 0 else ""
	if mode != LIVE:
		label.text = "ENTER    /    Listos   %d de %d    ·    %s" % [votes(), g.peers.size(), "Adelantar" if not (ready & (1 << p.slot)) else "Cancelar mi voto"]
		line.size.x = 514.0 * votes() / maxi(1, g.peers.size()); surge.size.x = 0.0
		u.task.text = "Busca equipo o vota para empezar" if mode == PREP else "Siguiente señal   /   " + NAMES[site]
		u.subtitle.text = "F1   Fusil      F3   Escopeta      F4   Subfusil      ·      Elige uno gratis" if mode == PREP and not jobs[p.slot] else "Defiende el aro a pie hasta cargar la señal. Si todos caen, termina la partida."
	else:
		line.size.x = 514.0 * charge / need; surge.size.x = 514.0 * extra / 10.0
		label.text = "%s     /     %d %%     ·     %d en zona" % [MUT[(wave - 1) % 5], int(charge * 100.0 / need), hold]
		u.task.text = "Mantén la posición    /    %d m" % roundi(loc.distance_to(p.body.position)) if charge < need else ("Sobrecarga lista   ·   Sobrevive" if over else "Señal lista   ·   Quédate %.1f s más para sobrecargar" % (10.0 - extra))
		u.subtitle.text = "Resiste hasta el cierre. Si falta carga, el equipo pierde un fusible." if charge < need else "La sobrecarga recupera un fusible y entrega suministros al cierre."
	if echo:
		u.task.text = "Ámbar o eco rosa    /    %d m" % roundi(stations[relay02].distance_to(p.body.position)) if stay02 <= 0.0 else "Eco 312    /    Mantén el aro rosa %.1f s" % (4.0 - stay02)
		u.subtitle.text = "Ámbar recupera un fusible. Rosa acorta la oleada 12 s y rescata a un caído. Elige un aro."
		if stay02 > 0.0: label.text = "ECO 312    /    %d %%" % int(stay02 * 25.0)
	elif mode == LIVE and won02:
		u.task.text = "Eco 312 recuperado"
		u.subtitle.text = "Resiste hasta el cierre. La siguiente señal cambiará de lugar."
	if pulse > 0 and mode == LIVE: label.text = "INTERFERENCIA    /    %.1f s" % pulse
	if p.dead > 0:
		u.task.text = "Un aliado cercano puede revivirte con Q"
		u.prompt.text = "ENTER    /    Aturdir a la horda 2,4 s" if mode == LIVE and not (sent & (1 << p.slot)) else "Si el equipo resiste, vuelves al cierre"
		var closest = INF
		var buddy = null
		for o in g.peers.values():
			if o.dead > 0: continue
			var dist = p.body.position.distance_squared_to(o.body.position)
			if dist < closest: closest = dist; buddy = o
		if buddy:
			g.cam.position = buddy.body.position + Vector3.UP * (0.99 if buddy.low else 1.55) + g.shoulder(buddy)
			g.cam.rotation = Vector3(buddy.pitch, buddy.yaw, 0.0)
			buddy.model.hide()
			u.score.text = "Observando a " + g.NAMES[buddy.slot]
	if g.wild.t.ride(p.slot) >= 0: u.task.text = "Baja del vehículo para cargar la señal"
