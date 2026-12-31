extends RefCounted

var HOME = [Vector3(-68, 0, 0), Vector3(68, 0, 0)]
const INK = ["58f3ff", "ff9036"]
var g
var rules = 0
var carrier = [-1, -1]
var where = HOME.duplicate()
var expiry = [0.0, 0.0]
var assists = [0, 0, 0, 0]
var saves = [0, 0, 0, 0]
var caps = [0, 0, 0, 0]
var turns = [0, 0, 0, 0]
var helped = { }
var victor = -1
var overtime = false
var event = ""
var until = 0.0
var seen = ""
var roots = []
var markers = []
var last_turn = -1
var fields = []
var scoreboard
var tip
var sub
var info
var preferred = 1
var choice
var initial = [0, 0, 0, 0]
var elapsed = 0.0
func setup(game, box):
	g = game
	var u = g.ui
	choice = OptionButton.new()
	box.add_child(choice)
	choice.position = Vector2(24, 81)
	choice.size = Vector2(383, 41)
	choice.add_theme_font_size_override("font_size", 22)
	choice.add_theme_stylebox_override("normal", u.style(Color("173542")))
	for title in ["Captura la bandera", "Bandera   /   Tres vidas", "Duelo táctico   /   A + B", "Última resistencia"]: choice.add_item(title)
	choice.item_selected.connect(select)
	info = u.label(box, "", 24, 124, 405, 61, 16, u.GRAY)
	select(0)
	scoreboard = u.label(u.strip, "", 274, 226, 732, 236, 19, u.PAPER, true, 1)
	scoreboard.add_theme_stylebox_override("normal", u.style(Color("04111bf5")))
	scoreboard.hide()
	for r in 6:
		var row = []
		var ink = u.AMBER if r == 0 else u.PAPER
		for col in (1 if r == 5 else 6):
			row.append(u.label(scoreboard, "", [16, 238, 316, 404, 493, 595][col], 12 + r * 35, 696 if r == 5 else [218, 78, 87, 89, 102, 111][col], 33, 16 if r == 0 else 18, ink, true, 0 if col == 0 and r != 5 else 1))
		fields.append(row)
	for j in 6: fields[0][j].text = ["JUGADOR", "BAJAS", "CAÍDAS", "ASIST.", "CAPT.", "DEFENSA"][j]
	tip = u.label(u.strip, "", 190, 101, 900, 36, 18, u.PAPER, true, 1)
	sub = u.label(u.strip, "", 225, 141, 830, 34, 20, u.AMBER, true, 1)
	for l in [tip, sub]:
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_outline_color", Color("041320"))
		l.hide()
func select(i):
	preferred = [1, 2, 0, 3][i]
	info.text = ["2 vs 2    ·    10 min    ·    Vidas infinitas\nUna captura decide. Al cierre cuentan las bajas.", "2 vs 2    ·    Tres vidas por persona\nRoba la bandera o elimina al equipo rival.", "Una vida por ronda    ·    Gana tres rondas\nActiva o defiende los puntos A y B.", "2 vs 2    ·    120 s    ·    Gana cinco rondas\nControla el núcleo o elimina. Un rescate."][i]
func clean():
	roots = []
	markers = []
	scoreboard.hide()
	tip.hide()
	sub.hide()
	seen = ""
	last_turn = -1
func reset():
	carrier = [-1, -1]
	where = HOME.duplicate()
	expiry = [0.0, 0.0]
	assists = g.fill01(0)
	saves = g.fill01(0)
	caps = g.fill01(0)
	turns = g.fill01(0)
	initial = g.fill01(0)
	helped = { }
	victor = -1
	overtime = false
	elapsed = 0.0
	event = ""
	until = 0.0
	last_turn = -1
func pack():
	return [rules, carrier, where, expiry, assists, saves, caps, turns, victor, overtime, event, until, elapsed]
func unpack(a):
	rules = a[0]
	carrier = a[1]
	where = a[2]
	expiry = a[3]
	assists = a[4]
	saves = a[5]
	caps = a[6]
	turns = a[7]
	victor = a[8]
	overtime = a[9]
	event = a[10]
	until = a[11]
	elapsed = a[12]
func notice(txt):
	event = txt
	until = g.stage_time + 2.45
func at_base(i):
	return carrier[i] < 0 and expiry[i] <= 0.0
