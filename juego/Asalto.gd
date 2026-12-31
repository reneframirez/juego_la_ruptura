extends RefCounted

const PREVIA = 0
const VIVA = 1
const CARGA = 2
const CORTE = 3
const FINAL = 4
var g
var enabled = false
var flag = preload("res://Estandartes.gd").new()
var phase = 0
var attack = 0
var runner = -1
var action = 0.0
var round_id = 0
var last_id = -1
var main = [1, 1, 3, 1]
var downs = [0, 0, 0, 0]
var msg = ""
var kills = []
var ding = -1
var feed
var bar
var timer_box
var log_text
var result
var sight
var roles = { }
var last_mode = -1
var gap = 0.0
var SITES = preload("res://Puente.gd").SITIOS
var NAMES = ["A · Templo", "B · Central"]
var armed = -1
var current = -1
var orders = [-1, -1]
var plan = 0
var smoke = []
var used = [false, false, false, false]
var effects = { }
var story = false
var rewards = [false, false]
var finish_clock = 0.0
var radar
var badges = []
var last_runner = -1
var veil
var last_gate = -1
var last_order = -1
func setup(game):
	g = game
	var u = g.ui
	var b = u.panel(u.menu, Vector2(793, 394), Vector2(431, 272), Color("071419e8"))
	u.panel(b, Vector2.ZERO, Vector2(4, 272), u.AMBER)
	u.label(b, "BATALLA LIBRE     /     2 VS 2", 24, 5, 385, 26, 15, u.AMBER, true)
	g.maps25.menu(b)
	flag.setup(g, b)
	for i in 2:
		var bt = u.button(b, ["Solo + bots", "Crear duelo LAN"][i], 23 + 195 * i, 188, 186, go22.bind(i == 1), i == 1)
		u.buttons.append(bt)
	u.label(b, "2 a 4 en red   /   Los bots ocupan los cupos libres", 24, 238, 410, 28, 14, u.GRAY)

	radar = preload("res://Radar.gd").new()
	radar.game = g
	radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radar.position = Vector2(34, 114)
	radar.hide()
	u.strip.add_child(radar)
	feed = u.label(u.strip, "", 817, 145, 429, 103, 16, u.PAPER, true, 2)
	log_text = u.label(u.strip, "", 286, 407, 708, 38, 19, u.AMBER, true, 1)
	for l in [feed, log_text]:
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_outline_color", Color("02131b"))
	bar = u.panel(u.strip, Vector2(489, 492), Vector2(302, 6), Color("ffad56"))
	bar.hide()
	timer_box = u.panel(u.strip, Vector2(432, 18), Vector2(416, 62), Color("061117ee"))
	sight = u.label(timer_box, "", 0, 2, 416, 32, 22, u.PAPER, true, 1)
	result = u.label(timer_box, "", 0, 33, 416, 26, 15, u.AMBER, true, 1)
	timer_box.hide()
	veil = u.panel(u.hud, Vector2.ZERO, Vector2(1280, 720), Color("6c7785"))
	u.hud.move_child(veil, 0)
	veil.hide()
	for i in 2:
		var b21 = u.panel(u.strip, Vector2(0, 0), Vector2(81, 27), Color("05101ee3"))
		var l = u.label(b21, "", 0, 0, 81, 27, 14, [Color("ffd380"), Color("81f6ff")][i], true, 1)
		b21.hide()
		badges.append([b21, l])
func go22(lan):
	launch(lan, flag.preferred)
func launch(lan, rules = 0, ranked = false, heist = false):
	if g.mode != "menu": return
	g.war.prepare(rules)
	g.rival.on = ranked and rules == 0
	g.golpe.configure(heist)
	g.liga.fast = g.rival.on and (heist or g.liga.quick_menu)
	if heist:
		g.war.health = 150; g.war.power = 1.0
		g.war.skills = [0, 2, 2, 2]
	g.maps25.use(g.maps25.pick)
	flag.rules = rules
	enabled = true
	if lan:
		g.start_host()
		if g.mode == "menu": enabled = false; g.golpe.configure(false)
		return
	g.mode = "solo"
	g.roster = { 1: 0 }
	begin()
func begin(retain = false):
	if g.rival.on: g.liga.next_layout()
	if retain:
		g.war.prepare(flag.rules, true)
		g.maps25.use(0)
	g.last24.active = flag.rules == 3
	if flag.rules >= 3: flag.rules = 0
	if not retain and g.mode == "solo": g.record23.remember()
	if not retain and not g.sala.active: g.team = g.war.PAIRS[g.war.cup].duplicate() if g.war.cup >= 0 else [0, 1, 0, 1]
	if not story: rewards = [false, false]
	main = [1, 1, 1, 1] if g.war.cup >= 0 else [1, 1, 3, 1]
	last_gate = -1
	last_mode = -1
	round_id = 0
	last_id = -1
	downs = g.fill01(0)
	g.roles = g.fill01(0)
	g.settings.clear()
	g.pack_blade = g.fill01(0)
	g.points = [0.0, 0.0]
	g.diary.active = false
	if g.sala.active: main = g.fill01(1)
	for i in g.seats():
		if not i in g.roster.values() and g.war.skills[i]: g.roster[-10 - i] = i
	g.war.expected = g.roster.size()
	g.advance(5)
