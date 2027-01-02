extends RefCounted
# El Ultimo Tren: historia y supervivencia en un solo modo, de 1 a 4. Nivel 1: Bosque Rojo.
# El anfitrion manda; todo lo que los demas necesitan viaja en d.
const Bosque = preload("res://Bosque13.gd")
const ETAPAS = ["La llegada", "Primer contacto", "La mina", "El puente", "El campamento", "La salida"]
const P_PANEL = Vector3(-103.4, 0, 0)
const P_TORNO = Vector3(5.6, 0, -85.8)
const NACE = [Vector3(-105, 0, 3), Vector3(-101, 0, 9), Vector3(-36, 0, -14), Vector3(3, 0, -62), Vector3(3, 0, 50), Vector3(6, 0, 70)]
# nombre, [madera, tela, chatarra, hierba, comida], explicacion
const RECETAS = [["Botiquín", [0, 2, 0, 1, 0], "Cura 100 y levanta a un caído"], ["Munición", [0, 0, 2, 0, 0], "48 de fusil, 24 de pistola, 8 cartuchos"], ["Señuelo", [0, 1, 1, 0, 0], "G para lanzarlo: van a mirar el ruido"], ["Fogata", [3, 0, 0, 0, 0], "Da calor y guarda el lugar"], ["Comer", [0, 0, 0, 0, 1], "+45 de salud y algo de calor"]]
const GUIA = [
	"Acércate al panel celeste junto al tren y calibra el visor.",
	"Sigue la señal hacia el este. Junta lo que encuentres: de noche hará frío.",
	"", "Cruza el río. El visor marca una señal en el puente.",
	"Agáchate con Ctrl y rodéalos. Apaga la baliza con la carga que trajiste de la mina.",
	"Vuelve al andén este y enciende la bengala para llamar al tren."]
var g
var u
var b
var visor
var activo = false
var active:
	get: return activo
var d = {}
var menu
var lan = false
var plan
var seguir
var usa = {}          # quien mantiene E
var ia = 0.0
var id_mob = 30100
var ruta = []
var ruta_eta = 0.0
var mochila = false   # panel de fabricar abierto
var pulso = -99.0
var visto = {}
var mantiene = false
var noche = 0.0
var niebla = 0.0
var sonidos = {}
var claro = null      # valores de luz del mapa antes de oscurecer
var fantasma = false
func setup(juego):
	g = juego
	u = g.ui
	visor = preload("res://Visor13.gd").new()
	visor.t = self
	u.hud.add_child(visor)
	visor.hide()
	menu = u.panel(u.menu, Vector2.ZERO, Vector2(1280, 720), Color("02080cee"))
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	var c = u.panel(menu, Vector2(84, 66), Vector2(1112, 591), Color("0a1b25"))
	var foto = TextureRect.new()
	foto.texture = load("res://tren13/portada.res") if ResourceLoader.exists("res://tren13/portada.res") else load("res://frentes/foto5.jpg")
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	foto.size = Vector2(1112, 591)
	c.add_child(foto)
	u.panel(c, Vector2.ZERO, Vector2(610, 591), Color("07131bE6"))
	u.panel(c, Vector2.ZERO, Vector2(1112, 3), Color("7fe8ff"))
	plan = u.label(c, "", 42, 28, 540, 35, 15, Color("7fe8ff"), true)
	var t = u.label(c, "EL ÚLTIMO TREN", 40, 58, 560, 77, 58, u.PAPER, true)
	t.add_theme_font_override("font", preload("res://OpenSans-CondBold.ttf"))
	var l = u.label(c, "Nivel 1   ·   Bosque Rojo\n\nEl Consejo los envió a detener una amenaza\nantes de que cruce a nuestro mundo.\nEl visor les dirá qué hacer.\n\nExploren, junten materiales, fabriquen,\naguanten el frío y vuelvan al tren.", 43, 150, 520, 230, 19, u.GRAY, false)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(530, 230)
	seguir = u.button(c, "Continuar", 42, 410, 420, func(): empezar(true), true)
	u.button(c, "Empezar desde el principio    ›", 42, 470, 420, func(): empezar(false))
	u.button(c, "‹   Volver", 42, 530, 156, menu.hide)
	menu.hide()
func abrir(en_red):
	lan = en_red
	plan.text = "HISTORIA Y SUPERVIVENCIA     /     " + ("LAN   ·   LOS DEMÁS ENTRAN POR «LAN COOPERATIVA»" if lan else "UN JUGADOR")
	var s = leer(lan)
	seguir.visible = not s.is_empty()
	if seguir.visible: seguir.text = "Continuar:  %d  ·  %s    ›" % [s.d.paso + 1, ETAPAS[s.d.paso]]
	menu.move_to_front()
	menu.show()
func nuevo():
	return {"n": 1, "paso": 0, "linea": "", "hasta": 0.0, "ev": 0, "bolsa": [1, 1, 1, 0, 1], "tomado": 0, "calor": [100.0, 100.0, 100.0, 100.0], "sen": [0, 0, 0, 0],
		"bajas": 0, "contacto": 0, "libres": 0, "alarma": false, "sigilo": true, "fuegos": [Vector3(-104.0, 0, -6.5)], "resp": NACE[0], "carro": 0.0, "motor": false, "esp": [3, 6], "haz": false,
		"puerta": 0.0, "peso": false, "torno": 0.0, "carga": false, "falla": -99.0, "niebla": Vector3(0, -99, 0), "corte": 0.0, "llama": -1.0, "tren": 0.0, "abordo": 0.0, "fin": false, "t": 0.0, "caidas": 0, "marca": Vector3(0, -99, 0)}
func empezar(continuar):
	if g.mode != "menu": return
	menu.hide()
	g.diary.active = false
	activo = true
	d = nuevo()
	usa.clear()
	g.settings.clear()
	var s = leer(lan) if continuar else {}
	if not s.is_empty():
		d.merge(s.d, true)
		g.settings = s.items
	if lan:
		g.start_host()
		if g.mode == "menu": apagar()
	else:
		g.mode = "solo"
		g.roster = {1: 0}
		partir()
func partir():
	d.n = g.roster.size()
	g.team = [-1, -1, -1, -1]
	g.roles = [0, 0, 0, 0]
	g.duel.enabled = false
	g.duel.story = false
	g.maps25.use(15)
	g.advance(9)
func cuantos(): return d.n if activo and g.phase == 9 else 2
func sala():
	u.quote.text = "Hasta cuatro personas. Comparten la mochila, el frío y las consecuencias."
	u.confirm.disabled = g.mode != "host" or g.roster.size() < 2 or g.pending
	u.confirm.text = "Subir al tren" if not u.confirm.disabled else "Esperando al grupo"
	u.state_line.text = "El Último Tren   /   %d de 4" % g.roster.size() + ("    /    IP    " + g.ips if g.mode == "host" else "")
