extends RefCounted

var g
var next = 0.0
var plans = [{ }, { }]
var acting = [-1, -1]
var members = [[], []]
func reset(game):
	g = game
	next = -1.0
	plans = [{ }, { }]
	members = [[], []]
	acting = [-1, -1]
func choose():
	var d = g.duel
	next = g.stage_time + 0.34
	members = [[], []]
	for o in g.peers.values():
		if o.dead <= 0.0 and o.hp > 0: members[g.team[o.slot]].append(o)
	for f in 2:
		var group = members[f]
		var mark = g.golpe.pos if g.golpe.on else d.SITES[d.armed if d.armed >= 0 else (d.orders[f] if d.orders[f] >= 0 else d.plan)]
		if d.flag.rules: mark = d.flag.HOME[f]
		var map = { }
		var nearest = INF
		acting[f] = -1
		for o in group:
			var q = o.body.position
			var cost = q.distance_squared_to(mark)
			if d.phase == d.CARGA and g.rival.kit[o.slot] and cost < 196.0: cost *= 0.54
			if d.runner == o.slot: cost = -3.0
			if g.golpe.owner == o.slot: cost = -4.0
			if cost < nearest: acting[f] = o.slot; nearest = cost
		var index = 0
		for o in group:
			if o.slot == acting[f]: map[o.slot] = 0
			else:
				index += 1
				map[o.slot] = index
		plans[f] = map
		if g.sala.skill >= 2 and g.sala.kind in [2, 3] and group.size() > 1 and d.orders[f] < 0 and not g.squad.active(g.squad.marks[f]):
			cover05(group, d, f)
func cover05(group, d, f):


	if d.flag.rules and (not d.flag.at_base(f) or d.flag.carrier[1 - f] >= 0): return
	var guard = null
	var ally = null
	var best = 196.0
	for friend in group:
		if friend.load <= 0.19 and (friend.hp > g.war.health * 0.28 or friend.rest < 0.2): continue
		for mate in group:
			if mate == friend or mate.load > 0.0 or mate.mags[mate.weapon] < 2 or mate.hold > 0.0: continue
			var uid = mate.body.get_meta("player", 0)
			if uid >= 0 or not d.roles.has(uid): continue
			var role = d.roles[uid]
			if role.seen >= 0 or role.cover_until > g.stage_time: continue
			var gap = mate.body.position.distance_squared_to(friend.body.position)
			if gap < best: best = gap; guard = role; ally = friend
	if not guard: return
	var toward = Vector3.FORWARD.rotated(Vector3.UP, ally.yaw)
	var mark = d.callouts[f]
	var watch = ally.body.position + Vector3.UP * 1.33 + toward * 13.0
	if not mark.is_empty() and mark[2] > g.stage_time: watch = mark[1] + Vector3.UP * 1.15
	elif guard.expiry > g.stage_time: watch = guard.last + Vector3.UP * 1.15
	guard.guard05 = g.stage_time + 0.48
	guard.watch05 = watch
	guard.guard_dest05 = ally.body.position + toward * 2.6 + Vector3(toward.z, 0.0, -toward.x) * signf(guard.lane) * 2.1
func rank(p):
	if g.stage_time >= next: choose()
	return plans[g.team[p.slot]].get(p.slot, 0)
