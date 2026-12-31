extends RefCounted

const TEAM = ["Arca", "Ruptura"]
const TINT = ["71e5f9", "ffa75e"]
const TITLE = ["La línea de frío", "Sed en el muelle", "Faros de regreso", "Una señal entre los pinos"]
const BASE = [Vector3(-6.5, 0, 120.6), Vector3(6.5, 0, 120.6)]
const CALLS = [
	["Activa el generador de la posta.", "Permanece a 9 m o menos del generador durante 16 s."],
	["Recoge la muestra de agua del río.", "Entrega la muestra en el puesto de Ruptura."],
	["Enciende la primera baliza.", "Enciende la luz al otro lado del puente."],
	["Busca la radio perdida en el bosque.", "Mantén la antena 20 s dentro de un radio de 9 m."]]
const POS = [[Vector3(-26, 0, 100), Vector3(-74, 0, 100)], [Vector3(2, 0, 57), Vector3(-2, 0, 42)], [Vector3(0, 0, 65), Vector3(0, 0, 36)], [Vector3(42, 0, 101), Vector3(80, 0, 100)]]
const WEATHER = ["Despejado", "Nubes", "Lluvia", "Tormenta", "Niebla", "Frío"]
var t
var s
var g
var stands = []
var flares = []
var lamps = []
var marker
var title
var crate
var next_label = 0.0
var ui
var opened = false
var track = true
var card = []
var notes = []
var title_text
var mission
var countdown
var footer
var ally
var hud_eta = 0.0
func reconcile():
	if t.rules[14] and stands.is_empty(): build()
	for post in stands: post.visible = bool(t.rules[14])
	if not t.rules[14] and is_instance_valid(marker):
		marker.hide(); crate.hide()
func state(): return t.d.red293
func init(source, old):
	t = source; s = t.s; g = t.g
	stands.clear(); flares.clear(); lamps.clear()
	opened = false; track = true; next_label = 0.0; hud_eta = 0.0
	if not t.d.has("red293"):
		var priority = -1 if old or g.mode == "client" else int(g.quality.cfg.get_value("mundo293", "derivacion", -1))
		if priority not in [0, 1]: priority = -1
		var rep = [0, 0]
		if priority >= 0: rep[priority] = 1
		t.d.red293 = { "rep": rep, "origin": priority, "job": -1, "side": 0, "step": 0, "serial": 0, "until": 0.0, "next": s.elapsed + 16.0, "clock": 0.0, "deadline": 0.0, "point": Vector3.ZERO, "claims": [[0, 0, 0, 0], [0, 0, 0, 0]], "done": 0, "miss": 0, "closed": [0.0, 0.0], "feed": [], "last": [], "returning": { }, "pack": 0.0, "bonus": [0, 0, 0, 0], "stamp": 0 }
		if t.rules[14]: logline("Mara abrió el canal de " + TEAM[priority] + "." if priority >= 0 else "Dos puestos responden junto al refugio.")
		if not old and not g.noche.on:
			for pair in [[6, -12, 134], [12, -17, 138], [7, 26, 145], [13, 25, 148], [11, 76, 123], [17, 83, 124], [9, 13, 117], [15, 16, 114]]:
				var r = t.d.people[pair[0]]
				r[1] = t.map.at(pair[1], pair[2]); r[3] = r[1]
	if t.rules[14]: build()
	create_ui()
func logline(txt):
	var r = state()
	r.feed.push_front(s.hour() + "   " + txt)
	if r.feed.size() > 4: r.feed.pop_back()
	t.dirty = true
func open_job():
	var r = state()
	var pool = [0, 1, 2, 3]
	if not r.last.is_empty(): pool.erase(r.last[-1])
	if r.last.size() > 1: pool.erase(r.last[-2])
	var k = pool[absi(hash([s.seed26, r.serial])) % pool.size()]
	if r.serial == 0: k = 0 if r.origin != 0 else 1
	elif t.weather() == 5 and pool.has(0): k = 0
	elif t.weather() in [2, 3] and pool.has(1): k = 1
	elif s.night() and pool.has(2): k = 2
	r.last.append(k)
	if r.last.size() > 2: r.last.pop_front()
	r.job = k; r.step = 0; r.clock = 0.0
	r.side = [0, 1, 1, 0][k]
	r.point = POS[k][0 if not r.serial or k == 2 else (r.serial % 2)]
	r.deadline = s.elapsed + (240.0 if not r.serial else 190.0)
	r.serial += 1
	logline(TEAM[r.side] + " solicita ayuda.")
	g.play("radio28", -12.0)
	g.announce(TEAM[r.side] + "   /   " + TITLE[k] + "    -    O para ver la radio")
