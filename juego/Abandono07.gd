extends RefCounted
# Valle Cero abandonado (0.7.2): chatarra, hiedra colgante y materiales tomados por la vegetacion.
const CH = preload("res://Chatarra07.gd")
var a
var t
var cortinas = []
var chatarra = []
var hojas
var polen
static func recursos():
	var r = []
	for f in ["matas.png", "hiedra.png", "ruinas.png", "grietas.jpg", "trebol.jpg", "hojarasca.jpg", "oxido.jpg"]: r.append("res://verde/" + f)
	return r
static func muro(m, fuerza = 1.0):
	m.set_shader_parameter("hiedra", load("res://verde/hiedra.png"))
	m.set_shader_parameter("manto", load("res://atmosfera/patina.png"))
	m.set_shader_parameter("verde", fuerza)
static func suelo(m):
	m.set_shader_parameter("earth", load("res://verde/hojarasca.jpg"))
	m.set_shader_parameter("moss", load("res://verde/trebol.jpg"))
	m.set_shader_parameter("tarmac", load("res://verde/grietas.jpg"))
static func limpiar(raiz, filas):
	# Quita de las mallas del pueblo los autos hechos con cajas: ahora se ponen carrocerias nuevas
	for n in raiz.get_children():
		if not n is MeshInstance3D: continue
		var caja = n.mesh.get_aabb()
		var mias = filas.filter(func(r): return caja.grow(0.5).has_point(Vector3(r[0], clampf(0.8, caja.position.y, caja.end.y), r[2])))
		if mias.is_empty(): continue
		var nueva = ArrayMesh.new()
		for k in n.mesh.get_surface_count():
			var arr = n.mesh.surface_get_arrays(k)
			var v = arr[Mesh.ARRAY_VERTEX]
			var fuera = PackedByteArray(); fuera.resize(v.size())
			for i in v.size():
				var p = v[i]
				if p.y < 0.02 or p.y > 2.6: continue
				for r in mias:
					if absf(p.x - r[0]) < 1.34 and absf(p.z - r[2]) < 2.75: fuera[i] = 1; break
			var idx = arr[Mesh.ARRAY_INDEX]
			var queda = PackedInt32Array()
			for i in range(0, idx.size(), 3):
				if fuera[idx[i]] and fuera[idx[i + 1]] and fuera[idx[i + 2]]: continue
				queda.append(idx[i]); queda.append(idx[i + 1]); queda.append(idx[i + 2])
			arr[Mesh.ARRAY_INDEX] = queda
			nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		n.mesh = nueva
func montar(mundo, tierra, filas):
	a = mundo
	t = tierra
	cortinas.clear(); chatarra.clear()
	var rng = RandomNumberGenerator.new()
	rng.seed = 1959
	for r in filas: poner(Vector3(r[0], 0, r[2]), PI * float(rng.randi() % 2) + rng.randf_range(-.05, 0.05), rng, false)
	# Mas autos a la orilla de los caminos que unen los pueblos
	var puestos = 0
	for i in 400:
		if puestos >= 46: break
		var eje = rng.randi_range(-4, 4) * 100.0
		var largo = rng.randf_range(-470.0, 470.0)
		var lado = 1.0 if rng.randf() < 0.5 else -1.0
		var vertical = rng.randf() < 0.5
		var x = eje + lado * 4.9 if vertical else largo
		var z = largo if vertical else eje + lado * 4.9
		if maxf(absf(x), absf(z)) < 128.0: continue
		if minf(absf(wrapf(largo, -50.0, 50.0)), 99.0) < 24.0: continue
		if absf(z - 50.0) < 13.0: continue
		if t.s.ridge295:
			var h = preload("res://Altura295.gd")
			if h.en_roca(x, z, 4.0) or h.campamento(x, z): continue
		var cerca = false
		for q in chatarra: if q.position.distance_squared_to(Vector3(x, q.position.y, z)) < 900.0: cerca = true
		if cerca: continue
		var giro = (0.0 if vertical else PI * 0.5) + (PI if rng.randf() < 0.5 else 0.0) + rng.randf_range(-.12, 0.12)
		poner(t.map.at(x, z), giro, rng, true)
		puestos += 1
	hojas = ShaderMaterial.new()
	hojas.shader = preload("res://verde/Matas.gdshader")
	hojas.set_shader_parameter("hojas", load("res://verde/matas.png"))
	hojas.set_shader_parameter("alcance", 400.0)
	colgar(rng)
	motas()
	detalle(a.active_detail)
