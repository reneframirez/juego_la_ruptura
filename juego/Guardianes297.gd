extends RefCounted

const VIDA = [[650, 1300, 2200, 3500], [760, 1600, 2700, 4200], [1080, 2300, 4000, 6500]]
func grupo(g):
	var humanos = 0
	for id in g.roster:
		if id > 0: humanos += 1
	return clampi(humanos, 1, 4)
func vida(g, trial):
	return VIDA[trial - 1][grupo(g) - 1]
func escolta(g): return [135, 185, 230, 275][grupo(g) - 1]
func elegir(g, m, dt, initial):
	if not initial or m.warn > 0 or m.dash > 0: return initial
	m.rethink297 = m.get("rethink297", 0.0) - dt
	if m.rethink297 > 0:
		var old = g.peers.get(m.get("focus297", 0))
		if old and old.dead <= 0: return old
		return initial
	m.rethink297 = 0.58
	var seen = []
	var pos = m.body.position
	for id in g.peers:
		var p = g.peers[id]
		if p.dead > 0 or not g.clear(pos, g.watch(m, p)): continue
		seen.append(id)
	m.focus297 = 0
	var top = INF
	for id in seen:
		var p = g.peers[id]
		var distance = p.body.position.distance_to(pos)
		var weight = distance
		for j in seen:
			if id == j: continue
			if p.body.position.distance_squared_to(g.peers[j].body.position) < 20.25:
				weight += 6.0 if m.trial == 3 else -3.0
		if m.trial == 2 and g.tick - p.noise_tick < 45: weight -= 4.0
		if m.get("step27", 1) > 1:
			if p.load > 0.2: weight -= 3.5
			if m.get("focus_last02", -1) == id and seen.size() > 1: weight += 6.0
			if m.trial == 1 and p.sprint: weight -= 2.0
		if id == m.get("prev297", 0) and m.trial == 3: weight += 5.0
		if weight < top:
			top = weight
			m.focus297 = id
	m.focus_last02 = m.focus297
	return g.peers.get(m.focus297, initial)
func tecnica(m, dist):
	if m.get("step27", 1) == 1: return m.trial - 1
	if m.trial == 1: return 2 if m.get("move297", 0) != 2 and dist >= 5.8 else 0
	if m.trial == 2: return 0 if dist < 7.8 and m.get("move297", 1) == 1 else 1
	if m.get("move297", 2) != 2: return 2
	if m.get("step27", 1) == 3 and dist < 9.6: return 0
	return 1
func anticipar(g, m, focus):
	var q = focus.body.position
	var v = focus.body.velocity
	v.y = 0.0
	var ahead = q + v.limit_length(7.0) * (0.63 if m.get("step27", 1) >= 2 else 0.44)
	if g.clear(m.body.position, ahead + Vector3.UP) and g.clear(q + Vector3.UP, ahead + Vector3.UP): return ahead
	return q
func recuperar(g, m, dt):
	if m.get("open297", 0.0) > 0.0:
		m.open297 = maxf(0.0, m.open297 - dt)
		m.cool = 0.45
		return true
	if m.get("flank297", 0.0) > 0.0:
		m.flank297 -= dt
		g.travel(m, m.exit297, dt, 7.8)
		if m.body.position.distance_squared_to(m.exit297) < 1.0: m.flank297 = 0.0
		return true
	return false
func cambiar_flanco(g, m):
	var p = m.body.position
	var side = m.heading.cross(Vector3.UP)
	m.side297 = -m.get("side297", 1)
	for signum in [m.side297, -m.side297]:
		var q = g.arena.free_place(p + side * signum * 6.0 - m.heading * 1.6)
		if q.distance_to(p) < 2.0 or q.distance_to(p) > 8.0 or not g.clear(p, q): continue
		m.exit297 = q
		m.flank297 = 0.89
		m.repath = 0.0
		break
func romper(g, m):
	var b = g.barriers292
	for i in b.walls.size():
		if b.walls[i][2] or b.hp[i * 3] + b.hp[i * 3 + 1] + b.hp[i * 3 + 2] <= 0: continue
		var q = b.walls[i][0].global_position + Vector3.UP
		var delta = q - m.body.position
		delta.y = 0.0
		if delta.length() > m.radius or delta.normalized().dot(m.heading) < 0.61: continue
		var hit = g.trace_wall(m.body.position, q)
		if hit and int(hit.collider.get_meta("tablon292", -9) / 3) != i: continue
		for k in 3: b.update_panel(i * 3 + k, 0)


func relevo(g, k, m, target):
	for j in g.mobs:
		if j == k: continue
		var o = g.mobs[j]
		if o.dead > 0 or o.job not in [1, 4, 5] or o.wind <= 0 or o.team != m.team: continue
		if o.aimpoint.distance_squared_to(target.body.position) > 13.0: continue
		if o.body.position.distance_squared_to(m.body.position) > 81.0: continue
		m.cool = o.wind + 0.35
		m.evade = g.flank_point(m.body.position, m.body.position + (m.search - m.body.position).normalized(), m.side, 2.9)
		m.side *= -1
		m.delay_move = 0.39
		m.avoid = 1.4
		m.repath = 0.0
		return true
	return false
