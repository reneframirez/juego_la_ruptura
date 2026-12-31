extends RefCounted
# Valparaiso 0.7.2: cables, ropa tendida, vegetacion de los cerros, palmeras, lanchas, gaviotas y ascensor
const TOPES = [9.6, 15.8, 22.0, 26.2, 31.9]
var st
var rng = RandomNumberGenerator.new()
static func archivos():
	return ["res://porteno/pintura.png", "res://porteno/pared_l.png", "res://porteno/adoquin.jpg", "res://porteno/calle.jpg", "res://verde/matas.png"]
static func ascensor(escena):
	# Los dos carros quietos pasan a moverse: se marcan sus vertices para el shader
	for n in escena.get_children():
		if n.name != "Barrio0O" and n.name != "Barrio0E": continue
		var nueva = ArrayMesh.new()
		for k in n.mesh.get_surface_count():
			var arr = n.mesh.surface_get_arrays(k)
			var v = arr[Mesh.ARRAY_VERTEX]; var u = arr[Mesh.ARRAY_TEX_UV2]; var col = arr[Mesh.ARRAY_COLOR]
			var madera = Color("4e3f33"); var riel = Color("1c2d38")
			for i in v.size():
				var c = col[i]
				if (absf(c.r - madera.r) + absf(c.g - madera.g) + absf(c.b - madera.b) < 0.02) or (absf(c.r - riel.r) + absf(c.g - riel.g) + absf(c.b - riel.b) < 0.02): continue
				if AABB(Vector3(0.1, 17.2, -54.4), Vector3(3.2, 3.3, 3.8)).has_point(v[i]): u[i].x += 20.0
				elif AABB(Vector3(-3.3, 6.9, -41.72), Vector3(3.2, 3.3, 3.8)).has_point(v[i]): u[i].x += 40.0
			arr[Mesh.ARRAY_TEX_UV2] = u
			nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		n.mesh = nueva
func tri(a, b, c, col, tipo, ua = Vector2.ZERO, ub = Vector2.ZERO, uc = Vector2.ZERO, pesos = null):
	var n = (c - a).cross(b - a).normalized()
	var ps = [a, b, c]; var us = [ua, ub, uc]
	for i in 3:
		st.set_color(col); st.set_normal(n); st.set_uv(us[i]); st.set_uv2(Vector2(tipo, pesos[i] if pesos else 0.0)); st.add_vertex(ps[i])
func cuad(a, b, c, d, col, tipo, r = Rect2(0, 0, 1, 1), pesos = null, doble = false):
	# a abajo izquierda, b abajo derecha, c arriba derecha, d arriba izquierda
	col = Color(col)
	var u = [Vector2(r.position.x, r.end.y), r.end, Vector2(r.end.x, r.position.y), r.position]
	var p = pesos if pesos else [0.0, 0.0, 0.0, 0.0]
	tri(a, c, b, col, tipo, u[0], u[2], u[1], [p[0], p[2], p[1]]); tri(a, d, c, col, tipo, u[0], u[3], u[2], [p[0], p[3], p[2]])
	if doble: tri(a, b, c, col, tipo, u[0], u[1], u[2], [p[0], p[1], p[2]]); tri(a, c, d, col, tipo, u[0], u[2], u[3], [p[0], p[2], p[3]])
func bloque(centro, m, col, tipo = 0):
	var h = m * 0.5; col = Color(col)
	for e in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK, 1.0], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD, 1.0], [Vector3.BACK, Vector3.UP, Vector3.LEFT, 0.82], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT, 0.66], [Vector3.UP, Vector3.FORWARD, Vector3.BACK.cross(Vector3.UP), 1.12]]:
		var n = e[0]; var arriba = e[1]; var lado = arriba.cross(n)
		var o = centro + n * h; var A = arriba * h; var B = lado * h
		cuad(o - A - B, o - A + B, o + A + B, o + A - B, Color(col.r * e[3], col.g * e[3], col.b * e[3]), tipo)