func recibir(v):
	activo = true
	d = v
func apagar():
	activo = false
	d = {}
	limpiar()
func limpiar():
	b = null
	usa.clear(); ruta.clear(); visto.clear()
	ruta_eta = 0.0; ia = 0.0; mochila = false; pulso = -99.0; mantiene = false; noche = 0.0; niebla = 0.0; fantasma = false
	claro = null
	if visor: visor.hide(); visor.cerrar()
	for n in ["noche13"]: RenderingServer.global_shader_parameter_set(n, 0.0)
	for n in ["linterna13", "fuego13_0", "fuego13_1", "fuego13_2", "fuego13_3"]: RenderingServer.global_shader_parameter_set(n, Vector4.ZERO)
# ---------------------------------------------------------------- guardado
func archivo(red): return "user://tren13_%s.sav" % ("lan" if red else "solo")
func leer(red):
	if not FileAccess.file_exists(archivo(red)): return {}
	var f = FileAccess.open(archivo(red), FileAccess.READ)
	if not f or f.get_length() > 60000: return {}
	var v = bytes_to_var(f.get_buffer(f.get_length()))
	if not v is Dictionary or v.get("version") != 13 or not v.get("d") is Dictionary or not v.get("items") is Dictionary or int(v.d.get("paso", -1)) not in range(0, 6): return {}
	return v
func guardar():
	if g.mode == "client" or (g.in_test and not g.diary.sandbox): return
	var items = {}
	for p in g.peers.values(): items[p.slot] = [p.mags.duplicate(), p.stock.duplicate(), p.unlock, p.kit, p.weapon, p.kills]
	var c = d.duplicate(true)
	for k in ["linea", "hasta", "falla", "fin", "llama", "tren", "abordo", "corte", "alarma", "niebla", "calor", "marca"]: c.erase(k)
	var f = FileAccess.open(archivo(g.mode == "host"), FileAccess.WRITE)
	if f: f.store_buffer(var_to_bytes({"version": 13, "d": c, "items": items}))
func borrar():
	if g.mode != "client" and not g.in_test and FileAccess.file_exists(archivo(g.mode == "host")): DirAccess.remove_absolute(archivo(g.mode == "host"))
# ---------------------------------------------------------------- arranque
func pos(v): return g.arena.free_place(v) - Vector3.UP * 1.06
func nace(n):
	var q = d.resp + Vector3((n % 2) * 1.5, 0, (n / 2) * 1.5 - (d.n - 1) * 0.3)
	return pos(q) + Vector3.UP * 0.1
func equipar(p):
	p.unlock |= 7
	if not g.settings.has(p.slot):
		p.mags = g.CAP.duplicate()
		p.stock[0] = 24; p.stock[1] = 60; p.stock[2] = 10
		p.weapon = 1
		p.kit = 1
	g.grenades[p.slot] = 0
func construir():
	b = Bosque.new()
	b.armar(self)
	visor.armar()
	visto = {"n": -1}
	for l in g.arena.find_children("*", "Label3D", true, false):
		if l.text.begins_with("A   /   ") or l.text.begins_with("B   /   "): l.text = l.text.substr(8)
	for p in g.arena.puente.pillars: p.hide()
	for p in g.peers.values(): p.yaw = -PI * 0.5
	g.yaw = -PI * 0.5
	u.net.show(); u.marker.show(); u.rail.show()
	sonar("silbato", Vector3(-109, 3, 8), 2.0)
	if g.mode == "client": return
	poblar()
	if d.paso == 0: decir("COMANDANTE   /   Llegaron a Bosque Rojo. Antes de dar un paso, calibren el visor en el panel del andén.", 9.0)
	else: decir("COMANDANTE   /   Los tengo otra vez en pantalla. Sigan la señal.", 6.0)
func vestir(k, m):
	var fig = m.body.get_meta("rig")
	fig.disfraz("criatura")
	if fig.left: fig.left.hide()
	for c in fig.weapon.get_children(): if c is MeshInstance3D and m.kind == 0: c.hide()
	if m.trial in [2, 3]: fig.weapon.hide()
	elif m.kind == 0:
		fig.tube(fig.weapon, Vector3(0, -0.15, 0), Vector3(0, 0.62, 0), 0.022, 0.026, "6b4c30")
		fig.tube(fig.weapon, Vector3(0, 0.52, 0), Vector3(0, 0.52, 0.17), 0.05, 0.075, "7a7f80")
	m.max = [96, 74, 60, 60][m.trial] + 14 * (d.n - 1)
	m.hp = m.max
	m.role292 = 0
	m.ancla = m.body.position
	m.duda = 0.0; m.pista = m.ancla; m.perdido = 0.0; m.grito = 0.0; m.meta = m.ancla; m.espera = 0.0
	if g.quality.active <= 1 and fig.persona: fig.persona.lod_bias = 0.55 if g.quality.active == 0 else 0.8
	m.tag.hide()
# trial: 0 con herramienta, 1 arquero, 2 desarmado, 3 parte de la historia
func criatura(donde, tipo = 0, estado = 0, k = -1):
	if k < 0: id_mob += 1; k = id_mob
	g.mob(k, g.arena.free_place(donde), 1 if tipo == 1 else 0, 2, tipo)
	var m = g.mobs[k]
	m.role292 = estado
	return m
func poblar():
	# Rondas del bosque: pocas, para que cada encuentro importe
	match d.paso:
		1: criatura(Vector3(-29, 0, -12), 3, 4, 30001)
		2:
			for q in [[-22, -40, 0], [16, -52, 1]]: criatura(Vector3(q[0], 0, q[1]), q[2])
		3:
			for q in [[14, -30, 0], [-12, 2, 1], [16, 12, 0]].slice(0, 2 + int(d.n > 2)): criatura(Vector3(q[0], 0, q[1]), q[2])
		4:
			for q in [[-9, 73, 0], [9, 73, 1], [-17, 86, 0], [7, 82, 0], [-4, 86, 1]]: criatura(Vector3(q[0], 0, q[1]), q[2])
			if d.n > 2: criatura(Vector3(-5, 0, 86), 0); criatura(Vector3(20, 0, 78), 1)
			for q in [[-6, 78], [-10, 91]]: criatura(Vector3(q[0], 0, q[1]), 2)
func decir(txt, seg = 7.0):
	d.linea = txt; d.hasta = g.stage_time + seg; d.ev += 1
