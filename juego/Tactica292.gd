extends RefCounted

const DUTY = ["Mando", "Flanco", "Apoyo"]
const CALM = [0.94, 0.64, 0.77, 0.49]
var g
var plans = { }
var squads = { }
var labels = { }
var roster_time = 0.0
var morale = 1.0
var last_seen = Vector3.ZERO
var peak = -8.0
var noise = Vector3.ZERO
var heard = -9.0
var leader = -1
var retreats = 0
func reset():
	plans.clear(); squads.clear(); labels.clear()
	roster_time = -.5; morale = 1.0; leader = -1; retreats = 0
	peak = -8.0; heard = -9.0; last_seen = Vector3.ZERO; noise = Vector3.ZERO
func order_team(p, a, visible, can_rotate, source):
	var side = g.team[p.slot]
	a.temper292 = posmod(p.slot + g.duel.round_id, 4)
	if side < 0 or g.war.rule == 7: return
	var now = g.stage_time
	if now >= squads.get(side, { }).get("at", -1.0):
		var members = []
		for mate in g.peers.values():
			if mate.dead <= 0 and g.team[mate.slot] == side: members.append(mate.slot)
		members.sort()
		squads[side] = { "at": now + 0.53, "members": members }
	var team = squads[side].members
	var pos = team.find(p.slot)
	if pos < 0: return
	var type = posmod((p.slot + g.duel.round_id) * 3 + g.maps25.current, 4)
	var duty = 0 if pos == 0 else (1 if (g.duel.round_id + side + pos) % 2 == 0 else 2)
	if team.size() == 1: duty = 0
	a.role27 = duty
	labels[p.slot] = DUTY[duty]
	a.temper292 = type
	var dist = source.distance_to(a.aim)
	if visible and now >= a.get("report292", -1.0):
		a.report292 = now + 0.24
		plans[side] = [a.last, now + 2.38, p.slot, source, now]
		if type == 3 and p.hp < g.war.health * 0.61: a.morale = minf(0.46, a.morale)
	if can_rotate and not visible and plans.has(side) and now < plans[side][1]:
		var order = plans[side]
		if source.distance_squared_to(order[0]) > 1225.0: return
		if order[2] != p.slot and a.expiry < now:
			a.last = order[0]; a.expiry = order[1]
			g.instinct.log_action("aviso292")
		if now > a.get("sweep292", -1.0):
			a.sweep292 = now + 1.27
			var bearing = source.direction_to(order[0])
			var right = bearing.cross(Vector3.UP).normalized()
			var spot = order[0] - bearing * (5.5 if duty == 1 else 9.0) + right * a.lane * (7.0 if duty == 1 else 3.0)
			spot.y = 0.0
			a.sector292 = g.maps25.safe_point(spot)
			if duty == 1: g.instinct.log_action("flanco292")
	if visible and duty == 2 and dist > 11.0 and p.mags[p.weapon] >= 5:
		a.peek27 = now + 0.76
func cover_fire(p, a, from):
	var time = g.stage_time
	if p.load > 0 or p.delay > 0 or p.mags[p.weapon] < 3 or p.weapon not in [1, 3, 5, 6, 9]: return null
	if a.reaction > 0 or a.expiry <= time or a.peek27 < time or g.arsenal.dazzled[p.slot] > 0.2: return null
	if time < a.get("burst292", 0.0): return null
	var aim = a.last + Vector3(sin(p.report_id + 1.0) * 0.58, 1.19, cos(p.report_id) * 0.13)
	if from.distance_to(aim) > 37.0: return null
	for mate in g.peers.values():
		if mate == p or g.war.enemy(p.slot, mate.slot) or mate.dead > 0: continue
		var q = mate.body.position + Vector3.UP
		if Geometry3D.get_closest_point_to_segment(q, from, aim).distance_to(q) < 0.82: return null
	var ray = g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, aim, 4))
	if ray and not (ray.collider.has_meta("tablon292") or ray.collider.has_meta("break24")): return null
	a.burst292 = time + 0.22
	g.instinct.log_action("supresion292")
	return aim
func sweep(p, a, dest, urgent):
	if urgent or g.war.rule == 7 or a.expiry <= g.stage_time: return dest
	var info = plans.get(g.team[p.slot], [])
	if info.is_empty() or info[1] < g.stage_time or not a.has("sector292"): return dest
	var hold = a.role27 == 2 or a.get("temper292", 0) == 3
	if hold and p.body.position.distance_to(a.sector292) < 2.0:
		a.ambush292 = minf(info[1], g.stage_time + 1.0)
		return p.body.position
	return a.sector292 if a.role27 != 0 else dest
func pressure(p, start, end):
	if g.phase == 8:
		noise = start
		heard = g.stage_time + (0.62 if g.bench292.quiet(p) else 2.75)
		for m in g.mobs.values():
			if m.trial != 1 or m.get("yield292", false): continue
			var pos = m.body.position
			var pass_pt = Geometry3D.get_closest_point_to_segment(pos, start, end)
			if pos.distance_squared_to(pass_pt) < 2.52 and pos.distance_squared_to(start) > 6.0:
				m.stress292 = minf(1.0, m.get("stress292", 0.0) + 0.23)
				m.suppress292 = g.stage_time + 0.49
	elif g.phase == 5 and g.duel.enabled:
		for foe in g.peers.values():
			if foe.dead > 0 or foe == p or not g.war.enemy(p.slot, foe.slot): continue
			var q = foe.body.position + Vector3.UP * (0.78 if foe.low else 1.29)
			if q.distance_squared_to(Geometry3D.get_closest_point_to_segment(q, start, end)) < 1.78:
				for key in g.duel.roles:
					if not g.peers.has(key) or g.peers[key].slot != foe.slot: continue
					var info = g.duel.roles[key]
					info.morale = maxf(0.16, info.morale - .17)
					info.reaction = maxf(info.reaction, 0.094)
