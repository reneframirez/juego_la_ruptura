extends RefCounted
var g
var doors = []
var mask = 0
var power = [0.0, 0.0]
var ready = [0.0, 0.0]
var cooldown = { }
var signs = []
var applied = -1
var status
var cache = 0.0
var near = -1
func setup(game):
	g = game
	var u = g.rival.ui
	status = u.text(g.ui.hud, "", 34, 336, 263, 43, 15, "90ede4", true, 1)
	status.add_theme_stylebox_override("normal", g.ui.style(Color("081a25e9")))
	status.hide()
func clean():
	doors = []; signs = []; power = [0.0, 0.0]; ready = [0.0, 0.0]; mask = 0; applied = -1
	near = -1; cache = 0.0; cooldown = { }
	status.hide()
func build():
	clean()
	if not (g.rival.on or g.sala.active): return
	var b = g.barriers292
	var a = g.arena
	var frames = preload("res://Obra02.gd").new()
	frames.init02(a)
	frames.side = 1
	frames.mid = Vector3.ZERO
	var glass = StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color("7bdfeba0")
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in b.walls.size():
		var wall = b.walls[i]
		if wall[2]: continue
		var root = wall[0]
		doors.append(i)
		var row = b.panels[i * 3 + 2]
		var pane = row[0]
		pane.set_meta("cristal299", true)
		var size = Vector3(0.09, 1.12, 2.1)
		pane.position.y = 1.635
		pane.get_child(0).shape.size = size
		var face = BoxMesh.new()
		face.size = size
		row[1].mesh = face
		row[1].material_override = glass
		b.max_hp[i * 3 + 2] = 1
		b.hp[i * 3 + 2] = 1
		var slat = a.block(row[1], Vector3(0, -.37, 0), Vector3(0.097, 0.045, 2.1), "8fffee")
		slat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for side in [-1, 1]:
			frames.piece(root.position + Vector3(0, 1.13, side * 1.134), Vector3(0.21, 2.3, 0.12), "445566")
			a.sign3("P    /    PUERTA", root.position + Vector3(0.175 * side, 2.55, 0), side * PI * 0.5, 0.003, "abf4ff")
			a.get_child(-1).visibility_range_end = 12.0
			a.get_child(-1).visibility_range_begin = 3.7
			a.get_child(-1).double_sided = false
		frames.piece(root.position + Vector3.UP * 2.237, Vector3(0.25, 0.097, 2.41), "ffce65")
	if doors.size(): frames.finish02(true)
	if g.sala.active: boards02(a, b)
	for i in 2:
		var q = g.duel.SITES[i]
		var light = a.block(a, q + Vector3.UP * 0.03, Vector3(0.52, 0.05, 0.52), "8fffee")
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sign = Label3D.new()
		a.add_child(sign)
		sign.position = q + Vector3.UP * 2.74
		sign.font_size = 43; sign.pixel_size = 0.005
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign.visibility_range_end = 12.0; sign.visibility_range_begin = 4.0
		signs.append([sign, light])
	update_lights(0)
func pack(): return [mask, power, ready]
func read(row):
	if row.size() != 3: return
	if mask != row[0]: motion(row[0])
	power = row[1]; ready = row[2]
	update_lights(bits())
func reset():
	motion(0, true)
	power = [0.0, 0.0]; ready = [0.0, 0.0]; cooldown = { }
	update_lights(0)
func bits():
	return int(power[0] > g.stage_time) + 2 * int(power[1] > g.stage_time)
func update_lights(bits_on):
	if signs.size() != 2 or bits_on == applied: return
	applied = bits_on
	for i in 2:
		var off = bool(bits_on & (1 << i))
		signs[i][0].text = "U    /    " + ("REARMAR" if off else "CORTAR LUZ")
		signs[i][0].modulate = Color("ffb161" if off else "a0ebed")
		signs[i][1].material_override = g.arena.mat("ff5322" if off else "8fffee")
	for light in g.arena.local_lights:
		if not light.has_meta("initial299"): light.set_meta("initial299", light.light_energy)
		light.light_energy = 0.0 if shadow(light.position) else light.get_meta("initial299")
	var m = g.arena.puente
	var area = Vector4(g.duel.SITES[0].z, g.duel.SITES[1].z, float(bits_on & 1), float(bits_on >> 1))
	for mat in [m.material, m.far_mat, m.floor299, m.ornamento04]:
		if mat: mat.set_shader_parameter("apagones299", area)
func shadow(point):
	if applied <= 0: return false
	for i in 2:
		if applied & (1 << i) and g.duel.SITES[i].distance_squared_to(point) < 272.0: return true
	return false
