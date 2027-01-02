extends RefCounted

var g
var walls = []
var panels = []
var hp = PackedByteArray()
var max_hp = PackedByteArray()
var echoes = []
var next_echo = 0.0
var maker = preload("res://Forja292.gd").new()
const IMPULSE = [16, 29, 9, 19, 63, 35, 45, 11, 49, 17, 87]
const FALL = [0.72, 0.29, 1.8, 0.84, 0.07, 0.36, 0.21, 2.0, 0.52, 0.76, 0.045]
func clear_all():
	walls.clear(); panels.clear(); hp.clear(); max_hp.clear()
	echoes.clear(); next_echo = 0.0
func build(game):
	g = game
	if g.duel.enabled and g.war.rule == 8:
		for s in [-1, 1]: add_wall(Vector3(s * 8, 32.0, 7), int(s > 0), true, [])
		g.arena.sign3("MADERA     /     01", Vector3(-8, 34.32, 7), 0, 0.006, "ffce65")
		g.arena.sign3("ACERO     /     02", Vector3(8, 34.32, 7), 0, 0.006, "7ee6f7")
		return
	if g.phase not in [1, 2, 5, 7, 8, 9]: return
	if not g.arena.red: return
	match g.phase:
		1:
			for z in [60, 14, -29, -64]: find_site(Vector3(6 if z > 0 else -6, 0, z), 0, true)
		2:
			for z in [81, 50, 12]: find_site(Vector3(-7 if z == 50 else 7, 0, z), 1, true)
		7:
			for xy in [[-19, 197], [14, 206], [-21, 105], [15, 93], [10, -17], [-88, -96], [91, -90], [110, 16]]:
				find_site(Vector3(xy[0], 0, xy[1]), walls.size() % 2, true)
		_:
			if not (g.duel.enabled or g.phase in [8, 9]): return
			for side in [-1, 1]:
				var m = g.maps25.map
				for lane in 2:
					if lane == 0 and g.rival.on and g.liga.layout == 1: continue
					find_site(Vector3(roundi(side * m.w * 0.275), 0, m.z[lane] + 5 * side), lane, false)
				if not g.rival.on or g.liga.layout != 2: find_site(Vector3(11 * side, 0, 6 * side), 0, false)
func find_site(at, metal, across):
	var grid = g.arena.red
	var direction = Vector2i.RIGHT if across else Vector2i.DOWN
	var line = Vector2i.DOWN if across else Vector2i.RIGHT
	for dx in [0, 2, -2, 4, -4]:
		for dz in [0, 2, -2, 4, -4]:
			var center = Vector2i(roundi(at.x) + dx, roundi(at.z) + dz)
			var gap = true
			for j in range(-2, 3):
				for k in range(-1, 2):
					var check = center + j * direction + k * line
					if not grid.is_in_boundsv(check) or grid.is_point_solid(check): gap = false; break
				if not gap: break
			if not gap: continue
			var point = Vector3(center.x, 0.0, center.y)
			if g.maps25.grande: point.y = g.maps25.suelo(point)
			if g.phase in [1, 7]:
				point = g.arena.tierra(point)
				var arm = Vector3(direction.x, 0, direction.y)
				if absf(g.arena.altura(point - arm) - g.arena.altura(point + arm)) > 0.47: continue
			if g.phase == 8:
				for goal in g.ecos.spots:
					if goal[0].distance_squared_to(point) < 25.0: gap = false
			if not gap: continue
			add_wall(point, metal, across, [center - direction, center, center + direction])
			return
func add_wall(point, metal, across, cells):
	var root = Node3D.new()
	g.arena.add_child(root)
	root.position = point
	if across: root.rotation.y = PI * 0.5
	walls.append([root, cells, metal])
	for j in 3:
		var piece = StaticBody3D.new()
		root.add_child(piece)
		piece.position.y = 0.274 + j * 0.538
		piece.set_meta("tablon292", panels.size())
		piece.collision_layer = 5; piece.collision_mask = 0
		var form = CollisionShape3D.new()
		form.shape = BoxShape3D.new()
		form.shape.size = Vector3(0.207, 0.538, 2.13)
		piece.add_child(form)
		var mesh = MeshInstance3D.new()
		mesh.mesh = maker.get_mesh(0, 10, metal)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.add_child(mesh)
		panels.append([piece, mesh])
		max_hp.append(113 if metal else 60)
		hp.append(max_hp[-1])
	mark(walls.size() - 1, true)
func mark(i, blocked):
	for cell in walls[i][1]: g.arena.red.set_point_solid(cell, blocked)
func reset():
	if panels.size(): read(max_hp.duplicate())
	echoes.clear(); next_echo = 0.0
func read(state):
	if state.size() != hp.size() or state == hp: return
	for i in hp.size():
		if state[i] != hp[i]: update_panel(i, state[i])