func pack():
	return [phase, attack, runner, action, round_id, main, downs, msg, kills, armed, current, orders, smoke, used, story, rewards, g.classic, flag.pack(), g.squad.pack(), g.war.pack(), g.rival.packet()]
func unpack(a):
	if phase == FINAL and a[0] == PREVIA: g.record23.new_game()
	phase = a[0]
	attack = a[1]
	runner = a[2]
	action = a[3]
	round_id = a[4]
	main = a[5]
	downs = a[6]
	msg = a[7]
	kills = a[8]
	armed = a[9]
	current = a[10]
	orders = a[11]
	smoke = a[12]
	used = a[13]
	story = a[14]
	rewards = a[15]
	g.classic = a[16]
	flag.unpack(a[17])
	g.squad.unpack(a[18])
	g.war.read(a[19])
	if a.size() > 20: g.rival.accept(a[20])
func home(n):
	if g.sala.active: return g.sala.home(n)
	var special = g.war.home(n)
	if special != null: return special
	var side = -1 if g.team[n] == 0 else 1
	if story and g.team.count(g.team[n]) > 2:
		var rank = 0
		for j in n:
			if g.team[j] == g.team[n]: rank += 1
		return Vector3(g.maps25.map.spawn * side, 0.05, (rank - 1) * 2.05)
	return Vector3(g.maps25.map.spawn * side, 0.05, side * (1.72 if g.team.find(g.team[n]) != n else -1.72))
var callouts = [[], []]
func reset():
	callouts = [[], []]
	g.squad.reset()
	if g.sala.active: g.sala.squad.reset(g)
	round_id += 1
	g.last24.reset()
	g.crossing.reset()
	g.tactics292.reset()
	g.barriers292.reset()
	g.arsenal.reset(round_id == 1)
	attack = int(g.points[0] + g.points[1]) % 2
	g.open_center = true
	phase = PREVIA
	g.timer = 12.0 if g.rival.on else (5.0 if g.war.cup >= 0 else (9.0 if round_id == 1 else 7.0))
	armed = -1
	current = -1
	plan = (round_id + randi_range(0, 1)) % 2
	orders = [-1, -1]
	last_order = -1
	smoke = []
	used = g.fill01(false)
	gap = 0.0
	runner = -1
	action = 0.0
	msg = ""
	g.grenades = g.fill01(1)
	g.gear_timer = g.fill01(0.0)
	kills = []
	roles.clear()
	g.war.reset()
	if flag.rules: flag.reset()
	for id in g.peers: equip(id, true)
	if g.rival.on: g.rival.reset()
	if g.golpe.on: g.golpe.reset()
	if g.sala.active and g.pulsa.ready: g.pulsa.round_start()
func equip(id, new_round):
	var p = g.peers[id]
	var n = p.slot
	g.init_motion(p)
	if id == g.local_id: g.visor09.reset05()
	p.hp = g.war.health
	p.burst27 = 0
	p.body.collision_layer = 8
	if new_round and round_id == 1: p.kills = 0
	p.dead = 0.0
	p.protect = 0.0
	p.rest = 0.0
	g.stance(p, false)
	p.body.get_child(0).position = Vector3(0, 0.93, 0)
	p.body.position = home(n) if new_round else g.war.safe_spawn(p, home(n))
	g.armas.reiniciar(p)
	g.gancho.reiniciar(p)
	g.squad.received[n] = { }
	g.squad.report[n] = ""
	p.dest = p.body.position
	p.body.collision_layer = 8
	p.body.velocity = Vector3.ZERO
	p.yaw = 0.0 if g.war.rule == 8 else (PI / 2 if p.body.position.x > 0 else -PI / 2)
	p.pitch = 0.0
	p.dir = Vector2.ZERO
	p.delay = 0.0
	p.load = 0.0
	p.trigger_window = 0.0
	p.shoot = false
	p.bash = false
	p.reload = false
	p.jump = false
	p.noise_tick = -9999
	p.kit = 0
	p.hold = 0.0
	p.unlock = 2047
	p.weapon = main[n]
	p.mags = g.CAP.duplicate()
	p.stock = [24, 48, 12, 64, 10, 120, 42, 10, 24, 90, 12]
	if g.carrera.on:
		if new_round and round_id == 1 and n < g.carrera.nivel.size(): g.carrera.nivel[n] = 0
		g.carrera.dar(p)
	g.arsenal.ammo[n] = 1
	g.arsenal.dazzled[n] = 0.0
	p.hold = 0.0
	p.heat = 0.0
	p.step_origin = p.body.position
	if id < 0: assign_ai(id, p)
func assign_ai(id, p):
	if id < 0:
		var lane = signf(p.body.position.z)
		if lane == 0: lane = 1
		roles[id] = { "lane": lane, "target": -1, "reaction": 0.0, "next": 0.0, "path": [], "burst": 0, "juke": 0.0, "strafe": lane, "elapsed": 0.0, "progress": p.body.position, "goal": Vector3.ZERO }
		g.instinct.bot_info(p, roles[id])
func ready_view():
	if last_id == round_id: return
	last_id = round_id
	g.pitch = 0.0
	g.yaw = 0.0 if g.war.rule == 8 else (PI / 2 if g.peers[g.local_id].dest.x > 0 else -PI / 2)
	g.use_pressed = false
	g.trigger = false
	g.torque = 0.0
	g.rise = 0.0
	g.gate_time = 0.0
	g.pending_shots.clear()
	g.news_time = 0.0