func cable(p, q, caida, w = 0.04, tono = "14181c", tramos = 5):
	var ant = p; var col = Color(tono)
	var lado = (q - p).cross(Vector3.UP).normalized() * w * 0.5
	for i in range(1, tramos + 1):
		var t = i / float(tramos)
		var x = p.lerp(q, t) + Vector3.DOWN * caida * 4.0 * t * (1.0 - t)
		var arriba = Vector3.UP * w * 0.5
		cuad(ant - arriba, x - arriba, x + arriba, ant + arriba, col, 0, Rect2(), null, true)
		cuad(ant - lado, x - lado, x + lado, ant + lado, col, 0, Rect2(), null, true)
		ant = x
func tubo(p, q, r0, r1, col, lados = 6):
	var eje = (q - p).normalized(); var a = eje.cross(Vector3.FORWARD if absf(eje.z) < 0.9 else Vector3.RIGHT).normalized(); var b = eje.cross(a)
	for i in lados:
		var u = TAU * i / lados; var v = TAU * (i + 1) / lados
		var d0 = a * cos(u) + b * sin(u); var d1 = a * cos(v) + b * sin(v)
		var luz = 0.72 + 0.4 * maxf(0.0, (d0 + d1).normalized().dot(Vector3(0.6, 0.3, 0.74)))
		var k = Color(col); k = Color(k.r * luz, k.g * luz, k.b * luz)
		cuad(p + d1 * r0, p + d0 * r0, q + d0 * r1, q + d1 * r1, k, 0)
func empezar():
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
func soltar(a, mat, nombre):
	st.index()
	var n = MeshInstance3D.new()
	n.name = nombre; n.mesh = st.commit(); n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(n)
	return n
func montar(a, b, mat, grid, horneado = false):
	rng.seed = 802
	# Las piezas recortadas van aparte: descartar pixeles frena a la grafica en todo lo que comparta material
	var calado = mat.duplicate()
	calado.shader = Shader.new()
	calado.shader.code = mat.shader.code.replace("//CALADO", "if(t.a<.45)discard;")
	if not horneado: b.ornamento04 = calado # para que los apagones de Sabotaje tambien la oscurezcan
	if not horneado:
		empezar(); tendido(); soltar(a, mat, "Porteno")
		empezar(); ropa(); rayados(grid); b.trim.append(soltar(a, calado, "Ropa"))
		empezar(); palmeras(); b.trim.append(soltar(a, calado, "Palmeras"))
		empezar(); lanchas(); soltar(a, mat, "Lanchas")
	for n in cerros(a): b.trim.append(n)
	b.trim.append(gaviotas(a))
func tendido():
	var postes = []
	for x in [-49.0, -34.0, -14.5, 14.5, 34.0, 49.0]:
		var p = Vector3(x, 3.4, -35.75); var alto = 8.4 + rng.randf_range(-.3, 0.5)
		tubo(p, p + Vector3.UP * alto, 0.15, 0.1, "5b4a3a")
		var c = p + Vector3.UP * alto
		for y in [0.25, 0.85]: bloque(c + Vector3.DOWN * y, Vector3(0.12, 0.12, 1.9), "4d3f33")
		bloque(c + Vector3(0.0, -1.75, 0.38), Vector3(0.5, 0.75, 0.5), "7d868a")
		bloque(c + Vector3(0.0, -2.7, 0.2), Vector3(0.32, 0.36, 0.2), "2a2f33")
		for k in 5:
			# Rollos y marañas de cable en el poste
			var o = c + Vector3(rng.randf_range(-.16, 0.16), -rng.randf_range(1.0, 2.7), 0.16); var r = rng.randf_range(0.16, 0.34); var ant = o + Vector3(r, 0, 0)
			for i in range(1, 9):
				var u = TAU * i / 8.0; var s = o + Vector3(cos(u) * r, sin(u) * r * 1.3, rng.randf_range(-.03, 0.05)); cable(ant, s, 0.0, 0.035, "14181c", 1); ant = s
		postes.append(c)
	for i in postes.size() - 1:
		for k in 7:
			var y = -[0.2, 0.2, 0.8, 0.8, 1.3, 1.9, 2.3][k]; var z = [-.8, 0.8, -.8, 0.8, 0.1, 0.12, 0.15][k]
			var o = Vector3(0, y, z)
			cable(postes[i] + o, postes[i + 1] + o, rng.randf_range(0.35, 0.7) * (1.0 + 0.5 * int(k > 3)), 0.055 if k > 3 else 0.036)
	for c in postes:
		for k in 6:
			var s = signf(c.x) * maxf(6.0, absf(c.x) + rng.randf_range(-9.0, 9.0))
			cable(c + Vector3(0, -rng.randf_range(0.3, 2.4), -.1), Vector3(s, rng.randf_range(7.2, 13.0), rng.randf_range(-45.0, -40.0)), rng.randf_range(0.2, 0.8))
	for s in [-1.0, 1.0]:
		var techo = Vector3(20.0 * s, 7.15, -8.8)
		for k in 4: cable(Vector3(14.5 * s, 10.9 - k * 0.45, -35.4), techo + Vector3((k - 1.5) * 1.1, 0, 0), 1.3 + k * 0.15)
		for k in 3: cable(techo + Vector3(3.6 * s, 0, k * 1.6), Vector3(38.2 * s, 8.5, -13.6 + k * 1.6), 0.9 + k * 0.14)
		for k in 3: cable(Vector3(46.0 * s, 8.6, -14.0 + k), Vector3(56.0 * s, 9.4, -9.0 + k * 3.0), 0.6)
