extends RefCounted


var g
var pressure = 0.45
var cooldown = 0.0
var events = 0
var fronts = { }
var recent = []
var teams = { }
var scans = 0
var routes = 0
var actions = { }
func setup(game):
	g = game
func reset():
	recent.clear()
	fronts.clear()
	teams.clear()
	actions.clear()
	pressure = 0.45
	cooldown = 0.0
	events = 0
	scans = 0
	routes = 0
func log_action(label):
	actions[label] = actions.get(label, 0) + 1
func bot_info(p, a):
	var i = p.slot
	var skill = clampi(g.war.skills[i], 1, 4)
	a.merge({ "rank27": skill, "sense": g.stage_time + 0.024 * i, "expiry": -1.0, "track": -1, "last": Vector3.ZERO, "aim": Vector3.ZERO, "seen": -1, "morale": 0.84, "hp27": p.hp, "cover_until": 0.0, "rest27": 0.0, "cover_point": Vector3.ZERO, "role27": (i + g.duel.round_id + g.maps25.current) % 3, "util27": g.stage_time + 6.0, "near27": -1, "last_path": Vector3.INF, "stall": 0, "next_climb": 0.0, "peek27": 0.0, "seek_until": 0.0 })
func sense(p, a, src):
	var now = g.stage_time
	var skill = a.rank27
	if a.hp27 > p.hp:
		a.morale = maxf(0.12, a.morale - .29)
		a.sense = 0.0
	a.hp27 = p.hp
	if now >= a.sense:
		scans += 1
		a.sense = now + [0.0, 0.19, 0.14, 0.105, 0.085][skill] + (0.012 * maxi(0, g.peers.size() - 5) if g.sala.active else 0.0)
		a.morale = minf(1.0, a.morale + 0.021)
		a.seen = -1
		var near = 68.0
		var priority = INF
		var sound = null
		var front = Vector3.FORWARD.rotated(Vector3.UP, p.yaw)
		for o in g.peers.values():
			if not g.war.enemy(o.slot, p.slot) or o.dead > 0: continue
			var point = o.body.position + Vector3.UP * (0.79 if o.low else 1.21) + g.shoulder(o)
			var dist = src.distance_to(point)
			var noise = g.tick - o.noise_tick < 45 and dist < o.get("noise292", 42.0)
			var steps = not o.low and dist < (17.0 if o.sprint else 6.0) and o.body.velocity.length_squared() > 8.0
			var sight = dist < 4.6 or front.dot((point - src).normalized()) > 0.35 - .092 * skill or (a.track == o.slot and now < a.expiry and dist < 15.0)
			var urgent = (g.golpe.on and g.golpe.owner == o.slot) or g.duel.runner == o.slot or o.hold > 0.05 or (g.duel.flag.rules and o.slot in g.duel.flag.carrier)
			var rank = dist - (5.0 if a.track == o.slot else 0.0) - (8.0 if urgent else 0.0) - (2.0 if noise else 0.0)
			if (g.rival.on or g.sala.active) and dist > 14.0 and not noise and g.sector.shadow(point): sight = false
			if dist < 68.0 and rank < priority and sight and not g.duel.obscured(src, point) and g.clear(src, point):
				if g.sala.active: o.seen02 = g.stage_time
				priority = rank
				near = dist
				a.seen = o.slot
				a.track = o.slot
				a.aim = point + o.body.velocity.limit_length(8.0) * [0.0, 0.012, 0.023, 0.036, 0.046][skill]
				a.last = o.body.position
				a.expiry = now + 2.0 + 0.48 * skill
			elif noise or steps:
				if noise and a.get("heard292", -1) != o.noise_tick:
					a.heard292 = o.noise_tick
					sound = o.noise_point
				elif steps: sound = point
		if a.seen < 0 and sound != null:
			a.last = sound + Vector3(a.lane * 0.74, 0.0, 0.38)
			a.expiry = now + 1.64
			log_action("oido")
		if a.seen >= 0 and (a.morale < 0.49 or (p.load > 0.32 and skill >= 2)) and near > 7.0 and now > a.rest27:
			a.rest27 = now + (2.6 if p.load > 0.32 else 4.2)
			var foot = p.body.position
			var away = (src - a.aim).normalized()
			var best = -INF
			for angle in [1.52, -1.52, 1.07, -1.07, 0.39, -.39]:
				var v = g.maps25.safe_point(foot + away.rotated(Vector3.UP, angle) * 4.8)
				if v.distance_to(foot) > 7.8: continue
				var w = v.distance_to(a.aim) + (8.0 if not g.clear(a.aim, v + Vector3.UP * 1.09) else 0.0)
				if w > best:
					best = w
					a.cover_point = v
			if best > -INF:
				a.cover_until = now + 1.24
				a.morale = 0.58
				a.next = 0.0
				log_action("repliegue")
	if a.seen < 0 or g.arsenal.dazzled[p.slot] > 0.21: return null
	var target = g.squad.get_member(a.seen)
	if not target or target.dead > 0: return null
	return target