func is_live():
	return phase == VIVA or phase == CARGA
func interact(id, k):
	var p = g.peers[id]
	if g.sala.active and phase == FINAL and k in [824, 11]:
		if id == 1 and g.mode == "host": g.sala.request61(false)
		return true
	if g.rival.on and k == 824:
		if phase == FINAL and id == 1 and g.mode != "client" and g.war.cup in [-1, 2]:
			g.record23.complete()
			g.war.cup = -1; g.war.totals = [0, 0, 0, 0]
			g.golpe.circuit = false
			g.liga.fast = true
			g.ecos.last_match = false
			begin()
		return true
	if g.rival.on and g.rival.order(id, k): return true
	if phase == FINAL and not story and id == 1 and k == 11:
		if g.war.cup >= 0:
			g.war.next_cup()
			return true
		g.record23.new_game()
		round_id = 0
		g.points = [0.0, 0.0]
		downs = g.fill01(0)
		for v in g.peers.values(): v.kills = 0
		reset()
		return true
	if g.carrera.on and k in [4, 5, 6, 70, 71, 72, 106, 107, 108, 109, 110]: return true
	if (flag.rules or g.war.rule in [4, 5, 7]) and p.dead > 0 and p.dead < 10 and phase == VIVA and k in [5, 6, 70, 71, 72, 106, 107, 108, 109, 110]:
		main[p.slot] = k - 4 if k < 7 else (k - 67 if k < 100 else k - 100)
		return true
	if p.dead > 0 or phase >= CORTE: return true
	if k in [53, 10] and g.war.rule not in [7, 8] and (phase != PREVIA or not story or rewards[g.team[p.slot]]):
		g.squad.marks[g.team[p.slot]] = []
		orders[g.team[p.slot]] = 0 if k == 53 else 1
		for key in roles:
			if g.team[g.peers[key].slot] == g.team[p.slot]:
				roles[key].met = false
				roles[key].next = 0.0
		return true
	if k == 44 and is_live() and not used[p.slot] and p.load <= 0:
		p.protect = 0.0
		if not g.sala.active or not g.pulsa.use_bonus(p.slot): used[p.slot] = true
		var a = p.body.position + Vector3.UP * (0.99 if p.low else 1.55)
		var dir = Vector3.FORWARD.rotated(Vector3.RIGHT, clampf(p.pitch, -1.3, 0.15)).rotated(Vector3.UP, p.yaw)
		var end = a + dir * 17.0
		var hit = g.trace_wall(a, end)
		if hit: end = hit.position + hit.normal * 0.41
		hit = g.trace_wall(end + Vector3.UP * 0.2, end - Vector3.UP * 12.0)
		if hit: end = hit.position + Vector3.UP * 1.38
		smoke.append([end, g.stage_time + 0.33, p.slot])
		return true
	if k in [4, 5, 6, 70, 71, 72, 106, 107, 108, 109, 110]:
		var w = k - 4 if k < 7 else (k - 67 if k < 100 else k - 100)
		if g.rival.on and w != 0 and w != main[p.slot]: return true
		if phase == PREVIA or g.war.rule == 8:
			if w != 0: main[p.slot] = w
		elif w != 0 and w != main[p.slot]:
			g.inform(id, "Llevas pistola y " + g.TYPE[main[p.slot]].to_lower())
			return true
		if p.weapon != w:
			p.delay = maxf(p.delay, 0.19)
			p.heat = 0.0
		return false
	if k == 90 or k == 91:
		p.hold = 0.29 if k == 90 and is_live() else 0.0
		return true
	return not is_live() or not k in [60, 61, 62, 74]
func win(winner, why):
	if not is_live(): return
	g.points[winner] += 1
	msg = g.TEAM[winner] + "   ·   " + why
	phase = FINAL if g.points[winner] >= g.war.rounds() else CORTE
	if g.rival.on: g.rival.finish(winner)
	if g.golpe.on: g.golpe.cierre()
	g.timer = 4.0
	finish_clock = 5.0
	smoke = []
	runner = -1
	action = 0.0
	for o in g.peers.values():
		o.shoot = false
		o.body.velocity = Vector3.ZERO
func site(p):
	var v = p.body.position
	if p.air: return -1
	for i in 2:
		if absf(v.y - SITES[i].y) > 1.25: continue
		if v.distance_squared_to(SITES[i]) < 12.96: return i
	return -1
func close_enough(p):
	var i = site(p)
	return i >= 0 and (armed < 0 or armed == i)