func ropa():
	var tonos = ["f4f1e8", "c94f43", "4d86b8", "e6bb4e", "6ea98a", "d98a9f", "f4f1e8", "3a4c66", "e88b52"]
	for s in [-1.0, 1.0]:
		for l in [[Vector3(24.3, 6.55, -8.2), Vector3(37.9, 6.75, -12.2), 0.35], [Vector3(34.0, 7.9, -35.6), Vector3(49.0, 7.7, -35.6), 0.4], [Vector3(24.3, 5.3, -4.2), Vector3(37.9, 6.2, -11.6), 0.3]]:
			var p = l[0] * Vector3(s, 1, 1); var q = l[1] * Vector3(s, 1, 1)
			if p.x > q.x: var w = p; p = q; q = w
			cable(p, q, l[2], 0.025, "d8d5cc")
			var largo = p.distance_to(q); var t = 0.9 / largo
			while t < 1.0 - 1.5 / largo:
				var pieza = rng.randi() % 4; var ancho = [0.72, 0.55, 0.72, 1.25][pieza]; var alto = [0.95, 1.05, 1.1, 1.0][pieza]
				var e = t + ancho / largo
				var a = p.lerp(q, t) + Vector3.DOWN * l[2] * 4.0 * t * (1.0 - t); var b = p.lerp(q, e) + Vector3.DOWN * l[2] * 4.0 * e * (1.0 - e)
				var col = Color(tonos[rng.randi() % tonos.size()])
				var r = Rect2(0.5 + pieza * 0.125 + 0.002, 0.8145, 0.121, 0.184)
				cuad(a + Vector3.DOWN * alto, b + Vector3.DOWN * alto, b, a, col, 90, r, [1.0, 1.0, 0.0, 0.0], true)
				t = e + rng.randf_range(0.12, 0.75) / largo
func rayados(grid):
	var k = 0
	for r in grid:
		if absf(r[1] - 1.36) > 0.02: continue
		k += 1
		if k % 3 == 0: continue
		var i = k % 4
		var caja = Rect2(i * 0.25 + 0.004, 0.627, 0.242, 0.183)
		var largo_x = r[3] > r[5]
		var s = -signf(r[2] - 12.0) if largo_x else -signf(r[0])
		if s == 0.0: s = 1.0
		var o = Vector3(r[0], 1.32, r[2]); var ancho = 3.3; var alto = 2.3
		var n = Vector3(0, 0, s) if largo_x else Vector3(s, 0, 0)
		var u = Vector3.UP.cross(n)
		o += n * ((r[5] if largo_x else r[3]) * 0.5 + 0.075) + u * rng.randf_range(-1.1, 1.1)
		cuad(o - u * ancho * 0.5 - Vector3.UP * alto * 0.5, o + u * ancho * 0.5 - Vector3.UP * alto * 0.5, o + u * ancho * 0.5 + Vector3.UP * alto * 0.5, o - u * ancho * 0.5 + Vector3.UP * alto * 0.5, Color(0.94, 0.94, 0.92), 10, caja)