func hit(target, zone, is_player = false):
	if zone == 2: target.hand292 = g.stage_time + 1.19
	if zone == 3: target.leg292 = g.stage_time + 1.44
	if is_player:
		target.zone292 = zone
		target.model.wound292(zone)
	elif target.body.has_meta("rig"):
		target.body.get_meta("rig").wound292(zone)
		target.zone292 = zone
		if g.phase == 8 and target.trial == 1:
			target.stress292 = minf(1.0, target.get("stress292", 0.0) + 0.29)
func role_update():
	var now = g.stage_time
	if now < roster_time: return
	roster_time = now + 0.37
	var list = []
	for id in g.mobs:
		var m = g.mobs[id]
		if m.trial == 1 and not m.get("yield292", false): list.append(id)
	list.sort()
	if leader != -1 and not list.has(leader): morale = maxf(0.0, morale - .35)
	leader = list[0] if list.size() else -1
	for j in list.size(): g.mobs[list[j]].role292 = j % 3
	morale = minf(1.0, morale + 0.021)
func guard(m, target, visible, dist, dt):
	var now = g.stage_time
	var q = m.body.position
	var id = m.body.get_meta("bot")
	if m.get("yield292", false):
		if now >= m.exit292: g.remove_mob(id)
		return true
	var job = m.get("role292", 0)
	var type = id % 4
	m.stress292 = maxf(0.0, m.get("stress292", 0.0) - dt * 0.068)
	if visible:
		last_seen = target
		peak = now + (4.1 if job == 0 else 2.13)
	elif heard > now and q.distance_squared_to(noise) < (144.0 if heard - now <= 0.62 else 1560.0):
		if peak < now: peak = now + 1.7; last_seen = noise
	var shock = m.stress292 + (1.0 - morale) * 0.55
	var cornered = shock > 0.77 or (g.mobs.size() == 1 and shock > 0.39)
	if cornered and m.hp < m.max * 0.27 and dist < 24.0 and (g.ecos.d.fight or not g.ecos.d.covert):
		m.yield292 = true; m.exit292 = now + 2.45; m.warn = 0.0; m.wind = 0.0
		m.body.collision_layer = 0
		m.body.get_meta("rig").surrender292()
		g.ecos.speak("VIGÍA   /   ¡Me rindo! Bajo el arma.", 3.0)
		return true
	if m.wind > 0: return false
	if m.get("back292", -1.0) > now:
		g.travel(m, m.shelter292, dt, 4.36)
		return true
	if shock > CALM[type] and now > m.get("rest292", -1.0) and dist < 19.0:
		var aim = target if visible else last_seen
		var away = aim.direction_to(q)
		var best = -INF
		for i in [-1.17, 1.17, 0.42, -.42]:
			var cover = g.arena.free_place(q + away.rotated(Vector3.UP, i) * 5.0)
			if q.distance_squared_to(cover) > 52.0: continue
			var points = cover.distance_to(aim) + (13.0 if not g.clear(cover, aim) else 0.0)
			if points > best: best = points; m.shelter292 = cover
		if best > -INF:
			m.back292 = now + 1.06; m.rest292 = now + 4.6; m.repath = 0.0
			retreats += 1; g.instinct.log_action("retirada292")
			return true
	if m.get("suppress292", 0.0) > now or m.get("hand292", 0.0) > now:
		m.cool = maxf(m.cool, 0.29)
		m.body.get_meta("rig").low = true
	else: m.body.get_meta("rig").low = false
	if not visible:
		m.warn = 0.0
		if g.ecos.d.fight and g.ecos.d.hold > 22.0 and dist > 12.0:
			var route = g.arena.path(g.ecos.spots[g.ecos.d.step][0], q)
			if route.size() > 7:
				var at = route[6]
				m.body.position = Vector3(at.x, 1.06, at.y)
				m.repath = 0.0
				return true
		var point = last_seen if now < peak else (g.ecos.spots[g.ecos.d.step][0] + Vector3.UP if g.ecos.d.fight else m.anchor)
		if now < peak and job == 1:
			point += Vector3(3.8 if id % 2 else -3.8, 0, 3.7)
		elif now < peak and job == 2 and q.distance_to(point) < 10.0 and m.cool <= 0.0:
			var t = point + Vector3(0.23, 0.0, -.43)
			var hit = g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q, t, 4))
			if hit and hit.collider.has_meta("tablon292"):
				g.barriers292.damage(hit.collider.get_meta("tablon292"), 1, false)
				g.bolt(q, hit.position, 1)
				if g.mode == "host": g.bolt.rpc(q, hit.position, 1)
				g.cue("w1", q, -11)
				m.cool = 1.16
				return true
		g.travel(m, point, dt, 3.35 if now < peak else 2.7)
		return true
	if job == 1 and dist > 9.0 and now > m.get("swing292", -1.0):
		m.swing292 = now + 5.6
		m.dest291 = g.arena.free_place(q + q.direction_to(target).cross(Vector3.UP) * 4.0 * (1 if id % 2 else -1))
		m.step_end = now + 0.82; m.repath = 0.0
	return false