func avanzar():
	d.paso = mini(d.paso + 1, 5)
	d.resp = NACE[d.paso]
	ruta_eta = 0.0
	for k in g.mobs.keys():
		if not cerca(g.mobs[k].body.position, 45.0): g.remove_mob(k)
	poblar()
	guardar()
func cerca(q, r):
	for p in g.peers.values(): if p.dead <= 0 and p.body.position.distance_to(q) < r: return p
	return null
# ---------------------------------------------------------------- acciones
func tecla(ev):
	if menu and menu.visible and g.mode == "menu" and ev is InputEventKey and ev.pressed:
		if ev.keycode == KEY_ESCAPE: menu.hide()
		return true
	if not activo or g.phase != 9 or g.busy or g.pending: return false
	if d.fin:
		if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_ESCAPE, KEY_ENTER]: g.leave()
		return not ev is InputEventMouseMotion
	if g.ui.pause.visible or not (ev is InputEventKey and ev.pressed and not ev.echo): return false
	match ev.physical_keycode:
		KEY_B:
			mochila = not mochila
			g.play("pick", -14)
			return true
		KEY_V:
			if d.paso > 0 and g.stage_time - pulso > 7.0:
				pulso = g.stage_time
				sonar("pulso", null, -9.0)
			return true
		KEY_G: g.order(960); return true
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			if mochila:
				g.order(950 + ev.physical_keycode - KEY_1)
				return true
		KEY_ESCAPE:
			if mochila: mochila = false; return true
	return false
func orden(id, k):
	if g.phase == 0:
		if k == 25 and id == 1 and g.roster.size() >= 2: partir()
		return true
	if g.phase != 9 or not g.peers.has(id): return false
	var p = g.peers[id]
	if d.fin: return true
	if k == 956: usa[id] = g.stage_time; return true
	if k == 957: usa.erase(id); return true
	if k >= 950 and k <= 954:
		if p.dead <= 0: fabricar(id, p, k - 950)
		return true
	if k == 960:
		if p.dead <= 0: lanzar(id, p)
		return true
	if k == 1:
		if p.dead <= 0: tocar(id, p)
		return true
	return k in [98, 99, 53, 54, 55, 44, 73, 74]
func alcanza(p, q, r = 2.7): return Vector2(p.body.position.x - q.x, p.body.position.z - q.z).length() < r
func tocar(id, p):
	for o in g.peers.values():
		if o != p and o.dead > 0 and alcanza(p, o.body.position, 2.6):
			o.dead = 0.0; o.hp = 60; o.protect = 2.0; o.rest = 5.0
			o.body.collision_layer = 8
			g.announce(g.NAMES[p.slot] + " levantó a " + g.NAMES[o.slot])
			return
	for i in b.botin.size():
		if not d.tomado & (1 << i) and alcanza(p, b.botin[i][0], 2.2):
			d.tomado |= 1 << i
			var tipo = b.botin[i][1]
			var n = 2 if tipo != 4 else 1
			d.bolsa[tipo] += n
			if tipo == 2: p.stock[1] += 12; p.stock[0] += 6
			g.announce("+%d %s%s" % [n, Bosque.NOMBRE[tipo].to_lower(), "   ·   algo de munición" if tipo == 2 else ""])
			return
	match d.paso:
		0:
			if alcanza(p, P_PANEL):
				decir("COMANDANTE   /   Visor en línea. Todo lo que marque en rojo es una amenaza. No duden: ellos no dudarán.", 9.0)
				avanzar()
		2:
			for i in 2:
				if alcanza(p, Bosque.ESPEJO[i]):
					d.esp[i] = (d.esp[i] + 1) % 8
					g.cue("steel", Bosque.ESPEJO[i], -12)
					return
			if d.puerta >= 1.0 and not d.carga and alcanza(p, Vector3(0, 0, -92.9)):
				d.carga = true
				decir("COMANDANTE   /   Esa es la carga que necesitábamos. Ignoren los dibujos de la pared: marcan territorio. Crucen el río.", 10.0)
				avanzar()
		5:
			if d.llama < 0 and alcanza(p, Bosque.SENAL):
				d.llama = 0.0
				decir("COMANDANTE   /   Veo la bengala. El tren tarda poco más de un minuto. Esa baliza llamaba a todo el bosque: aguanten.", 8.0)
func fabricar(id, p, i):
	var r = RECETAS[i]
	for k in 5:
		if d.bolsa[k] < r[1][k]:
			g.inform(id, "Falta " + Bosque.NOMBRE[k].to_lower())
			return
	if i == 3 and d.fuegos.size() >= 9: g.inform(id, "Ya hay demasiadas fogatas"); return
	if i == 4 and p.hp >= g.VIDA and d.calor[p.slot] > 90: g.inform(id, "No tienes hambre"); return
	match i:
		0: p.kit += 1
		1: p.stock[1] += 48; p.stock[0] += 24; p.stock[2] += 8
		2: d.sen[p.slot] += 1
		3:
			var q = pos(p.body.position + Vector3.FORWARD.rotated(Vector3.UP, p.yaw) * 1.9)
			if absf(q.z - 34.0) < 6.5: g.inform(id, "Aquí no prende"); return
			d.fuegos.append(q)
			d.resp = q + Vector3(1.6, 0, 0)
			guardar()
		4: p.hp = mini(g.VIDA, p.hp + 45); d.calor[p.slot] = minf(100.0, d.calor[p.slot] + 25.0)
	for k in 5: d.bolsa[k] -= r[1][k]
	g.inform(id, r[0] + ("   ·   listo" if i != 4 else ""))
func lanzar(id, p):
	if d.sen[p.slot] <= 0: g.inform(id, "Sin señuelos   ·   B para fabricar"); return
	d.sen[p.slot] -= 1
	var dir = Vector3.FORWARD.rotated(Vector3.UP, p.yaw)
	var q = p.body.position + Vector3.UP * 1.5
	var h = g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q, q + dir * 17.0, 4))
	var fin = (h.position - dir * 0.6) if not h.is_empty() else q + dir * 17.0
	fin.y = 0.2
	d.marca = fin
	for m in g.mobs.values():
		if m.trial != 3 and m.body.position.distance_to(fin) < 30.0 and m.role292 in [0, 1]:
			m.role292 = 1; m.pista = fin; m.perdido = 7.0; m.duda = minf(m.duda, 0.5)
# Disparo que da en algo del escenario
func disparo(_p, que):
	if que == "soga" and d.haz and not d.peso: soltar()
func soltar():
	d.peso = true
	g.cue("boom", Vector3(3.3, 1, -86), -14)
	decir("VISOR   /   Contrapeso liberado.", 3.0)
