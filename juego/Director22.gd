extends RefCounted

var rest = 0.0
var pulse = 0.0
var strain = 0.0
var state = "ronda"
var cadence = 3.4
var last_hit = -50.0
func reset():
	rest = 0.0
	pulse = 0.0
	strain = 0.0
	state = "ronda"
	cadence = 3.4
	last_hit = -50.0
func damage(g, amount):
	strain += amount / float(g.VIDA * maxi(1, g.peers.size()))
func step(g, dt):
	rest = maxf(0.0, rest - dt)
	strain = maxf(0.0, strain - dt * 0.048)
	pulse -= dt
	if pulse > 0.0: return
	pulse = 0.47
	var live = []
	var total = 0.0
	var centre = Vector3.ZERO
	var watch = false
	for p in g.peers.values():
		if p.dead > 0.0: continue
		live.append(p)
		total += p.hp
		centre += p.body.position
		watch = watch or p.still > 4.5
	if live.is_empty(): return
	centre /= live.size()
	var radius = 0.0
	for p in live: radius = maxf(radius, p.body.position.distance_to(centre))
	var weak = total / (g.peers.size() * float(g.VIDA)) < 0.38 or live.size() < g.peers.size()
	if (weak or strain > 0.29) and g.stage_time - last_hit > 16.0:
		rest = 5.2
		last_hit = g.stage_time
	state = "respiro" if rest > 0 else ("asedio" if watch else ("corte" if radius > 11.0 else "cerco"))
	cadence = 5.6 if weak else (2.4 if watch else 3.45)
	var occupied = [0, 0, 0, 0]
	for k in g.mobs:
		var m = g.mobs[k]
		if k == g.BOSS or m.dead > 0: continue
		var best = INF
		var chosen = -1
		for p in live:
			var i = p.slot
			var dist = m.body.position.distance_to(p.body.position)

			var bias = occupied[i] * 9.5 - (3.8 if m.assigned == i else 0.0)
			if m.job == 3:
				var isolation = 19.0
				for mate in live:
					if mate != p: isolation = minf(isolation, p.body.position.distance_to(mate.body.position))
				bias -= isolation * (1.5 if state == "corte" else 1.06)
			if state == "asedio" and p.still > 4: bias -= 5.2
			if dist + bias < best:
				chosen = i
				best = dist + bias
		m.assigned = chosen
		m.post = occupied[chosen]
		occupied[chosen] += 1
func angle(m, goal):
	var away = m.body.position - goal
	away.y = 0.0
	if away.length_squared() < 0.04: return goal
	var span = 1.36 if state == "asedio" else 1.03
	var a = [0.0, 1.0, -1.0, 0.52, -.52, 1.45, -1.45][m.post % 7] * span
	return goal + away.normalized().rotated(Vector3.UP, a) * (1.48 if m.post < 3 else 2.19)
func retreat(g, m):
	var pos = m.body.position
	if g.stage_time > m.get("help02", -1.0):
		m.help02 = g.stage_time + 5.0
		for mate in g.mobs.values():
			if mate == m or mate.dead > 0 or mate.wind > 0 or mate.hp < mate.max * 0.56 or mate.delay_move > 0: continue
			if mate.body.position.distance_squared_to(pos) > 110.0: continue
			var side02 = pos.direction_to(m.search).cross(Vector3.UP)
			var point02 = g.arena.free_place(pos + side02 * 3.2)
			if g.clear(mate.body.position, point02) and g.clear(point02, m.search):
				mate.evade = point02
				mate.repath = 0.0
				mate.delay_move = 1.1
				mate.search = m.search
				mate.remember = 3.0
				break
	var away = (pos - m.search).normalized()
	var best = -INF
	for turn in [0.0, 0.74, -.74, 1.29, -1.29]:
		var q = g.arena.free_place(pos + away.rotated(Vector3.UP, turn) * 5.8)
		var score = q.distance_to(m.search) + (7.0 if not g.clear(q, m.search) else 0.0)
		if score > best:
			m.evade = q
			best = score
	m.repath = 0.0
	m.delay_move = 1.32
	m.fled = true
	m.avoid = 2.8
