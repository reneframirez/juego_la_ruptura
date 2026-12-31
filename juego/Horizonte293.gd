extends RefCounted

static var vapor
static func clouds():
	if not vapor:
		var f = FastNoiseLite.new()
		f.seed = 312
		f.frequency = 0.018
		f.fractal_octaves = 5
		var img = f.get_seamless_image(256, 256)
		img.generate_mipmaps()
		vapor = ImageTexture.create_from_image(img)
	return vapor
var grass
var meadow
var world
var patches = { }
var queue = []
var tick = 0.0
var cold
var sky
var wind = 1.0
var canopy = false
var cover_time = 0.0
var terrain
var pond
var formation
var frost
var style = -1
var last_key = Vector2i(9999, 9999)
var wet = 0.0
var ice = 0.0
var haze = 0.0
func grow(a, camino, water):
	world = a
	terrain = camino; pond = water; sky = a.atmosphere.sky.sky_material
	sky.set_shader_parameter("vapor", clouds())
	grass = ShaderMaterial.new()
	grass.shader = preload("res://verde/Matas.gdshader")
	grass.set_shader_parameter("hojas", load("res://verde/matas.png"))
	patches.clear(); queue.clear()
	last_key = Vector2i(9999, 9999); style = -1
	wet = 0.0; ice = 0.0; haze = 0.0; cover_time = 0.0; tick = 0.0
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(grass)
	for giro in [0.0, 1.62]:
		var eje = Vector3(cos(giro), 0, sin(giro))
		for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
			st.set_uv(Vector2(q[0], 1.0 - q[1])); st.set_normal(Vector3.UP)
			st.add_vertex(eje * (q[0] - 0.5) + Vector3.UP * q[1])
	meadow = st.commit()
	make_flock()
	frost = CPUParticles3D.new()
	a.add_child(frost)
	frost.amount = 175; frost.lifetime = 3.1; frost.emitting = false
	frost.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	frost.emission_box_extents = Vector3(8, 2.0, 8)
	frost.gravity = Vector3(1.0, -.47, 0.23)
	frost.direction = Vector3(0.32, -1.0, 0)
	frost.spread = 22.0; frost.initial_velocity_min = 1.8; frost.initial_velocity_max = 2.8
	frost.mesh = BoxMesh.new()
	frost.mesh.size = Vector3(0.033, 0.033, 0.033)
	frost.mesh.material = a.mat("effaff")
	frost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func make_flock():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in [-1.0, 1.0]:
		for pt in [Vector3(0.0, 0.0, -.18), Vector3(0.6 * k, 0.08, 0.08), Vector3(0.09 * k, 0.04, 0.18)]:
			st.add_vertex(pt)
	var mesh = st.commit()
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://Bando293.gdshader")
	formation = MultiMeshInstance3D.new()
	formation.material_override = mat
	world.add_child(formation)
	var mm = MultiMesh.new()
	mm.mesh = mesh; mm.transform_format = MultiMesh.TRANSFORM_3D; mm.instance_count = 11
	for i in 11:
		var x = (i - 5) * 2.02
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, sin(x) * 0.54, absf(x) * 0.87 + cos(x))))
	formation.multimesh = mm
	formation.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func patch(key, amount):
	var origin = Vector3(key.x * 14.0, 0.0, key.y * 14.0)
	var rng = RandomNumberGenerator.new()
	rng.seed = abs(hash(key)) + 312
	var transforms = []
	for i in amount:
		var dx = rng.randf_range(0.0, 14.0)
		var dz = rng.randf_range(0.0, 14.0)
		var x = origin.x + dx
		var z = origin.z + dz
		var bank = absf(z - 50.0 - sin(x * PI / 50.0) * 4.0)
		var road = minf(absf(wrapf(x, -50.0, 50.0)), absf(wrapf(z, -50.0, 50.0)))
		var suelta = road < 3.48
		if bank < 4.98 or (suelta and (rng.randf() > 0.42 or road < 0.4)): continue
		if world.get_parent().wild.town294 and preload("res://Huella294.gd").occupied(x, z): continue
		if world.get_parent().wild.ridge295:
			var h295 = preload("res://Altura295.gd")
			if h295.en_roca(x, z) or h295.campamento(x, z): continue
		if world.red and world.red.is_in_bounds(roundi(x), roundi(z)) and world.red.is_point_solid(Vector2i(roundi(x), roundi(z))): continue
		var pos = Vector3(dx, preload("res://Cuenca26.gd").elev(x, z, world.get_parent().wild.town294, world.get_parent().wild.ridge295) - .048, dz)
		var n = sin(x * 0.375 + sin(z * 0.31)) + sin(z * 0.26 + x * 0.134)
		# Celda: 0 pasto alto, 1 maleza con flores, 2 arbusto
		var dado = rng.randf()
		var celda = 1 if dado < 0.34 else (2 if dado > 0.88 else 0)
		var alto = [rng.randf_range(0.55, 1.0), rng.randf_range(0.42, 0.72), rng.randf_range(0.7, 1.15)][celda] * (1.12 if n > 0.16 else 0.78)
		if road < 6.2 and not suelta: alto *= 1.12
		if suelta: celda = 1 if dado < 0.6 else 0; alto = rng.randf_range(0.22, 0.42)
		if bank < 7.8: celda = 0; alto *= 1.45
		var ancho = alto * rng.randf_range(1.25, 1.75)
		pos.y -= 0.03
		transforms.append([Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled_local(Vector3(ancho, alto, ancho)), pos), Color(celda % 2, floori(celda / 2.0), clampf(0.5 + n * 0.3 + rng.randf_range(-.2, 0.2), 0.0, 1.0), 0)])
	var group = MultiMeshInstance3D.new()
	var mm = MultiMesh.new()
	mm.mesh = meadow; mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true
	mm.instance_count = transforms.size()
	for j in transforms.size():
		mm.set_instance_transform(j, transforms[j][0])
		mm.set_instance_custom_data(j, transforms[j][1])
	group.multimesh = mm
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(group)
	group.position = origin; patches[key] = group