# ---------------------------------------------------------------- reloj del anfitrion
func usando(k): return usa.has(k) and g.stage_time - usa[k] < 0.3
func paso(dt):
	if d.fin: return
	d.t += dt
	frio(dt)
	match d.paso:
		1: contacto()
		2: mina(dt)
		3: puente()
		4: campamento(dt)
		5: salida(dt)
	ia += dt
	if ia < 0.083: return
	var q = ia
	ia = 0.0
	for k in g.mobs.keys(): if g.mobs.has(k): pensar(k, g.mobs[k], q)
func oscuridad(): return [0.0, 0.10, 0.34, 0.62, 0.92, 1.0][d.paso]
func frio(dt):
	var baja = [0.0, 0.0, 0.25, 0.6, 0.85, 0.8][d.paso]
	for p in g.peers.values():
		if p.dead > 0: d.calor[p.slot] = 70.0; continue
		var c = d.calor[p.slot]
		var junto = false
		for f in d.fuegos: if f.distance_to(p.body.position) < 5.5: junto = true
		if absf(p.body.position.x) > 107.5 and p.body.position.y > 0.9: junto = true
		if junto: c += 16.0 * dt
		else: c -= baja * (0.7 if p.sprint else 1.0) * dt
		d.calor[p.slot] = clampf(c, 0.0, 100.0)
		if c <= 0.0 and p.hp > 25 and g.tick % 30 == 0: p.hp -= 1; p.rest = 2.0
func contacto():
	var m = g.mobs.get(30001)
	if not m:
		if d.contacto == 0: d.contacto = 2
		if d.contacto == 1: decir("COMANDANTE   /   Buen disparo. Una menos. La señal fuerte viene de la mina, al norte.", 8.0)
		else: decir("COMANDANTE   /   ¿Por qué no dispararon? Ahora los demás saben que están ahí. Sigan a la mina, al norte.", 8.0)
		d.bolsa[3] += 2
		g.announce("Se le cayó una cesta   ·   +2 hierba")
		avanzar()
		return
	if m.role292 == 4:
		var p = cerca(m.body.position, 24.0)
		if p and (g.clear(p.body.position + Vector3.UP * 1.4, m.body.position) or cerca(m.body.position, 12.0)):
			m.role292 = 5; m.espera = 2.6
			m.body.rotation.y = mirar(m.body.position, p.body.position)
			decir("COMANDANTE   /   ¡Contacto! El visor la confirma. ¡Dispara antes de que avise a las demás!", 5.0)
func mina(dt):
	if not d.motor:
		var n = 0
		for k in g.peers:
			if usando(k) and g.peers[k].dead <= 0 and alcanza(g.peers[k], Vector3(Bosque.CARRO[0], 0, carro_z()), 2.6): n += 1
		if n:
			d.carro = minf(1.0, d.carro + dt * (1.5 + 0.5 * (n - 1)) / 16.4)
			if d.carro >= 1.0:
				d.motor = true
				decir("VISOR   /   Generador encendido. Ruido detectado a distancia: se acercan amenazas.", 6.0)
				g.cue("alarm", Vector3(-12, 1, -80), -10)
				for i in 2 + d.n: criatura(Vector3([-26, 24, -20, 20, 0, -30][i], 0, [-56, -60, -94, -93, -50, -70][i]), 1 if i == 1 else 0, 1).pista = Vector3(-8 + i * 3, 1, -78)
		return
	var antes = d.haz
	d.haz = d.esp[0] == 0 and d.esp[1] == 0
	if d.haz and not antes: g.cue("relay", Bosque.CANDADO, -4); decir("VISOR   /   Cerradura liberada. Falta soltar el contrapeso: dispárenle a la soga o usen el torno.", 7.0)
	if d.haz and not d.peso:
		for k in g.peers:
			if usando(k) and g.peers[k].dead <= 0 and alcanza(g.peers[k], P_TORNO):
				d.torno += dt / 5.0
				if d.torno >= 1.0: soltar()
				break
	if d.peso and d.puerta < 1.0:
		d.puerta = minf(1.0, d.puerta + dt / 2.4)
		if d.puerta >= 1.0: decir("COMANDANTE   /   Ese es el nido. Entren, tomen la carga y salgan.", 6.0)
func carro_z(): return lerpf(Bosque.CARRO[1], Bosque.CARRO[2], d.carro)
func puente():
	if d.niebla.y < -50:
		for p in g.peers.values():
			if p.dead <= 0 and p.body.position.z > 18.0:
				var x = [-46.0, 0.0, 46.0][0 if p.body.position.x < -23 else (2 if p.body.position.x > 23 else 1)]
				d.niebla = Vector3(x, 0, 36)
				criatura(Vector3(x, 0, 38), 3, 4, 30002)
				decir("COMANDANTE   /   No veo nada con esa niebla. Confíen en el visor.", 5.0)
				return
		return
	var m = g.mobs.get(30002)
	# Si le dispararon desde lejos o pasaron de largo, el visor falla igual: la historia nunca se queda pegada
	if d.falla < -50.0:
		var pasaron = false
		for o in g.peers.values(): if o.dead <= 0 and o.body.position.z > 44.0: pasaron = true
		if not m or m.hp <= 0 or pasaron:
			d.falla = g.stage_time + 0.4
			decir("VISOR   /   AMENAZA   ·   AMEN·ZA   ·   ·······", 3.0)
			if m: m.role292 = 5; m.espera = 2.0
			return
	if m and m.role292 == 4:
		var p = cerca(m.body.position, 8.5)
		if p:
			m.role292 = 5; m.espera = 2.9
			m.body.rotation.y = mirar(m.body.position, p.body.position)
			d.falla = g.stage_time + 0.5
			decir("VISOR   /   AMENAZA   ·   AMEN·ZA   ·   ·······", 3.0)
	elif d.falla > -50 and g.stage_time > d.falla + 3.4 and d.falla < 9000.0:
		d.falla = 9999.0
		decir("COMANDANTE   /   El visor tuvo una interferencia. Lo que hayan visto no es real. Sigan.", 7.0)
		for i in 1 + d.n: criatura(Vector3(d.niebla.x + [-14, 14, 0, -20, 20][i], 0, [52, 54, 60, 58, 47][i]), 1 if i == 1 else 0, 1).pista = Vector3(d.niebla.x, 1, 42)
	if d.falla > 9000:
		for p in g.peers.values():
			if p.dead <= 0 and p.body.position.z > 48.0:
				decir("COMANDANTE   /   El campamento está adelante. La baliza guía a los suyos hasta nosotros. Apáguenla sin que los vean.", 9.0)
				avanzar()
				return
