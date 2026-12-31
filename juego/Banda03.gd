extends RefCounted


const LABEL = ["", "Batidor", "Oyente", "Saboteador", "Tiradora", "Devorador", "Rastreador", "Custodio", "Doble", "Carcelero", "Interventor"]
const SIGN = ["", "ffcd61", "83dada", "d8ed5a", "ff7171", "fe8959", "ffa655", "6cdde0", "d691eb", "f49055", "fbd974"]
var e
var g
func bind(owner):
	e = owner; g = e.g
func mask(m, pos, size, color):
	var v = g.arena.block(m.body, pos, size, color)
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.visibility_range_end = 35.0
	return v
func make(id, m):
	var n = 0
	if g.phase == 1 and id >= 1000 and id % 4 < 2: n = 1
	elif g.phase == 2 and id in [500, 521, 541, 562, 982, 983]: n = 2
	elif g.phase == 8:
		var j = (id - 10001) % (3 + e.d.n)
		match e.d.c:
			3: n = 3 if j == 0 else 0
			4: n = 4 if j == 0 or (j == 4 and e.d.n > 2) else 0
			5: n = 5 if j == 0 else 0
			6: n = 6 if id <= 10004 else 0
			7: n = 7 if j in [0, 2] else 0
			8: n = 8
			9: n = 10 if id == 10990 else (9 if id % 3 == 2 else 0)
	if n == 0: return
	m.type03 = n
	var ink = SIGN[n]
	if n in [7, 10]:
		m.block = true
		m.cover03 = 110 + 42 * e.d.n if n == 7 else 4000
		m.shield03 = mask(m, Vector3(0, -.025, -.49), Vector3(0.95, 1.15, 0.09), "28556c" if n == 7 else "603723")
		var stripe = mask(m, Vector3(0, 0.02, -.55), Vector3(0.98, 0.09, 0.026), "8fffee" if n == 7 else "ffce65")
		stripe.reparent(m.shield03)
		if n == 10:
			m.body.scale = Vector3.ONE * 1.22
			m.tag.position.y = 1.37
			for i in [-1, 1]: mask(m, Vector3(0.37 * i, 0.45, 0), Vector3(0.36, 0.32, 0.42), "bb7830")
	elif n == 2:
		mask(m, Vector3(0, 0.67, -.205), Vector3(0.48, 0.15, 0.122), "264149")
	elif n == 5:
		mask(m, Vector3(0.0, 0.18, 0.29), Vector3(0.52, 0.72, 0.33), "bd5434")
		m.body.scale = Vector3.ONE * 1.11
	elif n == 8:
		m.eye03 = mask(m, Vector3(0, 0.18, 0), Vector3(0.24, 0.068, 0.22), "ffce65")
	else:
		mask(m, Vector3(0, 0.49, 0.03), Vector3(0.69, 0.11, 0.36), ink)
	if n in [4, 9, 10]:
		var mesh = mask(m, Vector3.ZERO, Vector3(1.0, 1.0, 1.0), "ff5322")
		mesh.hide()
		mesh.visibility_range_end = 44.0
		m.line03 = mesh
func tune(m):
	var t = m.get("type03", 0)
	if t == 10:
		m.max = 430 + 260 * e.d.n + 85 * g.expedition.difficulty
		m.cool = 1.6
		e.d.warden03 = 1
		m.block = e.d.lastcar != 1
	elif t == 7: m.max += 45
	elif t == 5: m.max += 65
	elif t == 8: m.max = maxi(63, m.max - 19)
	elif t == 4: m.max += 8
	m.hp = m.max
func label(m):
	var n = m.get("type03", 0)
	if not n: return
	if n == 8:
		var dim = m.block

		m.body.get_meta("rig").visible = not dim
		m.eye03.visible = dim
		if dim: m.tag.hide()
	if m.has("shield03"): m.shield03.visible = m.block
	if m.has("line03"):
		var l = m.line03
		l.visible = m.warn > 0 and m.wind > 0
		if l.visible:
			var a = m.body.position + Vector3.UP * 0.24
			var delta = m.mark - a
			if delta.length_squared() > 0.04 and absf(delta.normalized().dot(Vector3.UP)) < 0.998:
				var basis = Basis.looking_at(delta.normalized()).scaled_local(Vector3(0.022, 0.022, delta.length()))
				l.global_transform = Transform3D(basis, a + delta * 0.5)
			else: l.hide()
	if not m.tag.visible: return
	if m.get("yield292", false): return
	m.tag.modulate = Color(SIGN[n])
	m.tag.text = LABEL[n] + "   /   " + str(m.hp)
	if m.wind > 0.0: m.tag.text = "¡MUÉVETE!" if n in [4, 9, 10] else "¡ATRÁS!"
	elif n == 7 and m.block: m.tag.text = "Custodio   /   Escudo"