func tick(dt):
	if g.sala.active and is_live(): g.pulsa.tick()
	if phase == FINAL:
		if g.golpe.circuit and g.war.cup in [0, 1] and g.mode == "host" and g.golpe.next > 0.0:
			g.golpe.next = maxf(0.0, g.golpe.next - dt)
			if g.golpe.next <= 0.0:
				g.record23.complete()
				g.war.next_cup()
			return
		if story:
			finish_clock -= dt
			if finish_clock <= 0.0:
				g.victor = flag.victor if flag.rules else (0 if g.points[0] > g.points[1] else 1)
				enabled = false
				story = false
				for id in g.roster.keys():
					if id < 0: g.roster.erase(id)
				if g.ecos.active: g.ecos.after_duel()
				else: g.advance(6)
		return
	if not smoke.is_empty() and g.tick % 12 == 0:
		for i in range(smoke.size() - 1, -1, -1):
			if g.stage_time - smoke[i][1] > 7.0: smoke.remove_at(i)
	g.timer = maxf(0.0, g.timer - dt)
	if phase == CORTE:
		if g.timer <= 0.0: reset()
		return
	if phase == PREVIA:
		for p in g.peers.values():
			p.shoot = false
			p.trigger_window = 0.0
			p.jump = false
		if g.timer <= 0.0:
			phase = VIVA
			g.timer = g.war.limit_time()
			for p in g.peers.values():
				p.unlock = 2047 if g.war.rule == 8 else 1 | (1 << main[p.slot])
				if g.carrera.on: g.carrera.dar(p)
		return
	if not g.war.boxes.is_empty() and g.tick % 4 == 0: g.war.supplies()
	if g.golpe.on and phase == VIVA:
		g.golpe.step(dt)
		return
	if g.war.rule >= 4:
		g.war.custom_tick(dt)
		return
	if g.last24.active:
		g.last24.tick(dt)
		return
	if flag.rules:
		flag.tick(dt)
		return
	var alive = [0, 0]
	var use = -1
	var oper = attack if phase == VIVA else 1 - attack
	for id in g.peers:
		var p = g.peers[id]
		if p.dead > 0: continue
		if id < 0: bot(id, p, dt)
		if p.hold > 0:
			p.hold -= dt
			if g.team[p.slot] == oper and close_enough(p) and p.load <= 0 and p.act == 0 and (use < 0 or runner == p.slot):
				use = p.slot
				p.dir = Vector2.ZERO
				p.jump = false
				p.shoot = false
				p.bash = false
				p.trigger_window = 0.0
		g.simulate(id, p, dt)
	for p in g.peers.values():
		if p.dead <= 0: alive[g.team[p.slot]] += 1
		elif p.slot == use: use = -1
	if alive[1 - attack] == 0:
		win(attack, "Defensa eliminada")
		return
	if alive[attack] == 0 and phase == VIVA:
		win(1 - attack, "Ataque eliminado")
		return
	var selected = -1
	if use >= 0:
		for p in g.peers.values():
			if p.slot == use: selected = site(p)
		if selected < 0 or (armed >= 0 and selected != armed): use = -1
	if use != runner or current != selected:
		current = selected
		runner = use
		action = 0.0
	if runner >= 0:
		var seconds = 2.6 if phase == VIVA else 3.5
		if g.rival.on: seconds = 3.0 if phase == VIVA else (3.5 if g.rival.kit[runner] else 5.0)
		if g.golpe.on: seconds = g.golpe.DESACTIVA
		action += dt / seconds
		if action >= 0.999999:
			if g.rival.on: g.rival.objective(runner)
			if phase == CARGA:
				win(1 - attack, "Maletín desactivado" if g.golpe.on else "Bomba desactivada")
				return
			armed = current
			current = -1
			phase = CARGA
			g.timer = 35.0 if g.rival.on else 40.0
			for ai in roles.values(): ai.next = 0.0
			runner = -1
			action = 0.0
	if g.timer <= 0.0: win(attack if phase == CARGA else 1 - attack, "Detonación" if phase == CARGA else "Tiempo agotado")