func campamento(dt):
	var toca = false
	for k in g.peers:
		if usando(k) and g.peers[k].dead <= 0 and alcanza(g.peers[k], Bosque.BALIZA + Vector3(0, 0, 1.6), 3.0): toca = true
	d.corte = clampf(d.corte + (dt / 3.6 if toca else -dt * 0.5), 0.0, 1.0)
	if d.corte >= 1.0:
		d.sigilo = not d.alarma
		decir("COMANDANTE   /   Baliza apagada. " + ("Ni se enteraron. " if d.sigilo else "") + "Ahora todo el bosque viene hacia ustedes. ¡Al andén este!", 9.0)
		g.cue("boom", Bosque.BALIZA, -9)
		for m in g.mobs.values():
			if m.trial == 2: m.role292 = 3
			elif m.trial != 3: m.role292 = maxi(1, m.role292); m.pista = Bosque.BALIZA + Vector3.UP; m.perdido = 12.0
		avanzar()
func alarma(m):
	if d.alarma or d.paso != 4: return
	d.alarma = true
	if g.in_test: print("   nace la alarma: tipo %d en %s, pista %s" % [m.trial, m.body.position.snappedf(0.1), m.pista.snappedf(0.1)])
	g.cue("alarm", m.body.position, -5)
	decir("VISOR   /   Los descubrieron. Vienen más por el este.", 5.0)
	for i in 1 + d.n: criatura(Vector3(34 + i * 2, 0, 74 + i * 4), 1 if i == 1 else 0, 1).pista = m.pista
func salida(dt):
	if d.llama < 0: return
	d.llama += dt
	var ronda = int(d.llama / 17.0)
	if d.llama < 74.0 and ronda != visto.get("ronda", -1):
		visto.ronda = ronda
		var vivos = g.mobs.size()
		for i in mini(2 + d.n + int(ronda > 2), 9 - vivos):
			var q = [Vector3(82, 0, -26), Vector3(82, 0, 26), Vector3(78, 0, -12), Vector3(78, 0, 12)][(i + ronda) % 4]
			criatura(q, 1 if i % 3 == 1 else 0, 1).pista = Bosque.SENAL + Vector3.UP
	if d.llama > 70.0:
		if d.tren == 0.0: decir("COMANDANTE   /   El tren está entrando. ¡Suban todos al vagón!", 6.0)
		d.tren = minf(1.0, d.tren + dt / 7.0)
	if d.tren >= 1.0:
		var arriba = 0; var vivos = 0
		for p in g.peers.values():
			if p.dead <= 0: vivos += 1
			if p.dead <= 0 and p.body.position.distance_to(Vector3(109.3, 1.2, 5.6)) < 4.2: arriba += 1
		if arriba > 0: d.abordo += dt * (1.0 if arriba < g.peers.size() else 8.0)
		else: d.abordo = 0.0
		if d.abordo > 12.0:
			d.fin = true
			borrar()
			for k in g.mobs.keys(): g.remove_mob(k)
# ---------------------------------------------------------------- criaturas
func mirar(a, c): return atan2(a.x - c.x, a.z - c.z)
func herido(k, m):
	if m.hp == 0:
		d.bajas += 1
		if k == 30001: d.contacto = 1
		g.cue("growl", m.body.position, -9)
		return
	if g.mode == "client": return
	var p = cerca(m.body.position, 60.0)
	if p and m.role292 != 3: m.role292 = 2; m.pista = p.body.position + Vector3.UP; m.perdido = 6.0; m.grito = maxf(m.grito, 0.01); alarma(m)
	if m.trial in [2, 3] or (m.hp < m.max * 0.35 and k % 2 == 0): huir(m)
# El filo por la espalda, sin que lo noten, acaba de un golpe y en silencio
func golpe(m, desde, dmg, filo):
	if filo and m.role292 in [0, 1, 4] and (-m.body.global_basis.z).dot((desde - m.body.position).normalized()) < 0.15: return 999
	return dmg
func huir(m):
	m.role292 = 3
	var p = cerca(m.body.position, 200.0)
	var lejos = m.body.position - (p.body.position if p else Vector3.ZERO)
	lejos.y = 0
	var q = m.body.position + lejos.normalized() * 34.0
	m.meta = g.arena.free_place(Vector3(clampf(q.x, -84, 84), 0, clampf(q.z, -74, 74)))
	m.espera = 9.0
func percibir(m, p, dt):
	# Cuanto sube la sospecha: vista en cono, luz de fogata, agachado, ruido
	var q = m.body.position
	var o = p.body.position + Vector3.UP * (0.8 if p.low else 1.4)
	var dist = q.distance_to(o)
	var v = 0.0
	if g.tick - p.noise_tick < 30 and dist < p.get("noise292", 36.0) * (0.45 if p.loud < 0.5 else 1.0):
		m.pista = p.noise_point
		if m.role292 == 0: m.role292 = 1; m.perdido = 7.0
		v += 0.25
	if p.sprint and dist < 9.0: m.pista = o; v += 1.3 * dt
	var alcance = (6.0 if p.low else 21.0) * (1.0 if m.role292 == 0 else 1.35)
	if dist < alcance and Vector3.FORWARD.rotated(Vector3.UP, m.body.rotation.y).dot(q.direction_to(o)) > (0.5 if m.role292 == 0 else 0.1) and g.clear(q + Vector3.UP * 0.4, o):
		m.pista = o
		v += dt * lerpf(2.6, 0.55, dist / alcance) * (0.6 if p.low else 1.0)
	elif dist < 1.9 and not p.low: m.pista = o; v += dt * 2.0
	return v
