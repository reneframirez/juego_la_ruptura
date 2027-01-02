extends Control
# El visor del Consejo: marca amenazas, cuenta las eliminadas y muestra la mochila. Lo que dice no siempre es verdad.
const CEL = Color("7fe8ff"); const ROJO = Color("ff5a40"); const AMB = Color("ffc06a"); const PAPEL = Color("f3f6ee")
const B = preload("res://Bosque13.gd")
var t
var g
var letra = preload("res://OpenSans-CondBold.ttf")
var retrato
var habla = 0.0
var inicio = -1.0
var velo
var p
var ve = {}
func _ready():
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func armar():
	g = t.g
	inicio = -1.0 if t.d.paso == 0 else -9.0
	habla = 0.0
	ve.clear()
	if not retrato and ResourceLoader.exists("res://tren13/comandante.res"): retrato = load("res://tren13/comandante.res")
	move_to_front()
	show()
func cerrar(): p = null; queue_redraw()
func mirar(jugador, dt):
	p = jugador
	if t.d.paso > 0 and inicio == -1.0: inicio = g.stage_time
	habla = move_toward(habla, 1.0 if t.d.hasta > g.stage_time and t.d.linea.begins_with("COMANDANTE") else 0.0, dt * 5.0)
	if g.tick % 6 == 0:
		for k in g.mobs:
			var m = g.mobs[k]
			ve[k] = m.body.position.distance_to(g.cam.position) < 62.0 and g.clear(g.cam.position, m.body.position + Vector3.UP * 0.5)
	queue_redraw()
func txt(s, x, y, tam, c, al = 0, ancho = -1.0):
	draw_string_outline(letra, Vector2(x, y), s, al, ancho, tam, 4, Color(0, 0, 0, 0.55 * c.a))
	draw_string(letra, Vector2(x, y), s, al, ancho, tam, c)
func marco(r, c, l = 9.0, w = 2.0):
	for e in [[r.position, Vector2(1, 1)], [Vector2(r.end.x, r.position.y), Vector2(-1, 1)], [Vector2(r.position.x, r.end.y), Vector2(1, -1)], [r.end, Vector2(-1, -1)]]:
		draw_line(e[0], e[0] + Vector2(l * e[1].x, 0), c, w)
		draw_line(e[0], e[0] + Vector2(0, l * e[1].y), c, w)
func _draw():
	if not p or not t or t.d.is_empty() or not is_instance_valid(g.cam): return
	var d = t.d
	if d.fin: final(); return
	if d.paso > 0:
		var on = clampf((g.stage_time - inicio) / 1.6, 0.0, 1.0)
		arranque(on)
		marcas(on)
		contador(on)
	supervivencia()
	if habla > 0.0: comandante()
	if t.mochila and p.dead <= 0: fabricar()
	falla()
func arranque(on):
	# Borde del visor y barrido de encendido
	var a = 0.20 * on
	for s in [0, 1]:
		var x = 12.0 if s == 0 else 1268.0; var k = 1.0 if s == 0 else -1.0
		draw_polyline(PackedVector2Array([Vector2(x + 46 * k, 96), Vector2(x, 142), Vector2(x, 560), Vector2(x + 46 * k, 606)]), Color(CEL, a * 2.0), 1.5, true)
	if on < 1.0:
		var y = lerpf(60, 660, on)
		draw_rect(Rect2(0, y - 40, 1280, 40), Color(CEL, 0.06)); draw_line(Vector2(0, y), Vector2(1280, y), Color(CEL, 0.7), 2.0)
		txt("CALIBRANDO VISOR   %d %%" % int(on * 100), 0, 330, 24, CEL, 1, 1280)
	var f = g.stage_time - t.pulso
	if f < 1.0:
		var r = 60.0 + f * 720.0
		draw_arc(Vector2(640, 360), r, 0, TAU, 72, Color(CEL, 0.5 * (1.0 - f)), 3.0, true)
func proyecta(v):
	if g.cam.is_position_behind(v): return null
	return g.cam.unproject_position(v) * (Vector2(1280, 720) / get_viewport_rect().size)