func bot(id, p, dt):
	var a = roles[id]


	if g.sala.active and roles.size() > 3 and a.seen < 0 and a.elapsed > 0.1 and a.reaction <= 0.0 and p.hold <= 0.0 and not g.golpe.owner == p.slot:
		if (p.slot + g.tick) % 2 == 0:
			a.skip01 = dt
			return
	if a.has("skip01"):
		dt += a.skip01
		a.erase("skip01")
	a.elapsed += dt
	a.next -= dt
	a.reaction -= dt
	a.juke -= dt
	var pos = p.body.position
	var team = g.team[p.slot]
	var attacking = team == attack
	var working = g.war.rule == 0 and attacking == (phase == VIVA)
	var src = pos + Vector3.UP * (0.99 if p.low else 1.55)
	var side = 1 if team == 1 else -1
	var goal = orders[team]
	if goal < 0: goal = plan if attacking else (0 if a.lane < 0 else 1)
	if armed >= 0: goal = armed
	elif attacking and orders[team] < 0:
		for id2 in g.peers:
			var ally = g.peers[id2]
			if id2 > 0 and g.team[ally.slot] == team and ally.dead <= 0 and absf(ally.body.position.z) > 11: goal = int(ally.body.position.z > 0)
	elif not attacking and orders[team] < 0 and a.elapsed > 16.0:
		goal = (goal + int((a.elapsed - 16.0) / 10.0) + 1) % 2
	var dest = SITES[goal] + Vector3(side * 2.0, 0.0, a.lane * 1.22)
	if working and runner >= 0 and runner != p.slot and current >= 0:
		working = false
		goal = current
	if not working:
		dest = SITES[goal] + Vector3(side * (7.9 if a.lane > 0 else 4.0), 0.0, -a.lane * 3.65)
		if pos.distance_to(dest) < 3.0: dest = pos

	if phase == VIVA and a.elapsed < 12.0 and absf(pos.x) > 18.0 and ((round_id + p.slot) % 3 == 0 or (attacking and a.lane < 0)):
		if g.maps25.current:
			if absf(pos.z) < absf(SITES[goal].z) - 3.0 and a.elapsed < 6.0: dest = g.maps25.side_target(side, -1 if goal == 0 else 1)
		else:
			var z = -38.0 if goal == 0 else 38.0
			dest = Vector3(side * (68.0 if absf(pos.x) > 67.0 and absf(pos.z) < 32.0 else 7.0), 0.0, z)
	if flag.rules: dest = flag.bot_goal(id, p, a)
	if g.last24.active: dest = g.last24.goal(p, a)
	elif g.crossing.ready and g.crossing.pref[team] != 1 and not working and not flag.rules and orders[team] < 0 and armed < 0 and g.team.find(team) == p.slot:
		dest = Vector3(side * 17.0, 0.0, SITES[int(g.crossing.pref[team] > 1)].z)
	dest = g.instinct.patrol(p, a, dest)
	var urgent = (flag.rules and (p.slot in flag.carrier or flag.carrier[team] >= 0)) or (g.war.rule == 0 and (phase == CARGA or working)) or g.last24.active or g.war.rule == 5
	if g.golpe.on: urgent = true; working = false
	var target = g.instinct.sense(p, a, src)
	g.tactics292.order_team(p, a, target != null, not urgent, src)
	var aim = a.aim
	var best = src.distance_to(aim) if target else 100.0
	if g.sala.active and target and not urgent and best > 6.0 and p.hp < g.war.health * 0.4 and g.stage_time >= a.get("fall02", 0.0) and g.timer > 10.0:
		a.fall02 = g.stage_time + 4.4
		var flank = (aim - src).normalized().cross(Vector3.UP)
		for sign02 in [-1.0, 1.0]:
			var stop = g.arena.free_place(pos + flank * sign02 * 4.3 + Vector3(side * 2.0, 0.0, 0.0))
			if g.clear(src, stop) and not g.clear(stop, aim):
				a.cover_point = stop
				a.cover_until = g.stage_time + 1.22
				break
	var retreat = not urgent and g.stage_time < a.cover_until
	if not target: dest = g.instinct.pursue(p, a, dest, urgent)
	if retreat:
		target = null
		dest = a.cover_point
	var axis = Vector3.ZERO
	var shoot = false

	var seen = callouts[team]
	if g.war.rule != 7 and target and (seen.is_empty() or g.stage_time > seen[2] - .95):
		callouts[team] = [p.slot, a.last, g.stage_time + 1.75]
	elif g.war.rule != 7 and not retreat and not target and not seen.is_empty() and seen[0] != p.slot and seen[2] > g.stage_time and not g.squad.active(g.squad.marks[team]):
		if phase == VIVA and runner < 0 and pos.distance_to(seen[1]) < 20.0 and pos.distance_to(dest) > 4.0:
			if not flag.rules or (p.slot not in flag.carrier and flag.at_base(team)):
				dest = seen[1] + Vector3(side * 2.0, 0.0, a.lane * 3.3)
	var holding = not g.last24.active and not flag.rules and working and close_enough(p) and (not target or g.timer < 6.0 or runner == p.slot)
	if not target and not retreat and not holding and not g.squad.active(g.squad.marks[team]):
		dest = g.tactics292.sweep(p, a, dest, urgent)
	if g.golpe.on:
		var carrier = g.golpe.owner == p.slot
		dest = g.golpe.bot_goal(p, a)
		holding = (carrier and site(p) >= 0) or (g.golpe.owner < 0 and g.golpe.reach(p))
		if carrier and best > 6.0: target = null
		if phase == CARGA:
			# Con el maletin plantado: el rival corre a desactivarlo y el equipo que lo planto lo cuida
			var corta = team != attack and (runner < 0 or runner == p.slot)
			holding = corta and close_enough(p) and (not target or runner == p.slot or g.timer < g.golpe.DESACTIVA + 4.0)
	if g.sala.active:
		g.pulsa.bot_support(id, p, retreat, target != null)
		dest = g.sala.squad.objective(p, a, dest, holding, target != null, retreat)
		if g.sala.kind in [0, 1] and phase == CARGA and g.team[p.slot] != attack and g.sala.squad.rank(p) == 0 and g.timer < (12.0 if g.golpe.on else 7.8):
			if close_enough(p): holding = true
			else: target = null; dest = SITES[armed]
	if holding: p.hold = 0.25
	else: p.hold = 0.0
	if flag.rules and p.slot in flag.carrier and pos.distance_to(dest) > 2.4 and best > 5.0:
		target = null
	if g.arsenal.dazzled[p.slot] > 0.2: target = null
	p.wants_low = false
	p.tilt = 0.0
	if g.maps25.grande: dest.y = pos.y  # los destinos vienen a ras del plan y el cerro esta 3,4 m mas arriba
	if target and not holding:
		if not g.golpe.on or g.golpe.owner != p.slot: g.instinct.utility(id, p, a, aim, src)
		if a.role27 == 2 and best > 20.0 and p.load <= 0:
			p.wants_low = true
			p.tilt = int(a.strafe)

		if working and p.hp < g.war.health * 0.62 and best > 14.0 and not used[p.slot] and pos.distance_to(SITES[goal]) < 26.0:
			var save_yaw = p.yaw
			var save_pitch = p.pitch
			p.yaw = atan2(src.x - aim.x, src.z - aim.z)
			p.pitch = -.045
			interact(id, 44)
			p.yaw = save_yaw
			p.pitch = save_pitch
		if target.slot != a.target:
			a.target = target.slot
			a.reaction = [0.0, 0.66, 0.42, 0.29, 0.19][a.rank27] + randf_range(0.0, 0.14)
			a.burst = 0
		if a.juke <= 0:
			a.juke = randf_range(0.64, 1.36) * [0.86, 0.64, 1.12, 1.39][a.temper292]
			a.strafe *= -1
		var v = (aim - src).normalized()
		axis = v.cross(Vector3.UP) * a.strafe * (0.13 if a.reaction < 0.16 else 0.49)
		if best > [12.0, 8.0, 21.0][a.role27]: axis += v * (0.69 if a.role27 == 1 else 0.36)
		elif best < 4.0: axis -= v * 0.48
		if a.reaction <= 0 and p.delay <= 0 and p.load <= 0 and g.clear(src, aim) and not obscured(src, aim):
			aim += Vector3(randf_range(-1.0, 1.0), randf_range(-.76, 0.61), randf_range(-1.0, 1.0)) * (0.13 + best * 0.019) * [0.0, 1.98, 1.31, 0.93, 0.64][a.rank27]
			shoot = true
			a.burst += 1
			if a.burst >= 2 + a.rank27 + (1 if a.temper292 == 0 else (-1 if a.temper292 == 3 else 0)):
				a.reaction = randf_range(0.22, 0.36) + (4 - a.rank27) * 0.084
				a.burst = 0
			else: a.reaction = 0.13
	else:
		a.target = -1
		axis = g.instinct.path(p, a, pos, dest, holding)
		aim = src + axis * 4.0
		if not retreat and not p.jump and a.expiry > g.stage_time and a.last.distance_to(pos) > 1.5 and not urgent: aim = a.last + Vector3.UP * 1.1
	if holding: axis = Vector3.ZERO
	if not target and not holding and pos.distance_to(dest) < 0.8:
		axis = Vector3.ZERO
		aim = src + Vector3(-side, 0, 0) * 6.0
	if holding: aim = src + Vector3(-side, 0, 0)


	if g.sala.active and not holding and not target and not retreat and not urgent and not shoot and a.get("guard05", 0.0) > g.stage_time and orders[team] < 0 and not g.squad.active(g.squad.marks[team]):
		aim = a.watch05
		axis *= 0.36
	axis.y = 0
	if not target and not holding and not retreat and not urgent:
		if a.get("ambush292", -1.0) > g.stage_time and a.expiry > g.stage_time:
			axis = Vector3.ZERO; p.wants_low = true; aim = a.last + Vector3.UP
		if a.role27 == 2 and g.war.rule != 7:
			var line292 = g.tactics292.cover_fire(p, a, src)
			if line292 != null: aim = line292; shoot = true; axis *= 0.23
	var view = (aim - src).normalized()
	var az = atan2(-view.x, -view.z)
	var el = asin(clampf(view.y, -1.0, 1.0))
	p.shot_angle = Vector2(az, el)
	if g.sala.active: axis = g.sala.squad.spread(p, a, axis, holding)
	var dir = axis.rotated(Vector3.UP, -az)
	if p.mags[p.weapon] == 0 and p.stock[p.weapon] == 0 and p.weapon != 0 and not g.carrera.on:
		p.weapon = 0
		p.delay = 0.23
	var reload27 = (p.mags[p.weapon] < 1 or (not target and p.mags[p.weapon] <= g.CAP[p.weapon] * 0.35)) and not holding
	if g.sala.active and reload27 and p.mags[p.weapon] > 0 and a.get("guard05", 0.0) > g.stage_time: reload27 = false
	g.take_input(id, Vector2(dir.x, dir.z), az, el, not target and pos.distance_to(dest) > 9 and not holding, false, shoot, reload27)
	if shoot and target: g.armas.bot(id, p, a, best)
