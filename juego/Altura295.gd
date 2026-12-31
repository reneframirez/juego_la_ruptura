extends RefCounted

const MINAS = [Vector2(50, -50), Vector2(-250, 150)]
const NOMBRES = ["Paso del Cobre", "Gruta Azul"]
static func campamento(x, z): return absf(x - 11.22) < 4.39 and absf(z + 34.0) < 4.41
static func en_roca(x, z, plus = 0.0):
	for c in MINAS:
		if absf(c.x - x) < 26.0 + plus and absf(c.y - z) < 26.0 + plus: return true
	return false
static func galeria(x, z):
	for i in 2:
		var d = Vector2(x, z) - MINAS[i]
		if absf(d.x) < 5.2 and absf(d.y) < 23.4: return i
	return -1
static func terreno(x, z, u, v, river):

	if en_roca(x, z, 3.0): return 0.0
	var dist = maxf(absf(x), absf(z))
	var edge = smoothstep(116.0, 230.0, dist)
	var band = smoothstep(16.0, 49.0, u) * smoothstep(16.0, 49.0, v)
	var detail = sin(x * 0.143 + z * 0.075) * cos(z * 0.161 - x * 0.063)
	var fold = 0.5 + 0.5 * sin(x * 0.027 + z * 0.014) * cos(z * 0.045 - x * 0.008)
	var relief = (6.0 + edge * 9.0) * (0.83 + 0.48 * fold) + detail * 1.21
	var level = band * relief * smoothstep(7.0, 22.0, river)
	if dist < 105.0: level *= smoothstep(19.0, 31.0, minf(u, v))
	for c in MINAS: level *= smoothstep(29.0, 41.0, maxf(absf(x - c.x), absf(z - c.y)))
	return level
static func path_grid(red):
	for center in MINAS:
		for z in range(-23, 24):
			var radius = ceil(anchura(z) + 0.76)
			for x in range(-int(radius), int(radius) + 1):
				if abs(x) <= 3: continue
				red.set_point_solid(Vector2i(center) + Vector2i(x, z), true)
static func anchura(z): return 23.4 - 8.3 * pow(absf(z) / 23.0, 2.0) + sin(z * 0.37) * 0.91
