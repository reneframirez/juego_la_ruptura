extends RefCounted
# Carrocerias de la 0.7.2: perfil continuo en vez de cajas. El frente mira a -Z.
# tipo 0 camioneta, 1 sedan, 4 furgon, 5 familiar
const PINTURA = ["8f4a34", "44695f", "5b6670", "9a7540", "a39c87", "7e4035", "59683f"]
static var materiales = { }
static var mallas = { }
static func material(abandono):
	if not materiales.has(abandono):
		var m = ShaderMaterial.new()
		m.shader = preload("res://verde/Chatarra.gdshader")
		m.set_shader_parameter("oxido", load("res://verde/oxido.jpg"))
		m.set_shader_parameter("hiedra", load("res://verde/hiedra.png"))
		m.set_shader_parameter("abandono", abandono)
		materiales[abandono] = m
	return materiales[abandono]
static var centro = null
static func cara(st, a, b, c, d, col, clase):
	# Orienta cada cara hacia afuera del eje de la carroceria (o del centro de la rueda)
	var tono = Color(col); tono.a = clase
	for t in [[a, b, c], [a, c, d]]:
		var n = (t[2] - t[0]).cross(t[1] - t[0])
		if n.length_squared() < 0.0000001: continue
		var medio = (t[0] + t[1] + t[2]) / 3.0
		var eje = centro if centro != null else Vector3(0, 0.62, clampf(medio.z, -1.9, 1.9))
		var lista = t
		if n.dot(medio - eje) < 0.0: n = -n; lista = [t[0], t[2], t[1]]
		for v in lista: st.set_color(tono); st.set_normal(n.normalized()); st.add_vertex(v)
static func rueda(st, x, y, z, r, ancho, lado):
	var n = 14
	centro = Vector3(x + lado * ancho * 0.3, y, z)
	for i in n:
		var a = TAU * i / n; var b = TAU * (i + 1) / n
		var p = Vector3(x, y + sin(a) * r, z + cos(a) * r); var q = Vector3(x, y + sin(b) * r, z + cos(b) * r)
		var e = Vector3(lado * ancho, 0, 0); var c = Vector3(x + lado * ancho, y, z)
		if lado > 0: cara(st, p, p + e, q + e, q, "111111", 0.6)
		else: cara(st, p, q, q + e, p + e, "111111", 0.6)
		var pa = c + (p + e - c) * 0.62; var qa = c + (q + e - c) * 0.62
		if lado > 0:
			cara(st, p + e, pa, qa, q + e, "151515", 0.6)
			cara(st, pa, c - e * 0.12, c - e * 0.12, qa, "a09a90", 0.4)
		else:
			cara(st, p + e, q + e, qa, pa, "151515", 0.6)
			cara(st, pa, qa, c - e * 0.12, c - e * 0.12, "a09a90", 0.4)
	centro = null