func surface(q):
	if g.maps25.current: return g.maps25.surface(q)
	if absf(q.z) > 19 and absf(q.z) < 25 and absf(q.x) > 46 and absf(q.x) < 68 and q.y > 0.2: return "wood"
	if q.y > 6.5: return "wood"
	if q.z > 31.0 or (q.x < -34.0 and absf(q.z) < 7.0): return "steel"
	return "stone"
func obscured(a, b):
	for e in smoke:
		var age = g.stage_time - e[1]
		if age < 0.0 or age > 7.0: continue
		var delta = b - a
		var q = a + delta * clampf(delta.dot(e[0] - a) / maxf(0.001, delta.length_squared()), 0.0, 1.0)
		if q.distance_squared_to(e[0]) < 15.0: return true
	return false
func fog21():
	veil.hide()
	var active = []
	for e in smoke:
		var age = g.stage_time - e[1]
		if age < 0.0 or age > 7.0: continue
		var key = str(e[2]) + "_" + str(round_id) + "_" + str(e[1])
		active.append(key)
		if not effects.has(key):
			var ball = MeshInstance3D.new()
			ball.mesh = SphereMesh.new()
			ball.mesh.radial_segments = 20
			ball.mesh.rings = 10
			ball.mesh.radius = 1.0
			ball.mesh.height = 2.0
			ball.material_override = ShaderMaterial.new()
			ball.material_override.shader = preload("res://Niebla.gdshader")
			ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.arena.add_child(ball)
			ball.position = e[0]
			effects[key] = ball
			g.cue("door", ball.position, -9)
		var blob = effects[key]
		var k = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(6.4, 7.0, age))
		blob.scale = Vector3.ONE * maxf(0.05, 4.65 * k)
		if e[0].distance_to(g.cam.position) < 4.21 * k: veil.show()
	for key in effects.keys():
		if not key in active:
			if is_instance_valid(effects[key]): effects[key].queue_free()
			effects.erase(key)
