extends RefCounted
var s
var g
var due = 0.0
var serial = 0
var cursor = 0
var rng = RandomNumberGenerator.new()
var pressure = 0.0
var cool = 0.0
var roar = 0.0
var siren = 0.0
var slots = 0
func reset():
	g = s.g
	due = 2.0
	serial = 2000
	cursor = 0
	rng.seed = s.seed26
	pressure = 0.0
	cool = 0.0
	roar = 0.0
	siren = 0.0
func siege(): return s.signal_time >= 0.0 and s.signal_time < 90.0 and s.defended
func cap():
	var base = 5 + 3 * s.number + mini(s.day() - 1, 4) + (4 if s.night() else 0) + (6 if siege() else 0)
	return clampi(roundi(base * [0.59, 1.0, 1.25, 1.6][s.t.rules[3]]) + (5 if s.t.assault() else 0), 4, 32)
func distance2(pos):
	var near = INF
	for p in g.peers.values(): near = minf(near, p.body.position.distance_squared_to(pos))
	return near
func place():
	var people = g.peers.values()
	if people.is_empty(): return
	var center = people[cursor % people.size()].body.position
	cursor += 1
	if siege() and cursor % 3 != 0: center = s.POS[1]
	for i in 9:
		var r = rng.randf_range(24.0, 42.0) if siege() else rng.randf_range(32.0, 59.0)
		var q = center + Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(-PI, PI)) * r
		if absf(q.x) > 491.0 or absf(q.z) > 491.0: continue
		q = g.arena.free_place(q)
		if distance2(q) < 23.0 * 23.0 or q.distance_squared_to(s.POS[7]) < 30.0 * 30.0: continue
		var exposed = false
		for p in people:
			var delta = q - p.body.position
			if delta.length_squared() < 1600.0 and Vector3.FORWARD.rotated(Vector3.UP, p.yaw).dot(delta.normalized()) > 0.48 and g.clear(q, p.body.position + Vector3.UP):
				exposed = true
				break
		if exposed: continue
		var t = rng.randf()
		var k = 0 if t < 0.46 else (1 if t < 0.74 else (2 if t < 0.9 else 3))
		if not siege():
			var max_type = clampi(2 + s.day(), 3, 9)
			if s.day() >= 2 and t > 0.52: k = rng.randi_range(1, max_type)
			if s.t.assault() and cursor % 5 == 0: k = 8
			if s.night() and s.day() >= 4 and cursor % 6 == 0: k = 9
			if s.day() == 1: k = 0 if t < 0.86 else 3
		if serial < 2003: k = 0
		serial += 1
		g.mob(serial, q, [0, 1, 2, 1, 1, 1, 0, 2, 2, 1][k], 2, k)
		var m = g.mobs[serial]
		m.dormant = not siege() and not s.night() and rng.randf() < 0.4
		m.anchor = q
		m.search = q
		m.remember = 0.0
		if siege() or s.night() or cursor % 4 == 0:
			m.dormant = false
			m.remember = 12.0
			m.search = center
		return
func damage(m):
	m.dormant = false
	m.stun = maxf(m.stun, 0.1)
	m.remember = 7.0
func step(dt):
	for i in range(s.noise.size() - 1, -1, -1):
		if s.noise[i][2] < s.elapsed: s.noise.remove_at(i)
	due -= dt
	cool -= dt
	roar -= dt
	siren -= dt
	pressure = maxf(0.0, pressure - dt)
	if siege() and siren <= 0:
		siren = 7.0
		s.call_noise(s.POS[1], 80.0, 5.0)
		g.cue("alarm", s.POS[1] + Vector3.UP * 2.0, -9.0)
	if (s.night() or (s.day() > 1 and s.t.rules[4] == 2) or siege()) and due <= 0 and g.mobs.size() < cap() and (cool <= 0 or siege()):
		place()
		due = 0.78 if siege() or s.t.assault() else (1.52 if s.night() else 2.45)
	slots = 3
	var contact = false
	for k in g.mobs.keys():
		if not g.mobs.has(k): continue
		var m = g.mobs[k]
		if distance2(m.body.position) > 96.0 * 96.0 or (not siege() and not s.night() and s.t.rules[4] == 0):
			s.t.remember(m)
			g.remove_mob(k)
			continue
		if chase(k, m, dt): contact = true
	if contact and not siege(): pressure += dt * 1.6
	if pressure > 15.0:
		cool = 12.0
		pressure = 0.0
	if g.mobs.size() > 1:
		var list = g.mobs.values()
		for i in list.size():
			var a = list[i].body
			for j in range(i + 1, list.size()):
				var b = list[j].body
				var v = a.position - b.position
				v.y = 0.0
				var d = v.length_squared()
				if d > 1.68: continue
				var off = (v.normalized() if d > 0.001 else Vector3.RIGHT) * minf(0.18, (1.3 - sqrt(d)) * 0.36)
				if g.clear(a.position, a.position + off * 2.0): a.position += off
				if g.clear(b.position, b.position - off * 2.0): b.position -= off
