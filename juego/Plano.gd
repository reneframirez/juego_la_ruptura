extends Control
var game
var center = Vector2(640, 354)
var ratio = 4.0
var offset = 0.0
const GOLD = Color("ffbf60")
const WHITE = Color("f8fff7")
const CYAN = Color("6bdcd7")
const BLUE = Color("80b8ed")
const PINK = Color("f790bb")
func at(pos):
	return center + Vector2(pos.x, pos.z - offset) * ratio
func words(txt, where, size, color):
	draw_string(ThemeDB.fallback_font, where, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
func _draw():
	var g = game
	if not g or not is_instance_valid(g.arena) or not g.peers.has(g.local_id) or g.phase not in [1, 2, 5, 7, 8, 9]: return
	var me = g.peers[g.local_id]
	if g.phase == 7:
		g.wild.view.chart(self, me)
		return
	if g.duel.enabled or g.phase in [8, 9]:
		bridge(g, me)
		return
	var forest = g.phase == 1
	var metro = g.phase == 2
	offset = 41.5 if metro else 0.0
	ratio = 2.98 if forest else (3.82 if metro else 1.75)
	draw_rect(Rect2(0, 0, 1280, 720), Color("040e15ba"))
	draw_rect(Rect2(159, 50, 962, 620), Color("081a22f6"))
	draw_rect(Rect2(159, 50, 962, 3), GOLD)
	var size_world = Vector2(110, 180) if forest else (Vector2(24, 138) if metro else Vector2(300, 300))
	var area = Rect2(center - size_world * ratio * 0.5, size_world * ratio)
	draw_rect(area, Color("18392e") if forest else Color("142935"))
	if metro:
		for j in 2:
			var q = g.arena.CACHE22[j]
			var mid = at(Vector3(-23.5 if j == 0 else 23.5, 0, q.z))
			draw_rect(Rect2(mid - Vector2(11.5, 15) * ratio, Vector2(23, 30) * ratio), Color("21414c" if j == 0 else "483930"))
	for i in range(-150, 151, 10):
		if abs(i) < size_world.x * 0.5:
			draw_line(Vector2(center.x + i * ratio, area.position.y), Vector2(center.x + i * ratio, area.end.y), Color("aecac515"))
		if abs(i) < size_world.y * 0.5:
			draw_line(Vector2(area.position.x, center.y + i * ratio), Vector2(area.end.x, center.y + i * ratio), Color("aecac515"))
	if forest:
		var river = PackedVector2Array()
		var path = PackedVector2Array()
		for x in range(-54, 55):
			river.append(at(Vector3(x, 0, g.arena.curso(x))))
		for z in range(-80, 84): path.append(at(Vector3(2.5 * sin(z * 0.085), 0, z)))
		draw_polyline(river, Color("488791"), 9, true)
		draw_polyline(path, Color("b59462"), 4, true)
		for q in g.arena.REFUGIOS:
			draw_rect(Rect2(at(q) - Vector2(12, 10), Vector2(24, 20)), Color("77523d"))
	elif not metro:
		for i in [-1, 1]:
			draw_line(center + Vector2(i * 91, -220), center + Vector2(i * 91, 220), Color("64e6f444") if i < 0 else Color("ff69c755"), 2)
		draw_circle(center, (3.4 if g.duel.enabled else 6.0) * ratio, Color("feab4844"))
		draw_arc(center, (3.4 if g.duel.enabled else 6.0) * ratio, 0, TAU, 48, GOLD, 2, true)
	for obj in g.arena.get_children():
		if not obj is StaticBody3D or obj.collision_layer != 5: continue
		var shape = obj.get_child(0).shape
		if not shape is BoxShape3D or shape.size.x > 70 or shape.size.z > 145: continue
		if metro and (obj.has_meta("roof") or obj.position.y < 0 or obj.position.y - shape.size.y * 0.5 > 3.0): continue
		var wh = Vector2(shape.size.x, shape.size.z) * ratio
		var node = at(obj.position)
		if not metro and not area.has_point(node): continue
		if forest and wh.length() < 4:
			draw_circle(node, 2.3, Color("365746"))
		else: draw_rect(Rect2(node - wh * 0.5, wh), Color("769c95") if forest else (Color("97b6c7") if node.x < 640 else Color("9f889f")))
	if metro:
		for j in 2:
			var pos22 = at(g.arena.CACHE22[j])
			draw_circle(pos22, 4.0, GOLD)
			words("Taller" if j == 0 else "Farmacia", pos22 + Vector2(-64 if j == 0 else 11, 4), 15, GOLD)

	if not forest and not metro:
		for j in 2:
			var post = at(g.ZONES[j + 1])
			var col = GOLD if g.ownership[j] < 0 else (CYAN if g.ownership[j] == 0 else Color("ff8754"))
			draw_circle(post, 21, Color(col, 0.24))
			draw_arc(post, 21, 0, TAU, 30, col, 2)
			words("X" if j == 0 else "C", post + Vector2(-6, 6), 17, WHITE)
		words("Z", center + Vector2(-5, 6), 17, WHITE)
		for m in g.mobs.values():
			if m.team == g.team[g.slot] and m.dead <= 0: draw_circle(at(m.body.position), 3, CYAN)
	var locations = g.locations(g.slot)
	for j in locations.size():
		var spot = at(locations[j])
		if metro:
			var col = CYAN if j >= 3 else (GOLD if j > 1 or not g.flags & (1 << j) else BLUE)
			draw_circle(spot, 5, col)
			words(g.labels()[j], spot + Vector2(16 if spot.x > 640 else -132, 6), 15, col)
		elif forest and j >= 8:
			if me.loot & (1 << j): continue
			var num = g.ARMORY[j - 8]
			draw_circle(spot, 9, GOLD)
			words(str(num + 1), spot + Vector2(-4, 5), 14, Color("192731"))
		elif forest and j <= 3:
			var col = GOLD if j == g.number() else Color("79918c")
			draw_circle(spot, 10, Color("0c1f22"))
			draw_arc(spot, 10, 0, TAU, 28, col, 1.5, true)
			words(str(j + 1) if j < 3 else "P", spot + Vector2(-4, 5), 14, col)
		elif not me.loot & (1 << j):
			draw_rect(Rect2(spot - Vector2(6, 6), Vector2(12, 12)), Color("11333a"))
			draw_line(spot - Vector2(5, 0), spot + Vector2(5, 0), CYAN, 3)
			draw_line(spot - Vector2(0, 5), spot + Vector2(0, 5), CYAN, 3)
	if forest:
		for j in range(1, 6): words(str(j + 1) + "   " + g.TYPE[j], Vector2(926, 356 + j * 22), 15, GOLD)
		for j in 5:
			var q = at(g.expedition.SITES[j])
			var c = Color("709489") if me.loot & (1 << (22 + j)) else CYAN
			draw_circle(q, 10, Color("08161c"))
			draw_arc(q, 10, 0, TAU, 16, c, 1.6, true)
			var key = g.arsenal.KEYCAP[6 + j]
			words(key, q + Vector2(-4, 5), 14, c)
			words(key + "   " + g.expedition.SHORT[j] + "   /   " + g.TYPE[j + 6], Vector2(926, 495 + j * 21), 14, c)
	if forest and (me.loot & (1 << 15)) == 0:
		var radio = at(g.site10())
		draw_arc(radio, 8, 0, TAU, 18, BLUE, 2, true)
		words("R", radio + Vector2(-4, 5), 13, WHITE)
		words("R   Radio de Vidal", Vector2(189, 519), 15, BLUE)
	if forest and not g.convoy:
		var spot = at(locations[4 + g.field_seed % 3])
		draw_arc(spot, 13, 0, TAU, 32, GOLD, 2)
		words("Convoy médico", Vector2(189, 431), 17, GOLD)
		words("Equipo para todos", Vector2(189, 456), 15, WHITE)
		words("Busca el + dorado", Vector2(189, 480), 15, WHITE)
		draw_line(spot - Vector2(5, 0), spot + Vector2(5, 0), GOLD, 3)
		draw_line(spot - Vector2(0, 5), spot + Vector2(0, 5), GOLD, 3)
	if forest and g.wave == 3:
		var mark = at(g.shard)
		draw_arc(mark, 9, 0, TAU, 4, GOLD, 3)
	for p in g.peers.values():
		if p.slot != g.slot and g.team[p.slot] == g.team[g.slot]:
			draw_circle(at(p.body.position), 5, BLUE)
	var pos = at(me.body.position)
	var pts = PackedVector2Array()
	for a in [Vector2(0, -12), Vector2(8, 8), Vector2(0, 5), Vector2(-8, 8)]:
		pts.append(pos + a.rotated(-g.yaw))
	draw_circle(pos, 12, Color("071721ba"))
	draw_colored_polygon(pts, WHITE)
	draw_rect(area, Color("86a99b88"), false, 1.5)
	words("N", Vector2(633, 79), 17, WHITE)
	words("VALLE GRIS", Vector2(188, 118), 22, WHITE)
	words("BOSQUE" if forest else ("ANDÉN 04" if metro else "CIUDADELA"), Vector2(188, 143), 15, GOLD)
	var info = ["1   Aserradero", "2   Vado del río", "3   Santuario", "P   Presa"] if forest else (["U   Linterna", "E   Usar relé", "Ctrl   Sigilo"] if metro else ["B + X   Oeste", "B + Z   Central", "C   Este", "V   Seguir", "H   Defender", "J   Reunir"])
	for j in info.size(): words(info[j], Vector2(188, 239 + j * 32), 17, GOLD if forest and g.number() == j else WHITE)
	words("REFERENCIAS", Vector2(928, 118), 16, GOLD)
	for j in 4: words(["▲   Tu posición", "●    Aliado", "+    Suministros", "◇   Fragmento" if forest else ("●    Objetivo" if metro else "○    Captura")][j], Vector2(928, 172 + j * 35), 17, [WHITE, BLUE, CYAN, GOLD][j])
	words("10 m", Vector2(189, 572), 15, WHITE)
	draw_line(Vector2(189, 584), Vector2(189 + ratio * 10, 584), WHITE, 3)
	words("Suelta M para cerrar    /    La partida continúa", Vector2(463, 651), 15, WHITE)

func bridge(g, me):
	offset = 0.0
	var front = g.maps25.propio
	var m = g.maps25.map
	ratio = minf(448.0 / m.w, 218.0 / m.h)
	var d = g.duel
	draw_rect(Rect2(0, 0, 1280, 720), Color("02070cd9"))
	draw_rect(Rect2(151, 33, 978, 654), Color("09151ffb"))
	draw_rect(Rect2(151, 33, 978, 3), GOLD)
	words(g.maps25.NAMES[g.maps25.current].to_upper(), Vector2(192, 81), 23, WHITE)
	if g.phase in [8, 9]:
		words("PATRULLA", Vector2(571, 78), 15, CYAN)
		words("RUTA", Vector2(751, 78), 15, GOLD)
	else:
		words(d.NAMES[0].to_upper(), Vector2(541, 78), 17, GOLD)
		words(d.NAMES[1].to_upper(), Vector2(733, 78), 17, CYAN)
	words(("CAP.   %02d" % g.ecos.chapter()) if g.phase == 8 else "NIVEL   01" if g.phase == 9 else ("BANDERA" if d.flag.rules else "RONDA   %02d" % d.round_id), Vector2(973, 78), 16, WHITE)
	var size = Vector2(m.w, m.h) * ratio
	var area = Rect2(center - size, size * 2.0)
	if front:
		draw_rect(area, Color(["33323f", "263b47", "172f3c", "423932", "242742", "263c34", "244251", "4a3a2c"][g.maps25.current]))
		for x in range(-int(m.w), int(m.w), 10):
			draw_line(at(Vector3(x, 0, -m.h)), at(Vector3(x, 0, m.h)), Color("bde4e91b"))
		for z in range(-int(m.h), int(m.h), 10):
			draw_line(at(Vector3(-m.w, 0, z)), at(Vector3(m.w, 0, z)), Color("bde4e91b"))
		for r in m.grid:
			var mid = at(Vector3(r[0], 0, r[2]))
			if r[7] == 4:
				draw_circle(mid, 2.3, Color("81a58e"))
			elif r[7] == 0 or r[7] == 3:
				var width = Vector2(maxf(0.64, r[3]), maxf(0.64, r[5])) * ratio
				var rect = Rect2(mid - width * 0.5, width)
				draw_rect(rect, Color("56b5b1" if r[7] == 3 else ("a3b1b5" if r[4] > 1.65 else "68838b")))
		for i in m.boards.size():
			if i >= g.crossing.hp.size() or g.crossing.hp[i] <= 0: continue
			var r = m.boards[i]
			var pos = at(Vector3(r[0], 0, r[2]))
			draw_line(pos + Vector2.UP * 5, pos - Vector2.UP * 5, Color("ff986c"), 3.0)
		for f in 2:
			var q = at(Vector3(m.spawn * (-1 if f == 0 else 1), 0.0, 0.0))
			draw_arc(q, 11.0, 0.0, TAU, 6, CYAN if not f else GOLD, 2.0)
	else:
		draw_rect(area, Color("243b49"))
		for lane in [-1, 1]:
			var top = at(Vector3(-90, 0, -45 if lane < 0 else 31))
			draw_rect(Rect2(top, Vector2(180, 14) * ratio), Color("5f4739" if lane < 0 else "124654"))
			for side in [-1, 1]:
				var q = at(Vector3(42.5 * side, 0, 13.5 * lane))
				draw_rect(Rect2(q - Vector2(10, 5) * ratio, Vector2(20, 10) * ratio), Color("4d5c60"))
				draw_line(q + Vector2(side * 10 * ratio, 0), q + Vector2(side * 27 * ratio, 0), Color("6e7878"), 9.0)
				for j in range(4):
					var x = q + Vector2(side * (13 + j * 3) * ratio, 0)
					draw_polyline(PackedVector2Array([x + Vector2(side * 4, -5), x, x + Vector2(side * 4, 5)]), WHITE, 1.3)
		for i in range(-80, 81, 10):
			draw_line(at(Vector3(i, 0, -45)), at(Vector3(i, 0, 45)), Color("bde4e91b"))
		for j in range(-40, 41, 10):
			draw_line(at(Vector3(-90, 0, j)), at(Vector3(90, 0, j)), Color("bde4e91b"))
		for row in g.arena.puente.grid:
			if row[7] != 0: continue
			var w = Vector2(maxf(1.0, row[3]), maxf(1.0, row[5])) * ratio
			var q = at(Vector3(row[0], 0, row[2]))
			draw_rect(Rect2(q - w * 0.5, w), Color("a6b6b2" if row[4] > 1.65 else "758989"))
		var below = PackedVector2Array()
		for coord in [Vector2(-28.4, 34), Vector2(-28.4, 27.85), Vector2(28.4, 27.85), Vector2(28.4, 34)]: below.append(at(Vector3(coord.x, 0, coord.y)))
		draw_polyline(below, Color("64ebd8"), 2.0)
		for s in [-1, 1]:
			for j in [-1, 1]:
				var lift = at(Vector3(s * 30.81, 0, j * 13.44))
				draw_circle(lift, 8, Color("183341"))
				words("↑", lift + Vector2(-5, 4), 14, GOLD)
	if g.sala.active and g.arena.via01:
		var v = g.arena.via01
		var left = at(Vector3(-v.x, 0, v.z))
		var right = at(Vector3(v.x, 0, v.z))
		draw_line(left, right, Color("08252d"), 12)
		draw_dashed_line(left, right, Color("81ffcb"), 3.5, 7)
		for t in [left, right]:
			draw_circle(t, 6, Color("85ffd9"))
			draw_circle(t, 3, Color("113942"))
	for e in d.smoke:
		if g.stage_time - e[1] > 0.01 and g.stage_time - e[1] < 7.0 and not g.war.enemy(e[2], g.slot):
			draw_circle(at(e[0]), ratio * 4.6, Color("dce3f697"))
	draw_rect(area, Color("a5cdd288"), false, 1.5)
	for row in [[m.lanes[0].to_upper(), 7 - m.h], [m.lanes[1].to_upper(), 9.5 if g.maps25.grande else 0.0], [m.lanes[2].to_upper(), m.h - 7]]:
		if g.maps25.grande and absf(absf(row[1]) - absf(m.z[1])) < 16.0: continue  # taparia el circulo de A o B
		var q = at(Vector3(0, 0, row[1]))
		var w = ThemeDB.fallback_font.get_string_size(row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_rect(Rect2(q - Vector2(9 + w * 0.5, 12), Vector2(w + 18, 24)), Color("050d13e5"))
		words(row[0], q + Vector2(-w * 0.5, 5), 13, WHITE)
	if g.phase == 8:
		g.ecos.chart(self, me)
		return
	if g.phase == 9:
		g.tren.plano(self, me)
		return
	for row in [["ARCA", 192], ["RUPTURA", 1007]]:
		words(row[0], Vector2(row[1], 118), 15, CYAN if row[1] < 500 else GOLD)
	for i in 2:
		var q = at(d.SITES[i])
		var ink = Color("ff593e") if d.armed == i else (GOLD if i == 0 else CYAN)
		draw_circle(q, 18, Color("09151f"))
		draw_arc(q, 18, 0, TAU, 40, ink, 2.3, true)
		if (g.last24.active and i == g.last24.site) or (not g.last24.active and (d.orders[g.team[g.slot]] == i or d.armed == i)): draw_arc(q, 24.0, 0, TAU, 4, ink, 2.5, true)
		words("A" if i == 0 else "B", q + Vector2(-7, 7), 20, ink)
	if g.rival.on:
		for i in 2:
			if g.sector.applied > 0 and g.sector.applied & (1 << i):
				draw_arc(at(d.SITES[i]), 29, 0, TAU, 28, Color("ff794e"), 3.0, true)
	if g.golpe.on:
		var bag = at(g.golpe.marker())
		draw_rect(Rect2(bag - Vector2(9, 7), Vector2(18, 14)), GOLD)
		words("MALETÍN" if g.golpe.owner < 0 or g.team[g.golpe.owner] == g.team[g.slot] else "ÚLTIMA SEÑAL", bag + Vector2(14, 5), 14, GOLD)
	if d.flag.rules:
		for i in 2:
			var q = at(d.flag.HOME[i])
			draw_arc(q, 13, 0, TAU, 32, Color(d.flag.INK[i]), 2.0)
			if i == g.team[g.slot] and d.flag.carrier[i] >= 0: continue
			var pos_flag = at(d.flag.where[i])
			draw_line(pos_flag, pos_flag - Vector2(0, 25), WHITE, 2.0)
			draw_rect(Rect2(pos_flag - Vector2(0, 25), Vector2(19, 12)), Color(d.flag.INK[i]))
	for ally in g.peers.values():
		if g.war.enemy(ally.slot, g.slot) or ally.dead > 0: continue
		var pos = at(ally.body.position)
		var pts = PackedVector2Array()
		for q in [Vector2(0, -13), Vector2(8, 9), Vector2(0, 5), Vector2(-8, 9)]: pts.append(pos + q.rotated(-g.yaw if ally == me else -ally.yaw))
		draw_circle(pos, 13, Color("071721ba"))
		draw_colored_polygon(pts, WHITE if ally == me else Color("86ff97"))
	words("Tú", Vector2(193, 612), 15, WHITE)
	if g.war.rule != 7: words("Compañero", Vector2(247, 612), 15, Color("86ff97"))
	if g.war.rule != 7: words("V   Marcar A       B   Marcar B", Vector2(405, 612), 15, WHITE)
	words("Z / X   Asomarse       G   Humo       Y   Granada", Vector2(686, 612), 15, WHITE)
	words("10 m", Vector2(1038, 612), 13, WHITE)
	draw_line(Vector2(1037, 621), Vector2(1037 + 10 * ratio, 621), WHITE, 2.0)
	var info = "CARGA EN   " + d.NAMES[d.armed].to_upper() if d.armed >= 0 else ("ATACAS   /   Activa A o B con E" if d.attack == g.team[g.slot] else "DEFIENDES   /   Vigila A y B")
	if g.war.rule >= 4: info = g.war.TITLES[g.war.rule] + "   /   " + g.maps25.nombre()
	if d.flag.rules: info = "Roba la bandera rival y vuelve a tu base"
	if g.last24.active: info = "Controla " + d.NAMES[g.last24.site] + " durante 7 segundos.   E   /   Rescatar"
	if g.golpe.on: info = "Planta el maletín en A o B.   Q   /   Pasar o soltar" if d.armed < 0 else "MALETÍN PLANTADO EN   " + d.NAMES[d.armed].to_upper()
	if g.sala.active and g.arena.via01:
		var via = g.arena.via01
		words("TRAZO VERDE     /     " + via.TITLES[via.i] + ("     ·     Pasarela elevada" if not via.i else "     ·     Acceso subterráneo por ambos extremos"), Vector2(192, 590), 15, Color("88ffce"))
	else: words("Turquesa   /   Rampa      ·      Naranja   /   Barrera rompible      ·      Hexágono   /   Salida" if front else "↑   Ascensor     ·     Trazo turquesa   /   Paso inferior     ·     P   /   Accionar", Vector2(192, 590), 15, CYAN)
	words(info, Vector2(192, 654), 16, GOLD)
	words("Suelta M para cerrar    /    La ronda continúa", Vector2(740, 654), 15, WHITE)