func switch_light(id, p):
	if not (g.rival.on or g.sala.active) or not g.duel.is_live() or p.dead > 0: return
	var i = g.duel.site(p)
	if i < 0:
		g.inform(id, "Entra en A o B para operar el interruptor")
		return
	if g.stage_time < ready[i]:
		g.inform(id, "Interruptor disponible en %d s" % ceili(ready[i] - g.stage_time))
		return
	var active = power[i] > g.stage_time
	power[i] = 0.0 if active else g.stage_time + 14.0
	ready[i] = g.stage_time + (8.0 if active else 3.0)
	update_lights(bits())
	g.announce(("Luz restablecida" if active else "Corte de luz   /   14 s") + "    ·    Sector " + ("A" if i == 0 else "B"))
func closest(p):
	if p.dead > 0 or not g.duel.is_live(): return -1
	var b = g.barriers292
	for i in doors:
		var q = b.walls[i][0].position
		var k = 3 * i
		if b.hp[k] + b.hp[k + 1] + b.hp[k + 2] == 0: continue
		if p.body.position.distance_squared_to(q) > 7.8: continue
		var hit = g.trace_wall(p.body.position + Vector3.UP * 0.76, q + Vector3.UP * 0.76)
		if hit and int(hit.collider.get_meta("tablon292", -15) / 3) != i: continue
		return i
	return -1
func toggle(id, p):
	var i = closest(p)
	if i < 0: return false
	if cooldown.get(i, -1.0) > g.stage_time: return true
	var q = g.barriers292.walls[i][0].position
	if mask & (1 << i):
		for o in g.peers.values():
			var t = q - o.body.position
			if o.dead <= 0 and absf(t.x) < 0.83 and absf(t.z) < 1.69 and o.body.position.y < 2.32:
				g.inform(id, "Hay alguien en el paso")
				return true
		if g.golpe.on and g.golpe.owner < 0 and g.golpe.pos.distance_squared_to(q) < 2.5: return true
	cooldown[i] = g.stage_time + 0.57
	motion(mask ^ (1 << i))
	return true
func motion(value, force = false):
	var b = g.barriers292
	for i in doors:
		if not force and not ((mask ^ value) & (1 << i)): continue
		var open = bool(value & (1 << i))
		var root = b.walls[i][0]
		if not force: g.cue("timber", root.position, -7.0)
		var intact = false
		for j in 3:
			var k = i * 3 + j
			var active = b.hp[k] > 0 and not open
			if active: intact = true
			b.panels[k][0].collision_layer = 5 if active else 0
			var mesh = b.panels[k][1]
			if mesh.has_meta("slide299"):
				var tween = mesh.get_meta("slide299")
				if tween and tween.is_valid(): tween.kill()
			var z = 0.025 if open else 1.0
			var offset = 1.04 if open else 0.0
			if force:
				mesh.scale.z = z; mesh.position.z = offset
			else:
				var tw = mesh.create_tween().set_parallel()
				tw.tween_property(mesh, "scale:z", z, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(mesh, "position:z", offset, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				mesh.set_meta("slide299", tw)
		b.mark(i, intact)
	mask = value
	for brain in g.duel.roles.values(): brain.next = 0.0
func draw(p, dt):
	if applied > 0: update_lights(bits())
	var u = g.ui
	var show = g.duel.is_live() and not u.pause.visible and not u.plano.visible and not u.tab.visible and p.dead <= 0
	status.visible = false
	if not show: return
	cache -= dt
	if cache <= 0.0:
		near = closest(p); cache = 0.14
	if near >= 0:
		status.text = "P    /    " + ("Cerrar puerta" if mask & (1 << near) else "Abrir puerta")
	elif g.duel.site(p) >= 0:
		var n = g.duel.site(p)
		status.text = "U    /    " + ("Rearmar sector" if power[n] > g.stage_time else "Cortar luz  ·  14 s")
	elif applied > 0:
		status.text = "Sin luz    /    " + ("A + B" if applied == 3 else ("A" if applied == 1 else "B"))
	else: return
	status.visible = true

func boards02(a, b):
	if b.panels.is_empty(): return
	var cube = BoxMesh.new()
	cube.size = Vector3(0.199, 0.512, 2.126)
	var material = ShaderMaterial.new()
	material.shader = preload("res://Tablon02.gdshader")
	material.set_shader_parameter("grain", load("res://frente296/grano1.jpg"))
	cube.material = material
	var batch = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = cube
	batch.instance_count = b.panels.size() - doors.size()
	var item = MultiMeshInstance3D.new()
	item.name = "PanelesDeSector"
	item.multimesh = batch
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(item)
	var index = 0
	for j in b.panels.size():
		var row = b.panels[j]
		if row[0].has_meta("cristal299"): continue
		batch.set_instance_custom_data(index, Color(float(b.walls[int(j / 3)][2]), 0.0, 0.0))
		var model = row[1]
		model.set_script(preload("res://Tablon02.gd"))
		model.attach02(batch, index)
		index += 1