func finish(win):
	var r = state()
	if r.job < 0: return
	var j = r.side
	if win:
		r.rep[j] = mini(5, r.rep[j] + 1)
		r.closed[j] = 0.0
		r.done += 1
		for p in g.peers.values():
			if t.d.perma[p.slot]: continue
			var b = s.packs[p.slot]
			b[4] += 2; b[18 if not j else 3] += 2
			t.d.rep[p.slot] += 1; t.xp(p.slot, 9, 3)
		logline(TEAM[j] + " entrega suministros al grupo.")
		g.announce(TEAM[j] + "   -   Confianza %d / 5    -    +2 repuestos y " % r.rep[j] + ("2 vendas" if not j else "2 aguas"))
		g.play("pick", -9.0)
		if mini(r.rep[0], r.rep[1]) >= 2 and not r.stamp:
			r.stamp = s.day()
			logline("Corredor común abierto en el refugio.")
	else:
		r.miss += 1
		r.rep[j] = maxi(0, r.rep[j] - 1)
		r.closed[j] = s.elapsed + 75.0
		logline(TEAM[j] + " cierra su puesto por 75 s.")
		g.announce(TEAM[j] + "   /   Se perdió la señal. Puesto cerrado durante 75 s.")
	r.job = -1; r.step = 0; r.clock = 0.0
	r.next = s.elapsed + (52.0 if win else 88.0)
	t.dirty = true
func second(delta):
	var r = state()
	for key in r.returning.keys():
		if s.day() >= r.returning[key] and s.director.distance2(t.d.people[key][3]) > 85.0 * 85.0:
			var a = t.d.people[key]
			a[2] = 40.0 + 12.0 * a[0]; a[1] = a[3]; a[5] = 0.0
			r.returning.erase(key)
			t.dirty = true
	if not t.rules[14]: return
	if r.job < 0:
		if s.elapsed >= r.next and not (s.signal_time >= 0.0 and s.signal_time < 90.0): open_job()
		return
	if s.elapsed >= r.deadline: finish(false); return
	if r.job in [0, 3] and r.step:
		var present = false
		for p in g.peers.values():
			if p.dead <= 0 and not t.d.perma[p.slot] and t.ride(p.slot) < 0 and p.body.position.distance_squared_to(r.point) <= 81.0:
				present = true; break
		var was = r.clock
		r.clock = clampf(r.clock + delta * (1.0 if present else -.5), 0.0, 20.0)
		if int(r.clock / 4.0) > int(was / 4.0): s.call_noise(r.point, 48.0, 4.5)
		if r.clock >= goal_time(): finish(true)
func goal_time(): return 16.0 if state().job == 0 else 20.0
func targets(candidates):
	if not t.rules[14]: return
	var r = state()
	for j in 2: candidates.append(["stand293", j, "Puesto de " + TEAM[j], BASE[j]])
	if r.job >= 0 and s.elapsed < r.deadline and not (r.step and r.job in [0, 3]): candidates.append(["call293", r.serial, verb(), r.point])
func verb():
	var r = state()
	if r.job < 0: return ""
	return [["Activar generador", "Sostener la línea"], ["Tomar muestra", "Entregar muestra"], ["Encender faro sur", "Encender faro norte"], ["Conectar radio", "Sostener señal"]][r.job][r.step]
