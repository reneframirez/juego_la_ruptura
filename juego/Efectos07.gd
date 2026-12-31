extends MultiMeshInstance3D
# Destellos, humo, chispas y polvo de la 0.7.2. Se escribe una vez por particula y la grafica la anima.
const LIMITE = 160
var i = 0
var reloj = 0.0
var viejo = 0
var nacidos = []
var mat
func _ready():
	mat = ShaderMaterial.new()
	mat.shader = preload("res://efectos07/Chispa.gdshader")
	mat.set_shader_parameter("atlas", load("res://efectos07/chispa_l.png"))
	mat.render_priority = 2
	var q = QuadMesh.new(); q.material = mat
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true; mm.use_custom_data = true
	mm.mesh = q; mm.instance_count = LIMITE
	for k in LIMITE:
		mm.set_instance_transform(k, Transform3D(Basis(), Vector3(0, -500, 0)))
		mm.set_instance_custom_data(k, Color(0, 0.001, 0, 0))
		nacidos.append(-1.0)
	multimesh = mm
	custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()
func poner(celda, pos, vel, tam, dura, tinte, fuerza = 1.0):
	var c = Color(tinte); c.a = fuerza
	multimesh.set_instance_transform(i, Transform3D(Basis(Vector3(tam, 0, 0), vel, Vector3(0, 0, tam)), pos))
	multimesh.set_instance_color(i, c)
	# El reloj da la vuelta cada 8 s: los datos por particula tienen poca precision
	multimesh.set_instance_custom_data(i, Color(fposmod(reloj, 8.0), dura, celda, randf() * TAU))
	nacidos[i] = reloj
	i = (i + 1) % LIMITE
	if i == viejo: viejo = (viejo + 1) % LIMITE
	show(); set_process(true)
func _process(dt):
	reloj += dt
	mat.set_shader_parameter("ahora", fposmod(reloj, 8.0))
	while viejo != i and reloj - nacidos[viejo] > 1.3:
		multimesh.set_instance_custom_data(viejo, Color(0, 0.001, 0, 0))
		viejo = (viejo + 1) % LIMITE
	if viejo == i: hide(); set_process(false)
func disparo(boca, dir, arma, propio, nivel):
	var g = [0.30, 0.42, 0.62, 0.36, 0.72, 0.40, 0.44, 0.34, 0.66, 0.52, 0.80][clampi(arma, 0, 10)]
	poner(0, boca + dir * 0.05, dir * 0.6, g * (0.5 if propio else 1.35), 0.055, "fff0d0", 0.9)
	if nivel > 0: poner(2, boca, dir * 0.4, g * (1.1 if propio else 2.2), 0.075, "ffb35c", 0.42)
	if nivel > 0 or not propio: poner(1, boca + dir * 0.14, dir * randf_range(0.7, 1.3) + Vector3.UP * 0.35, g * (0.55 if propio else 1.1), randf_range(0.32, 0.5), "c9c4ba", 0.20 if propio else 0.4)
func explosion(p):
	poner(0, p + Vector3.UP * 1.4, Vector3.ZERO, 13.0, 0.16, "fff2d8", 1.0)
	for k in 14:
		var v = Vector3(randf_range(-1, 1), randf_range(0.25, 1.1), randf_range(-1, 1)).normalized()
		poner(2, p + Vector3.UP + v * 0.8, v * randf_range(3.0, 7.0), randf_range(3.0, 6.0), randf_range(0.3, 0.55), "ff8b34", 0.9)
		poner(1, p + Vector3.UP * 1.2 + v, v * randf_range(1.6, 4.2) + Vector3.UP * 1.4, randf_range(3.5, 7.0), randf_range(0.9, 1.25), "5a4d44", 0.8)
func golpe(p, n, piel, nivel, cerca):
	if n.length_squared() < 0.2: n = Vector3.UP
	n = n.normalized()
	var o = p + n * 0.05
	if piel in ["flesh", "critical"]:
		poner(3, o, n * 0.7 + Vector3.UP * 0.2, 0.8 if piel == "critical" else 0.6, 0.28, "8c1f18", 1.0)
		if nivel > 0: poner(1, o, n * 0.35, 0.36, 0.34, "7a2a22", 0.45)
		if piel == "critical": poner(2, o, Vector3.ZERO, 0.5, 0.09, "ffd9a0", 0.8)
		return
	if piel in ["steel", "block"]:
		poner(0, o, Vector3.ZERO, 0.5, 0.08, "ffdba0", 1.0)
		poner(2, o, n * 0.3, 0.62, 0.12, "ff9c3c", 0.6)
		if nivel > 0: poner(1, o, n * 0.5 + Vector3.UP * 0.3, 0.6, 0.45, "b4b7b8", 0.45)
		return
	var t = {"timber": "c79a62", "grass": "7d7a48", "glass299": "cfeef2"}.get(piel, "e6dcc8")
	poner(3, o, n * 1.1 + Vector3.UP * 0.3, 0.85, 0.28, t, 1.0)
	if nivel > 0:
		poner(1, o, n * 0.8 + Vector3.UP * 0.35, 1.15, randf_range(0.5, 0.8), t, 0.75)
		if nivel > 1 and cerca: poner(1, o + n * 0.12, n * 0.4 + Vector3.UP * 0.6, 0.8, 0.95, t, 0.32)