func separate(g):

	var list = g.mobs.values()
	var force = PackedVector3Array()
	force.resize(list.size())
	for i in list.size():
		var m = list[i]
		for j in range(i):
			var n = list[j]
			var delta = m.body.position - n.body.position
			if delta.length_squared() > 6.0: continue
			delta.y = 0.0
			var space = 2.32 if m.body.get_meta("bot") == g.BOSS or n.body.get_meta("bot") == g.BOSS else 1.53
			var dist = delta.length()
			if dist >= space: continue
			var push = (delta / dist if dist > 0.005 else Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)) * (space - dist) * 0.36
			force[i] += push
			force[j] -= push
	for i in list.size():
		var m = list[i]
		if force[i].length_squared() < 0.00025 or m.wind > 0 or m.body.get_meta("bot") == g.BOSS or m.dash > 0: continue
		var pos = m.body.position
		var q = pos + force[i].limit_length(0.26)
		if g.clear(pos, q + force[i].normalized() * 0.39):
			m.body.position = g.arena.tierra(q) + Vector3.UP * 1.06 if g.phase == 1 else q



func manoeuvre(g, k, m, target, d):
	if not target or m.delay_move > 0 or m.dash > 0 or g.stage_time < m.get("plan23", 0.0): return
	var pos = m.body.position
	if m.job == 0 and d > 10.0 and d < 27.0 and not m.get("lurked", false):
		m.plan23 = g.stage_time + 3.0
		var best = 56.0
		var hiding = null
		for tree in g.arena.old_oaks:
			var cost = tree.distance_squared_to(pos)
			if cost < best and tree.distance_squared_to(m.search) > 36.0:
				best = cost
				hiding = tree
		if hiding != null:
			var dest = g.arena.free_place(hiding + (hiding - m.search).normalized() * 1.3)
			m.evade = dest
			m.repath = 0.0
			m.delay_move = pos.distance_to(dest) / 7.8 + 0.68 + 0.16 * (k % 4)
			m.lurked = true
			m.avoid = 0.0
			m.flank = 0.0
	elif m.job == 1 and d > 8.0 and d < 28.0 and m.cool > 0.32:
		m.plan23 = g.stage_time + 4.0 + 0.31 * (k % 5)
		var best = -INF
		for i in 7:
			var angle = float(i) * 0.8976 + k + m.side
			var q = g.arena.free_place(pos + Vector3(sin(angle), 0, cos(angle)) * (4.0 + (i % 3)))
			var dist = q.distance_to(m.search)
			if dist > 23 or dist < 6 or not g.clear(q, m.search): continue
			var weight = q.y * 2.7 - absf(dist - 15.0) * 0.145 - .05 * q.distance_to(pos)
			if weight > best:
				m.evade = q
				best = weight
		if best > -INF:
			m.delay_move = minf(1.19, pos.distance_to(m.evade) / 5.5 + 0.08)
			m.repath = 0.0
			m.side *= -1
func rally23(g, leader):
	var order = 0
	for other in g.mobs.values():
		if leader == other or other.dead > 0 or other.body.position.distance_squared_to(leader.body.position) > 441: continue
		if other.job not in [0, 2, 3, 6]: continue
		other.search = leader.search
		other.remember = 4.0
		other.side = 1 if order % 2 else -1
		other.rage = 3.45
		other.flank = 2.65 if order != 2 else 0.0
		other.role_until = 0.0
		order += 1
		if order >= 3: break
func command_lost(g, k, m):
	var n = 0
	for i in g.mobs:
		var other = g.mobs[i]
		if i == k or i == g.BOSS or other.dead > 0 or other.body.position.distance_squared_to(m.body.position) > 529.0: continue
		if n % 2 == 0:
			var away = (other.body.position - m.search).normalized()
			other.evade = g.arena.free_place(other.body.position + away * 6.0 + Vector3(1.7 * other.side, 0, 0))
			other.rage = 0.0
			other.wind = 0.0
			other.dash = 0.0
			other.throwing = false
			other.delay_move = 1.44
			other.repath = 0.0
			other.cool = 1.62
		else:
			other.delay_move = 0.0
			other.rage = 4.5
		n += 1
	if n > 0: g.announce("Cayó el comandante   /   Su escolta se dispersa")