func action(p, what, idx):
	if g.mode == "client" or not t.rules[14] or p.dead > 0 or t.d.perma[p.slot] or t.ride(p.slot) >= 0: return ""
	var r = state()
	var n = p.slot
	if what == "call293":
		if r.job < 0 or idx != r.serial or s.elapsed >= r.deadline or p.body.position.distance_to(r.point) > 3.76: return ""
		if not g.clear(p.body.position + Vector3.UP * 1.28, r.point + Vector3.UP * 1.23): return "Busca el otro lado del transmisor"
		if r.step == 0:
			r.step = 1; r.clock = 0.0
			if r.job == 1: r.point = BASE[1] + Vector3(0, 0, 1.5)
			elif r.job == 2: r.point = POS[2][1]
			else: s.call_noise(r.point, 64.0, 6.0)
			g.cue("relay", p.body.position, -7)
			t.dirty = true
			return CALLS[r.job][1]
		if r.job in [1, 2]: finish(true)
		return ""
	if what != "stand293" or idx < 0 or idx > 1 or p.body.position.distance_to(BASE[idx]) > 3.76: return ""
	if not g.clear(p.body.position + Vector3.UP * 1.28, BASE[idx] + Vector3.UP * 1.23): return "Acércate por delante del puesto"
	if r.job == 1 and r.step == 1 and idx == 1 and s.elapsed < r.deadline:
		finish(true); return ""
	if s.elapsed < r.closed[idx]: return "Puesto cerrado   /   Faltan %d s" % ceili(r.closed[idx] - s.elapsed)
	if r.rep[idx] < 1: return "Ayuda a " + TEAM[idx] + " en su próxima llamada   -   O abre la radio"
	if r.claims[idx][n] == s.day(): return "Ya retiraste tu entrega. Vuelve al amanecer."
	r.claims[idx][n] = s.day()
	var b = s.packs[n]
	var amount = 1 + int(r.rep[idx] >= 3)
	if idx == 0: p.kit += amount; b[18] += 1
	else: b[3] += 2 * amount; b[11] += amount
	var bonus = r.stamp and r.bonus[n] != s.day()
	if bonus: r.bonus[n] = s.day(); b[2] += 2; b[4] += 3
	t.dirty = true
	return ("Botiquín y venda" if not idx else "Agua y combustible") + ("   -   Corredor común +2 raciones y +3 repuestos" if bonus else "   -   " + TEAM[idx])
func fallen(i):
	var a = t.d.people[i]
	if a[0] in [0, 1, 3, 5]:
		state().returning[i] = s.day() + [2, 3, 0, 1, 0, 4][a[0]]
		t.dirty = true
func escape(row, point):
	var dir = row[1] - point; dir.y = 0.0
	return row[1] + dir.normalized() * 9.0
func wildlife(i, r, nearby, dist, dt):
	var k = r[0]
	var tm = s.scaled()
	var q = r[1]
	var dest = r[3]
	var origin = dest
	if k == 5:
		if dist < 23.0:
			if dist < 2.1 and g.clear(q + Vector3.UP, nearby.body.position + Vector3.UP):
				if r[5] <= 0:
					g.hurt(nearby, 17); r[5] = 2.1
					s.call_noise(q, 25.0, 1.0); g.cue("growl", q, -7.0)
				return [q, 0.0]
			return [nearby.body.position, 4.5]
		var best = 26.0 * 26.0
		var target = -1
		for j in t.d.people.size():
			var animal = t.d.people[j]
			if animal[0] not in [0, 1] or animal[2] <= 0: continue
			var d = q.distance_squared_to(animal[1])
			if d < best: best = d; target = j
		if target >= 0:
			var other = t.d.people[target]
			if best < 3.6 and r[5] <= 0 and g.clear(q + Vector3.UP, other[1] + Vector3.UP):
				other[2] -= 27.0; r[5] = 1.7
				if other[2] <= 0: fallen(target); r[5] = 5.4
			return [other[1], 4.85 if r[5] < 2.0 else 0.0]
		if s.night(): return [origin + Vector3(cos(tm * 0.04 + i), 0, sin(tm * 0.04 + i)) * 22.0, 2.2]
	elif k == 4:
		if dist < 11.0: return [nearby.body.position, 2.6 if dist > 3.0 else 0.0]
	else:
		if dist < 9.0: return [escape(r, nearby.body.position), 4.8]
		for call in s.noise:
			if call[2] > s.elapsed and q.distance_to(call[0]) < minf(40.0, call[1]): return [escape(r, call[0]), 5.25]
		for wolf in t.d.people:
			if wolf[0] == 5 and wolf[2] > 0 and q.distance_squared_to(wolf[1]) < 225.0: return [escape(r, wolf[1]), 4.2]
		if k in [0, 1]:
			var herd = Vector3.ZERO
			var members = 0
			for peer in t.d.people:
				if peer[0] == k and peer[2] > 0 and q.distance_squared_to(peer[1]) < 625.0:
					herd += peer[1]; members += 1
			if members > 1: dest = dest.lerp(herd / members, 0.35)
			var water = 1.0 - smoothstep(42.0, 104.0, minf(absf(tm - 42.0), absf(tm - 378.0)))
			dest.z += clampf(50.0 - origin.z, -24.0, 24.0) * water
			if s.night() or t.weather() == 3: dest = origin
		elif k == 3: dest += Vector3(cos(tm * 0.34), 0, sin(tm * 0.34)) * 12.0
	return [dest + Vector3(sin(s.elapsed * 0.27 + i), 0, cos(s.elapsed * 0.27 + i)) * 4.2, 3.9 if k == 3 else 1.32]
