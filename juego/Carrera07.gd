extends RefCounted
# Carrera de armas: individual. Cada baja cambia el arma; gana quien complete las 11.
const ORDEN = [3, 1, 5, 9, 2, 6, 7, 8, 4, 10, 0]
const META = 11
var g
var on = false
var nivel = []
var ultimo = -1
func setup(game):
	g = game
func empezar(activa):
	on = activa
	nivel = g.fill01(0)
	ultimo = -1
func arma(n): return ORDEN[mini(nivel[n], META - 1)] if n < nivel.size() else ORDEN[0]
func dar(p, llena = true):
	var w = arma(p.slot)
	g.duel.main[p.slot] = w
	p.unlock = 1 << w
	p.weapon = w
	p.load = 0.0
	p.esp_cola = 0
	p.stock[w] = g.CAP[w] * 6
	if llena:
		p.mags[w] = g.CAP[w]
		p.delay = maxf(p.delay, 0.22)
		p.heat = 0.0
		p.trigger_window = 0.0
func baja(a, b, filo):
	if not on or a == b: return
	nivel[a.slot] = mini(META, nivel[a.slot] + 1)
	if filo and nivel[b.slot] > 0:
		# El filo humilla: el rival retrocede un arma
		nivel[b.slot] -= 1
		g.duel.main[b.slot] = arma(b.slot)
		var id = g.roster.find_key(b.slot)
		if id != null and id > 0: g.inform(id, "Te bajaron con el filo   /   Retrocedes un arma")
	if nivel[a.slot] < META: dar(a)
func paso(p):
	if p.dead > 0: return
	if p.weapon != arma(p.slot): dar(p)
	elif p.stock[p.weapon] < g.CAP[p.weapon] * 2: p.stock[p.weapon] = g.CAP[p.weapon] * 6
func puntos():
	# Marca a cada plaza ocupada; las vacias no compiten
	var t = g.fill01(-1)
	for p in g.peers.values(): t[p.slot] = nivel[p.slot]
	return t
func sitios():
	var m = g.maps25.map
	var r = []
	for x in [-0.86, 0.86, -0.43, 0.43, 0.0]:
		for z in [-0.62, 0.62]:
			var q = g.arena.free_place(Vector3(x * m.spawn, 0, z * m.h * 0.92)) - Vector3.UP * 0.98
			r.append(q)
	return r
func inicio(n):
	return sitios()[n % 10]
func reaparecer(p):
	var mejor = null
	var alto = -INF
	for q in sitios():
		var nota = 90.0
		for o in g.peers.values():
			if o == p or o.dead > 0: continue
			var d = q.distance_to(o.body.position)
			nota = minf(nota, d - (18.0 if g.clear(q + Vector3.UP * 1.4, o.body.position + Vector3.UP * 1.4) else 0.0))
		nota += randf() * 4.0
		if nota > alto: alto = nota; mejor = q
	return mejor
func tabla():
	var filas = g.peers.values()
	filas.sort_custom(func(a, b): return nivel[a.slot] > nivel[b.slot] if nivel[a.slot] != nivel[b.slot] else (a.kills > b.kills if a.kills != b.kills else a.slot < b.slot))
	return filas
func hud(p, reloj):
	var d = g.duel
	var u = g.ui
	var n = nivel[p.slot]
	var lider = tabla()[0]
	d.sight.text = "TÚ  %d/11      %s      LÍDER  %d/11" % [mini(n + 1, 11), reloj, mini(nivel[lider.slot] + 1, 11)]
	u.title.text = "CARRERA DE ARMAS"
	u.score.text = "%d bajas   ·   %d caídas" % [p.kills, d.downs[p.slot]]
	if d.phase == 0:
		u.subtitle.text = "Todos contra todos. Cada baja te cambia el arma. Gana quien complete las 11."
		u.task.text = "Empiezas con   " + g.TYPE[ORDEN[0]] + "     /     Con el filo (F) haces retroceder al rival"
	if d.phase == d.FINAL:
		# El ganador ya sale en la tabla final
		d.result.text = "FIN DE LA CARRERA"
		u.notice.text = ""
	elif d.is_live() and u.tab.visible: u.notice.text = ""
	if d.is_live():
		d.result.text = "ÚLTIMA ARMA   /   UNA BAJA PARA GANAR" if n >= META - 1 else "SIGUIENTE   /   " + g.TYPE[ORDEN[n + 1]].to_upper()
		if n != ultimo and ultimo >= 0 and n < META:
			g.tell(("Arma %d de 11   /   " % (n + 1)) + g.TYPE[ORDEN[n]], 1.6)
			g.play("toma27" if n > ultimo else "down", -9)
		ultimo = n
		if p.dead > 0: u.task.text = "Vuelves con   " + g.TYPE[arma(p.slot)]
