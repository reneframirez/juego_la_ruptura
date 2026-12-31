extends Control

var game
var last_update = 0
var plate02
var arena02 = -1
func _draw():
	var g = game
	if not g or not g.duel.enabled or not g.peers.has(g.local_id): return
	var d = g.duel
	var center = Vector2(98, 52)
	var text = ThemeDB.fallback_font
	draw_rect(Rect2(0, 0, 196, 104), Color("05121edc"))
	var m = g.maps25.map
	var factor = minf(90.0 / m.w, 45.0 / m.h)
	var span = Vector2(m.w, m.h) * factor
	draw_rect(Rect2(center - span, span * 2.0), Color("304350a3"))
	if g.maps25.current:
		if arena02 != g.maps25.codigo() or not plate02:
			arena02 = g.maps25.codigo()
			var grid = Image.create(196, 104, false, Image.FORMAT_RGBA8)
			grid.fill(Color.TRANSPARENT)
			for r in m.grid:
				if r[7] != 0 and r[7] != 3: continue
				var sz = Vector2(maxf(1.0, r[3] * factor), maxf(1.0, r[5] * factor))
				var point = center + Vector2(r[0], r[2]) * factor - sz * 0.5
				grid.fill_rect(Rect2i(Vector2i(point.round()), Vector2i(sz.round())), Color("72a2a4" if r[7] == 3 else "627276"))
			plate02 = ImageTexture.create_from_image(grid)
		draw_texture(plate02, Vector2.ZERO)
	if g.sala.active and g.arena.via01:
		var v = g.arena.via01
		var q0 = center + Vector2(-v.x, v.z) * factor
		var q1 = center + Vector2(v.x, v.z) * factor
		draw_dashed_line(q0, q1, Color("76ffbd"), 1.5, 3.0)
		for pt in [q0, q1]: draw_circle(pt, 2.3, Color("88ffb6"))
	for i in 2:
		var col = Color("ffd183" if i == 0 else "74eaff")
		var q = center + Vector2(0, d.SITES[i].z) * factor
		if not g.maps25.current:
			draw_rect(Rect2(8, 7 + 76 * i, 180, 14), Color(col, 0.14))
			draw_rect(Rect2(8 + 157 * i, 45, 23, 14), Color("698494"))
			for j in [-1, 1]:
				draw_rect(Rect2(q + Vector2(j * 42 - 10, 0 if i == 0 else -10), Vector2(20, 10)), Color("627276"))
				draw_rect(Rect2(q + Vector2(j * 23 - 3, -5), Vector2(6, 10)), Color("627276"))
		draw_circle(q, 11, Color("bb3e26") if i == d.armed else Color("071018"))
		if (g.last24.active and i == g.last24.site) or (not g.last24.active and i == d.orders[g.team[g.slot]]): draw_arc(q, 12.0, 0, TAU, 24, col, 1.7, true)
		draw_string(text, q + Vector2(-5, 5), "A" if i == 0 else "B", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, col)
	if not g.maps25.current: draw_rect(Rect2(center - Vector2(4, 4), Vector2(8, 8)), Color("9b9186"))
	if g.rival.on:
		for j in 2:
			if g.sector.applied > 0 and g.sector.applied & (1 << j):
				draw_arc(center + Vector2(0, d.SITES[j].z) * factor, 10.0, 0, TAU, 14, Color("fa7250"), 2.0)
	if g.golpe.on:
		var bag = g.golpe.marker()
		var spot = center + Vector2(bag.x, bag.z) * factor
		draw_rect(Rect2(spot - Vector2(6, 5), Vector2(12, 10)), Color("051119"))
		draw_rect(Rect2(spot - Vector2(5, 4), Vector2(10, 8)), Color("ffbe60"))
	if d.flag.rules:
		for i in 2:
			var v = d.flag.where[i]
			if d.flag.carrier[i] >= 0 and i == g.team[g.slot]: v = d.flag.HOME[i]
			var q = center + Vector2(v.x, v.z) * factor
			draw_line(q + Vector2(0, 5), q - Vector2(0, 10), Color.WHITE, 1.6)
			draw_rect(Rect2(q - Vector2(0, 10), Vector2(9, 6)), Color(d.flag.INK[i]))
	var signal_data = g.squad.local_mark
	if g.squad.active(signal_data):
		var pos23 = center + Vector2(signal_data[1].x, signal_data[1].z) * factor
		draw_arc(pos23, 6.7, 0, TAU, 16, Color("ff7659" if signal_data[3] else "ffdf72"), 2.0, true)
	for p in g.peers.values():
		if p.dead > 0: continue
		if g.war.enemy(p.slot, g.slot):
			if g.sala.active and g.pulsa.scan(g.team[g.slot]) and p.protect <= 0.0:
				var ping = center + Vector2(p.body.position.x, p.body.position.z) * factor
				draw_circle(ping, 4.5, Color("381312"))
				draw_circle(ping, 3.2, Color("ff6e57"))
			continue
		var pt = p.body.position
		var q = center + Vector2(pt.x, pt.z) * factor
		if p.slot != g.slot:
			draw_circle(q, 5.0, Color("061721"))
			draw_circle(q, 3.75, Color("78ff8b"))
		else:
			var arrow = PackedVector2Array()
			for a in [Vector2(0, -8), Vector2(5, 5), Vector2(0, 3), Vector2(-5, 5)]: arrow.append(q + a.rotated(-g.yaw))
			draw_circle(q, 7.0, Color("030816c0"))
			draw_colored_polygon(arrow, Color.WHITE)