func restore(i):
	expiry[i] = 0.0
	carrier[i] = -1
	where[i] = HOME[i]
func mark(attacker, victim):
	if rules and g.duel.enabled:
		if not helped.has(victim.slot): helped[victim.slot] = { }
		helped[victim.slot][attacker.slot] = g.stage_time
func drop(p):
	var i = carrier.find(p.slot)
	if i < 0: return
	carrier[i] = -1
	var pt = p.body.position
	var hit = g.trace_wall(pt + Vector3.UP * 0.33, pt - Vector3.UP * 20.0)
	if hit: pt = hit.position
	where[i] = pt
	expiry[i] = g.stage_time + 20.0
	notice("Bandera de " + g.TEAM[i] + " en el suelo")
func credited(a, b):
	if not rules or not g.duel.enabled or not g.duel.is_live(): return
	var f = g.team[a.slot]
	g.points[f] += 1
	if carrier[f] == b.slot or b.body.position.distance_to(HOME[f]) < 13.0: saves[a.slot] += 1
	for slot in helped.get(b.slot, { }):
		if slot != a.slot and g.team[slot] == f and g.stage_time - helped[b.slot][slot] <= 8.0: assists[slot] += 1
	helped.erase(b.slot)
	drop(b)
	if overtime: finish(f, "Muerte súbita")
func scores():
	var goals = [0, 0]
	for o in g.peers.values(): goals[g.team[o.slot]] += caps[o.slot]
	return goals
func finish(f, reason):
	if victor >= 0: return
	var d = g.duel
	victor = f
	d.phase = d.FINAL
	d.msg = g.TEAM[f] + "   ·   " + reason
	d.finish_clock = 9.0
	d.smoke = []
	g.timer = 0.0
	for p in g.peers.values():
		p.body.velocity = Vector3.ZERO
		p.shoot = false
func tick(dt):
	var d = g.duel
	elapsed += dt
	for i in 2:
		if expiry[i] > 0.0 and g.stage_time >= expiry[i]:
			restore(i)
			notice("Regresó la bandera de " + g.TEAM[i])

	for id in g.peers:
		if victor >= 0: return
		var p = g.peers[id]
		var n = p.slot
		if p.dead > 0:
			drop(p)
			if rules == 2 and d.downs[n] >= 3: continue
			p.dead = maxf(0.0, p.dead - dt)
			if p.dead <= 0.0:
				d.equip(id, false)
				p.protect = 2.0
				p.unlock = 1 | (1 << d.main[n])
				turns[n] += 1
				d.used[n] = false
				g.gear_timer[n] = 0.0
				g.grenades[n] = 1
				helped.erase(n)
			continue
		if id < 0: d.bot(id, p, dt)
		if p.shoot or p.bash: p.protect = 0.0
		g.simulate(id, p, dt)
	if victor >= 0: return
	if rules == 2:
		for f in 2:
			var alive = false
			for p in g.peers.values():
				if g.team[p.slot] == f and d.downs[p.slot] < 3: alive = true
			if not alive:
				finish(1 - f, "Sin vidas rivales")
				return
	for p in g.peers.values():
		if p.dead > 0:
			drop(p)
			continue
		var n = p.slot
		var f = g.team[n]
		var pt = p.body.position
		if carrier[1 - f] == n: where[1 - f] = pt
		if p.air: continue
		if expiry[f] > 0 and pt.distance_to(where[f]) < 2.12:
			restore(f)
			saves[n] += 1
			if g.sala.active: g.pulsa.award(n, 35)
			notice(g.NAMES[n] + " recuperó la bandera de " + g.TEAM[f])
		if carrier[1 - f] < 0 and pt.distance_to(where[1 - f]) < 2.12:
			expiry[1 - f] = 0.0
			carrier[1 - f] = n
			if g.sala.active: g.pulsa.first_touch(n)
			where[1 - f] = pt
			p.protect = 0.0
			notice(g.NAMES[n] + " lleva la bandera de " + g.TEAM[1 - f])
	for p in g.peers.values():
		var f = g.team[p.slot]
		if carrier[1 - f] == p.slot and p.dead <= 0 and not p.air and at_base(f) and p.body.position.distance_to(HOME[f]) < 2.68:
			caps[p.slot] += 1
			if g.sala.active: g.pulsa.award(p.slot, 65)
			if rules == 1 and scores()[f] < g.war.capture_goal and not overtime and g.squad.last_run < 0 and g.timer > 0.0:
				restore(1 - f)
				notice("Punto de " + g.TEAM[f] + "     /     " + str(scores()[f]) + " de " + str(g.war.capture_goal))
				for bot in d.roles.values(): bot.next = 0.0
			else:
				if rules == 1 and g.war.capture_goal > 1 and scores()[f] < g.war.capture_goal and not overtime:
					restore(1 - f)
					g.squad.last_run = -1
					g.squad.check_clock()
				else: finish(f, "Bandera capturada por " + g.NAMES[p.slot])
			return
	g.squad.check_clock()
