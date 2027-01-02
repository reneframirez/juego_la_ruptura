extends RefCounted
# Arma mallas con cajas biseladas y cilindros en una sola pieza: un dibujo por objeto, aunque tenga cientos de partes
const O = preload("res://Ocaso08.gd")
static var base
var st = SurfaceTool.new()
var choques = []
func _init(): st.begin(Mesh.PRIMITIVE_TRIANGLES)
static func material():
	if not base:
		base = ShaderMaterial.new()
		base.shader = preload("res://Pieza13.gdshader")
	base.set_shader_parameter("color_capas", O.capas("color.res"))
	base.set_shader_parameter("relieve", O.capas("relieve.res"))
	return base
func tono(c, capa):
	c = Color(c).srgb_to_linear()
	st.set_color(Color(sqrt(c.r), sqrt(c.g), sqrt(c.b), capa / 15.0))
func cara(pts, n):
	# Triangulos hacia afuera: Godot dibuja el lado horario
	if (pts[1] - pts[0]).cross(pts[2] - pts[0]).dot(n) > 0: pts.reverse()
	for i in range(1, pts.size() - 1):
		for v in [pts[0], pts[i], pts[i + 1]]:
			st.set_normal(n)
			st.add_vertex(v)
func caja(c, s, color, capa = 8, giro = Basis(), choca = false, bisel = -1.0):
	tono(color, capa)
	var h = s * 0.5
	var b = bisel if bisel >= 0 else minf(0.045, minf(h.x, minf(h.y, h.z)) * 0.3)
	var P = func(sg, eje):
		var v = Vector3.ZERO
		for k in 3: v[k] = sg[k] * (h[k] if k == eje else h[k] - b)
		return c + giro * v
	for e in 3:
		var a = (e + 1) % 3; var d = (e + 2) % 3
		for s1 in [-1, 1]:
			var n = Vector3.ZERO; n[e] = s1
			var l = []
			for par in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var g = Vector3.ZERO; g[e] = s1; g[a] = par[0]; g[d] = par[1]
				l.append(P.call(g, e))
			cara(l, giro * n)
			if b < 0.004: continue
			for s2 in [-1, 1]:
				var g1 = Vector3.ZERO; g1[e] = s1; g1[a] = s2; g1[d] = -1
				var g2 = g1; g2[d] = 1
				cara([P.call(g1, e), P.call(g2, e), P.call(g2, a), P.call(g1, a)], giro * (g1 + g2).normalized())
	if b >= 0.004:
		for x in [-1, 1]:
			for y in [-1, 1]:
				for z in [-1, 1]:
					var g = Vector3(x, y, z)
					cara([P.call(g, 0), P.call(g, 1), P.call(g, 2)], giro * g.normalized())
	if choca: choques.append([c, s, giro])
func tubo(a, b, r1, r2, color, capa = 8, n = 12, tapas = true):
	tono(color, capa)
	var e = (b - a).normalized()
	var u = e.cross(Vector3.UP if absf(e.y) < 0.9 else Vector3.RIGHT).normalized()
	var w = e.cross(u)
	var arriba = []; var abajo = []
	for i in n:
		var t0 = TAU * i / n; var t1 = TAU * (i + 1) / n
		var n0 = u * cos(t0) + w * sin(t0); var n1 = u * cos(t1) + w * sin(t1)
		var v = [[a + n0 * r1, n0], [a + n1 * r1, n1], [b + n1 * r2, n1], [b + n0 * r2, n0]]
		if (v[1][0] - v[0][0]).cross(v[2][0] - v[0][0]).dot(n0) > 0: v.reverse()
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_normal(v[k][1]); st.add_vertex(v[k][0])
		abajo.append(a + n0 * r1); arriba.append(b + n0 * r2)
	if tapas:
		if r1 > 0.01: cara(abajo, -e)
		if r2 > 0.01: cara(arriba, e)
func panel(l, color, capa = 6):
	# Tela o techo: se ve por los dos lados
	tono(color, capa)
	var n = (l[1] - l[0]).cross(l[2] - l[0]).normalized()
	cara(l.duplicate(), n); cara(l.duplicate(), -n)
func poner(padre, pos = Vector3.ZERO, giro = 0.0, lejos = 0.0, propio = false):
	var m = MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = material().duplicate() if propio else material()
	m.position = pos
	m.rotation.y = giro
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if lejos > 0: m.visibility_range_end = lejos
	padre.add_child(m)
	for c in choques: choque(m, c[0], c[1], c[2])
	return m
static func choque(padre, c, s, giro = Basis(), capa = 5):
	var b = StaticBody3D.new()
	b.collision_layer = capa
	b.collision_mask = 0
	var f = CollisionShape3D.new()
	f.shape = BoxShape3D.new()
	f.shape.size = s
	b.add_child(f)
	b.transform = Transform3D(giro, c)
	padre.add_child(b)
	return b
static func tapar(a, x0, x1, z0, z1):
	for x in range(ceili(x0 - 0.5), floori(x1 + 0.5) + 1):
		for z in range(ceili(z0 - 0.5), floori(z1 + 0.5) + 1):
			if a.red.is_in_bounds(x, z): a.red.set_point_solid(Vector2i(x, z))