func palmeras():
	for q in [Vector3(-54.6, 0, -3.5), Vector3(-55.2, 0, 9.5), Vector3(-54.4, 0, 24.0), Vector3(54.6, 0, -3.5), Vector3(55.2, 0, 10.5), Vector3(54.4, 0, 25.0)]:
		var p = q; var alto = rng.randf_range(9.0, 12.5); var dob = Vector3(rng.randf_range(-.5, 0.5), 0, rng.randf_range(-.5, 0.5))
		for i in 4:
			var s = p + Vector3.UP * alto / 4.0 + dob * (i + 1) * 0.22
			tubo(p, s, 0.3 - i * 0.04, 0.26 - i * 0.04, "8a7760" if i % 2 else "7a6852"); p = s
		for i in 15:
			var a = TAU * i / 15.0 + rng.randf_range(-.15, 0.15); var piso = i % 3
			var d = Vector3(cos(a), 0, sin(a)); var lado = d.cross(Vector3.UP)
			var pts = [p, p + d * 1.3 + Vector3.UP * [1.0, 0.55, 0.05][piso], p + d * 2.7 + Vector3.UP * [1.0, 0.15, -.75][piso], p + d * 3.7 + Vector3.UP * [0.3, -.85, -2.0][piso]]
			for j in 3:
				var x0 = 0.47 - j * 0.155; var luz = [1.35, 1.1, 0.85][piso]
				# UV: la hoja corre a lo largo de la rama
				hoja(pts[j], pts[j + 1], lado * 0.62, x0, x0 - 0.155, Color(luz, luz, luz * 0.9))
func hoja(p, q, w, u0, u1, col):
	var y0 = 0.8145; var y1 = 0.998
	for s in [false, true]:
		var A = [p + w, p - w, q - w, q + w]; var U = [Vector2(u0, y0), Vector2(u0, y1), Vector2(u1, y1), Vector2(u1, y0)]
		var orden = [[0, 1, 2], [0, 2, 3]] if s else [[0, 2, 1], [0, 3, 2]]
		for t in orden: tri(A[t[0]], A[t[1]], A[t[2]], col, 10, U[t[0]], U[t[1]], U[t[2]])
func lanchas():
	var casco = [[-3.1, 0.02, 1.25], [-2.2, 0.72, 0.98], [-.8, 1.06, 0.8], [1.0, 1.06, 0.76], [2.5, 0.86, 0.84]]
	var tonos = [["e2b13c", "2a5f8f"], ["c8463d", "f1e9d6"], ["3f86a8", "e2b13c"], ["f1e9d6", "b63c33"], ["3d8a63", "f1e9d6"]]
	for i in 11:
		var o = Vector3(rng.randf_range(-46.0, 46.0) if i > 1 else [-9.0, 17.0][i], -2.05, rng.randf_range(41.5, 62.0) if i > 1 else 42.0)
		var g = Basis(Vector3.UP, rng.randf_range(-.6, 0.6) + PI * 0.5 * float(i % 2)); var c = tonos[i % 5]
		for j in casco.size() - 1:
			var a = casco[j]; var b = casco[j + 1]
			for s in [-1.0, 1.0]:
				var f = func(e, y, k): return o + g * Vector3(s * e[1] * k, y, e[0])
				for fr in [[-.1, 0.62, 0.55, 0.92, c[1]], [0.55, 0.92, 0.0, 1.0, c[0]]]:
					var ya = fr[2] if fr[2] > 0 else a[2]; var yb = fr[2] if fr[2] > 0 else b[2]
					var p = [f.call(a, fr[0], fr[1]), f.call(b, fr[0], fr[1]), f.call(b, yb, fr[3]), f.call(a, ya, fr[3])]
					if s > 0: cuad(p[1], p[0], p[3], p[2], fr[4], 60)
					else: cuad(p[0], p[1], p[2], p[3], fr[4], 60)
			var q = func(e, s): return o + g * Vector3(s * e[1] * 0.97, 0.5, e[0])
			cuad(q.call(b, -1.0), q.call(b, 1.0), q.call(a, 1.0), q.call(a, -1.0), "6b5442", 60)
		var e = casco[-1]
		cuad(o + g * Vector3(-e[1] * 0.92, -.1, e[0]), o + g * Vector3(e[1] * 0.92, -.1, e[0]), o + g * Vector3(e[1], e[2], e[0]), o + g * Vector3(-e[1], e[2], e[0]), c[0], 60)
		if i % 3 != 2:
			for w in [[Vector3(0, 1.15, 0.9), Vector3(1.15, 1.3, 1.3), "ece5d4"], [Vector3(0, 1.86, 0.9), Vector3(1.4, 0.1, 1.6), c[1]]]: caja_g(o, g, w[0], w[1], w[2])
		caja_g(o, g, Vector3(0, 1.6, -.6), Vector3(0.07, 2.3, 0.07), "4a3c30")