var observando06 = -1
func hud(p):
	ready_view()
	var u = g.ui
	u.plano.visible = Input.is_physical_key_pressed(KEY_M) and not u.pause.visible
	if u.plano.visible: u.plano.queue_redraw()
	u.trim10(p)
	radar.visible = not u.plano.visible and not g.visor09.focused and phase in [1, 2]
	if radar.visible and Time.get_ticks_msec() > radar.last_update + (95 if g.quality.active == 0 else 66):
		radar.last_update = Time.get_ticks_msec()
		radar.queue_redraw()
	var f = g.team[p.slot]
	var alive = [0, 0]
	var mate = null
	var rows = PackedStringArray()
	for id in g.peers:
		var o = g.peers[id]
		var t = g.team[o.slot]
		if o.dead <= 0: alive[t] += 1
		if p.dead > 0 and o != p and not g.war.enemy(o.slot, p.slot) and o.dead <= 0 and (not mate or o.slot == observando06): mate = o
		if u.tab.visible and not g.sala.active: rows.append("%s   ·   %s%s     %d bajas    /    %d caídas" % [g.TEAM[t], g.NAMES[o.slot], " IA" if id < 0 else "", o.kills, downs[o.slot]])
	observando06 = mate.slot if mate else -1
	if p.dead > 0 and mate:
		g.cam.position = mate.body.position + g.suave.desfase(mate) + Vector3.UP * (0.99 if mate.low else 1.55) + g.shoulder(mate)
		g.cam.rotation = Vector3(mate.pitch, mate.yaw, 0.0)
		mate.model.hide()
	fog21()
	g.arena.puente.tick(phase, g.timer, g.get_process_delta_time(), armed)
	if g.rival.on:
		for gem in g.arena.puente.pillars:
			gem.visible = phase < CORTE and gem.position.distance_squared_to(g.cam.position) > 27.0
			if gem.visible: gem.scale = Vector3.ONE * 0.53
	if phase == PREVIA and g.timer <= 1.27 and last_gate != round_id:
		g.play("carga27", -10)
		last_gate = round_id
	for i in 2:
		if phase not in [1, 2] or u.plano.visible or (armed >= 0 and (i != armed or g.golpe.on)):
			badges[i][0].hide()
			continue
		var q = SITES[i] + Vector3.UP * 4.54
		var local = (q - g.cam.position).rotated(Vector3.UP, -g.cam.rotation.y)
		var angle = atan2(local.x, -local.z)
		var badge = badges[i][0]
		badge.visible = phase in [1, 2] and not u.plano.visible and (armed < 0 or i == armed)
		var x = clampf(640 + angle * 432, 65, 1215)
		if radar.visible and x < 273: x = 273
		badge.position = Vector2(x - 40, 182.0 if g.golpe.on else 87.0 + i * 28.0)
		if g.golpe.on and i == 1 and badges[0][0].visible:
			var junto = badge.position.x - badges[0][0].position.x
			if absf(junto) < 86.0: badge.position.x += (86.0 - absf(junto)) * (1.0 if junto >= 0.0 else -1.0)
		badges[i][1].text = ("A" if i == 0 else "B") + "  " + str(roundi(SITES[i].distance_to(g.cam.position))) + " m"
		badge.color = Color("982d16ed" if armed == i else ("0f6157ec" if orders[f] == i else "05101ee3"))
	if last_order != orders[f]:
		last_order = orders[f]
		if last_order >= 0: g.play("pick", -11)
	u.hp.text = str(p.hp)
	if not u.hud.get_meta("salud298", false):
		for item in u.hud.get_children():
			if item is Label and item.text == "SALUD    +    KITS": item.text = "SALUD"
		u.hud.set_meta("salud298", true)
	u.life10.size.x = 163.0 * p.hp / g.war.health
	u.hint.visible = true
	if not g.rival.on: u.hint.text = "M  Plano    ·    V / B  Marcar A / B\nY  Granada    ·    G  Humo"
	u.title.text = g.TEAM[f].to_upper() + "    /    " + ("ATACAS" if f == attack else "DEFIENDES")
	u.score.text = "%s    ·    %d vs %d" % [g.NAMES[p.slot], alive[f], alive[1 - f]]
	u.orders.hide()
	u.marker.hide()
	u.rail.hide()
	for l in u.compass: l.hide()
	u.net.hide()
	timer_box.show()
	var time = ceili(g.timer) if phase != FINAL else 0
	sight.text = "ARCA    %d      %02d:%02d      %d    RUPTURA" % [g.points[0], time / 60, time % 60, g.points[1]]
	result.text = "RONDA  %d    /    " % (int(g.points[0] + g.points[1]) + int(phase < CORTE)) + ["PREPARACIÓN", g.maps25.NAMES[g.maps25.current].to_upper(), "CARGA   " + ("A" if armed == 0 else "B"), "DESCANSO", "FIN DEL DUELO"][phase]
	result.add_theme_color_override("font_color", Color("ff7757") if phase == CARGA else u.AMBER)
	u.card.hide()
	u.subtitle.hide()
	u.prompt.text = ""
	u.task.text = ""
	u.cue10.text = ""
	log_text.text = ""
	if u.tab.visible: u.tab.text = "\n".join(rows)
	var op = attack if phase <= VIVA else 1 - attack
	var mine = op == f
	var action_name = "plantar la bomba" if phase == VIVA else "desactivar"
	if phase == PREVIA:
		u.notice.text = ""
		u.prompt.text = "2   Fusil      3   Escopeta      4   Subfusil      5   Precisión      6   Ametralladora"
		u.subtitle.text = "Elige A o B. Mantén E durante 2,6 s y protege el punto durante 40 s." if mine else "Vigila A y B. Si activan uno, mantén E allí durante 3,5 s para cortar la carga."
		u.card.show()
		u.subtitle.show()
	elif phase >= CORTE:
		u.notice.text = ("VICTORIA    /    " if g.points[f] >= g.war.rounds() else "DERROTA    /    " if phase == FINAL else "") + msg
		u.prompt.text = ("T    /    Revancha       Esc    /    Salir" if g.mode != "client" else "El anfitrión decide la revancha   /   Esc para salir") if phase == FINAL else "Cambio de funciones"
		if phase == FINAL:
			u.tab.show()
			if story: u.prompt.text = "El último mensaje del valle…"
	elif p.dead > 0:
		u.notice.text = "Observando a " + g.NAMES[mate.slot] if mate else "Has caído"
	elif mine and close_enough(p):
		u.prompt.text = "Mantén E para " + action_name + "   /   " + NAMES[site(p)]
	elif armed >= 0:
		u.prompt.text = ("Desactiva   /   " if mine else "Protege   /   ") + NAMES[armed]
	elif g.stage_time < 14.0:
		u.prompt.text = "Elige un punto de ataque" if mine else "Defiende ambos puntos"
	u.task.text = ""
	if phase < 3:
		u.task.text = ("Humo  " + str(int(not used[p.slot])) + "    ·    Granada  " + str(g.grenades[p.slot]))
		if phase == PREVIA: u.task.text = "Elige el arma principal    /    " + g.TYPE[main[p.slot]]
		if orders[f] >= 0: u.task.text += "    /    Equipo a " + NAMES[orders[f]]
		elif story and phase == PREVIA: u.task.text += "    /    " + ("Radio anticipada   ·   V o B" if rewards[f] else "Radio al salir")
	var heard = runner >= 0 and current >= 0 and (mine or g.cam.position.distance_to(SITES[current]) < 13.0)
	bar.visible = heard
	if heard:
		bar.size.x = 302 * action
		log_text.text = g.NAMES[runner] + "    /    " + ("ACTIVANDO" if phase == VIVA else "DESACTIVANDO")
	elif is_live() and alive[f] == 1 and p.dead <= 0: log_text.text = "ÚLTIMO EN PIE"
	u.aim.visible = p.dead <= 0 and not g.visor09.point and phase < CORTE
	if runner != last_runner:
		last_runner = runner
		if heard and runner >= 0: g.cue("relay", SITES[current] + Vector3.UP, 0)
	if flag.rules: flag.hud(p, mate, alive)
	if last_mode != phase:
		if last_mode == CARGA and phase in [FINAL, CORTE] and msg.contains("Detonación"):
			g.play("onda27", -6)
			if armed >= 0: g.shake20(SITES[armed], g.serial); g.efectos07.explosion(SITES[armed])
		last_mode = phase
		g.play("relay" if phase != CARGA else "alarm", -9)
	if phase == CARGA:
		if not heard and p.dead <= 0:
			var danger = Color("ff624b" if g.timer < 8 else "ffb86a")
			result.add_theme_color_override("font_color", danger)
			if mine and g.timer <= 3.5 and not g.rival.on: u.notice.text = "La carga es irreversible"
		gap -= g.get_process_delta_time()
		if gap <= 0.0:
			gap = clampf(g.timer * 0.049, 0.15, 0.89)
			g.play("down", -16.0)

func kill(attacker, victim, weapon, critical):
	if g.sala.active: g.pulsa.kill(attacker, victim)
	downs[victim.slot] += 1
	if enabled:
		g.war.credit(attacker, victim, critical)
		if g.carrera.on: g.carrera.baja(attacker, victim, weapon == "Filo")
		if g.rival.on:
			g.rival.down(attacker, victim)
		g.squad.down(attacker, victim, weapon, critical)
		g.record23.record(attacker, victim)
	flag.credited(attacker, victim)
	kills.push_front([g.stage_time, g.NAMES[attacker.slot] + "   " + ("◆ " if critical else "") + weapon + "   ›   " + g.NAMES[victim.slot]])
	if kills.size() > 3: kills.pop_back()
func notifications():
	var list = PackedStringArray()
	for line in kills:
		if g.stage_time - line[0] < 4.6: list.append(line[1])
	feed.text = "\n".join(list)
	# Debajo de la lista de aliados, no encima
	var filas = g.ui.context10.text.count("\n") + 1 if g.ui.context10.text != "" else 0
	feed.position.y = 145 if filas == 0 else 148 + 25 * filas
