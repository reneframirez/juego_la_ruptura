extends RefCounted

const HERO = ["Vidal", "Inés", "Simón"]
const INK = ["ffd78c", "7de3f5", "ffab6e"]
var cast = { }
var plans = { }
var sent = { }
var guards = { }
var last_change = -8.0
var delay = 0.0
var seen_shot = { }
var visited = { }
var last_alarm = 0.0
func clear():
	cast.clear()
	plans.clear()
	sent.clear()
	guards.clear()
	seen_shot.clear()
	visited.clear()
	last_change = -8.0
	delay = 0.0
func begin(e):
	var d = e.d
	var r = e.spots[d.step]
	var people = []
	if d.rescue & 1 and d.c != 4: people.append(1)
	if d.rescue & 2 and d.c != 5: people.append(2)
	if people.is_empty(): people.append(0)
	d.crew = []
	d.post = true
	plans.clear()
	guards.clear()
	seen_shot.clear()
	for j in people.size():
		var q = e.pos(r[0].x - 2.0, r[0].z + (-2.0 if j == 0 else 2.0))

		d.crew.append([people[j], q, 0.0, 0, 0, q, 0.0])
		plans[people[j]] = { "cool": 1.18 + j * 0.45, "path": [], "next": 0.0, "heal": 1, "goal": q, "shot": 0.0 }
func signal_order(e, id):
	if not e.d.fight or e.g.stage_time < last_change + 0.65: return
	last_change = e.g.stage_time
	e.d.post = not e.d.post
	e.speak("BRIGADA   /   Permanecemos en la consola." if e.d.post else "BRIGADA   /   Nos reagrupamos contigo.", 3.0)
	e.d.leader = e.g.peers[id].slot
	for plan in plans.values(): plan.next = 0.0
func advance(e, r, a, dest, dt):
	var g = e.g
	var q = r[1]
	a.next -= dt
	if a.next <= 0.0 or a.goal.distance_squared_to(dest) > 9.0:
		a.goal = dest
		a.next = 0.78
		a.path = g.arena.path(q, dest)
	while a.path.size():
		var point = a.path[0]
		var v = Vector3(point.x, 0.0, point.y)
		if q.distance_to(v) < 0.32: a.path.remove_at(0); continue
		var next = q.move_toward(v, dt * 4.1)
		if g.clear(q + Vector3.UP, next + Vector3.UP):
			r[1] = next
			r[2] = atan2(q.x - next.x, q.z - next.z)
			r[3] = 1
		else: a.path.clear()
		return
func tick(e, dt):
	if not e.d.fight: return
	var g = e.g
	var d = e.d
	var place = e.spots[d.step][0]
	var leader = g.teammate(d.get("leader", 0))
	for r in d.get("crew", []):
		var who = r[0]
		var a = plans[who]
		var pos = r[1]
		a.cool -= dt
		r[3] = 0
		if r[6] > g.stage_time: r[3] = 3; continue
		var dest = place + Vector3(-2, 0, -2 if who != 2 else 2)
		if not d.post and leader and leader.dead <= 0:
			dest = leader.body.position + Vector3(2.18 if who == 2 else -2.18, 0, 1.95).rotated(Vector3.UP, leader.yaw)
		var wound = null
		if who == 1 and a.heal:
			for p in g.peers.values():
				if p.dead <= 0.0 and p.hp < g.VIDA * 0.53 and p.body.position.distance_to(place) < 13.0:
					if not wound or p.hp < wound.hp: wound = p
		if wound:
			dest = wound.body.position
			if pos.distance_to(dest) < 2.55 and g.clear(pos + Vector3.UP, dest + Vector3.UP):
				wound.hp = mini(g.VIDA, wound.hp + 54)
				a.heal -= 1
				r[3] = 3
				r[6] = g.stage_time + 1.34
				e.speak("INÉS   /   Quédate conmigo, " + g.NAMES[wound.slot] + ". Ya cerré la herida.", 4.0)
				g.cue("pick", dest, -14.0)
				continue
		var enemy = a.get("assigned02", -1)
		var muzzle = pos + Vector3.UP * 1.3
		if not g.mobs.has(enemy): enemy = -1
		if not wound and (a.cool <= 0 or g.stage_time >= a.get("scan02", 0.0)):
			a.scan02 = g.stage_time + 0.22 + 0.031 * who
			enemy = -1
			var best = INF
			for key in g.mobs:
				var m = g.mobs[key]
				if m.dead > 0 or m.get("yield292", false): continue
				var q = m.body.position
				var length = q.distance_squared_to(muzzle)
				if length > (484.0 if who == 2 else 256.0): continue
				var cost = length * 0.44 + q.distance_squared_to(place) * 0.35 - (32.0 if m.wind > 0 else 0.0) - (21.0 if m.trial and who == 2 else 0.0)
				if m.wind > 0 and m.mark.distance_squared_to(dest) < 20.0: cost -= 62.0
				for mate in plans:
					if mate != who and plans[mate].get("assigned02", -1) == key and plans[mate].shot > 0: cost += 82.0
				if cost < best and g.clear(muzzle, q):
					best = cost
					enemy = key
			a.assigned02 = enemy
			if a.cool <= 0 and enemy < 0: a.cool = 0.11
		if not wound and enemy >= 0 and a.cool <= 0.0:
			var point = g.mobs[enemy].body.position
			r[2] = atan2(pos.x - point.x, pos.z - point.z)
			r[3] = 2; r[4] += 1; r[5] = point
			a.shot = 0.36
			a.cool = [2.5, 2.35, 1.58][who]
			g.hurt_mob(enemy, [19, 18, 34][who])
			continue
		a.shot -= dt
		if a.shot > 0: r[3] = 2
		elif dest.distance_to(pos) > 1.85: advance(e, r, a, dest, dt)
		elif enemy >= 0:
			var aim = g.mobs[enemy].body.position
			r[2] = atan2(pos.x - aim.x, pos.z - aim.z)