func objective(p, a, dest, holding, engaged, retreat):
	var d = g.duel
	var f = g.team[p.slot]
	var i = rank(p)
	var n = members[f].size()
	var side = -1.0 if f == 0 else 1.0
	var wing = -1.0 if i % 2 == 0 else 1.0
	var pos = p.body.position
	var move = dest
	var urgent = holding or engaged or retreat or d.orders[f] != -1 or g.squad.active(g.squad.marks[f])
	if g.golpe.on and d.armed < 0 and n > 1 and not urgent:
		var case = g.golpe
		if case.owner < 0 and i > 0 and dest.y >= -.5:

			move = case.pos + Vector3(side * (1.8 if i % 3 == 0 else 4.5), 0, wing * (3.4 + float(i % 3) * 1.7))
			if g.maps25.grande:
				# Mapa grande: uno va por el maletin, otro lo cubre desde una esquina y el resto espera cerca de A o B
				if i % 3 == 2: move = case.pos + Vector3(side * 15.0, 0, wing * 13.0)
				else: move = d.SITES[posmod(d.round_id + int(i / 3) + f, 2)] + Vector3(side * 9.0, 0, wing * 5.0)
		elif case.owner >= 0 and g.team[case.owner] == f and case.owner != p.slot:
			var gate = d.SITES[case.route]
			move = case.pos.move_toward(gate, 4.0 + i % 4) + Vector3(wing * (2.3 + float(i % 3)), 0, 0)
		elif case.owner >= 0 and g.team[case.owner] != f and i > 0:

			var gate = d.SITES[(i - 1) % 2]
			move = gate.move_toward(case.ping, minf(7.0, gate.distance_to(case.ping) * 0.37)) + Vector3(side * 2.7, 0, 0)
	elif g.sala.kind in [0, 1] and not urgent and n >= 2:
		if d.armed >= 0:
			var site = d.SITES[d.armed]
			if f == d.attack:
				move = site + Vector3(side * (4.3 + 2.8 * (i % 3)), 0, wing * (4.0 + i % 4))
			elif i == 0 or g.timer < 7.0: move = site
			else: move = site + Vector3(-side * 3.9, 0, wing * (4.0 + i % 3))
		elif f != d.attack:
			var gate = d.SITES[i % 2]
			move = gate + Vector3(side * (4.6 + (i % 3) * 2.4), 0, (1.0 if i < 2 else -1.0) * 3.9)
		elif i > 0 and g.timer > 8.0:
			var gate = d.SITES[d.plan]
			move = gate + Vector3(side * (3.8 + i % 4), 0, wing * (3.5 + i % 3))
	elif d.flag.rules and not urgent:
		if d.flag.carrier[1 - f] == p.slot: return dest
		if d.flag.expiry[f] > 0 and i == 0: return d.flag.where[f]
		if n >= 3 and i == 0 and d.flag.at_base(f) and d.flag.carrier[1 - f] < 0 and g.timer > 20.0:
			move = d.flag.HOME[f] + Vector3(-side * 8.0, 0.0, sin(g.stage_time * 0.38) * 6.0)
		elif n >= 3 and i >= 2 and d.flag.carrier[1 - f] >= 0 and d.flag.at_base(f):
			move = d.flag.where[1 - f] + Vector3(-side * (2.0 + i), 0, wing * 3.0)
	elif g.sala.kind == 2 and not urgent and not a.get("expiry", 0.0) > g.stage_time:
		move += Vector3(1.6 * side * (i % 3), 0, wing * float(i % 4))

	var v = g.arena.via01
	if v and v.i and not urgent and n >= 3 and g.timer > 19.0 and d.armed < 0 and not a.get("used_tunnel", false):
		var ok = (g.sala.kind == 2 or (d.flag.rules and d.flag.carrier[0] < 0 and d.flag.carrier[1] < 0))
		if ok and i == n - 1 and a.elapsed < 16.0 and pos.x * side > v.x + 2.0:
			a.flank01 = true
		if ok and a.get("flank01", false) and a.elapsed < 27.0:
			move = Vector3(-side * (v.x + 9.0), 0.0, v.z)
			if pos.x * side < -v.x - 5.0: a.used_tunnel = true
		elif not ok: a.flank01 = false
	if not urgent and not holding and not engaged and not retreat and i == 1 and g.sala.skill >= 2 and g.sala.kind == 2:
		var lane = g.pulsa.preferred(f)
		if lane: move = Vector3(side * 12.0, 0.0, d.SITES[int(lane > 0)].z)
	if not urgent and a.get("guard05", 0.0) > g.stage_time and pos.y >= -.25 and a.guard_dest05.y >= -.25:
		a.flank01 = false
		move = a.guard_dest05
	if move.y >= -.5 and v and v.i and not holding:
		if not a.has("move01") or move.distance_squared_to(a.move01) > 4.0:
			a.move01 = move
			a.safe01 = g.maps25.safe_point(move)
		move = a.safe01
	return move
func route(p, a, pos, dest):
	var v = g.arena.via01
	if not v or not v.i: return []
	var sign_x = -1.0 if pos.x < 0 else 1.0
	var offset = absf(pos.z - v.z)
	var span = absf(pos.x)
	var inside = pos.y < -.25 or (span > v.x - 4.95 and span < v.x + 5.25 and offset < 2.4 and pos.y < 0.28)
	var goal_low = dest.y < -.55 and absf(dest.z - v.z) < 4.25
	if not inside:
		if not goal_low and (not a.get("flank01", false) or a.get("used_tunnel", false) or absf(dest.z - v.z) > 1.0 or dest.x * sign_x > 0): return []
		if span >= v.x + 4.8 and span < v.x + 9.5 and offset < 1.95:
			a.to01 = -sign_x
			return [true, Vector3(sign_x * (v.x - 6.0), pos.y, v.z)]
		return [false, Vector3(sign_x * (v.x + 7.7), 0, v.z)]
	if not a.has("to01"): a.to01 = -sign_x if dest.x * sign_x < 0.0 else sign_x
	var end = a.to01
	if goal_low:
		end = signf(dest.x - pos.x)
		if absf(dest.x - pos.x) < 3.0: return [true, Vector3(dest.x, pos.y, dest.z)]
	var line = v.z + (-1.49 if p.slot % 2 else 1.49)
	if absf(pos.x) < 4.7 and offset > 1.1: line = v.z + signf(pos.z - v.z) * 1.62
	if span < v.x - 4.8 and absf(pos.z - line) > 0.32 and span > 3.1: return [true, Vector3(pos.x, pos.y, line)]
	if span > v.x + 4.5 and pos.x * end > 0:
		a.used_tunnel = true
		a.flank01 = false
		a.erase("to01")
		a.next = 0.0
	return [true, Vector3(end * (v.x + 8.0), pos.y, line)]
func spread(p, a, axis, holding):
	if holding or axis.length_squared() < 0.01 or p.body.position.y < -.25: return axis
	if a.get("spread_time", -1.0) < g.stage_time:
		a.spread_time = g.stage_time + 0.18
		var push = Vector3.ZERO
		for other in members[g.team[p.slot]]:
			if other == p or other.dead > 0: continue
			var gap = p.body.position - other.body.position
			var d2 = gap.length_squared()
			if d2 < 3.61 and d2 > 0.001: push += gap * (1.9 - sqrt(d2)) / maxf(0.43, sqrt(d2))
		a.push01 = push.limit_length(0.55)
	return axis + a.get("push01", Vector3.ZERO)