func build():
	var a = g.arena
	for j in 2:
		var post = t.map.art.create(a, "radio293_" + str(j), BASE[j])
		post.visibility_range_end = 82.0
		stands.append(post)
		var label = t.map.label(post, Vector3(0, 2.97, 0), TEAM[j].to_upper(), 32.0, 0.0062)
		label.modulate = Color(TINT[j])
		flares.append(label)
		var light = OmniLight3D.new()
		post.add_child(light)
		light.position = Vector3(0, 2.24, 0.67)
		light.light_color = Color(TINT[j]); light.omni_range = 4.7
		light.distance_fade_enabled = true; light.distance_fade_begin = 18.0; light.distance_fade_length = 9.0
		lamps.append(light)
	marker = t.map.art.create(a, "radio293_2")
	marker.visibility_range_end = 110.0
	title = t.map.label(marker, Vector3.UP * 2.72, "", 50.0, 0.006)
	marker.hide()
	crate = t.map.art.create(a, "auto_4", Vector3(8.35, 0, 125.0), -.33)
	crate.visibility_range_end = 66.0
	t.map.label(crate, Vector3.UP * 2.76, "CORREDOR COMÚN", 17.0)
	crate.hide()
func create_ui():
	if is_instance_valid(ui): ui.hide(); return
	var u = g.ui
	ui = u.panel(u.hud, Vector2(188, 100), Vector2(904, 475), Color("07161df9"))
	u.panel(ui, Vector2.ZERO, Vector2(904, 3), Color("eed397"))
	u.label(ui, "O N D A    C O R T A      /      0 6", 32, 19, 421, 26, 14, Color("f6ce85"), true)
	title_text = u.label(ui, "", 31, 45, 632, 53, 32, Color("edf6ee"), true)
	countdown = u.label(ui, "", 645, 42, 218, 47, 24, Color("ffcf7f"), true, 2)
	mission = u.label(ui, "", 32, 96, 845, 39, 17, Color("c6dbe1"))
	for j in 2:
		var x = 32 + j * 428
		var panel = u.panel(ui, Vector2(x, 148), Vector2(410, 125), Color("102e39" if j == 0 else "302924"))
		var ink = Color(TINT[j])
		u.panel(panel, Vector2.ZERO, Vector2(3, 125), ink)
		u.label(panel, TEAM[j].to_upper(), 20, 10, 159, 36, 19, ink, true)
		var status = u.label(panel, "", 154, 11, 236, 31, 15, ink, true, 2)
		var bars = []
		for i in 5: bars.append(u.panel(panel, Vector2(20 + i * 75, 51), Vector2(70, 5), ink))
		var line = u.label(panel, "", 20, 64, 383, 50, 15, Color("e0ebed"))
		card.append([status, bars, line])
	u.label(ui, "ÚLTIMOS AVISOS", 32, 289, 405, 27, 14, Color("f6ce85"), true)
	for j in 3: notes.append(u.label(ui, "", 32, 319 + j * 27, 589, 26, 15, Color("bcd2da")))
	ally = u.label(ui, "", 586, 292, 285, 117, 15, Color("a8e2c5"), true, 2)
	u.panel(ui, Vector2(32, 418), Vector2(840, 1), Color("2d434a"))
	footer = u.label(ui, "", 32, 426, 840, 39, 15, Color("ffcf7f"), true)
	ui.hide()
func close_radio():
	opened = false
	if is_instance_valid(ui): ui.hide()
func handle(key):
	if g.noche.on: return false
	if key == KEY_O or (key == KEY_ESCAPE and opened):
		opened = not opened
		hud_eta = 0.0
		ui.visible = opened
		return true
	if opened and key == KEY_T:
		track = not track; hud_eta = 0.0
		s.view.selected = -1
		return true
	return false
