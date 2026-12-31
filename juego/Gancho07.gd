extends RefCounted
# Gancho de la 0.7. El anfitrion decide; los invitados solo dibujan la cuerda.
const ACTO = 6
const ALCANCE = 22.0
const MINIMO = 3.2
const VELOCIDAD = 19.0
const DURACION = 1.35
const RECARGA = 6.0
const SOLTAR = 12.4
var g
var techo = 11.0
var cuerdas = { }
var panel
var texto
var barra
var ultimo = ""
func setup(game):
	g = game
	panel = ColorRect.new()
	panel.color = Color("071722c4")
	panel.position = Vector2(920, 640)
	panel.size = Vector2(124, 55)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.hud.add_child(panel)
	texto = g.ui.label(panel, "", 10, 5, 108, 36, 14, g.ui.PAPER, true)
	barra = ColorRect.new()
	barra.color = Color("78ded4")
	barra.position = Vector2(10, 47)
	barra.size = Vector2(104, 3)
	panel.add_child(barra)
	panel.hide()
func reiniciar(p):
	p.gancho = null
	p.gancho_borde = null
	p.gancho_paso = null
	p.gancho_listo = 0.0
	p.gancho_traba = 0.0
func disponible(p):
	# Solo competitivo: en campaña permitiria saltarse puertas y misiones
	if not g.duel.enabled or p.dead > 0 or p.act in [3, 5, ACTO] or p.stagger23 > 0: return false
	if g.war.rule == 8 or p.hold > 0.0: return false
	if g.golpe.on and g.golpe.owner == p.slot: return false
	if g.duel.flag.rules and p.slot in g.duel.flag.carrier: return false
	return g.stage_time >= p.get("gancho_listo", 0.0)
func dentro(q):
	var m = g.maps25.map
	return absf(q.x) < m.w - 0.6 and absf(q.z) < m.h - 0.6 and q.y < techo and q.y > -6.0
func ojo(p): return p.body.position + Vector3.UP * (0.99 if p.low else 1.55)
func buscar(p) -> Array:
	# Rayo central y una pequeña ayuda alrededor de la mira
	var base = Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, p.pitch)
	var src = ojo(p)
	for ayuda in [Vector2.ZERO, Vector2(0, -0.045), Vector2(0.04, 0), Vector2(-0.04, 0), Vector2(0, 0.045)]:
		var dir = (-base.z + base.x * ayuda.x + base.y * ayuda.y).normalized()
		var hit = g.trace_wall(src, src + dir * ALCANCE)
		if hit.is_empty() or hit.collider is CharacterBody3D: continue
		if hit.normal.y > 0.7 or not dentro(hit.position): continue
		if src.distance_to(hit.position) < MINIMO: continue
		var plano = Vector3(dir.x, 0, dir.z).normalized()
		var borde = null
		for alto in [0.7, 1.7, 2.8]:
			var arriba = hit.position + plano * 0.42 + Vector3.UP * alto
			var tapa = g.trace_wall(arriba, arriba - Vector3.UP * (alto + 0.1))
			if not tapa.is_empty() and tapa.normal.y > 0.85 and dentro(tapa.position) and cabe(p, tapa.position + plano * 0.3):
				borde = tapa.position + plano * 0.3
				break
		var paso = ruta(p, hit, borde) if borde != null else null
		return [hit.position + hit.normal * 0.06, borde if paso != null else null, paso]
	return []
func ruta(p, hit, borde):
	# Punto frente al muro desde el que el cuerpo sube y pasa sin chocar con aleros
	var fuera = Vector3(hit.normal.x, 0, hit.normal.z)
	if fuera.length_squared() < 0.01: return null
	fuera = fuera.normalized()
	var arriba = borde.y + 0.06
	for d in [0.55, 0.95, 1.4, 1.9, 2.5]:
		var pie = Vector3(hit.position.x, borde.y - 1.5, hit.position.z) + fuera * d
		if p.body.test_move(Transform3D(p.body.basis, pie), Vector3.UP * 1.56): continue
		var alto = Vector3(pie.x, arriba, pie.z)
		if p.body.test_move(Transform3D(p.body.basis, alto), Vector3(borde.x, arriba, borde.z) - alto): continue
		# El vuelo hasta ese punto tambien debe estar libre, salvo el roce con el suelo
		var desde = p.body.position + Vector3.UP * 0.12
		if p.body.test_move(Transform3D(p.body.basis, desde), pie + Vector3.UP * 0.5 - desde): continue
		return pie + Vector3.UP * 0.5
	return null
func cabe(p, pie):
	return not p.body.test_move(Transform3D(p.body.basis, pie + Vector3.UP * 0.07), Vector3.UP * 0.02)
func lanzar(p):
	if not disponible(p): return false
	var res = buscar(p)
	if res.is_empty(): return false
	p.act = ACTO
	p.duration = DURACION
	p.gancho = res[0]
	p.gancho_borde = res[1]
	p.gancho_paso = res[2]
	p.gancho_traba = 0.0
	p.gancho_listo = g.stage_time + RECARGA
	p.buffer = 0.0
	p.grace = 0.0
	p.protect = 0.0 if p.protect < 100.0 else p.protect
	p.loud = 0.45
	return true