func render(e, dt):
	var g = e.g
	var crew = e.d.get("crew", []) if e.d.fight else []
	for item in cast.values(): item[0].visible = false
	if crew.is_empty(): return
	for r in crew:
		var who = r[0]
		var sc = e.relato.sc
		if not cast.has(who):
			var ally = sc.person(g.arena, who, r[1], r[2])
			ally.set_process(true)
			ally.support.active = true
			ally.gear292([3, 0, 1][who], [0, 2, 1][who])
			ally.arm292([1, 3, 6][who], [1, 7, 11][who])
			ally.weapon.show()
			var label = sc.word(ally, Vector3(0, 2.18, 0), "", INK[who], 0.0035, true, 20)
			cast[who] = [ally, label]
		var row = cast[who]
		var model = row[0]
		model.visible = true
		model.position = model.position.lerp(r[1], 1.0 - exp(-17.0 * dt)) if model.position.distance_squared_to(r[1]) < 36 else r[1]
		model.rotation.y = lerp_angle(model.rotation.y, r[2], 1.0 - exp(-14.0 * dt))
		model.interacting = r[3] == 3
		model.low = r[3] == 3
		model.strike = 0.34 if r[3] == 2 else 0.0
		row[1].text = HERO[who].to_upper() + ["    /    APOYO", "    /    EN RUTA", "    /    CUBRIENDO", "    /    CURANDO"][r[3]]
		if r[4] > 0 and seen_shot.get(who, 0) != r[4]:
			seen_shot[who] = r[4]
			var tip = model.position + Vector3.UP * 1.32
			g.tracer(tip, r[5], INK[who])
			g.play("w9", -21.0)
func draw_map(e, map):
	if not e.d.fight: return
	for r in e.d.get("crew", []):
		var pt = map.at(r[1])
		map.draw_circle(pt, 6.0, Color(INK[r[0]]))
		map.words(HERO[r[0]], pt + Vector2(-10, 21), 13, Color(INK[r[0]]))
func maneuver(e, m, nearest, visible, dist, dt):
	var g = e.g
	var now = g.stage_time
	var q = m.body.position
	var n = int(m.body.get_meta("bot"))
	if m.wind > 0 or not e.d.fight: return false
	if m.get("step_end", 0.0) > now:
		g.travel(m, m.dest291, dt, 4.55 if not m.trial else 3.48)
		return true
	if now < m.get("check291", 0.0): return false
	m.check291 = now + 1.8 + 0.19 * (n % 5)
	if not visible or dist < 4.7 or dist > 19.0: return false
	var aim = nearest.body.position + Vector3.UP
	var delta = (aim - q).normalized()
	var side = delta.cross(Vector3.UP) * (1.0 if n % 2 == 0 else -1.0)
	if m.trial and m.cool > 0.25:
		for s in [1.0, -1.0]:
			var cover = g.arena.free_place(q + side * 3.9 * s)
			if g.clear(q, cover) and not g.clear(cover, aim):
				m.dest291 = cover
				m.step_end = now + 0.87
				m.repath = 0.0
				return false
	elif not m.trial and n % 3 != 0 and dist > 7.0:
		var target = g.arena.free_place(q + delta * 3.7 + side * 3.3 + nearest.body.velocity.limit_length(4.0) * 0.48)
		if g.clear(q, target):
			m.dest291 = target
			m.step_end = now + 0.95
			m.repath = 0.0
	return false