func chase(k, m, dt):
	var pos = m.body.position
	var t = m.trial
	m.cool -= dt
	m.stun -= dt
	m.remember -= dt
	m.warcry -= dt
	m.swing = maxf(m.swing - dt, 0.0)
	if m.stun > 0.0: return false
	if m.wind > 0.0:
		m.wind = maxf(0.0, m.wind - dt)
		if m.wind <= 0.0:
			var victim = g.teammate(m.focus)
			if victim and victim.dead <= 0:
				var q = victim.body.position + Vector3.UP
				if pos.distance_to(q) < (3.3 if t == 2 else 2.45) and q.distance_to(m.aimpoint) < (2.5 if t == 2 else 1.9) and g.clear(pos, q):
					g.hurt(victim, [22, 16, 49, 19, 25, 22, 14, 31, 48, 32][t] + mini(8, 2 * (s.day() - 1)))
					if t == 2:
						victim.stagger23 = 0.42
						victim.push23 = (q - pos).normalized()
			m.swing = 0.44
			m.cool = [1.44, 1.08, 2.31, 1.52, 1.34, 1.11, 1.55, 1.53, 2.54, 1.22][t]
		return true
	var enemy = null
	var distance = INF
	var sound = null
	var hear = false
	for p in g.peers.values():
		if p.dead > 0: continue
		var target = p.body.position + Vector3.UP
		var d = pos.distance_to(target)
		if not g.noche.on and g.stage_time < 16.0 and target.distance_to(s.POS[7]) < 20.0: continue
		if p.loud > 0.08 and d < (59.0 if p.loud > 0.8 else 13.0) * (0.67 if s.t.weather() in [2, 3] else 1.0):
			hear = true
			sound = target
		var vision = 9.0 if m.get("dormant", false) else (29.0 if s.night() or siege() else 22.0)
		if p.low and m.remember < 0.0: vision *= 0.54 - .014 * s.t.level(p.slot, 8)
		if s.t.weather() == 4: vision *= 0.62
		if p.slot == g.slot and g.lamps_on: vision *= 1.33
		if p.sprint: vision += 7.0
		if d < distance and d < vision and g.clear(pos, target):
			distance = d
			enemy = p
	for info in s.noise:
		if pos.distance_to(info[0]) < info[1]:
			sound = info[0]
			hear = true
			if distance > 7.0 and info[2] - s.elapsed > 3.0: enemy = null
	if enemy:
		m.dormant = false
		m.search = enemy.body.position + Vector3.UP
		m.remember = 6.0
		if t == 3 and m.warcry <= 0 and roar <= 0:
			m.warcry = 18.0
			roar = 9.0
			s.call_noise(m.search, 55.0, 3.0)
			g.cue("growl", pos, 1.0)
		if distance < (2.65 if t == 2 else 1.93):
			if m.cool <= 0:
				m.aimpoint = m.search
				m.focus = enemy.slot
				m.wind = [0.63, 0.43, 1.12, 0.61, 0.56, 0.5, 0.6, 0.77, 1.22, 0.44][t]
				m.body.rotation.y = atan2(pos.x - m.search.x, pos.z - m.search.z)
				g.cue("growl", pos, -8.0)
			return true
	elif hear:
		m.dormant = false
		m.search = sound
		m.remember = 5.8
	if m.get("dormant", false): return false
	var goal = m.search
	var stalk = enemy and s.night() and not siege() and t in [1, 4, 9] and distance > 6.0 and distance < 21.0 and k % 3 == 0
	if stalk and g.stage_time >= m.get("check02", 0.0):
		m.check02 = g.stage_time + 0.82
		var to_enemy = (pos - enemy.body.position).normalized()
		var watch = Vector3.FORWARD.rotated(Vector3.UP, enemy.yaw).dot(to_enemy) > 0.78
		if watch and g.stage_time >= m.get("stalk02", 0.0):
			var point = g.arena.free_place(pos + to_enemy.cross(Vector3.UP) * (4.9 if k % 2 else -4.9))
			if g.clear(pos, point):
				m.turn02 = point
				m.hide02 = g.stage_time + 1.46
				m.stalk02 = g.stage_time + 5.7
	var speed = [3.86, 6.89, 3.17, 4.54, 4.94, 5.45, 3.2, 3.58, 2.85, 7.79][t] * [0.69, 1.0, 1.21][s.t.rules[5]] * (1.13 if s.night() else 1.0)
	if t == 9 and not s.night(): speed *= 0.46
	if t == 4 and distance > 7.0: speed *= 0.68
	if m.remember > 0 and s.t.wall_hit(m, goal): return true
	if m.remember <= 0.0:
		speed = 1.52
		m.skill -= dt
		if m.skill <= 0.0:
			m.skill = rng.randf_range(5.0, 10.0)
			m.search = g.arena.free_place(m.anchor + Vector3.RIGHT.rotated(Vector3.UP, rng.randf_range(-PI, PI)) * rng.randf_range(3.0, 13.0))
		goal = m.search
	elif stalk and g.stage_time < m.get("hide02", 0.0):
		goal = m.turn02
	elif enemy and distance > 7.0 and k % 3 != 1:
		var side = (goal - pos).normalized().cross(Vector3.UP)
		var flank = goal + side * m.side * minf(5.0, distance * 0.34)
		if g.clear(pos, flank): goal = flank
	if absf(pos.x - goal.x) + absf(pos.z - goal.z) < 0.47: return false
	if g.clear(pos, goal) and m.get("grid_until", -1.0) < g.stage_time:
		m.route = [Vector2(goal.x, goal.z)]
		m.repath = 0.54
	elif m.route.is_empty() or m.repath < dt:
		if slots <= 0: return false
		slots -= 1
	g.travel(m, goal, dt, speed)
	return enemy != null