static func malla(tipo, color):
	var clave = "%d_%d" % [tipo, color]
	if mallas.has(clave): return mallas[clave]
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pint = PINTURA[color % PINTURA.size()]
	var alto = 0.14 if tipo in [0, 4] else 0.0
	# z, cintura, medio ancho
	var caja = [[-2.32, 0.62, 0.78], [-2.2, 0.74, 0.9], [-1.5, 0.86, 0.97], [-0.85, 0.94, 0.99], [0.3, 0.95, 1.0], [1.35, 0.96, 0.99], [2.05, 0.93, 0.94], [2.33, 0.86, 0.84]]
	if tipo == 4: caja = [[-2.32, 0.72, 0.84], [-2.22, 0.86, 0.94], [-1.75, 1.0, 0.98], [-1.2, 1.05, 1.0], [0.3, 1.05, 1.0], [1.35, 1.05, 1.0], [2.1, 1.05, 1.0], [2.33, 1.02, 0.98]]
	for i in caja.size() - 1:
		var a = caja[i]; var b = caja[i + 1]
		for s in [-1, 1]:
			var pa = []
			for e in [a, b]:
				var y = e[1] + alto
				pa.append([Vector3(s * e[2] * 0.9, 0.24 + alto, e[0]), Vector3(s * e[2] * 1.01, 0.44 + alto, e[0]), Vector3(s * e[2] * 1.02, y - 0.16, e[0]), Vector3(s * e[2] * 0.93, y, e[0]), Vector3(0, y + 0.045, e[0])])
			for k in 4:
				var cl = 0.6 if k == 0 else 1.0
				if tipo == 0 and i >= 4 and k == 3: continue
				if s > 0: cara(st, pa[0][k], pa[0][k + 1], pa[1][k + 1], pa[1][k], pint, cl)
				else: cara(st, pa[0][k], pa[1][k], pa[1][k + 1], pa[0][k + 1], pint, cl)
	for k in [0, caja.size() - 1]:
		var e = caja[k]; var y = e[1] + alto; var f = -1 if k == 0 else 1
		var p = [Vector3(-e[2] * 0.95, 0.26 + alto, e[0]), Vector3(e[2] * 0.95, 0.26 + alto, e[0]), Vector3(e[2] * 0.93, y, e[0]), Vector3(-e[2] * 0.93, y, e[0])]
		if f < 0: cara(st, p[0], p[3], p[2], p[1], pint, 1.0)
		else: cara(st, p[0], p[1], p[2], p[3], pint, 1.0)
		var bz = e[0] + f * 0.07
		for s in [-1, 1]:
			var l = [Vector3(s * 0.46, y - 0.2, bz), Vector3(s * 0.74, y - 0.2, bz), Vector3(s * 0.74, y - 0.05, bz), Vector3(s * 0.46, y - 0.05, bz)]
			if s * f < 0: l.reverse()
			cara(st, l[0], l[1], l[2], l[3], "ffe9b0" if f < 0 else "c8351f", 0.2)
		# Parachoques
		var g = [Vector3(-0.92, 0.32 + alto, bz + f * 0.05), Vector3(0.92, 0.32 + alto, bz + f * 0.05), Vector3(0.92, 0.5 + alto, bz + f * 0.05), Vector3(-0.92, 0.5 + alto, bz + f * 0.05)]
		if f < 0: g.reverse()
		cara(st, g[0], g[1], g[2], g[3], "6d6c68", 0.4)
		var t = [g[3], g[2], g[2] - Vector3(0, 0, f * 0.2), g[3] - Vector3(0, 0, f * 0.2)] if f > 0 else [g[1], g[0], g[0] + Vector3(0, 0, 0.2), g[1] + Vector3(0, 0, 0.2)]
		cara(st, t[0], t[1], t[2], t[3], "6d6c68", 0.4)
		if f < 0:
			var r = [Vector3(-0.42, y - 0.2, bz), Vector3(0.42, y - 0.2, bz), Vector3(0.42, y - 0.06, bz), Vector3(-0.42, y - 0.06, bz)]; r.reverse()
			cara(st, r[0], r[1], r[2], r[3], "101010", 0.6)
	# Cabina: base delantera, techo delantero, techo trasero, base trasera
	var cab = { 0: [-0.95, -0.35, 0.42, 0.58], 1: [-0.92, -0.2, 0.85, 1.55], 4: [-1.6, -1.05, 2.2, 2.3], 5: [-0.92, -0.25, 1.75, 2.12] }[tipo]
	var y0 = (1.05 if tipo == 4 else 0.95) + alto; var y1 = y0 + (0.95 if tipo == 4 else 0.53)
	var w0 = 0.91; var w1 = 0.84 if tipo == 4 else 0.7
	var A = [Vector3(1, 0, 0) * w0 + Vector3(0, y0, cab[0]), Vector3(w1, y1, cab[1]), Vector3(w1, y1, cab[2]), Vector3(w0, y0, cab[3])]
	var m = Vector3(-1, 1, 1)
	cara(st, A[0] * m, A[1] * m, A[1], A[0], "20282a", 0.8)
	cara(st, A[2] * m, A[3] * m, A[3], A[2], "20282a", 0.8)
	var cima = Vector3(0, 0.05, 0)
	for par in [[A[1], A[2]]]:
		var c0 = Vector3(0, y1, par[0].z) + cima; var c1 = Vector3(0, y1, par[1].z) + cima
		cara(st, c0, c1, par[1], par[0], pint, 1.0)
		cara(st, par[0] * m, par[1] * m, c1, c0, pint, 1.0)
	for s in [Vector3.ONE, m]:
		var v = [A[0] * s, A[1] * s, A[2] * s, A[3] * s]
		if s.x < 0: cara(st, v[0], v[3], v[2], v[1], pint, 1.0)
		else: cara(st, v[0], v[1], v[2], v[3], pint, 1.0)
		var ventanas = [[0.0, 0.46], [0.5, 1.0]] if tipo in [1, 5] else ([[0.0, 1.0]] if tipo == 0 else [[0.0, 0.26]])
		for u in ventanas:
			var baja0 = v[0].lerp(v[3], u[0] * 0.86 + 0.07); var baja1 = v[0].lerp(v[3], u[1] * 0.86 + 0.07)
			var alta0 = v[1].lerp(v[2], u[0] * 0.92 + 0.04); var alta1 = v[1].lerp(v[2], u[1] * 0.92 + 0.04)
			var f = Vector3(0.012 * s.x, 0, 0)
			var q = [baja0.lerp(alta0, 0.1) + f, baja0.lerp(alta0, 0.88) + f, baja1.lerp(alta1, 0.88) + f, baja1.lerp(alta1, 0.1) + f]
			if s.x < 0: q.reverse()
			cara(st, q[0], q[1], q[2], q[3], "20282a", 0.8)
	if tipo == 0:
		cara(st, Vector3(-0.86, 0.72, 0.6), Vector3(0.86, 0.72, 0.6), Vector3(0.8, 0.72, 2.3), Vector3(-0.8, 0.72, 2.3), "3d3b38", 0.4)
		cara(st, Vector3(-0.8, 0.72, 2.3), Vector3(-0.86, 0.72, 0.6), Vector3(-0.86, 0.72, 0.6), Vector3(0.8, 0.72, 2.3), "3d3b38", 0.4)
		for s in [-1, 1]:
			var q = [Vector3(s * 0.86, 0.7, 0.5), Vector3(s * 0.86, 1.09, 0.5), Vector3(s * 0.8, 1.02, 2.3), Vector3(s * 0.8, 0.7, 2.3)]
			if s > 0: q.reverse()
			cara(st, q[0], q[1], q[2], q[3], pint, 1.0)
		cara(st, Vector3(-0.9, 0.7, 0.58), Vector3(0.9, 0.7, 0.58), Vector3(0.9, 1.09, 0.58), Vector3(-0.9, 1.09, 0.58), pint, 1.0)
	var rr = 0.4 if tipo in [0, 4] else 0.34
	for s in [-1, 1]:
		for z in [-1.42, 1.42]:
			# Hueco del guardabarros y rueda
			var hx = 1.035 * s
			for i in 9:
				var a = PI * i / 9; var b = PI * (i + 1) / 9; var R = rr + 0.09; var cy = rr
				var o = Vector3(hx, cy, z); var p = o + Vector3(0, sin(a), cos(a)) * R; var q = o + Vector3(0, sin(b), cos(b)) * R
				if s > 0: cara(st, o, p, q, q, "0a0a0a", 0.6)
				else: cara(st, o, q, p, p, "0a0a0a", 0.6)
			rueda(st, 0.84 * s, rr - 0.02, z, rr, 0.225, s)
	st.index()
	mallas[clave] = st.commit()
	return mallas[clave]
static func crear(padre, tipo, color, pos, giro, abandono):
	var m = MeshInstance3D.new()
	padre.add_child(m)
	m.mesh = malla(tipo, color)
	m.material_override = material(abandono)
	m.position = pos
	m.rotation.y = giro
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