func damage(m, origin, amount, head):
	var n = m.get("type03", 0)
	if not n: return amount
	if n == 8: m.block = false; m.exposed03 = g.stage_time + 1.45
	if n == 2: m.search = origin; m.remember = 3.6
	if head or not n in [7, 10] or not m.block: return amount
	var front = (-m.body.basis.z).normalized().dot((origin - m.body.position).normalized())
	if front < 0.37: return amount
	if n == 7:
		m.cover03 = maxi(0, m.cover03 - amount)
		if m.cover03 == 0:
			m.block = false
			m.cool = 1.45
			g.cue("relay", m.body.position, -12.0)
	return maxi(1, roundi(amount * 0.28))
func feast(key, m):
	if e.d.c != 5: return
	for j in g.mobs:
		var q = g.mobs[j]
		if key == j or q.get("type03", 0) != 5 or q.hp <= 0 or q.body.position.distance_squared_to(m.body.position) > 81.0: continue
		if not g.clear(q.body.position, m.body.position): continue
		q.hp = mini(q.max + 70, q.hp + 44)
		q.rage = 4.0; q.cool = 0.12
		g.announce("El Devorador se alimenta    /    Sepáralo de los demás")
		break
func track(m, target, dist, dt):
	if not target or dist < 4.0 or dist > 18.0 or m.delay_move > 0.0 or m.get("link03", 0.0) > g.stage_time: return
	m.link03 = g.stage_time + 3.8
	for other in g.mobs.values():
		if other == m or other.get("type03", 0) != 1 or other.wind > 0 or m.body.position.distance_squared_to(other.body.position) > 625.0: continue
		var q = g.watch(m, target)
		other.search = q; other.remember = 4.0; other.rage = 2.3
		other.assigned = target.slot; other.link03 = m.link03
		m.evade = g.flank_point(m.body.position, q, 1 if m.body.get_meta("bot") % 2 else -1, 4.0)
		m.delay_move = 0.68; m.repath = 0.0
		break
func listen(m, dt):
	var pos = m.body.position
	var best = INF
	var sound = null
	for p in g.peers.values():
		if p.dead > 0: continue
		var shot = g.tick - p.noise_tick < 58
		var walking = p.body.velocity.length_squared() > 3.0
		var loc = p.noise_point if shot else p.body.position + Vector3.UP
		var distance = pos.distance_squared_to(loc)
		if distance > best: continue
		var range2 = 1296.0 if shot else (361.0 if p.sprint and walking else (42.0 if walking and not p.low else 3.3))
		if distance < range2: best = distance; sound = loc
	if sound != null:
		m.remember = 2.6
		m.search = sound
	m.remember -= dt
	m.cool -= dt
	if m.wind > 0:
		m.wind -= dt
		if m.wind <= 0:
			m.swing = 0.38
			for p in g.peers.values():
				var q = p.body.position + Vector3.UP
				if p.dead <= 0 and pos.distance_squared_to(q) < 8.12 and m.mark.distance_squared_to(q) < 4.2 and g.clear(pos, q): g.hurt(p, 24)
		return
	if m.remember <= 0: return
	if pos.distance_to(m.search) < 2.22 and g.clear(pos, m.search):
		if m.cool <= 0:
			m.wind = 0.58; m.cool = 1.52; m.mark = m.search
			g.spot(m, m.search, dt)
			g.cue("growl", pos, -14)
	else: g.travel(m, m.search, dt, 5.85)