func npos(p):
	var n = 0
	for i in p.slot:
		if g.team[i] == g.team[p.slot]: n += 1
	return n
func bot_goal(id, p, a):
	var d = g.duel
	var pos = p.body.position
	var f = g.team[p.slot]
	var sign_x = -1.0 if f == 0 else 1.0
	var own = HOME[f]
	var enemy = HOME[1 - f]
	var mate
	for other in g.peers.values():
		if other != p and g.team[other.slot] == f: mate = other
	var guard = g.team.find(f) == p.slot
	if not mate or mate.dead > 0: guard = false
	if carrier[1 - f] == p.slot:
		if expiry[f] > 0: return where[f]
		if not at_base(f) and pos.distance_to(own) < 14.0: return own + Vector3(-sign_x * 4.0, 0.0, 9.0)
		return own
	if expiry[f] > 0 and (guard or pos.distance_to(where[f]) < 18.0): return where[f]
	if carrier[f] >= 0:

		var missing = where[f]
		if guard or absf(pos.x - missing.x) < 16.0 or carrier[1 - f] >= 0:
			var sight = g.clear(pos + Vector3.UP * 1.3, missing + Vector3.UP)
			if sight and not d.obscured(pos, missing):
				a.report = missing
				a.report_time = g.stage_time
				return missing
			if g.stage_time - a.get("report_time", -10.0) < 3.6: return a.report.lerp(enemy, 0.14)
			return enemy + Vector3(sign_x * 9.0, 0.0, a.lane * 4.0)
	if carrier[1 - f] >= 0:
		var holder = g.squad.get_member(carrier[1 - f])
		if holder:
			var wing = 1 if npos(p) % 2 == 0 else -1
			return holder.body.position + Vector3(sign_x * (3.0 if npos(p) % 3 else -3.0), 0.0, wing * 2.7)
	if expiry[1 - f] > 0: return where[1 - f]
	var order = d.orders[f]
	var lane = 1.0 if (order == 1 if order >= 0 else ((int(g.stage_time / 27.0) + p.slot + f) % 2 == 0)) else -1.0
	if order >= 0 and not a.get("met", false):
		if pos.distance_to(d.SITES[order]) < 6.0: a.met = true
		else: return d.SITES[order] + Vector3(sign_x * 2.0, 0.0, a.lane * 2.0)
	if g.maps25.current:
		var front = g.maps25.map
		if guard and order < 0 and g.crossing.pref[f] != 1 and pos.x * sign_x > 12.0:
			return g.maps25.safe_point(Vector3(sign_x * front.w * 0.41, 0.0, front.z[int(g.crossing.pref[f] > 1)]))
		if guard and int(g.stage_time / 12.0) % 3 != 2:
			return g.maps25.safe_point(Vector3(sign_x * front.home * (0.49 if int(g.stage_time / 7.0) % 2 else 0.69), 0.0, lane * 9.0))
		if pos.x * sign_x > front.w * 0.22 and a.elapsed < 9 and (turns[p.slot] + p.slot) % 3 == 0:
			return g.maps25.side_target(sign_x, lane)
		if pos.x * sign_x > 4.0:
			return g.maps25.safe_point(Vector3(-sign_x * 3.0, 0.0, lane * (absf(front.z[int(lane > 0)]) if a.lane > 0.0 else 9.0)))
		return enemy
	if guard and order < 0 and g.crossing.pref[f] != 1 and pos.x * sign_x > 12.0:
		return Vector3(sign_x * 34.0, 0.0, (g.crossing.pref[f] - 1) * 21.0)
	if guard and (int(g.stage_time / 14.0) % 3 != 2 or (mate and absf(mate.body.position.x) > 32.0 and mate.body.position.x * sign_x < 0)):
		if pos.distance_to(own) < 9.0 and a.elapsed > 5.0: return own + Vector3(-sign_x * 10.0, 0.0, lane * 8.0)
		return Vector3(sign_x * (48.0 if int(g.stage_time / 9.0) % 2 else 31.0), 0.0, lane * 8.0)
	if pos.x * sign_x > 4.0:
		if (turns[p.slot] + p.slot) % 3 == 0 and pos.x * sign_x > 18.0:
			return Vector3(sign_x * (67 if absf(pos.z) < 32.0 and absf(pos.x) > 67.0 else 6.0), 0.0, lane * 38.0)
		return Vector3(-sign_x * 3.0, 0.0, lane * (19.0 if a.lane > 0.0 else 8.0))
	return enemy
