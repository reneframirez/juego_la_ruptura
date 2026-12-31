extends RefCounted
# Armas de la 0.7 en competitivo: papel de cada una y disparos especiales.
#   0 Pistola 1 Fusil 2 Escopeta 3 Subfusil 4 Precision 5 Ametralladora
#   6 Semiauto 7 Dos caños 8 Magnum 9 Silenciado 10 Cerrojo
const DANO = [38, 36, 17, 26, 98, 39, 51, 21, 75, 24, 114]
const DANO_LEJOS = [30, 33, 8, 18, 98, 35, 51, 7, 58, 15, 114]
const TRAMO = [20.0, 38.0, 14.0, 20.0, 999.0, 42.0, 999.0, 12.0, 24.0, 20.0, 999.0]
const CABEZA = [93, 108, 32, 68, 169, 97, 123, 27, 150, 63, 185]
# Rapidez al moverse con cada arma en la mano
const PESO = [1.05, 1.0, 1.0, 1.05, 0.96, 0.92, 0.98, 1.02, 1.03, 1.05, 0.95]
# Dispersion por correr y por estar en el aire: menor que en la 0.6.1
const CORRER = [0.006, 0.008, 0.007, 0.0028, 0.024, 0.012, 0.011, 0.01, 0.007, 0.003, 0.034]
const AIRE = [0.018, 0.024, 0.016, 0.015, 0.034, 0.03, 0.026, 0.016, 0.02, 0.015, 0.034]
# arma: [nombre, balas que gasta, recarga en segundos]
const ESPECIAL = { 2: ["Bala única", 2, 5.0], 7: ["Impulso", 2, 4.0], 8: ["Abanico", 4, 6.0], 10: ["Perforante", 1, 7.0] }
var g
var panel
var texto
var barra
var ultimo = ""
var usos_bot = 0
func setup(game):
	g = game
	panel = ColorRect.new()
	panel.color = Color("071722c4")
	panel.position = Vector2(788, 640)
	panel.size = Vector2(124, 55)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.hud.add_child(panel)
	texto = g.ui.label(panel, "", 10, 5, 110, 36, 14, g.ui.PAPER, true)
	barra = ColorRect.new()
	barra.position = Vector2(10, 47)
	barra.size = Vector2(104, 3)
	panel.add_child(barra)
	panel.hide()
func reiniciar(p):
	p.esp = -1
	p.esp_cola = 0
	p.esp_listo = 0.0
func dano(w, d, cabeza):
	return CABEZA[w] if cabeza else (DANO[w] if d < TRAMO[w] else DANO_LEJOS[w])
func dano_unica(d, cabeza):
	return 160 if cabeza else (100 if d < 45.0 else 80)
func lanzar(id, p):
	var w = p.weapon
	if not g.duel.enabled or not ESPECIAL.has(w) or p.dead > 0 or p.load > 0 or p.delay > 0.03: return false
	if p.act in [3, 5] or p.stagger23 > 0 or p.esp_cola > 0 or g.war.rule == 8: return false
	if g.stage_time < p.get("esp_listo", 0.0) or p.mags[w] < ESPECIAL[w][1]: return false
	p.esp_listo = g.stage_time + ESPECIAL[w][2]
	p.protect = 0.0 if p.protect < 100.0 else p.protect
	if w == 8:
		p.esp_cola = 4
		return true
	tirar(id, p, w)
	if w == 2:
		p.mags[w] -= 1
		p.delay = 0.75
	elif w == 7:
		p.mags[w] -= 1
		p.delay = 0.5
		# El retroceso empuja al lado contrario de la mira: sirve para saltar mas alto o escapar
		var atras = Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, p.pitch) * Vector3.BACK
		var v = p.body.velocity + atras * 13.0
		var h = Vector2(v.x, v.z).limit_length(13.4)
		p.body.velocity = Vector3(h.x, clampf(maxf(v.y, 3.6), 3.6, 11.0), h.y)
		p.impulso = 0.5
		p.grace = 0.0
		p.grace_step = 0.0
		if p.act != 0:
			p.act = 0
			p.gancho = null
	return true
func tirar(id, p, modo):
	p.esp = modo
	p.shot_angle = Vector2(p.yaw, p.pitch)
	p.request09 = 0
	g.fire_weapon(id, p, false)
	p.esp = -1
func avanzar(id, p):
	if p.get("esp_cola", 0) <= 0: return
	p.shoot = false
	p.trigger_window = 0.0
	if p.weapon != 8 or p.mags[8] <= 0 or p.load > 0:
		p.esp_cola = 0
		return
	if p.delay > 0.0: return
	p.esp_cola -= 1
	tirar(id, p, 8)
	p.delay = 0.085 if p.esp_cola > 0 else 0.4
func bot(id, p, a, lejos):
	# Los bots de nivel normal o mas lo usan donde conviene
	if a.rank27 < 2 or not ESPECIAL.has(p.weapon) or g.stage_time < a.get("esp07", 0.0): return
	var w = p.weapon
	if (w == 2 and lejos > 13.0 and lejos < 34.0) or (w == 8 and lejos < 13.0) or (w == 10 and lejos > 12.0):
		if lanzar(id, p):
			a.esp07 = g.stage_time + randf_range(7.0, 13.0)
			usos_bot += 1
func fila(p): return maxf(0.0, p.get("esp_listo", 0.0) - g.stage_time)
func leer(p, x): p.esp_listo = g.stage_time + x
func dibujar(p):
	var w = p.weapon
	panel.visible = g.duel.enabled and ESPECIAL.has(w) and g.war.rule != 8 and p.dead <= 0 and g.duel.phase < g.duel.CORTE and not g.ui.tab.visible and not g.ui.plano.visible
	if not panel.visible: return
	var info = ESPECIAL[w]
	var falta = p.get("esp_listo", 0.0) - g.stage_time
	var balas = p.mags[w] >= info[1]
	var tecla = "Clic central" if g.rival.on else "Q"
	var t = info[0].to_upper() + "\n" + (("%d s" % ceili(falta)) if falta > 0 else ((tecla + "   Listo") if balas else "Faltan balas"))
	if t != ultimo: texto.text = t; ultimo = t
	barra.size.x = 104.0 * clampf(1.0 - falta / info[2], 0.0, 1.0)
	barra.color = Color("ffcd72" if falta <= 0 and balas else "ffb15b")