func boss(m, target, dist, visible, dt):
	var d = e.d
	var t = g.stage_time
	var pos = m.body.position
	var level = 3 if m.hp <= m.max * 0.27 else (2 if m.hp <= m.max * 0.61 else 1)
	if d.warden03 != level:
		d.warden03 = level
		m.cool = 0.55; m.open03 = t + 1.8; m.warn = 0.0; m.wind = 0.0
		g.announce("Interventor   /   " + ("Mantengan las distancias" if level == 2 else "¡Última descarga!"))
	m.block = d.lastcar != 1 and t > m.get("open03", 0.0) and m.warn == 0
	if m.warn > 0:
		g.spot(m, m.mark, dt)
		if m.wind <= 0.0:
			m.warn = 0.0; m.swing = 0.3; m.open03 = t + 1.8
			g.tracer(pos + Vector3.UP * 0.23, m.mark, "ffcd72")
			g.cue("w1", pos, -5.0)
			for p in g.peers.values():
				if p.dead > 0: continue
				var dst = p.body.position + Vector3.UP
				if dst.distance_squared_to(m.mark) < m.radius * m.radius and g.clear(pos, dst): g.hurt(p, 25 + level * 6)
			m.cool = [0.0, 2.25, 1.72, 1.22][level]
		return
	if not visible or dist > 22.0:
		g.travel(m, target, dt, 4.3 + level * 0.57)
		return
	g.spot(m, target, dt)
	if m.cool > 0:
		if dist > 5.0 and dist < 16.0: g.travel(m, target, dt, 2.3)
		return
	var victim = target
	var score = -10
	for p in g.peers.values():
		var q = p.body.position + Vector3.UP
		if p.dead > 0 or pos.distance_squared_to(q) > 625.0 or not g.clear(pos, q): continue
		var value = 0 if p.slot == m.get("last03", -1) else 1
		for other in g.peers.values():
			if p != other and other.dead <= 0.0 and other.body.position.distance_squared_to(p.body.position) < 25.0: value += 3
		if q.distance_squared_to(m.get("lastpos03", Vector3(0, -100, 0))) < 12.0: value += 2
		if value > score:
			victim = q; score = value; m.pick03 = p.slot
	m.last03 = m.get("pick03", -1)
	m.lastpos03 = victim
	m.radius = 2.65 + 0.3 * level
	m.mark = victim
	m.wind = 1.78 - level * 0.21
	m.warn = 1.0
	m.block = false
func behavior(m, p, visible, dist, dt):
	var n = m.get("type03", 0)
	if not n or m.get("yield292", false): return false
	var target = p.body.position + Vector3.UP
	var pos = m.body.position
	var t = g.stage_time
	if n == 10:
		boss(m, target, dist, visible, dt)
		return true
	if n == 6 and e.d.covert: return false
	if n == 3 and e.d.c == 3 and e.d.fight:
		var machine = e.spots[e.d.step][0] + Vector3.UP
		if pos.distance_squared_to(machine) > 7.0 and dist > 2.6 and m.warn <= 0 and e.d.hold < e.duration():
			g.travel(m, machine, dt, 5.8)
			return true
	if n == 5:
		m.rage = maxf(0.0, m.rage - dt)
		if dist > 2.25 and m.warn <= 0.0:
			g.travel(m, target, dt, 6.85 if m.rage > 0 else 4.3)
			return true
	if n == 7:
		m.block = m.cover03 > 0 and m.wind <= 0.0 and dist > 2.6
		if dist > 2.5 and m.warn <= 0.0:
			g.travel(m, target, dt, 3.48 if m.block else 5.95)
			return true
	if n == 8:
		m.block = t >= m.get("exposed03", 0.0) and dist > 4.4 and m.warn <= 0 and fposmod(t + m.body.get_meta("bot"), 3.5) < 2.3
		if m.warn <= 0 and dist > 2.45:
			g.travel(m, target, dt, 6.5 if m.block else 4.8)
			return true
	if n in [4, 9]:
		if m.warn > 0.0:
			g.spot(m, m.mark, dt)
			if m.wind <= 0.0:
				var shot = m.mark
				m.warn = 0.0; m.swing = 0.25; m.cool = 2.65 if n == 4 else 1.55
				g.cue("w1", pos, -8)
				g.tracer(pos + Vector3.UP * 0.24, shot, "ffc061")
				if shot.distance_to(target) < 1.24 and visible:
					if n == 9 and p.protect <= 0:
						p.vigor = maxf(0.0, p.vigor - 38.0)
						p.leg292 = t + 1.05
					g.hurt(p, 34 if n == 4 else 20)
				m.evade = g.flank_point(pos, target, m.side, 4.5)
				m.side *= -1; m.repath = 0.0; m.avoid = t + 1.4
			return true
		if t < m.avoid:
			g.travel(m, m.evade, dt, 5.45)
			return true
		if not visible or dist > (37.0 if n == 4 else 23.0):
			g.travel(m, target, dt, 4.55)
		else:
			g.spot(m, target, dt)
			if m.cool <= 0.0:
				m.mark = target
				m.wind = 1.32 if n == 4 else 0.84
				m.warn = 1.0
		return true
	return false