func caja_g(o, g, p, m, col):
	var h = m * 0.5; var k = Color(col)
	for e in [[Vector3.RIGHT, 1.0], [Vector3.LEFT, 0.8], [Vector3.BACK, 0.7], [Vector3.FORWARD, 0.95], [Vector3.UP, 1.1]]:
		var n = e[0]; var arriba = Vector3.UP if n != Vector3.UP else Vector3.FORWARD; var lado = arriba.cross(n)
		var q = [n * h - arriba * h - lado * h, n * h - arriba * h + lado * h, n * h + arriba * h + lado * h, n * h + arriba * h - lado * h].map(func(v): return o + g * (p + v))
		cuad(q[0], q[1], q[2], q[3], Color(k.r * e[1], k.g * e[1], k.b * e[1]), 60)
func cerros(a):
	# Matorral, hiedra y buganvilias en los muros de contencion de cada nivel del cerro
	var verde = []; var flor = []
	for fila in range(1, 6):
		# Arboles y matorral que asoman sobre los techos del nivel anterior
		var tope = TOPES[fila - 1]; var z = -36.5 - 9.0 * fila
		for s in [-1.0, 1.0]:
			var x = 5.5
			while x < 92.0:
				var h = rng.randf_range(3.6, 6.6)
				mata(flor if rng.randf() < 0.16 else verde, Vector3(s * x, tope - 0.4, z + 0.5), h, 2 if rng.randf() < 0.75 else 1)
				x += rng.randf_range(3.2, 9.5)
	for s in [-1.0, 1.0]:
		# Jardineras del paseo y enredaderas que caen por el muro hacia la plaza
		for x in [6.5, 10.0, 12.6, 16.2, 26.4, 28.8, 31.5, 36.8, 45.5, 47.4]:
			mata(flor if rng.randf() < 0.4 else verde, Vector3(s * x, 3.38, -36.0), rng.randf_range(1.1, 2.3), 2)
		for t in [[13.6, 4.6, 0], [16.6, 2.6, 1], [25.6, 3.4, 1], [28.4, 2.6, 0], [38.6, 3.6, 0], [49.0, 3.8, 1], [4.6, 2.4, 0]]:
			cuelga(flor if t[2] else verde, Vector3(s * t[0], 3.5, -19.9), t[1], rng.randf_range(1.3, 2.3), 0.0)
		for t in [[16.4, 6.95, -2.52, 2.6, 0.0], [23.2, 6.9, -2.52, 2.0, 0.0], [38.6, 8.6, -11.58, 3.0, 0.0], [45.4, 8.6, -11.58, 2.4, 0.0]]:
			cuelga(verde, Vector3(s * t[0], t[1], t[2]), t[3], rng.randf_range(1.6, 3.0), 0.0)
		for z in [-17.0, -6.5, 1.0, 6.0, 12.0, 21.0, 27.0]:
			cuelga(flor if rng.randf() < 0.45 else verde, Vector3(s * 51.8, 4.55, z), rng.randf_range(2.6, 4.6), rng.randf_range(1.2, 2.3), -s * PI * 0.5)
	return sembrar(a, verde, flor)