func poner(p, giro, rng, solido):
	var tipo = [1, 1, 5, 0, 4][rng.randi() % 5]
	var m = CH.crear(a, tipo, rng.randi() % 7, p + Vector3(0, -.06, 0), giro, 1.0)
	m.rotation.z = rng.randf_range(-.025, 0.025)
	chatarra.append(m)
	if solido:
		var vertical = absf(cos(giro)) > 0.7
		t.map.solid(p + Vector3.UP * 0.8, Vector3(2.2, 1.6, 4.8) if vertical else Vector3(4.8, 1.6, 2.2))
func colgar(rng):
	# Cortinas de hiedra en los aleros de las casas, agrupadas por zona para dibujarlas de una vez
	var zonas = { }
	for par in a.district294.houses:
		var casa = par[0]
		var caja = casa.mesh.get_aabb()
		var alto = minf(caja.end.y - 0.35, 5.2) if caja.end.y < 7.0 else 3.42
		for i in 9:
			if rng.randf() < 0.24: continue
			var cara = i % 4
			var u = rng.randf_range(-3.9, 3.9)
			if cara == 0: u = signf(u + 0.01) * rng.randf_range(2.9, 4.6)
			var w = rng.randf_range(1.5, 2.9); var h = rng.randf_range(1.1, 2.5)
			var y = 3.36 if cara == 0 else rng.randf_range(3.2, maxf(3.3, alto))
			var pos = [Vector3(u, y, 4.47), Vector3(5.42, y, u * 0.9), Vector3(u, y, -4.44), Vector3(-5.42, y, u * 0.9)][cara]
			var b = Basis(Vector3.UP, [0.0, PI * 0.5, PI, -PI * 0.5][cara])
			var tr = casa.transform * Transform3D(b.scaled_local(Vector3(w, h, 1.0)), pos)
			var clave = Vector2i(floori(tr.origin.x / 60.0), floori(tr.origin.z / 60.0))
			if not zonas.has(clave): zonas[clave] = []
			zonas[clave].append([tr, rng.randf_range(0.0, 0.5)])
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
		st.set_uv(Vector2(q[0], q[1])); st.set_normal(Vector3.BACK)
		st.add_vertex(Vector3(q[0] - 0.5, -q[1], 0.0))
	var malla = st.commit()
	for clave in zonas:
		var centro = Vector3(clave.x * 60.0 + 30.0, 0, clave.y * 60.0 + 30.0)
		var n = MultiMeshInstance3D.new()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malla
		mm.instance_count = zonas[clave].size()
		for i in mm.instance_count:
			var r = zonas[clave][i]
			mm.set_instance_transform(i, Transform3D(r[0].basis, r[0].origin - centro))
			mm.set_instance_custom_data(i, Color(1, 1, r[1], 1))
		n.multimesh = mm; n.material_override = hojas
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position = centro
		a.add_child(n)
		cortinas.append(n)
func motas():
	polen = CPUParticles3D.new()
	a.add_child(polen)
	polen.amount = 46; polen.lifetime = 7.0; polen.preprocess = 5.0
	polen.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	polen.emission_box_extents = Vector3(9, 3, 9)
	polen.gravity = Vector3(0.02, 0.012, 0.0)
	polen.direction = Vector3(1, 0.15, 0.3); polen.spread = 60.0
	polen.initial_velocity_min = 0.08; polen.initial_velocity_max = 0.3
	polen.scale_amount_min = 0.5; polen.scale_amount_max = 1.3
	var q = QuadMesh.new(); q.size = Vector2(0.022, 0.022)
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.93, 0.72, 0.62)
	q.material = m
	polen.mesh = q
	polen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func detalle(v):
	for n in cortinas:
		n.visible = v > 0
		n.visibility_range_end = [62.0, 84.0, 110.0, 140.0, 170.0][v]
	for m in chatarra:
		m.visibility_range_end = [70.0, 105.0, 140.0, 170.0, 200.0][v]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if v >= 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if polen: polen.visible = v > 0
func aire(pos, seco, noche, viento, escarcha, sol):
	polen.position = pos + Vector3.UP * 0.6
	polen.emitting = seco and noche < 0.5
	hojas.set_shader_parameter("viento", viento)
	hojas.set_shader_parameter("escarcha", escarcha)
	hojas.set_shader_parameter("sol", sol)