func patrol(p, a, dest):
	var w = g.war
	var d = g.duel
	var f = g.team[p.slot]
	if w.rule == 5:
		var side = 0 if g.team.find(f) == p.slot else 1
		if w.owner[side] == f and not w.blocked[side] and w.owner[1 - side] != f: side = 1 - side
		dest = d.SITES[side] + Vector3(1.25 * a.lane, 0.0, 0.6)
	elif w.rule in [4, 6, 7]:
		var step = int((a.elapsed + 1.0) / 6.0)
		var lane = (step + p.slot + d.round_id) % 3
		var s = 1.0 if f == 0 else -1.0
		var x = [0.0, 0.35, 0.73, 0.17, -.5][step % 5] * g.maps25.map.spawn * s
		dest = Vector3(x, 0.0, [d.SITES[0].z, 0.0, d.SITES[1].z][lane])
		if a.elapsed < 5.0: dest = Vector3(-.35 * g.maps25.map.spawn * s, 0.0, a.lane * absf(d.SITES[0].z))
	if w.rule != 7: dest = g.squad.bot_dest(p, dest)
	return dest
func pursue(p, a, dest, urgent):
	var t = g.stage_time
	if not urgent and t < a.expiry:
		if a.role27 == 1 and p.body.position.distance_squared_to(a.last) > 100.0:
			return a.last + Vector3(-a.lane * 2.0, 0.0, 3.6 * a.lane)
		return a.last
	if p.stock[g.duel.main[p.slot]] <= g.CAP[g.duel.main[p.slot]] and not urgent:
		for row in g.war.boxes:
			if row[3] != p.slot and p.body.position.distance_squared_to(row[1]) < 144.0: return row[1]
	return dest
func path(p, a, pos, dest, holding):
	var now = g.stage_time
	if g.sala.active and not holding:
		var route01 = g.sala.squad.route(p, a, pos, dest)
		if not route01.is_empty():
			if route01[0]:
				a.path.clear()
				a.next = 0.0
				return (route01[1] - pos).normalized()
			dest = route01[1]
	var dist = pos.distance_to(dest)
	if a.next <= 0.0 or dest.distance_squared_to(a.last_path) > 49.0:
		routes += 1
		a.next = 0.39 + 0.04 * p.slot
		a.last_path = dest
		if g.maps25.current: dest = g.maps25.safe_point(dest)
		var stuck = pos.distance_to(a.progress) < 0.245 and dist > 1.65 and not holding and a.elapsed > 1.0
		a.stall = a.stall + 1 if stuck else 0
		if a.stall > 1:
			a.lane *= -1
			dest = g.maps25.safe_point(pos + Vector3(a.lane * 3.0, 0.0, a.strafe * 4.0))
			log_action("rodeo")
		a.path = g.arena.path(pos, dest)
		if a.path.size() > 1: a.path.remove_at(0)
		if stuck: p.jump = true
		a.progress = pos
	while not a.path.is_empty():
		var q = a.path[0]
		a.goal = Vector3(q.x, pos.y, q.y)
		if pos.distance_to(a.goal) > 0.67: break
		a.path.remove_at(0)
	if a.path.is_empty(): a.goal = Vector3(dest.x, pos.y, dest.z)
	var axis = (a.goal - pos).normalized()

	if now > a.next_climb and not p.air and p.act == 0 and not holding and dist > 2.0 and p.vigor >= 18.0:
		a.next_climb = now + 0.31
		var dir = dest - pos
		dir.y = 0.0
		dir = dir.normalized()
		var low = pos + Vector3.UP * 0.54
		if g.trace_wall(low, low + dir * 1.2) and not g.trace_wall(low + Vector3.UP * 1.07, low + Vector3.UP * 1.07 + dir * 1.65):
			p.jump = true
			axis = dir
			log_action("trepar")
	return axis
func utility(id, p, a, aim, src):
	if g.stage_time < a.util27 or p.load > 0 or a.rank27 < 2: return
	var dist = src.distance_to(aim)
	if dist < 9.5 or dist > 18.0: return
	a.util27 = g.stage_time + 6.0
	for o in g.peers.values():
		if o != p and not g.war.enemy(p.slot, o.slot) and o.body.position.distance_squared_to(aim) < 64.0: return
	var save = Vector2(p.yaw, p.pitch)
	p.yaw = atan2(src.x - aim.x, src.z - aim.z)
	p.pitch = -.067
	if g.grenades[p.slot] and a.role27 == 0:
		g.grenade(id, p)
		log_action("granada")
	elif g.arsenal.ammo[p.slot] and a.role27 == 1:
		g.arsenal.throw_flash(p)
		log_action("destello")
	p.yaw = save.x
	p.pitch = save.y
func difficulty():
	return [0.74, 0.98, 1.12, 1.24][g.expedition.difficulty] * (0.87 + 0.29 * pressure)