func sembrar(a, verde, flor):
	var salida = []
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
		st.set_uv(Vector2(q[0], 1.0 - q[1])); st.set_normal(Vector3.BACK); st.add_vertex(Vector3(q[0] - 0.5, q[1], 0))
	var malla = st.commit()
	for par in [[verde, Vector3(0.92, 0.95, 0.86)], [flor, Vector3(2.3, 0.36, 2.5)]]:
		if par[0].is_empty(): continue
		var m = ShaderMaterial.new()
		m.shader = preload("res://verde/Matas.gdshader")
		m.set_shader_parameter("hojas", load("res://verde/matas.png"))
		m.set_shader_parameter("alcance", 900.0); m.set_shader_parameter("viento", 0.35); m.set_shader_parameter("sol", par[1])
		var mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malla; mm.instance_count = par[0].size()
		for i in mm.instance_count: mm.set_instance_transform(i, par[0][i][0]); mm.set_instance_custom_data(i, par[0][i][1])
		var n = MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.name = "Vegetacion%d" % salida.size()
		a.add_child(n); salida.append(n)
	return salida
func mata(lista, p, h, celda):
	for giro in [0.0, 1.35]:
		var w = h * rng.randf_range(1.15, 1.5)
		lista.append([Transform3D(Basis(Vector3.UP, giro + rng.randf_range(-.3, 0.3)).scaled_local(Vector3(w, h, w)), p), Color(celda % 2, floori(celda / 2.0), rng.randf_range(0.1, 0.8), 0)])
func cuelga(lista, p, w, h, giro):
	lista.append([Transform3D(Basis(Vector3.UP, giro).scaled_local(Vector3(w, -h, 1.0)), p + Vector3.UP * 0.12), Color(1, 1, rng.randf_range(0.0, 0.6), 1)])
func gaviotas(a):
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pinta = func(p, c): st.set_color(Color(c)); st.add_vertex(p)
	for s in [-1.0, 1.0]:
		for t in [[Vector3(0.04 * s, 0, 0.12), "f3f2ee", Vector3(0.42 * s, 0, 0.14), "d5d8da", Vector3(0.04 * s, 0, -.13), "e8e8e6"], [Vector3(0.42 * s, 0, 0.14), "d5d8da", Vector3(0.38 * s, 0, -.08), "c3c8cc", Vector3(0.04 * s, 0, -.13), "e8e8e6"], [Vector3(0.42 * s, 0, 0.14), "bfc5c9", Vector3(0.86 * s, 0, -.12), "17191c", Vector3(0.38 * s, 0, -.08), "aab0b5"]]:
			pinta.call(t[0], t[1]); pinta.call(t[2], t[3]); pinta.call(t[4], t[5])
	for t in [[Vector3(0, 0.03, 0.42), "e9b23c", Vector3(0.075, 0, 0.16), "f6f5f1", Vector3(-.075, 0, 0.16), "f6f5f1"], [Vector3(0.075, 0, 0.16), "f6f5f1", Vector3(0, 0, -.42), "ffffff", Vector3(-.075, 0, 0.16), "f6f5f1"]]:
		pinta.call(t[0], t[1]); pinta.call(t[2], t[3]); pinta.call(t[4], t[5])
	var mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = st.commit(); mm.instance_count = 18
	for i in 18:
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(0, 11.0, 0)))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var m = ShaderMaterial.new(); m.shader = preload("res://porteno/Gaviota.gdshader")
	var n = MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.position = Vector3(0, 0, 22)
	n.name = "Gaviotas"; n.custom_aabb = AABB(Vector3(-60, 0, -45), Vector3(120, 40, 90)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(n)
	return n