func build():
	var a = g.arena
	for i in 2:
		var c = INK[i]
		var root = Node3D.new()
		a.add_child(root)
		roots.append(root)
		a.cone(root, Vector3.UP * 1.59, 0.046, 0.046, 3.18, "b8a67c", 10)
		a.cone(root, Vector3.UP * 3.28, 0.14, 0.0, 0.33, c, 6)
		var flag = MeshInstance3D.new()
		flag.mesh = QuadMesh.new()
		flag.mesh.subdivide_width = 14
		flag.mesh.subdivide_depth = 4
		flag.mesh.size = Vector2(1.88, 1.21)
		flag.material_override = ShaderMaterial.new()
		flag.material_override.shader = preload("res://Seda22.gdshader")
		flag.material_override.set_shader_parameter("tint", Color(c))
		root.add_child(flag)
		flag.position = Vector3(0, 2.43, 0.94)
		flag.rotation.y = PI / 2
		var base = Node3D.new()
		a.add_child(base)
		base.position = HOME[i]
		markers.append(base)
		var ring = MeshInstance3D.new()
		ring.mesh = TorusMesh.new()
		ring.mesh.inner_radius = 2.43
		ring.mesh.outer_radius = 2.58
		ring.mesh.rings = 32
		ring.mesh.ring_segments = 5
		ring.material_override = StandardMaterial3D.new()
		ring.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override.albedo_color = Color(c)
		base.add_child(ring)
		var label = Label3D.new()
		label.text = g.TEAM[i].to_upper() + "    /    BASE"
		label.position.y = 4.55
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.pixel_size = 0.009
		label.font_size = 62
		label.modulate = Color(c)
		label.visibility_range_end = 30.0
		base.add_child(label)
	for gem in a.puente.pillars: gem.hide()
func tally(n):
	for p in g.peers.values():
		if p.slot == n: return p.kills * 2 + assists[n] + saves[n] * 2 + caps[n] * 8
	return 0