func visit(pos, q):
	var center = Vector2i(floori(pos.x / 14.0), floori(pos.z / 14.0))
	var radius = [1, 2, 2, 3, 3][q]
	if style != q:
		for n in patches.values(): n.queue_free()
		patches.clear()
		frost.amount = [34, 64, 119, 175, 226][q]
		grass.set_shader_parameter("alcance", [14.0, 28.0, 28.0, 42.0, 42.0][q])
	if center != last_key or style != q:
		style = q; last_key = center; queue.clear()
		for k in patches.keys():
			if maxi(absi(k.x - center.x), absi(k.y - center.y)) > radius:
				patches[k].queue_free()
				patches.erase(k)
		for x in range(-radius, radius + 1):
			for z in range(-radius, radius + 1):
				var cell = center + Vector2i(x, z)
				if not patches.has(cell): queue.append(cell)
		queue.sort_custom(func(a, b): return a.distance_squared_to(center) < b.distance_squared_to(center))
	if queue.size(): patch(queue.pop_front(), [34, 74, 104, 128, 170][q])
func air(p, t, dt):
	var g = t.g
	var pos = g.cam.position
	var tm = t.s.elapsed
	var weather = t.weather()
	var q = g.quality.active
	visit(pos, q)
	cover_time -= dt
	if cover_time <= 0.0:
		cover_time = 0.36
		canopy = not g.trace_wall(pos, pos + Vector3.UP * 10.0).is_empty()
	frost.position = pos + Vector3(-2.0, 5.0, 0)
	frost.emitting = not canopy and weather == 5
	t.map.rain.emitting = not canopy and weather in [2, 3]
	formation.visible = q >= 3 and not t.s.night() and weather not in [3, 4]
	if formation.visible:
		var sweep = fposmod(tm * 4.6, 184.0) - 92.0
		formation.position = Vector3(pos.x + sweep, 22.0 + 2.4 * sin(tm * 0.35), pos.z - 46.0 + 10.0 * sin(tm * 0.16))
		formation.rotation.y = -PI * 0.5
	tick -= dt
	if tick > 0.0: return
	tick = 0.19
	ice = move_toward(ice, 1.0 if weather == 5 else 0.0, 0.029)
	wet = move_toward(wet, 1.0 if weather in [2, 3] else 0.0, 0.041 if weather in [2, 3] else 0.009)
	haze = move_toward(haze, [0.0, 0.44, 0.65, 0.91, 0.7, 0.38][weather], 0.084)
	var n07 = t.s.world.noche07; var am07 = t.s.world.ambar07
	var sol07 = Vector3(1.02, 1.0, 0.9).lerp(Vector3(1.2, 0.8, 0.5), am07) * Vector3(1, 1, 1).lerp(Vector3(0.2, 0.29, 0.48), n07) * (1.0 - 0.3 * haze)
	grass.set_shader_parameter("viento", 0.7 + haze * 1.9)
	grass.set_shader_parameter("escarcha", ice)
	grass.set_shader_parameter("sol", sol07)
	t.s.world.abandono.aire(pos, weather in [0, 1] and not canopy, n07, 0.6 + haze, ice, sol07)
	terrain.set_shader_parameter("wet", wet)
	terrain.set_shader_parameter("frost", ice)
	pond.set_shader_parameter("rain", wet)
	if q >= 2 or weather in [2, 3]: sky.set_shader_parameter("drift", fmod(tm * 0.0035, 1.0))
	sky.set_shader_parameter("storm", haze)
	sky.set_shader_parameter("frost", ice)
	sky.set_shader_parameter("flash", 0.5 if weather == 3 and fposmod(tm, 12.0) < 0.28 else 0.0)