func marcas(on):
	if on < 0.9: return
	var d = t.d
	var falla = g.stage_time - d.falla
	for k in g.mobs:
		var m = g.mobs[k]
		var q = m.body.position
		var dist = q.distance_to(g.cam.position)
		var barrido = g.stage_time - t.pulso < 5.0 and dist < 46.0
		if m.dead > 0 or m.hp <= 0 or not (ve.get(k, false) or barrido): continue
		var a = proyecta(q + Vector3.UP * 0.95); var c = proyecta(q + Vector3.DOWN * 1.05)
		if a == null or c == null: continue
		var h = absf(c.y - a.y); var w = h * 0.5
		var r = Rect2(a.x - w * 0.5, a.y, w, h).grow(4)
		if not Rect2(-100, -100, 1480, 920).intersects(r): continue
		if k == 30002 and falla > 0.0 and falla < 1.5:
			if int(falla * 14) % 3: marco(r, PAPEL, 10)
			txt(["A·E··ZA", "······", "P·····A", "·······"][int(falla * 9) % 4], r.position.x - 60, r.position.y - 9, 17, PAPEL, 1, r.size.x + 120)
			continue
		var tinta = ROJO if m.role292 in [2, 5] else (AMB if m.role292 == 1 else Color(ROJO, 0.75))
		if m.role292 == 3: tinta = Color(ROJO, 0.6)
		marco(r, tinta, clampf(h * 0.18, 5, 16), 2.0 if m.role292 in [2, 5] else 1.5)
		var nombre = "AMENAZA"
		if m.role292 == 3: nombre = "AMENAZA  ·  HUYE"
		if m.role292 == 5: nombre = "AMENAZA  ·  ELIMINAR"
		txt(nombre, r.position.x - 80, r.position.y - 8, clampf(18 - dist * 0.12, 12, 17), tinta, 1, r.size.x + 160)
		txt("%d m" % dist, r.position.x - 80, r.end.y + 16, 12, Color(tinta, 0.9), 1, r.size.x + 160)
		if m.wind > 0.0: draw_arc(r.get_center(), maxf(14, h * 0.33), -PI / 2, -PI / 2 + TAU * clampf(m.wind / 0.7, 0, 1), 28, Color("fff2d8"), 3.0, true)
		elif m.role292 < 2 and m.tone > 0.02:
			# Cuanto sospecha de ti
			var y = r.position.y - 30
			draw_rect(Rect2(a.x - 20, y, 40, 5), Color(0, 0, 0, 0.55)); draw_rect(Rect2(a.x - 20, y, 40 * clampf(m.tone, 0, 1), 5), AMB)
	# El pulso muestra provisiones cercanas
	var f = g.stage_time - t.pulso
	if f < 5.0:
		for i in t.b.botin.size():
			if d.tomado & (1 << i): continue
			var l = t.b.botin[i]
			var dist = l[0].distance_to(g.cam.position)
			if dist > 42.0 or dist > f * 60.0: continue
			var s = proyecta(l[0] + Vector3.UP * 0.5)
			if s == null or not Rect2(0, 0, 1280, 720).has_point(s): continue
			var c = Color(B.INK[l[1]], clampf(5.0 - f, 0, 1))
			draw_colored_polygon(PackedVector2Array([s + Vector2(0, -7), s + Vector2(6, 0), s + Vector2(0, 7), s + Vector2(-6, 0)]), c)
			if dist < 22.0: txt(B.NOMBRE[l[1]], s.x - 60, s.y + 22, 13, c, 1, 120)
func contador(on):
	txt("AMENAZAS ELIMINADAS", 1040, 228, 13, Color(CEL, 0.75 * on), 2, 210)
	txt("%02d" % t.d.bajas, 1040, 262, 34, Color(PAPEL, on), 2, 210)
func supervivencia():
	# Mochila compartida y frio, sobre la barra de salud
	var d = t.d
	var x = 30.0; var y = 548.0
	var c = d.calor[p.slot]
	if t.noche > 0.25 or c < 99.0:
		var k = c / 100.0
		var tinta = Color("8fd0ff").lerp(Color("ffb060"), k)
		txt("CALOR" if c > 30 or int(g.stage_time * 3) % 2 else "BUSCA FUEGO", x, y - 12, 13, tinta)
		draw_rect(Rect2(x, y - 6, 150, 5), Color(0, 0, 0, 0.5)); draw_rect(Rect2(x, y - 6, 150 * k, 5), tinta)
		if c < 35.0:
			var a = (1.0 - c / 35.0) * 0.30
			for i in 5: draw_rect(Rect2(i * 9, i * 9, 1280 - i * 18, 720 - i * 18), Color(0.72, 0.88, 1.0, a * (1.0 - i * 0.18)), false, 10.0)
	for i in 5:
		draw_rect(Rect2(x + i * 31, y + 6, 28, 23), Color(0.03, 0.07, 0.09, 0.72))
		draw_rect(Rect2(x + i * 31, y + 6, 28, 2), Color(B.INK[i]))
		txt(str(d.bolsa[i]), x + i * 31, y + 25, 15, PAPEL if d.bolsa[i] else Color(PAPEL, 0.4), 1, 28)
	if d.sen[p.slot] > 0: txt("G   Señuelo  ×%d" % d.sen[p.slot], x, y + 48, 14, AMB)