func hud(p, mate, alive):
	var d = g.duel
	var u = g.ui
	var f = g.team[p.slot]
	if roots.is_empty(): build()
	if turns[p.slot] != last_turn:
		last_turn = turns[p.slot]
		d.last_id = -1
		d.ready_view()
	if event != seen:
		seen = event
		if event != "": g.play("alarm", -12)
	tip.visible = d.phase == d.VIVA and not u.plano.visible
	sub.visible = tip.visible and g.stage_time < until
	sub.text = event
	for i in 2:
		var node = roots[i]
		node.visible = carrier[i] != p.slot and not (mate and mate.slot == carrier[i] and p.dead > 0)
		node.position = where[i]
		node.scale = Vector3.ONE
		if carrier[i] >= 0:
			for o in g.peers.values():
				if o.slot == carrier[i]:
					node.position = o.body.position + Vector3.UP * 0.78 + Vector3.BACK.rotated(Vector3.UP, o.yaw) * 0.31
					node.scale = Vector3.ONE * 0.68
		var txt = "EN BASE" if at_base(i) else ("EN JUEGO" if carrier[i] >= 0 else "SUELO  " + str(maxi(0, ceili(expiry[i] - g.stage_time))) + " s")
		var bd = d.badges[i]
		bd[0].visible = false
		if i == 0: tip.text = "ARCA   " + txt
		else: tip.text += "       /       RUPTURA   " + txt
	var mine = carrier[1 - f] == p.slot
	var dest = HOME[f] if mine else where[1 - f]
	var objective = "Lleva la bandera a tu base" if mine else "Roba la bandera rival"
	if carrier[f] >= 0:
		objective = "Intercepta al portador rival" if not mine else "Tu equipo debe recuperar su bandera"
	elif expiry[f] > 0:
		objective = "Recupera tu bandera"
		dest = where[f]
	elif carrier[1 - f] >= 0 and not mine: objective = "Escolta a " + g.NAMES[carrier[1 - f]]
	var live = d.phase == d.VIVA
	if live and p.dead <= 0:
		u.prompt.text = objective
		u.task.text = "Humo  %d     ·     Granada  %d" % [int(not d.used[p.slot]), g.grenades[p.slot]]
		if d.orders[f] >= 0: u.task.text += "   /   Equipo a " + d.NAMES[d.orders[f]]
		if carrier[f] < 0 or mine:
			var angle = (dest - g.cam.position).rotated(Vector3.UP, -g.cam.rotation.y)
			var tag = d.badges[f if mine or expiry[f] > 0 else 1 - f]
			tag[0].visible = not u.plano.visible
			tag[0].position = Vector2(clampf(600 + atan2(angle.x, -angle.z) * 417, 240, 1150), 177.0)
			tag[0].color = Color("06111be3")
			tag[1].text = "⚑  %d m" % roundi(dest.distance_to(g.cam.position))
		if mine: d.log_text.text = "LLEVAS EL ESTANDARTE"
		elif expiry[1 - f] <= 0 and carrier[f] < 0 and carrier[1 - f] < 0 and at_base(f): d.log_text.text = ""
		elif not sub.visible: d.log_text.text = ""
	elif live:
		u.notice.text = "Regresas en %d s" % ceili(p.dead) if rules == 1 or d.downs[p.slot] < 3 else "Sin vidas   ·   Observando"
		u.prompt.text = "2–0 y −    /    Cambiar arma para la siguiente vida" if p.dead < 10 else ""
		u.task.text = "Próxima arma   /   " + g.TYPE[d.main[p.slot]] if p.dead < 10 else ""
	elif d.phase == d.PREVIA:
		u.subtitle.text = "Roba y vuelve con tu bandera a salvo.   E   Relevo a 7 m   ·   C   Señalar"
	elif d.phase == d.FINAL:
		u.notice.text = ("VICTORIA    /    " if victor == f else "DERROTA    /    ") + d.msg
		if d.story: u.prompt.text = "El valle espera tu decisión…"
		d.log_text.text = ""
	u.title.text = g.TEAM[f].to_upper() + "    /    BANDERA"
	u.score.text = "%s  ·  %d bajas  ·  " % [g.NAMES[p.slot], p.kills] + ("∞" if rules == 1 else "%d vidas" % maxi(0, 3 - d.downs[p.slot]))
	d.result.text = "FIN DE PARTIDA" if d.phase == d.FINAL else ("PREPARACIÓN" if d.phase == 0 else ("MUERTE SÚBITA" if overtime else "BAJAS    /    BANDERA"))
	if p.protect > 0 and live and p.dead <= 0: d.log_text.text = "PROTECCIÓN    %.1f s" % p.protect
	if g.sala.active:
		scoreboard.hide()
		return
	u.tab.hide()
	scoreboard.visible = (Input.is_key_pressed(KEY_TAB) or d.phase == d.FINAL) and not u.plano.visible
	if scoreboard.visible:
		var best = 0
		for n in 4:
			for item in fields[n + 1]: item.text = ""
			for id in g.peers:
				var o = g.peers[id]
				if o.slot != n: continue
				if tally(n) > tally(best): best = n
				var row = fields[n + 1]
				row[0].text = g.TEAM[g.team[n]] + "   /   " + g.NAMES[n] + ("  IA" if id < 0 else "")
				row[0].add_theme_color_override("font_color", Color(INK[g.team[n]]))
				for j in 5: row[1 + j].text = str([o.kills, d.downs[n], assists[n], caps[n], saves[n]][j])
		fields[5][0].text = "Destacado    ·    " + g.NAMES[best] if tally(best) > 0 else "El estandarte decide la partida"
		if g.squad.relays.max() > 0: fields[5][0].text += "      /      Relevos   " + str(g.squad.relays.reduce(func(a, b): return a + b)) + " en total"