func pulse(dt):
	cooldown -= dt
	if cooldown > 0: return
	cooldown = 0.65
	var total = 0.0
	var live = 0.0
	for p in g.peers.values():
		if p.dead > 0: continue
		live += 1.0
		total += p.hp / float(g.VIDA)
	var now = g.stage_time
	while recent.size() and now - recent[0] > 12.0: recent.pop_front()
	var size = maxi(g.peers.size(), 1)
	var pace = clampf((total / size) * 0.55 + minf(0.42, recent.size() * 0.097 / size) - g.mando.strain * 0.63 - (0.25 if live < size else 0.0), 0.05, 1.0)
	pressure = move_toward(pressure, pace, 0.08)
	if g.phase == 1:
		g.mando.cadence = clampf(g.mando.cadence / difficulty(), 1.92, 7.0)
	for f in fronts.keys():
		if now - fronts[f].at > 6.0: fronts.erase(f)
func loss(k, m):
	if k == g.BOSS: return
	recent.append(g.stage_time)
	for i in g.mobs:
		if i == k or i == g.BOSS: continue
		var other = g.mobs[i]
		if other.body.position.distance_squared_to(m.body.position) > 200.0: continue
		other.nerve = maxf(0.0, other.get("nerve", 0.81) - (0.62 if m.job == 5 else 0.185))
		if other.job in [2, 6] and m.job != 5: other.rage = maxf(other.rage, 1.65)
func sees(m, p, pt, dist):
	if dist < 4.2: return true
	var memory = m.get("look27", -1.0) > g.stage_time and pt.distance_squared_to(m.search) < 100.0
	var cone = -.28 if memory else (0.32 if m.job in [1, 5] else 0.15)
	var forward = -m.body.basis.z
	if forward.dot((pt - m.body.position).normalized()) < cone: return false
	var reach = ([33.0, 45.0, 51.0, 58.0][g.expedition.difficulty] + (4.0 if m.job == 1 else 0.0)) * (0.62 if p.low and not memory else 1.0)
	return dist < reach
func hearing(m, pt, radius):
	var dist = m.body.position.distance_to(pt)
	if dist > radius: return false
	return dist < radius * 0.5 or g.clear(m.body.position, pt)
func hunt(k, m, dt, target, dist):
	var now = g.stage_time
	if not m.has("persona"):
		m.persona = posmod(k * 5 + g.field_seed, 4)
		m.nerve = m.get("nerve", [0.93, 0.69, 0.82, 0.73][m.persona])
		m.pulse27 = now + 0.04 * (k % 7)
	if target:
		m.look27 = now + 1.3
		if m.job in [1, 3, 5] and now >= m.get("msg27", 0.0):
			m.msg27 = now + 1.7
			fronts[target.slot] = { "at": now, "point": m.search, "velocity": target.body.velocity.limit_length(7.0), "from": m.body.position }
	if now < m.pulse27: return
	m.pulse27 = now + 0.59 + float(k % 4) * 0.06
	m.nerve = minf(1.0, m.nerve + 0.047)
	if m.wind > 0 or m.dash > 0 or m.delay_move > 0 or m.stun > 0: return
	var pos = m.body.position
	if m.nerve < 0.34 and m.job not in [2, 4, 6] and not m.fled and dist > 3.2:
		g.mando.retreat(g, m)
		m.nerve = 0.62
		log_action("moral")
		return
	if not target:
		for r in fronts.values():
			if now - r.at > 2.75 or pos.distance_squared_to(r.from) > 900.0: continue
			if m.job in [0, 3, 6] and m.persona in [0, 2]:
				m.search = g.arena.free_place(r.point + r.velocity * 0.47 + Vector3(m.side * 2.4, 0.0, 0.0))
				m.remember = 2.75
				log_action("intercepcion")
				break
		return
	if m.job in [0, 3] and m.persona != 1 and dist > 9.0 and dist < 26.0 and now >= m.get("cross27", 0.0):
		m.cross27 = now + 4.8
		var ahead = m.search + target.body.velocity.limit_length(6.0) * 0.54
		var span = 6.2 if m.persona == 2 else 4.3
		m.turn = g.flank_point(pos, ahead, m.side, span)
		m.role_until = now + 1.28
		m.flank = 1.8
		m.repath = 0.0
		log_action("corte")
	if m.job in [1, 5] and m.cool > 0.55 and dist < 25.0 and dist > 7.0 and now >= m.get("hide27", 0.0):
		m.hide27 = now + 3.5
		var across = (m.search - pos).normalized().cross(Vector3.UP) * m.side
		for step in [2.6, -2.6, 4.0, -4.0]:
			var v = g.arena.free_place(pos + across * step)
			if not g.clear(pos, v) or g.clear(v, m.search): continue
			m.evade = v
			m.delay_move = minf(m.cool, 0.85)
			m.repath = 0.0
			log_action("cobertura")
			break
func boss(m):
	if m.hp <= 0: return
	var phase = 3 if m.hp <= m.max * 0.25 else (2 if m.hp <= m.max * 0.55 else 1)
	if phase <= m.get("step27", 1): return
	m.step27 = phase
	if phase == 2:
		g.announce("El guardián cambia de ataque   /   Sepárense y cubran la recarga")
		m.skill = minf(m.skill, 2.1)
	if phase == 3:
		m.skill = minf(m.skill, 1.8)
		m.rage = 4.0
		g.announce("Última ofensiva   /   Esquiva el segundo ataque")
		log_action("furia")