func fabricar():
	var d = t.d
	var r = Rect2(390, 178, 500, 338)
	draw_rect(r, Color("07141cf2")); draw_rect(Rect2(r.position, Vector2(500, 3)), CEL)
	txt("MOCHILA DEL GRUPO", 414, 212, 21, PAPEL)
	txt("B   Cerrar", 790, 211, 14, Color(CEL, 0.8), 2, 80)
	for i in 5:
		txt(B.NOMBRE[i], 414 + i * 94, 242, 14, Color(B.INK[i])); txt(str(d.bolsa[i]), 414 + i * 94, 264, 20, PAPEL)
	for i in 5:
		var q = t.RECETAS[i]; var y = 284.0 + i * 45
		var puede = true; var pide = []
		for k in 5:
			if q[1][k] > 0: pide.append("%d %s" % [q[1][k], B.NOMBRE[k].to_lower()])
			if d.bolsa[k] < q[1][k]: puede = false
		draw_rect(Rect2(408, y, 464, 40), Color("12303c") if puede else Color("0c1c24"))
		txt(str(i + 1), 420, y + 27, 21, CEL if puede else Color("5b7078"))
		txt(q[0], 450, y + 18, 17, PAPEL if puede else Color("8a9a9e"))
		txt(q[2], 450, y + 34, 12, Color("b8c8c8") if puede else Color("66787c"))
		txt("  +  ".join(pide), 660, y + 26, 14, AMB if puede else Color("7a6a58"), 2, 200)
func comandante():
	var a = habla
	var r = Rect2(30, 300, 108, 126)
	draw_rect(r.grow(3), Color(0.02, 0.06, 0.08, 0.85 * a))
	if retrato: draw_texture_rect(retrato, r, false, Color(0.78, 0.95, 1.0, a))
	for i in 21: draw_rect(Rect2(r.position.x, r.position.y + i * 6 + fmod(g.stage_time * 22, 6), 108, 1), Color(0, 0.1, 0.14, 0.35 * a))
	marco(r.grow(4), Color(CEL, a), 12)
	txt("COMANDANTE", 30, 446, 14, Color(CEL, a)); txt("CONSEJO", 30, 462, 11, Color(PAPEL, 0.6 * a))
func falla():
	var f = g.stage_time - t.d.falla
	if f < -0.4 or f > 1.9: return
	var k = 1.0 if f > 0.0 and f < 1.5 else 0.5
	for i in 16:
		var y = randf() * 720; var h = randf_range(1, 16)
		draw_rect(Rect2(0, y, 1280, h), Color([CEL, ROJO, Color.WHITE, Color.BLACK][i % 4], randf_range(0.03, 0.20) * k))
	for i in 5: draw_rect(Rect2(randf() * 1200, randf() * 700, randf_range(30, 200), randf_range(3, 24)), Color(1, 1, 1, 0.10 * k))
	txt("SIN SEÑAL" if f < 0.0 or f > 1.5 else "CORRIGIENDO IMAGEN", 0, 200, 22, Color(PAPEL, 0.9), 1, 1280)
func final():
	var d = t.d
	draw_rect(Rect2(0, 0, 1280, 720), Color("04090df5"))
	draw_rect(Rect2(140, 96, 4, 520), CEL)
	txt("EL ÚLTIMO TREN     /     NIVEL 1 COMPLETO", 172, 122, 16, CEL)
	txt("BOSQUE ROJO", 168, 190, 66, PAPEL)
	txt("INFORME AL CONSEJO", 172, 250, 15, AMB)
	var filas = [["Amenazas eliminadas", "%02d" % d.bajas], ["Escaparon", "%02d" % d.libres], ["Primer contacto", "Eliminado" if d.contacto == 1 else "Lo dejaron ir"], ["Baliza", "Apagada sin que los vieran" if d.sigilo else "Apagada bajo alarma"], ["Tiempo", "%d:%02d" % [int(d.t) / 60, int(d.t) % 60]]]
	for i in filas.size():
		txt(filas[i][0], 172, 296 + i * 42, 21, Color("b9c8cb")); txt(filas[i][1], 470, 296 + i * 42, 24, PAPEL)
		draw_rect(Rect2(172, 307 + i * 42, 560, 1), Color(CEL, 0.18))
	var fin = "«Buen trabajo. Un mundo menos que temer. Próxima parada: la carretera.»" if d.bajas > 3 else "«Dejaron a muchas con vida. Eso nos va a costar caro. Próxima parada: la carretera.»"
	txt(fin, 172, 532, 21, PAPEL); txt("COMANDANTE", 172, 558, 14, CEL)
	txt("Enter   ·   Volver al inicio", 172, 612, 18, AMB)
	if retrato: draw_texture_rect(retrato, Rect2(900, 150, 250, 292), false, Color(0.75, 0.93, 1.0)); marco(Rect2(894, 144, 262, 304), CEL, 22)
