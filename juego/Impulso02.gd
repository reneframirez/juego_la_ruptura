extends RefCounted
var g
var ready = false
var charge = []
var until = []
var quick = []
var spare = []
var radar = [0.0, 0.0]
var lock = [0.0, 0.0]
var crates = [[], []]
var boxes = []
var relay_at = []
var touches = []
var bar
var ink
var hint
var delta_ui = 0.0
var last_text = ""
var lanes = [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
var last_seen = { }
var lane_sample = 0.0
var next_supply = 0.0
var pilots02 = []
func setup(game):
	g = game
	var u = g.ui
	bar = u.panel(u.hud, Vector2(34, 225), Vector2(196, 47), Color("06151fea"))
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint = u.label(bar, "", 9, 1, 185, 41, 13, Color("eaffff"), true, 0)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink = u.panel(bar, Vector2(0, 44), Vector2(196, 3), Color("64e5cc"))
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.hide()
func clear_all():
	ready = false
	if is_instance_valid(bar): bar.hide()
	boxes.clear()
	last_seen.clear()
	last_text = ""
func start():
	clear_all()
	ready = true
	charge = g.fill01(40)
	pilots02 = g.fill01(0.0)
	lanes = [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
	relay_at = g.fill01(-10.0)
	touches = g.fill01(-10.0)
	lane_sample = 0.0; next_supply = 0.0; delta_ui = 0.0
	for f in 2:
		var node = Node3D.new()
		g.arena.add_child(node)
		var c = "51e9df" if f == 0 else "ff994d"
		for row in [[0.22, 0.4, "22303c"], [0.34, 0.08, c], [0.46, 0.08, "738a91"]]:
			var part = g.arena.block(node, Vector3.UP * row[0], Vector3(0.82, row[1], 0.6), row[2])
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.visibility_range_end = 44.0
		var label = Label3D.new()
		node.add_child(label)
		label.text = "MUNICIÓN   /   " + g.TEAM[f]
		label.position = Vector3.UP * 0.94
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(c)
		label.pixel_size = 0.005
		label.font_size = 35
		label.visibility_range_end = 14.0
		node.hide()
		boxes.append(node)
	round_start()
func round_start():
	until = g.fill01(0.0); quick = g.fill01(0.0); spare = g.fill01(0)
	radar = [0.0, 0.0]; crates = [[], []]; lock = [0.0, 0.0]
	if g.mode == "client": return
	if not g.rival.on: g.sector.reset()
	var doors = g.sector.doors
	var mask = 0
	if doors.size() >= 2:
		var pair = maxi(1, int(doors.size() / 2))
		var pick = posmod(g.serial + g.duel.round_id + g.maps25.current, pair + 1)
		if pick < pair: mask = (1 << doors[pick]) | (1 << doors[pick + pair])
	g.sector.motion(mask, true)
	if g.duel.round_id >= 2:
		for k in g.roster.values():
			var f = g.team[k]
			if g.points[f] < g.points[1 - f]: award(k, 18)
func pack():
	if not ready or not g.sala.active: return []
	return [PackedByteArray(charge), PackedFloat32Array(until), PackedFloat32Array(quick), PackedByteArray(spare), radar, crates, lock, [] if g.rival.on else g.sector.pack()]
func read(data):
	if not ready or not g.sala.active or data.size() != 8: return
	charge = data[0]; until = data[1]; quick = data[2]; spare = data[3]; radar = data[4]; crates = data[5]; lock = data[6]
	if not g.rival.on: g.sector.read(data[7])
func fast(n): return ready and quick[n] > g.stage_time
func scan(f): return ready and radar[f] > g.stage_time
func award(n, amount):
	if ready and g.mode != "client" and n >= 0 and n < charge.size(): charge[n] = mini(100, charge[n] + amount)
func first_touch(n):
	if ready and g.stage_time >= touches[n]:
		touches[n] = g.stage_time + 24.0
		award(n, 22)
func relay(n):
	if ready and g.stage_time >= relay_at[n]:
		relay_at[n] = g.stage_time + 20.0
		award(n, 24)
func kill(a, b):
	if not ready or g.carrera.on or g.team[a.slot] == g.team[b.slot]: return
	var defending = g.duel.flag.rules and g.duel.flag.carrier[g.team[a.slot]] == b.slot
	var important = defending or g.golpe.owner == b.slot or g.duel.runner == b.slot
	award(a.slot, 54 if important else 32)
	for n in g.squad.received[b.slot]:
		var dmg = g.squad.received[b.slot][n]
		if n != a.slot and g.team[n] == g.team[a.slot] and dmg[0] >= 15 and g.stage_time - dmg[2] <= 8.0: award(n, 30)
	quick[b.slot] = 0.0
	spare[b.slot] = 0
func use_bonus(n):
	if not ready or spare[n] == 0: return false
	spare[n] = 0
	return true
func request(id, p, k):
	if g.carrera.on: return
	if not ready or not g.sala.active or not g.duel.is_live() or p.dead > 0 or g.mode == "client" or k < 0 or k > 3: return
	var n = p.slot
	var f = g.team[n]
	var t = g.stage_time
	if charge[n] < 100:
		if id > 0: g.inform(id, "Apoyo   ·   %d / 100   ·   Gana puntos en equipo" % charge[n])
		return
	if t < until[n] or t < lock[f]:
		if id > 0: g.inform(id, "Apoyo disponible en %d s" % ceili(maxf(until[n], lock[f]) - t))
		return
	match k:
		0: radar[f] = t + 3.0
		1:
			if spare[n] > 0: return
			if g.duel.used[n]: g.duel.used[n] = false
			else: spare[n] = 1
		2:
			quick[n] = t + 9.0
			if p.load > 0: p.load *= 0.64
		3:
			if p.air or p.act != 0 or (not crates[f].is_empty() and t < crates[f][1]):
				if id > 0: g.inform(id, "Espera un espacio libre y apoya los pies")
				return
			crates[f] = [p.body.position, t + 16.0, 0]
	charge[n] = 0
	until[n] = t + 20.0
	lock[f] = t + 6.0
	p.protect = 0.0
	var msg = g.NAMES[n] + "    /    " + ["Radar   ·   3 s", "Humo extra   ·   G", "Recarga rápida   ·   9 s", "Caja de munición   ·   16 s"][k]
	for pid in g.peers:
		if pid > 0 and g.team[g.peers[pid].slot] == f: g.inform(pid, msg)
func bot_support(id, p, retreat, contact):
	if not ready or charge[p.slot] < 100 or g.stage_time < pilots02[p.slot] or p.protect > 0: return
	pilots02[p.slot] = g.stage_time + 0.85
	var f = g.team[p.slot]
	for pid in g.peers:
		var mate = g.peers[pid]
		if pid > 0 and g.team[mate.slot] == f and mate.dead <= 0 and charge[mate.slot] >= 100 and g.stage_time >= until[mate.slot]: return
	if retreat and g.duel.used[p.slot]: request(id, p, 1)
	elif p.load > 0.15 and contact: request(id, p, 2)
	elif not contact and p.stock[p.weapon] < g.CAP[p.weapon] and not p.air and p.act == 0: request(id, p, 3)
func tick():
	if not ready: return
	var t = g.stage_time
	if t >= lane_sample:
		lane_sample = t + 0.57
		for f in 2:
			for j in 3: lanes[f][j] *= 0.968
		for o in g.peers.values():
			var pos = o.body.position
			if o.dead > 0 or absf(pos.x) > g.maps25.map.spawn * 0.73: continue
			var lane = 1 if pos.y < -1.0 or absf(pos.z) < 8.0 else (0 if pos.z < 0.0 else 2)
			if t - o.get("seen02", -30.0) > 2.0: continue
			if last_seen.has(o.slot) and last_seen[o.slot][0] == lane and t - last_seen[o.slot][1] < 5.0: continue
			last_seen[o.slot] = [lane, t]
			lanes[g.team[o.slot]][lane] += 1.0
	if t < next_supply: return
	next_supply = t + 0.2
	for f in 2:
		var row = crates[f]
		if row.is_empty(): continue
		if t >= row[1]: crates[f] = []; continue
		for p in g.peers.values():
			if g.team[p.slot] != f or p.dead > 0 or row[2] & (1 << p.slot) or p.body.position.distance_squared_to(row[0]) > 7.84: continue
			if not g.clear(p.body.position + Vector3.UP, row[0] + Vector3.UP * 0.7): continue
			var delivered = false
			for w in g.CAP.size():
				if not p.unlock & (1 << w) or p.stock[w] >= g.CAP[w] * 4: continue
				p.stock[w] = mini(g.CAP[w] * 4, p.stock[w] + g.CAP[w])
				delivered = true
			if delivered: row[2] |= 1 << p.slot
func preferred(f):
	var a = lanes[1 - f]
	var best = a.max()
	if best < 1.35 or a[1] >= best: return 0
	return -1 if a[0] > a[2] else 1
func draw(p, dt):
	if not ready: return
	var u = g.ui
	var visible = not g.carrera.on and g.duel.is_live() and p.dead <= 0 and not (u.pause.visible or u.tab.visible or u.plano.visible or g.sala.menu.table.visible)
	bar.visible = visible
	delta_ui -= dt
	if delta_ui > 0.0: return
	delta_ui = 0.09
	var t = g.stage_time
	for f in 2:
		var row = crates[f]
		boxes[f].visible = g.duel.is_live() and not row.is_empty() and row[1] > t
		if boxes[f].visible: boxes[f].position = row[0]
	if not visible: return
	var n = p.slot
	var f = g.team[n]
	var wait = ceili(maxf(until[n], lock[f]) - t)
	var value = charge[n]
	var line = "APOYO    %d / 100" % value
	var more = "Sube con bajas y metas"
	if value == 100 and wait <= 0:
		line = "F1 Radar      F2 Humo"
		more = "F3 Recarga  F4 Munición"
	elif scan(f): more = "Radar activo   %d s" % ceili(radar[f] - t)
	elif fast(n): more = "Recarga rápida   %d s" % ceili(quick[n] - t)
	elif spare[n]: more = "G    /    Humo de reserva"
	elif not crates[f].is_empty() and boxes[f].visible: more = "Munición   ·   %d m" % roundi(p.body.position.distance_to(crates[f][0]))
	elif wait > 0: more = "Reutilizar en %d s" % wait
	var text = line + "\n" + more
	if text != last_text:
		hint.text = text; last_text = text
		ink.size.x = value * 1.96
		ink.color = Color("ffc26a" if value == 100 else "64e5cc")