func update_panel(i, value):
	var row = panels[i]
	var was = hp[i]
	hp[i] = value
	var wall = int(i / 3)
	var opened = g.duel.enabled and bool(g.sector.mask & (1 << wall))
	row[0].collision_layer = 5 if value and not opened else 0
	row[1].visible = value > 0
	row[1].rotation.x = (1.0 - float(value) / max_hp[i]) * 0.061 * (-1 if i % 2 else 1)
	if was > 0 and value == 0:
		var q = row[0].global_position
		var metal = walls[wall][2]
		var glass = row[0].has_meta("cristal299")
		if is_instance_valid(g.cam) and q.distance_squared_to(g.cam.position) < 1764.0:
			g.cue("steel" if metal or glass else "timber", q, -6.0)
			g.effects27.impact(q, Vector3.UP, "glass299" if glass else ("steel" if metal else "timber"), g.quality.active)
			if g.quality.active > 0 and not glass:
				for j in 4:
					var frag = g.arena.block(g.arena, q, Vector3(0.138, 0.174, 0.46), "415466" if metal else "995933")
					frag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					frag.rotation.y = walls[wall][0].rotation.y
					var d = Vector3((j % 2 - .5) * 1.5, 0.18 + sin(j) * 0.24, (j - 1.5) * 0.54).rotated(Vector3.UP, frag.rotation.y)
					var tw = frag.create_tween()
					tw.tween_property(frag, "position", q + d * 0.67, 0.125).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
					tw.parallel().tween_property(frag, "rotation", Vector3(0.91, j, 1.57), 0.44)
					tw.parallel().tween_property(frag, "position", q + d - Vector3.UP * (row[0].position.y + 0.26 + d.y), 0.35).set_delay(0.125).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					tw.tween_callback(frag.queue_free)
	if bool(was) != bool(value):
		var idx = wall * 3
		var still_closed = hp[idx] + hp[idx + 1] + hp[idx + 2] > 0
		mark(wall, still_closed and not opened and not (g.duel.enabled and g.rival.on and g.rival.gates & (1 << wall)))
		if not still_closed:
			for brain in g.duel.roles.values(): brain.next = 0.0
			for m in g.mobs.values(): m.repath = 0.0
func damage(i, w, melee):
	if panels[i][0].has_meta("cristal299"):
		update_panel(i, 0)
		return 0.0 if melee else 0.88
	var steel = walls[int(i / 3)][2] == 1
	var n = 43 if melee else IMPULSE[w]
	update_panel(i, maxi(0, hp[i] - n))
	if melee: return 0.0
	if not hp[i]: return 0.58 if steel else 0.74
	if steel: return 0.28 if w in [4, 10] else 0.0
	return [0.23, 0.55, 0.0, 0.32, 0.74, 0.59, 0.66, 0.0, 0.62, 0.3, 0.81][w]
func trace(world, from, dir, reach, rid, w, melee):
	var end = from + dir * reach
	var shot = PhysicsRayQueryParameters3D.create(from, end, 11, [rid])
	var hit = world.intersect_ray(shot)
	if melee or w in [2, 7] or (hit and from.distance_squared_to(hit.position) < 1225.0): return hit

	if hit and hit.collider.has_meta("tablon292") and from.distance_to(hit.position) < 37.0: return hit
	var last = from + dir * 35.0
	for span in ([90.0, reach] if reach > 150.0 else [reach]):
		var dest = from + dir * span - Vector3.UP * FALL[w] * pow((span - 35.0) / 70.0, 2.0)
		shot.from = last; shot.to = dest
		hit = world.intersect_ray(shot)
		if hit: return hit
		last = dest
	return { }
func attenuate(weapon, code, length):
	var start = [14.0, 33.0, 11.0, 17.0, 81.0, 34.0, 43.0, 8.0, 24.0, 19.0, 103.0][weapon]
	var end = start + ([94.0, 130.0, 43.0, 80.0, 229.0, 122.0, 140.0, 43.0, 113.0, 89.0, 246.0][weapon] - start)
	var quiet = int(code / 3) % 3 == 2
	return lerpf(1.0, 0.56 if quiet else 0.75, smoothstep(start * (0.78 if quiet else 1.0), end, length))
func acoustics(src, end, skin, quiet):
	if not g.mix09.enabled or quiet or g.stage_time < next_echo or not is_instance_valid(g.cam): return
	if src.distance_squared_to(g.cam.position) > 1936.0: return
	next_echo = g.stage_time + 0.18
	var indoor = g.phase == 2 or (g.phase in [8, 5] and g.maps25.current == 2)
	var hard = skin in ["wall", "steel", "block"]
	if not (indoor or hard): return
	var q = src.lerp(end, 0.78)
	var distance = src.distance_to(end)
	if distance < 2.5 or distance > 53.0: return
	echoes.append([g.stage_time + clampf(0.04 + distance * 0.005, 0.05, 0.265), q, "nave27" if indoor else "campo27", -15.0 if indoor else -21.0])
func mix():
	while not echoes.is_empty() and echoes[0][0] <= g.stage_time:
		var a = echoes.pop_front()
		g.cue(a[2], a[1], a[3])

func near_panel(end):
	for item in walls:
		if item[0].position.distance_squared_to(end) < 4.55: return true
	return false