func soltar(p, salto):
	p.act = 0
	p.duration = 0.0
	p.rest_move = 0.12
	p.gancho = null
	p.gancho_borde = null
	p.buffer = 0.0
	p.impulso = 0.3
	var v = p.body.velocity
	var h = Vector2(v.x, v.z).limit_length(SOLTAR)
	p.body.velocity = Vector3(h.x, clampf(v.y, -3.0, 5.0) + (3.4 if salto else 0.0), h.y)
	p.gancho_listo = g.stage_time + RECARGA
func subir(p):
	# Ultimo tramo: usa la misma animacion y las mismas reglas que trepar
	p.act = 3
	p.climb_span = 0.36
	p.duration = 0.36
	p.rest_move = 0.42
	p.climb_start = p.body.position
	p.climb_end = p.gancho_borde + Vector3.UP * 0.06
	p.body.velocity = Vector3.ZERO
	p.gancho = null
	p.gancho_borde = null
	p.gancho_listo = g.stage_time + RECARGA
func avanzar(p, dt):
	var b = p.body
	if p.get("gancho") == null:
		p.act = 0
		return
	var meta = p.gancho
	if p.gancho_borde != null: meta = p.gancho_paso + Vector3.UP * 1.05
	var tramo = meta - (b.position + Vector3.UP * 1.05)
	var cerca = tramo.length()
	if p.gancho_borde != null:
		if b.position.distance_to(p.gancho_paso) < 0.4:
			subir(p)
			return
	if p.buffer > 0.0 and p.duration < DURACION - 0.08:
		soltar(p, true)
		return
	if (cerca < 1.15 and p.gancho_borde == null) or p.duration <= dt or g.team.is_empty():
		soltar(p, false)
		return
	b.velocity = b.velocity.move_toward(tramo.normalized() * VELOCIDAD, 118.0 * dt)
	var previo = b.position
	b.move_and_slide()
	p.air = true
	p.gancho_traba = p.gancho_traba + dt if b.position.distance_to(previo) < VELOCIDAD * dt * 0.22 else 0.0
	if p.gancho_traba > 0.13: soltar(p, false)
func fila(p):
	return [p.get("gancho"), maxf(0.0, p.get("gancho_listo", 0.0) - g.stage_time)]
func leer(p, x):
	p.gancho = x[0]
	p.gancho_listo = g.stage_time + x[1]
func cuerda(id):
	if cuerdas.has(id) and is_instance_valid(cuerdas[id]): return cuerdas[id]
	var m = MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = Vector3(0.022, 0.022, 1.0)
	m.material_override = StandardMaterial3D.new()
	m.material_override.albedo_color = Color("2b3136")
	m.material_override.roughness = 0.7
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(m)
	cuerdas[id] = m
	return m
func dibujar(p):
	for id in cuerdas.keys():
		if not g.peers.has(id):
			if is_instance_valid(cuerdas[id]): cuerdas[id].queue_free()
			cuerdas.erase(id)
	for id in g.peers:
		var o = g.peers[id]
		var fin = o.get("gancho")
		var activa = fin != null and o.act == ACTO and o.dead <= 0
		if activa != o.get("gancho_vis", false):
			o.gancho_vis = activa
			if activa:
				if id == g.local_id: g.play("edge", -12)
				else: g.cue("edge", o.body.position, -14.0)
				g.effects27.impact(fin, (o.body.position - fin).normalized(), "steel", g.quality.active)
			elif cuerdas.has(id): cuerdas[id].hide()
		if not activa: continue
		var m = cuerda(id)
		var ini
		if id == g.local_id: ini = g.cam.global_transform * Vector3(-0.24, -0.3, -0.5)
		else: ini = o.body.position + Vector3.UP * 1.25
		var d = fin - ini
		m.visible = d.length() > 0.2
		if m.visible:
			m.global_position = ini + d * 0.5
			m.look_at(fin, Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.RIGHT)
			var fino = 0.32 if id == g.local_id else 1.0
			m.scale = Vector3(fino, fino, d.length())
	panel.visible = g.duel.enabled and g.war.rule != 8 and p.dead <= 0 and g.duel.phase < g.duel.CORTE and not g.ui.tab.visible and not g.ui.plano.visible
	if not panel.visible: return
	var falta = p.get("gancho_listo", 0.0) - g.stage_time
	var carga = (g.golpe.on and g.golpe.owner == p.slot) or (g.duel.flag.rules and p.slot in g.duel.flag.carrier)
	var t = "GANCHO\nCon carga: no" if carga else ("T    GANCHO\nListo" if falta <= 0 else "GANCHO\n%d s" % ceili(falta))
	if t != ultimo: texto.text = t; ultimo = t
	barra.size.x = 104.0 * clampf(1.0 - falta / RECARGA, 0.0, 1.0)
	barra.color = Color("78ded4" if falta <= 0 and not carga else "ffb15b")
func limpiar():
	for m in cuerdas.values():
		if is_instance_valid(m): m.queue_free()
	cuerdas.clear()
	if panel: panel.hide()