func refresh_ui(p):
	var r = state()
	var active = r.job >= 0 and t.rules[14]
	var present = t.rules[14] > 0
	title_text.text = TITLE[r.job] if active else ("Radio del refugio" if present else "Frecuencia sin operadores")
	var secs = ceili(maxf(0.0, (r.deadline if active else r.next) - s.elapsed))
	countdown.text = ("%02d : %02d" % [int(secs / 60.0), secs % 60]) if present else s.hour()
	if active:
		mission.text = TEAM[r.side] + "    /    " + CALLS[r.job][r.step] + "   -   %d m" % roundi(p.body.position.distance_to(r.point))
	else:
		mission.text = "Próxima llamada en espera. Acércate a cada puesto y pulsa E para retirar tu entrega." if present else "Se desactivaron los habitantes al crear este valle. Las señales de socorro siguen disponibles."
	for j in 2:
		var active_day = r.claims[j][p.slot] == s.day()
		var unavailable = r.closed[j] > s.elapsed
		card[j][0].text = "Confianza   %d / 5" % r.rep[j] if present else "Desconectado"
		for i in 5: card[j][1][i].color = Color(TINT[j]) if i < r.rep[j] else Color("445457")
		var value = "Ayuda en una llamada para abrir el puesto."
		if r.rep[j]: value = "Entrega retirada. Vuelve al amanecer." if active_day else "Entrega lista junto al refugio."
		if unavailable: value = "Puesto cerrado   -   %d s" % ceili(r.closed[j] - s.elapsed)
		if not present: value = "Sin habitantes"
		card[j][2].text = ["Botiquínes y vendas", "Agua y combustible"][j] + "\n" + value
	for i in 3: notes[i].text = r.feed[i] if i < r.feed.size() else ""
	var live = 0
	for animal in t.d.people:
		if animal[0] <= 5 and animal[2] > 0: live += 1
	var tag = "Corredor compartido" if r.stamp else "Corredor al llegar a 2 en ambos"
	ally.text = (tag + "\n" if present else "") + "Fauna del valle    %d\n" % live + WEATHER[t.weather()] + "   -   " + s.hour()
	footer.text = "O    Cerrar       /       T    " + ("Volver a la ruta de evacuación" if track else "Seguir la llamada en la brújula") + "       /       El reloj sigue corriendo"
func draw(p, dt):
	if g.noche.on: return
	var r = state()
	if t.rules[14] and is_instance_valid(marker):
		marker.visible = r.job >= 0 and not (r.job == 1 and r.step == 1)
		if marker.visible: marker.position = r.point
		crate.visible = r.stamp > 0
		next_label -= dt
		if next_label <= 0.0:
			next_label = 0.32
			for j in 2:
				var open = r.closed[j] <= s.elapsed
				flares[j].text = TEAM[j].to_upper() + ("   /   CERRADO" if not open else ("   /   ENTREGA" if r.rep[j] and r.claims[j][p.slot] != s.day() else ""))
				lamps[j].visible = open and g.quality.active > 0
				lamps[j].light_energy = 1.45 if s.night() else 0.57
			if marker.visible:
				title.text = verb().to_upper()
				title.modulate = Color(TINT[r.side])
	var u = g.ui
	ui.visible = opened and not (u.pause.visible or u.plano.visible or t.ui.panel.visible or p.dead > 0 or s.rescued)
	if s.rescued or t.ui.panel.visible or u.plano.visible or u.pause.visible: return
	if ui.visible:
		hud_eta -= dt
		if hud_eta <= 0.0:
			hud_eta = 0.16
			refresh_ui(p)
		return
	if p.dead > 0 or t.ui.build_id >= 0 or t.ride(p.slot) >= 0: return
	if t.rules[14] and r.job >= 0 and track and (s.signal_time < 0.0 or s.signal_time >= 90.0) and s.view.selected < 0:
		var delta = r.point - p.body.position
		u.orient(g.yaw, delta, TEAM[r.side])
		var holding = r.job in [0, 3] and r.step == 1
		if t.ride(p.slot) < 0 and s.packs[p.slot][0] > 0 and s.packs[p.slot][1] > 0:
			u.task.text = (("Radio de 9 m   -   %d / %d s" % [int(r.clock), int(goal_time())]) if holding else verb()) + "   /   %d m" % ceili(delta.length())
			if holding and delta.length() > 9.0: u.prompt.text = "Vuelve a la señal para continuar"
		u.subtitle.text = CALLS[r.job][r.step] + "   /   %d s    -    O   Radio" % maxi(0, ceili(r.deadline - s.elapsed))
	elif t.rules[14] and s.elapsed < 15.0: u.subtitle.text = "O    Radio del refugio      -      Los puestos de Arca y Ruptura entregan ayuda cada día."
func chart(c, base, ratio):
	if not t.rules[14]: return
	var r = state()
	for j in 2:
		var q = base + Vector2(BASE[j].x, BASE[j].z) * ratio
		c.draw_rect(Rect2(q - Vector2(3, 3), Vector2(6, 6)), Color(TINT[j]))
	if r.job >= 0:
		var q = base + Vector2(r.point.x, r.point.z) * ratio
		c.draw_arc(q, 12, 0, TAU, 28, Color(TINT[r.side]), 2.5)
		c.words(TEAM[r.side].to_upper(), q + Vector2(17, 6), 15, Color(TINT[r.side]))
		c.words(verb() + "   -   O   Radio", Vector2(742, 612), 16, Color(TINT[r.side]))