func pensar(k, m, dt):
	if m.dead > 0: return
	m.grid_until = g.stage_time + 9.0
	m.cool -= dt
	m.swing = maxf(0.0, m.swing - dt)
	var q = m.body.position
	if m.trial == 3:
		if m.role292 == 5:
			m.espera -= dt
			if m.espera <= 0.0:
				m.role292 = 3
				m.meta = g.arena.free_place(Vector3(-14, 0, -56) if k == 30001 else Vector3(d.niebla.x * 0.7 + 10, 0, 64))
				m.espera = 14.0
		elif m.role292 == 3: correr(k, m, dt, 5.3)
		return
	if m.role292 == 3:
		if m.trial == 2 and m.grito > 0.0:
			m.grito -= dt
			if m.grito <= 0.0: alarma(m)
		correr(k, m, dt, 5.0)
		return
	var mejor = null; var dm = INF; var sube = 0.0
	for p in g.peers.values():
		if p.dead > 0: continue
		var x = q.distance_to(p.body.position + Vector3.UP)
		if x < dm: dm = x; mejor = p
		if x < 60.0: sube = maxf(sube, percibir(m, p, dt))
	if not mejor: patrullar(m, dt); return
	if m.role292 < 2:
		m.duda = clampf(m.duda + (sube if sube > 0 else -dt * 0.22), 0.0, 1.0)
		m.tone = m.duda
		if m.duda >= 1.0:
			if m.trial == 2: huir(m); m.grito = 2.2; return  # quien no pelea corre y avisa: hay un instante para evitarlo
			# Primero avisa: levanta el brazo y grita antes de atacar
			m.role292 = 2; m.grito = 0.85; m.perdido = 6.0
			g.cue("growl", q, -7)
			alarma(m)
			for o in g.mobs.values():
				if o != m and o.trial < 2 and o.role292 < 2 and o.body.position.distance_to(q) < 17.0: o.role292 = 1; o.pista = m.pista; o.perdido = 8.0; o.duda = 0.6
			return
		if m.duda > 0.35 and m.role292 == 0: m.role292 = 1; m.perdido = 5.0
		if m.role292 == 1:
			m.perdido -= dt
			if q.distance_to(m.pista) > 2.2: g.travel(m, m.pista, dt, 2.7)
			else: m.body.rotation.y += dt * 1.4 * (1 if k % 2 else -1)
			if m.perdido <= 0.0 and q.distance_to(m.pista) < 3.0 or m.perdido < -14.0: m.role292 = 0; m.ancla = m.body.position if d.paso != 4 else m.ancla
		else: patrullar(m, dt)
		return
	# Ataque
	m.tone = 1.0
	var o = mejor.body.position + Vector3.UP * (0.7 if mejor.low else 1.1)
	var ve = g.clear(q, o)
	if m.grito > 0.0:
		m.grito -= dt
		m.body.rotation.y = mirar(q, o)
		m.warn = maxf(0.0, m.grito)
		return
	if ve: m.pista = o; m.perdido = 6.0
	else: m.perdido -= dt
	if m.perdido <= 0.0: m.role292 = 1; m.duda = 0.5; m.perdido = 6.0; m.wind = 0.0; m.warn = 0.0; return
	var alcance = 19.0 if m.trial == 1 else 2.3
	if m.wind > 0.0:
		m.wind -= dt
		m.body.rotation.y = lerp_angle(m.body.rotation.y, mirar(q, o), 0.35)
		if m.wind <= 0.0:
			m.wind = 0.0; m.warn = 0.0; m.swing = 0.34
			if m.trial == 1:
				g.bolt(q + Vector3.UP * 0.3, m.mark, 2)
				if g.mode == "host": g.bolt.rpc(q + Vector3.UP * 0.3, m.mark, 2)
				if m.mark.distance_to(o) < 0.95 and ve: g.hurt(mejor, 15)
			elif dm < 2.75 and ve: g.hurt(mejor, 21)
			m.cool = 1.9 if m.trial == 1 else 1.15
		return
	if ve and dm < alcance:
		m.body.rotation.y = mirar(q, o)
		if m.cool <= 0.0: m.wind = 0.78 if m.trial == 1 else 0.5; m.warn = 1.0; m.mark = o
		elif m.trial == 1 and dm < 7.0: g.travel(m, g.arena.free_place(q + (q - o).normalized() * 6.0), dt, 3.4)
		return
	g.travel(m, m.pista if not ve else o, dt, 3.5 if m.trial == 1 else 4.6)
func correr(k, m, dt, v):
	m.espera -= dt
	g.travel(m, m.meta, dt, v)
	if m.body.position.distance_to(m.meta) < 2.5 or m.espera <= 0.0:
		if not cerca(m.body.position, 9.0) or m.espera <= -6.0:
			d.libres += 1
			if k == 30001: d.contacto = 2
			g.remove_mob(k)
func patrullar(m, dt):
	m.tone = m.duda
	m.espera -= dt
	if m.espera <= 0.0 and m.body.position.distance_to(m.meta) < 1.5 or m.espera < -9.0:
		m.meta = g.arena.free_place(m.ancla + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (4.5 if d.paso == 4 else 8.0))
		m.espera = randf_range(1.5, 4.0)
	if m.espera <= 0.0: g.travel(m, m.meta, dt, 1.55)
# ---------------------------------------------------------------- lo que ve cada uno
func meta(p):
	match d.paso:
		0: return [P_PANEL, "Panel del visor"]
		1:
			if g.mobs.has(30001) and g.mobs[30001].role292 > 3: return [g.mobs[30001].body.position, "Contacto"]
			return [Vector3(-32, 0, -11), "Señal desconocida"]
		2:
			if not d.motor: return [Vector3(Bosque.CARRO[0], 0, carro_z() + 1.2), "Carro con carbón"]
			if not d.haz: return [Bosque.ESPEJO[0] if d.esp[0] != 0 else Bosque.ESPEJO[1], "Espejo"]
			if not d.peso: return [Vector3(3.3, 0, -86.2), "Contrapeso"]
			return [Vector3(0, 0, -92.9), "Carga"]
		3: return [Vector3(d.niebla.x if d.niebla.y > -50 else clampf(roundf(p.body.position.x / 46.0), -1, 1) * 46.0, 0, 50 if d.falla > 9000 else 34), "Puente"]
		4: return [Bosque.BALIZA, "Baliza"]
	if d.tren >= 1.0: return [Vector3(107.4, 0, 5.6), "Vagón"]
	return [Bosque.SENAL, "Andén este"]
func guia():
	if d.paso == 2:
		if not d.motor: return "El generador no tiene carbón. Ponte detrás del carro y mantén E para empujarlo."
		if not d.haz: return "Gira los espejos con E hasta que la luz llegue a la cerradura de la puerta."
		if not d.peso: return "Dispara a la soga del contrapeso, arriba a la derecha de la puerta, o mantén E en el torno."
		return "La mina está abierta. Busca la carga adentro."
	if d.paso == 4 and d.alarma: return "Ya los vieron. Llega a la baliza y mantén E para apagarla."
	if d.paso == 5 and d.llama >= 0:
		if d.tren >= 1.0: return "Suban al vagón. El tren no espera."
		return "Aguanten junto al andén. El tren llega en %d s." % maxi(0, ceili(77.0 - d.llama))
	return GUIA[d.paso]
func aviso(p):
	# Lo que se puede hacer justo aqui
	for o in g.peers.values(): if o != p and o.dead > 0 and alcanza(p, o.body.position, 2.6): return "E    ·    Levantar a " + g.NAMES[o.slot]
	for i in b.botin.size(): if not d.tomado & (1 << i) and alcanza(p, b.botin[i][0], 2.2): return "E    ·    " + Bosque.NOMBRE[b.botin[i][1]]
	match d.paso:
		0: if alcanza(p, P_PANEL): return "E    ·    Calibrar el visor"
		2:
			if not d.motor and alcanza(p, Vector3(Bosque.CARRO[0], 0, carro_z()), 2.6): return "Mantén E    ·    Empujar el carro   %d %%" % int(d.carro * 100)
			for i in 2: if d.motor and not d.haz and alcanza(p, Bosque.ESPEJO[i]): return "E    ·    Girar el espejo"
			if d.haz and not d.peso and alcanza(p, P_TORNO): return "Mantén E    ·    Soltar el contrapeso   %d %%" % int(d.torno * 100)
			if d.puerta >= 1.0 and alcanza(p, Vector3(0, 0, -92.9)): return "E    ·    Tomar la carga"
		4: if alcanza(p, Bosque.BALIZA + Vector3(0, 0, 1.6), 3.0): return "Mantén E    ·    Apagar la baliza   %d %%" % int(d.corte * 100)
		5: if d.llama < 0 and alcanza(p, Bosque.SENAL): return "E    ·    Encender la bengala"
	return ""
func panel(p):
	if d.is_empty() or not b: return
	u.plano.visible = Input.is_physical_key_pressed(KEY_M) and not u.pause.visible and not d.fin
	if u.plano.visible: u.plano.queue_redraw()
	u.trim10(p)
	var m = meta(p)
	u.title.text = "EL ÚLTIMO TREN    /    BOSQUE ROJO"
	u.score.text = ETAPAS[d.paso]
	u.hint.text = "B   Mochila     V   Pulso\nM   Plano     U   Linterna"
	u.hint.visible = true
	u.cue10.text = ""
	u.card.show(); u.subtitle.show()
	u.orient(g.yaw, m[0] - p.body.position, m[1])
	u.task.text = "%d   /   6     ·     %s" % [d.paso + 1, ETAPAS[d.paso]]
	u.subtitle.text = d.linea if d.hasta > g.stage_time else guia()
	u.prompt.text = aviso(p) if p.dead <= 0 else ("Caíste   ·   un compañero puede levantarte con E" if d.n > 1 else "Caíste")
	if ruta_eta <= g.stage_time:
		ruta = g.arena.path(p.body.position, m[0])
		ruta_eta = g.stage_time + 0.7
func plano(mapa, p):
	var pts = PackedVector2Array()
	for q in ruta: pts.append(mapa.at(Vector3(q.x, 0, q.y)))
	if pts.size() > 1: mapa.draw_polyline(pts, Color("7fe8ff99"), 2.0, true)
	for e in Bosque.EDIFICIOS: mapa.draw_circle(mapa.at(Vector3(e[0], 0, e[1])), 5.0, Color("ffcf7a"))
	for f in d.fuegos: mapa.draw_circle(mapa.at(f), 4.0, Color("ff8a3a"))
	for q in g.peers.values():
		var xy = mapa.at(q.body.position)
		mapa.draw_circle(xy, 7.0, Color("6eeadd"))
		if q == p: mapa.draw_line(xy, xy + Vector2.UP.rotated(-g.yaw) * 22, Color.WHITE, 3.0)
	var m = meta(p)
	mapa.draw_arc(mapa.at(m[0]), 11.0, 0, TAU, 24, Color("ff6a50"), 2.5, true)
	mapa.words(m[1].to_upper(), mapa.at(m[0]) + Vector2(16, 5), 14, Color("ffd6c8"))
	mapa.words("AMARILLO   Edificios con provisiones     ·     NARANJA   Fogatas", Vector2(190, 647), 16, Color("ffe2a5"))
func dibujar(p, dt):
	if g.phase != 9 or not b or d.is_empty(): return
	var usar = Input.is_physical_key_pressed(KEY_E) and not u.pause.visible and p.dead <= 0
	if usar != mantiene or (usar and g.tick % 6 == 0 and g.tick != visto.get("tick", -1)):
		visto.tick = g.tick
		g.order(956 if usar else 957)
	mantiene = usar
	ambiente(p, dt)
	escena(dt)
	g.lamp.visible = g.lamps_on and p.dead <= 0 and noche > 0.2
	visor.visible = not u.plano.visible or d.fin
	visor.mirar(p, dt)
func ambiente(p, dt):
	noche = move_toward(noche, oscuridad(), dt * (0.05 if g.stage_time > 1.5 else 99.0))
	var e = g.arena.atmosphere
	if not claro: claro = [g.arena.sun.light_energy, e.ambient_light_energy, e.fog_light_color, e.fog_density, e.adjustment_contrast, e.adjustment_brightness]
	RenderingServer.global_shader_parameter_set("noche13", maxf(noche, 0.001))
	g.arena.sun.light_energy = claro[0] * lerpf(1.0, 0.24, noche)
	e.ambient_light_energy = claro[1] * lerpf(1.0, 0.50, noche)
	e.adjustment_contrast = lerpf(claro[4], 1.0, noche)
	e.adjustment_brightness = lerpf(claro[5], 1.12, noche)
	var q = p.body.position
	var cerca_rio = clampf(1.0 - (absf(q.z - 36.0) - 8.0) / 14.0, 0.0, 1.0) if d.paso in [3, 4] else 0.0
	niebla = move_toward(niebla, cerca_rio, dt * 0.35)
	e.fog_density = claro[3] + 0.05 * niebla
	e.fog_light_color = claro[2].lerp(Color("141b26"), noche).lerp(Color("3a4650"), niebla * 0.7)
	g.arena.sun.light_color = Color("ffe3b6").lerp(Color("a9c4ff"), noche)
	# Linterna del jugador y las cuatro fogatas mas cercanas
	var c = g.cam.global_transform
	var on = g.lamps_on and p.dead <= 0 and noche > 0.2
	RenderingServer.global_shader_parameter_set("linterna13", Vector4(c.origin.x, c.origin.y, c.origin.z, 2.1 * smoothstep(0.2, 0.5, noche) if on else 0.0))
	RenderingServer.global_shader_parameter_set("mira13", -c.basis.z)
	var l = d.fuegos.duplicate()
	if d.paso >= 3: l.append_array([Vector3(-9, 0, 79.5), Vector3(9, 0, 79.5)])
	if d.paso >= 5: l.append(Vector3(104.0, 0, -6.5))
	while b.hogares.size() < l.size(): b.hoguera(l[b.hogares.size()])
	if g.tick % 20 == 0 or not visto.has("orden"):
		l.sort_custom(func(x, y): return x.distance_squared_to(c.origin) < y.distance_squared_to(c.origin))
		visto.orden = l
	for i in 4:
		var f = visto.orden[i] if i < visto.orden.size() else null
		var w = (0.95 + 0.13 * sin(g.stage_time * 9.0 + i * 2.0) + 0.08 * sin(g.stage_time * 23.0 + i)) * lerpf(0.5, 1.5, noche) if f != null and f.distance_to(c.origin) < 70.0 else 0.0
		RenderingServer.global_shader_parameter_set("fuego13_%d" % i, Vector4(f.x, 0.9, f.z, w) if f != null else Vector4.ZERO)
		b.luces[i].light_energy = w * 1.5
		b.luces[i].visible = w > 0.0
		if f != null: b.luces[i].position = f + Vector3.UP * 0.9
func escena(dt):
	for i in b.botin.size(): b.botin[i][2].visible = not d.tomado & (1 << i)
	b.carro.position.z = lerpf(b.carro.position.z, carro_z(), minf(1.0, dt * 9.0))
	b.motor.material_override.set_shader_parameter("encendido", 1.0 if d.motor else 0.0)
	b.lampara.material_override.set_shader_parameter("encendido", 1.6 if d.motor else 0.02)
	b.candado.material_override.set_shader_parameter("encendido", 1.3 if d.haz else 0.04)
	var ac = [dir_espejo(0), dir_espejo(1)]
	for i in 2: b.espejos[i].rotation.y = lerp_angle(b.espejos[i].rotation.y, normal_espejo(i), minf(1.0, dt * 7.0))
	rayo(0, Bosque.LAMPARA, en(0), d.motor)
	var da = d.motor and d.esp[0] == 0
	rayo(1, en(0), en(1) if da else tope(en(0), ac[0]), d.motor)
	rayo(2, en(1), Bosque.CANDADO if d.esp[1] == 0 else tope(en(1), ac[1]), da)
	for i in 2: b.espejos[i].material_override.set_shader_parameter("encendido", 1.1 if (d.motor if i == 0 else da) else 0.16)
	b.puerta.position.y = 3.0 * ease(d.puerta, 1.8)
	b.pesa.position.y = lerpf(b.pesa.position.y, 1.12 if d.peso else 4.2, minf(1.0, dt * 6.0))
	b.soga.visible = not d.peso
	b.carga.visible = not d.carga
	var late = 0.5 + 0.5 * sin(g.stage_time * 2.2) if d.paso < 5 else 0.0
	b.baliza.material_override.set_shader_parameter("encendido", 0.02 if d.paso == 5 else 0.5 + late)
	b.faro.light_energy = (0.6 + 2.2 * late) * lerpf(0.4, 1.0, noche) if d.paso < 5 else 0.0
	b.bengala.visible = d.llama >= 0
	b.bengala.material_override.set_shader_parameter("encendido", 1.4 + 0.7 * sin(g.stage_time * 31.0))
	b.tren2.visible = d.tren > 0.0
	if d.tren > 0.0:
		b.tren2.position.z = -32.0 * pow(1.0 - d.tren, 2.0)
		if not visto.get("pita", false): visto.pita = true; sonar("silbato", Vector3(109, 3, -14), 5.0); sonar("rieles", Vector3(108, 1, -8), 2.0)
		if d.tren < 1.0: b.tren2.get_node("Cuerpo").material_override.set_shader_parameter("corte", Vector2(-15.2, 15.2))
	# El tren de la llegada se va cuando ya estan lejos
	# El visor falla: por un momento se ve lo que hay
	var f = g.stage_time - d.falla
	var ver = f > 0.0 and f < 1.5
	for m in g.mobs.values():
		var fig = m.body.get_meta("rig") if m.body.has_meta("rig") else null
		if fig and fig.persona:
			var quien = "habitante" if ver and int(f * 11.0) % 7 != 3 else "criatura"
			if fig.persona_id != quien: fig.disfraz(quien)
			fig.persona.material_override.set_shader_parameter("falla", randf() if f > -0.4 and f < 1.9 else 0.0)
	# En la falla la figura queda alumbrada, para que se alcance a ver quien es
	b.destello.visible = ver and g.mobs.has(30002)
	if b.destello.visible: b.destello.position = g.mobs[30002].body.position.lerp(g.cam.position, 0.35) + Vector3.UP * 0.9
	if ver and not fantasma: sonar("falla", null, -4.0)
	fantasma = ver
	if d.marca.y > -50 and d.marca != visto.get("marca"):
		visto.marca = d.marca
		sonar("senuelo", d.marca, 0.0)
		g.effects27.impact(d.marca, Vector3.UP, "steel", g.quality.active)
	if d.ev != visto.get("ev", 0):
		visto.ev = d.ev
		sonar("radio", null, -13.0)
func en(i): return Bosque.ESPEJO[i] + Vector3.UP * 2.4
func dir_espejo(i):
	var s = (en(1) - en(0) if i == 0 else Bosque.CANDADO - en(1)).normalized()
	return s.rotated(Vector3.UP, d.esp[i] * PI / 4)
func normal_espejo(i):
	var viene = (en(0) - Bosque.LAMPARA if i == 0 else en(1) - en(0)).normalized()
	var s = (en(1) - en(0) if i == 0 else Bosque.CANDADO - en(1)).normalized()
	var n = (s - viene).normalized().rotated(Vector3.UP, d.esp[i] * PI / 4)
	return atan2(n.x, n.z)
func tope(a, v):
	var h = g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + v * 0.8, a + v * 26.0, 4))
	return h.position if not h.is_empty() else a + v * 26.0
func rayo(i, a, c, si):
	var r = b.rayos[i]
	r.visible = si and a.distance_to(c) > 0.3
	if not r.visible: return
	r.position = (a + c) * 0.5
	r.scale = Vector3(1, 1, 1)
	r.look_at(c, Vector3.UP)
	r.scale = Vector3(1, 1, a.distance_to(c))
# ---------------------------------------------------------------- sonido propio
func sonar(cual, donde, db = 0.0):
	if g.in_test and DisplayServer.get_name() == "headless": return
	var f = "res://tren13/%s.res" % cual
	if not ResourceLoader.exists(f) or not is_instance_valid(g.arena): return
	var s = AudioStreamPlayer3D.new() if donde != null else AudioStreamPlayer.new()
	s.stream = load(f)
	s.volume_db = db
	s.bus = "Entorno" if donde != null else "Radio"
	if donde != null: s.position = donde; s.max_distance = 160.0; s.unit_size = 14.0
	g.arena.add_child(s)
	s.finished.connect(s.queue_free)
	s.play()
