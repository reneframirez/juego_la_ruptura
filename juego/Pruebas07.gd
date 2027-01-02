extends "res://Ensayo.gd"
# Pruebas de la 0.7. Uso: godot --headless --path juego -- qa07-mov | qa07-gancho<mapa 0-6>
const DT = 1.0 / 60.0
const ALTO = 60.0
var p
func caja(centro, medida):
	var s = StaticBody3D.new()
	var c = CollisionShape3D.new()
	c.shape = BoxShape3D.new()
	c.shape.size = medida
	s.add_child(c)
	s.position = centro
	s.collision_layer = 1
	g.arena.add_child(s)
func pasos(n, cada = Callable()):
	for i in n:
		await get_tree().physics_frame
		p.age = 0.0
		if cada.is_valid(): cada.call(i)
		g.stage_time += DT
		g.move_actor(p, DT)
		p.jump = false
func plano_xz(): return Vector2(p.body.velocity.x, p.body.velocity.z).length()
func poner(pos, yaw = 0.0):
	g.init_motion(p)
	g.stance(p, false)
	p.body.position = pos
	p.body.velocity = Vector3.ZERO
	p.yaw = yaw; p.pitch = 0.0
	p.dir = Vector2.ZERO; p.jump = false; p.sprint = false; p.wants_low = false
	p.grace = 0.0; p.buffer = 0.0
	if "gancho" in g: g.gancho.reiniciar(p)
func start(game, arg):
	g = game
	if arg == "qa07-lan-host" or arg == "qa07-lan-cliente":
		await lan(arg == "qa07-lan-host")
		return
	if arg.begins_with("qa07-carr") and (arg.ends_with("-host") or arg.ends_with("-cliente")):  # qa07-carr<mapa>-host
		await lan_carrera(arg.ends_with("-host"), 6 if arg[9] == "-" else int(arg[9]))
		return
	if arg.begins_with("qa07-male") and (arg.ends_with("-host") or arg.ends_with("-cliente")):  # qa07-male<mapa>-host
		await lan_maletin(arg.ends_with("-host"), 6 if arg[9] == "-" else int(arg[9]))
		return
	if arg.begins_with("qa07-nace") and (arg.ends_with("-host") or arg.ends_with("-cliente")):  # qa07-nace<mapa>-host
		await nacer(arg.ends_with("-host"), int(arg[9]))
		return
	if arg.begins_with("qa07-vista"):  # qa07-vista-host|-cliente  partidas seguidas: lo que ve el invitado en su pantalla
		await vista_lan(arg.ends_with("-host"))
		return
	if arg.begins_with("qa07-vuelve") and (arg.ends_with("-host") or arg.ends_with("-cliente")):  # qa07-vuelve<mapa>-host  corte y regreso
		await vuelve(arg.ends_with("-host"), int(arg[11]), false)
		return
	if arg.begins_with("qa07-pega") and (arg.ends_with("-host") or arg.ends_with("-cliente")):  # qa07-pega<mapa>-host  el invitado se queda pegado cargando
		await vuelve(arg.ends_with("-host"), int(arg[9]), true)
		return
	if arg == "qa07-culpable":  # qa07-culpable <m> x y z giro cabeceo : que nodo pinta los puntos negros de esa vista
		await culpable()
		return
	if arg.begins_with("qa07-pisos"):  # qa07-pisos<m|m+10 grande>
		await pisos(int(arg.trim_prefix("qa07-pisos")))
		return
	if arg.begins_with("qa07-oculto"):  # qa07-oculto<m|m+10 grande> [calidad] [semilla]
		await oculto(int(arg.trim_prefix("qa07-oculto")))
		return
	if arg == "qa07-maletin":
		await maletin()
		return
	if arg.begins_with("qa07-piezas"):
		await piezas(int(arg.substr(11, 1)), int(arg.substr(12, 1)))
		return
	if arg.begins_with("qa07-trabas"):
		await trabas(int(arg.right(1)))
		return
	if arg.begins_with("qa07-grande"):
		await grande10(int(arg.right(1)) if arg != "qa07-grande" else 6)
		return
	if arg == "qa07-fotomale":
		await fotomale()
		return
	if arg == "qa07-suave":
		await suave()
		return
	if arg == "qa07-primera":
		await primera()
		return
	if arg.begins_with("qa07-cpu"):
		await cpu(int(arg.substr(8, 1)), int(arg.substr(9, 1)))
		return
	if arg.begins_with("qa07-rondas"):
		await rondas(int(arg.substr(11, 1)), int(arg.substr(12, 1)), int(arg.substr(13, 1)))
		return
	if arg == "qa07-armas":
		await armas()
		return
	if arg.begins_with("qa07-carrera"):
		await carrera(int(arg.right(1)))
		return
	if arg == "qa07-super-host" or arg == "qa07-super-cliente":
		await lan_super(arg == "qa07-super-host")
		return
	if arg.begins_with("qa07-camp"):
		await camp(int(arg.right(1)))
		return
	if arg.begins_with("qa07-trenmide"):  # qa07-trenmide<0 competitivo|1 historia>  CAL=calidad
		await trenmide(arg.ends_with("1"))
		return
	if arg == "qa07-trensigilo" or arg == "qa07-trenguarda":
		await call(arg.trim_prefix("qa07-"))
		return
	if arg.begins_with("qa07-trenvista"):  # qa07-trenvista<grupo>  estampas del nivel sin jugarlo
		await trenvista(arg.trim_prefix("qa07-trenvista"))
		return
	if arg.begins_with("qa07-tren"):  # qa07-tren | -host | -cliente | qa07-trenfoto | qa07-trenmenu
		await tren13(arg.trim_prefix("qa07-tren"))
		return
	if arg.begins_with("qa07-elenco"):
		await elenco()
		return
	if arg.begins_with("qa07-gente"):
		await gente(int(arg.right(1)))
		return
	if arg.begins_with("qa07-costo"):
		await costo(int(arg.substr(10, 1)), int(arg.substr(11, 1)))
		return
	if arg.begins_with("qa07-barrio"):
		await barrio(int(arg.substr(11, 1)), int(arg.substr(12, 1)))
		return
	if arg.begins_with("qa07-postal"):
		await postal(int(arg.right(1)))
		return
	if arg == "qa07-menus":
		await menus()
		return
	if arg.begins_with("qa07-amplio"):  # como qa07-mapa, con la version grande
		await mapa08(int(arg.substr(11, 1)), int(arg.substr(12, 1)), 0)
		return
	if arg.begins_with("qa07-mapa"):
		await mapa08(int(arg.substr(9, 1)), int(arg.substr(10, 1)))
		return
	if arg.begins_with("qa07-punto"):
		await punto(int(arg.right(1)))
		return
	if arg == "qa07-mira":
		await mira()
		return
	if arg.begins_with("qa07-manos"):
		await manos(int(arg.right(1)))
		return
	if arg == "qa07-efectos":
		await efectos()
		return
	if arg.begins_with("qa07-valpo"):
		await valpo(int(arg.right(1)))
		return
	if arg.begins_with("qa07-valle"):
		await valle(int(arg.right(1)))
		return
	if arg == "qa07-vista":
		await vista()
		return
	if arg.begins_with("qa07-volcar"):
		await volcar(int(arg.right(1)))
		return
	if arg.begins_with("qa07-ocaso"):
		await ocaso(arg)
		return
	if arg.begins_with("qa07-fotos"):
		await fotos(int(arg.right(1)))
		return
	var mapa = int(arg.substr(11)) if arg.begins_with("qa07-gancho") else 6  # 0-7 cortos, 10-17 grandes
	if mapa > 9: await sala(0, mapa - 10, 1, 1)
	else:
		g.maps25.choose(mapa)
		g.duel.launch(false, 4)
		await cargar()
	g.set_physics_process(false)
	g.set_process(false)
	p = g.peers[1]
	p.protect = 9999.0
	seed(707)
	if arg.begins_with("qa07-gancho"): await barrido(mapa)
	else: await movimiento()
	print("RESULTADO07 ", arg, " fallos=", failures)
	get_tree().quit(1 if failures else 0)
func cargar(fase = 5):
	# Con --fixed-fps el reloj del juego corre mas que la carga; se espera en tiempo real
	var tope = Time.get_ticks_msec() + 45000
	while g.phase != fase or g.busy or g.pending or g.ui.loadbox.visible or not g.peers.has(1):
		if Time.get_ticks_msec() > tope:
			printerr("TIMEOUT de carga"); get_tree().quit(1); return
		OS.delay_msec(3)
		await get_tree().process_frame
func movimiento():
	caja(Vector3(0, ALTO - 0.5, 0), Vector3(90, 1, 60))
	if "gancho" in g: g.gancho.techo = 90.0
	await pasos(3)
	# Carrera
	poner(Vector3(0, ALTO + 0.02, 28)); p.dir = Vector2(0, -1); p.sprint = true
	await pasos(40)
	var carrera = plano_xz()
	assert_ok(absf(carrera - 10.25) < 0.3, "Carrera %.2f m/s" % carrera)
	# Deslizar y saltar conservando el impulso
	p.wants_low = true
	await pasos(8)
	assert_ok(p.act == 1, "Se desliza al agacharse corriendo")
	p.jump = true
	await pasos(2)
	p.wants_low = false
	assert_ok(p.body.velocity.y > 5.0 and p.act == 0, "Salta desde el deslizamiento  vy=%.1f" % p.body.velocity.y)
	await pasos(24)
	var vuelo = plano_xz()
	assert_ok(not p.body.is_on_floor() and vuelo > 11.0, "Conserva impulso en el aire  %.2f m/s" % vuelo)
	# Caer con Ctrl vuelve a deslizar
	p.wants_low = true
	var otra = [false]
	await pasos(40, func(_i): if p.act == 1: otra[0] = true)
	assert_ok(otra[0], "Encadena otro deslizamiento al caer")
	# La energia limita la cadena
	poner(Vector3(0, ALTO + 0.02, 28)); p.dir = Vector2(0, -1); p.sprint = true; p.wants_low = false
	await pasos(30)
	var cuenta = [0, 0, 0.0, 0.0]
	await pasos(600, func(_i):
		if p.body.position.z < -26.0: p.body.position.z = 26.0
		p.wants_low = p.body.is_on_floor() or p.body.velocity.y < 0.0
		if p.act == 1 and cuenta[1] != 1: cuenta[0] += 1
		cuenta[1] = p.act
		p.jump = p.act == 1 and p.duration < 0.42
		cuenta[2] += plano_xz(); cuenta[3] = maxf(cuenta[3], plano_xz()))
	assert_ok(cuenta[0] >= 4 and cuenta[0] <= 9 and cuenta[2] / 600.0 < 12.6 and cuenta[3] < 14.6, "Cadena limitada: %d deslizamientos en 10 s, media %.1f, maxima %.1f m/s" % [cuenta[0], cuenta[2] / 600.0, cuenta[3]])
	# Frenar en el suelo sigue siendo inmediato
	poner(Vector3(0, ALTO + 0.02, 28)); p.dir = Vector2(0, -1); p.sprint = true
	await pasos(40)
	p.dir = Vector2.ZERO
	await pasos(8)
	assert_ok(plano_xz() < 0.6, "Frena al soltar  %.2f m/s" % plano_xz())
	# Control: en el aire se puede frenar con la direccion contraria
	# Trepar desde el aire a 2.9 m
	caja(Vector3(0, ALTO + 1.45, 4), Vector3(12, 2.9, 6))
	await pasos(2)
	poner(Vector3(0, ALTO + 0.02, 10.5)); p.dir = Vector2(0, -1); p.sprint = true
	await pasos(70, func(i): p.jump = i == 12 or i == 26 or i == 32)
	assert_ok(p.body.position.y > ALTO + 2.8, "Trepa desde el aire a un contenedor de 2.9 m  y=%.2f" % (p.body.position.y - ALTO))
	if not "gancho" in g: return
	var h = g.gancho
	# Gancho hasta un borde de 6 m
	caja(Vector3(-25, ALTO + 3, 4), Vector3(12, 6, 6))
	await pasos(2)
	poner(Vector3(-25, ALTO + 0.02, 19)); p.pitch = 0.26
	assert_ok(h.lanzar(p), "El gancho se clava en un muro a 12 m")
	assert_ok(p.act == 6, "Estado de gancho activo")
	var llego = [-1]
	await pasos(120, func(i): if llego[0] < 0 and p.body.position.y > ALTO + 5.9 and p.act == 0: llego[0] = i)
	assert_ok(llego[0] > 0 and llego[0] < 100, "Sube a un techo de 6 m en %.2f s  y=%.2f" % [llego[0] * DT, p.body.position.y - ALTO])
	assert_ok(not h.lanzar(p), "Respeta la recarga")
	poner(Vector3(-25, ALTO + 0.02, 19)); p.pitch = -0.6
	assert_ok(not h.lanzar(p), "No se clava en el suelo")
	poner(Vector3(30, ALTO + 0.02, 28)); p.pitch = 0.3
	assert_ok(not h.lanzar(p), "No se clava en el vacio")
	poner(Vector3(-25, ALTO + 0.02, 19)); p.pitch = 0.26
	g.golpe.on = true; g.golpe.owner = p.slot
	assert_ok(not h.lanzar(p), "Con el maletin no hay gancho")
	g.golpe.on = false; g.golpe.owner = -1
	# Ruta real: tecla T -> orden -> anfitrion
	g.duel.phase = g.duel.VIVA
	push_key(KEY_T, true); push_key(KEY_T, false)
	Input.flush_buffered_events()
	assert_ok(not g.order_queue.is_empty() and g.order_queue[-1][1] == 64, "La tecla T pide el gancho")
	while not g.order_queue.is_empty():
		var o = g.order_queue.pop_front()
		g.interact(o[0], o[1])
	assert_ok(p.act == 6, "La orden lanza el gancho en partida")
	p.jump = true
	await pasos(6)
	assert_ok(p.act != 6 and plano_xz() > 4.0, "Saltar suelta el gancho con impulso  %.1f m/s" % plano_xz())
func barrido(mapa):
	# Miles de pasos al azar: nadie debe salir del mapa, atravesar el suelo ni quedar atrapado
	var h = g.gancho
	var m = g.maps25.map
	var bordes = 0; var subidas = 0
	var usos = 0; var fuera = 0; var atrapado = 0; var hondo = 0; var alto = 0.0
	for intento in 90:
		var q = g.arena.free_place(Vector3(randf_range(-m.w + 4, m.w - 4), 0, randf_range(-m.h + 4, m.h - 4))) - Vector3.UP * 0.98
		poner(q, randf_range(-PI, PI))
		p.pitch = randf_range(0.05, 0.9)
		await pasos(1)
		if not h.lanzar(p): continue
		usos += 1
		var borde = p.gancho_borde
		var arriba = [false]
		var tope = [-99.0, -1]
		p.dir = Vector2(0, -1)
		await pasos(100, func(i):
			p.jump = i in [85]
			# Vale quedar arriba o cruzar por encima de un muro angosto
			if borde != null:
				tope[0] = maxf(tope[0], p.body.position.y)
				if p.act == 3: tope[1] = i
				if p.body.position.y > borde.y - 0.05: arriba[0] = true)
		if borde != null:
			bordes += 1
			if arriba[0]: subidas += 1
			else: print("sin subir ", q, " borde ", borde, " tope %.2f trepa %d" % tope)
		var b = p.body.position
		alto = maxf(alto, b.y)
		if absf(b.x) > m.w + 0.5 or absf(b.z) > m.h + 0.5: fuera += 1; print("fuera ", q, " -> ", b)
		if b.y < -7.0: hondo += 1
		if p.act == 6: atrapado += 1
		var ini = p.body.position; var mejor = 0.0
		for k in 4:
			p.yaw += PI / 2
			await pasos(14)
			mejor = maxf(mejor, p.body.position.distance_to(ini))
		if mejor < 0.35: atrapado += 1; print("atrapado ", q, " -> ", ini)
	assert_ok(usos > 8, "Mapa %d: %d ganchos validos de 90" % [mapa, usos])
	assert_ok(subidas * 10 >= bordes * 8, "Mapa %d: sube %d de %d bordes" % [mapa, subidas, bordes])
	assert_ok(fuera == 0 and hondo == 0, "Mapa %d: nadie sale (fuera %d, hondo %d), altura maxima %.1f" % [mapa, fuera, hondo, alto])
	assert_ok(atrapado == 0, "Mapa %d: nadie queda atrapado (%d)" % [mapa, atrapado])

func fotos(mapa):
	# Capturas reales de la interfaz y del gancho en una sala con bots. Deja PNG en user://
	seed(94001)
	g.quality.limit = 0
	g.maps25.pick = mapa
	g.sala.map = mapa
	g.sala.kind = 2
	g.sala.bots = 7
	g.sala.skill = 1
	g.sala.host("", false)
	g.sala.start()
	await cargar()
	await delay(0.5)
	await foto("previa")
	g.timer = 0.04
	while not g.duel.is_live(): await get_tree().process_frame
	p = g.peers[1]
	p.protect = 9999.0
	await delay(1.0)
	await foto("vivo")
	for k in 400:
		p.yaw = randf_range(-PI, PI); p.pitch = 0.3
		if g.gancho.buscar(p).size() and g.gancho.buscar(p)[1] != null: break
		if k % 8 == 7: p.body.position = g.arena.free_place(Vector3(randf_range(-40, 40), 0, randf_range(-20, 20)))
		await get_tree().physics_frame
	g.yaw = p.yaw; g.pitch = p.pitch
	p.body.velocity = Vector3.ZERO
	push_key(KEY_T, true); push_key(KEY_T, false)
	for k in 60:
		await get_tree().physics_frame
		if p.act == 6 and p.duration < 1.1: break
	print("FOTO acto ", p.act, " borde ", p.gancho_borde, " pos ", p.body.position)
	await foto("gancho")
	await delay(1.0); print("FOTO techo en ", p.body.position)
	await delay(1.2)
	await foto("techo")
	for o in g.peers.values():
		if g.team[o.slot] != g.team[p.slot]:
			for k in 3: g.duel.kill(o, p, "Ametralladora", k == 1)
			p.protect = 0.0
			p.hp = 0
			p.dead = 4.0
			break
	await delay(0.4)
	await foto("caida")
	get_tree().quit()
func ocaso(arg):
	# Recorrido de la zona de prueba 0.8. qa07-ocaso1 = calidad 1; sufijo "s" sin interfaz
	seed(8)
	g.quality.limit = 0
	await sala(2, 0, 3)
	var nivel = int(arg.substr(10, 1)) if arg.length() > 10 else 1
	g.quality.active = nivel; g.quality.preferred = nivel; g.quality.adaptive = false; g.quality.apply()
	p.protect = 9999.0
	await delay(.6)
	var vistas = {"salida": [Vector3(-85, 0.1, 0), Vector3(-40, 3, -4)], "puente": [Vector3(-55, 0.1, -4), Vector3(0, 4, -14)], "nucleo": [Vector3(-9, 0.1, 9), Vector3(0, 2, 20)], "templo": [Vector3(9, 0.1, -10), Vector3(-1, 2.6, -20)], "castillo": [Vector3(24, 0.1, 4), Vector3(90, 9, -6)], "alto": [Vector3(-42, 7.1, 12), Vector3(20, 4, -10)]}
	for n in vistas:
		if arg.contains("-") and arg.get_slice_count("-") > 2 and not n in arg.get_slice("-", 2).split(","): continue
		var v = vistas[n]
		var t0 = 0
		for k in 10:
			if k == 4: t0 = Time.get_ticks_usec()
			p.body.position = v[0]; p.body.velocity = Vector3.ZERO
			var d = (v[1] - v[0] - Vector3.UP * 1.62).normalized()
			g.yaw = atan2(-d.x, -d.z); g.pitch = asin(d.y); p.yaw = g.yaw; p.pitch = g.pitch
			await get_tree().process_frame
		print("FOTO %s ms/cuadro %.0f  tri %d  llamadas %d" % [n, (Time.get_ticks_usec() - t0) / 6000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		await foto(n)
	get_tree().quit()
func foto(n):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("user://%s.png" % n)
	print("FOTO ", n)

func esperar(cond, seg):
	var tope = Time.get_ticks_msec() + seg * 1000
	while Time.get_ticks_msec() < tope:
		if cond.call(): return true
		await get_tree().process_frame
	return false
func lan(anfitrion):
	# Dos copias reales: el invitado usa T y ambos deben ver lo mismo
	if anfitrion:
		g.maps25.pick = 6; g.sala.map = 6; g.sala.kind = 2; g.sala.bots = 2; g.sala.skill = 0
		g.sala.host("", false)
		assert_ok(await esperar(func(): return g.roster.size() >= 2 and g.roster.keys().any(func(k): return k > 1), 25), "Entra el invitado")
		await delay(0.6)
		g.sala.start()
	else:
		await delay(2.0)
		g.sala.join("127.0.0.1", "")
	assert_ok(await esperar(func(): return g.phase == 5 and not g.busy and not g.pending and g.peers.size() >= 2 and g.duel.enabled, 30), "Partida cargada")
	if anfitrion: g.timer = 0.04
	assert_ok(await esperar(func(): return g.duel.is_live(), 12), "Partida en vivo")
	if anfitrion:
		var inv = null
		for k in g.peers:
			if k > 1: inv = g.peers[k]
		g.peers[1].protect = 9999.0; inv.protect = 9999.0
		# Frente a la casa roja de la prueba anterior
		inv.body.position = Vector3(9.067769 - 6.0, 0.1, -4.6)
		var visto = [false, 0.0]
		await esperar(func():
			if inv.act == 6: visto[0] = true
			visto[1] = maxf(visto[1], inv.body.position.y)
			return visto[0] and visto[1] > 6.9, 14)
		assert_ok(visto[0], "El anfitrion ve el gancho del invitado")
		assert_ok(visto[1] > 6.9, "El invitado sube al techo  y=%.2f" % visto[1])
		await delay(3.0)
	else:
		p = g.peers[g.local_id]
		assert_ok(await esperar(func(): return Vector2(p.body.position.x - 3.07, p.body.position.z + 4.6).length() < 2.5, 8), "Recibe su posicion  %s" % p.body.position)
		g.yaw = -PI / 2 - 0.08; g.pitch = 0.38
		await delay(0.5)
		push_key(KEY_T, true); push_key(KEY_T, false)
		assert_ok(await esperar(func(): return p.act == 6 and p.gancho != null, 3), "El invitado recibe su gancho")
		await delay(0.1)
		assert_ok(g.gancho.cuerdas.has(g.local_id) and g.gancho.cuerdas[g.local_id].visible, "Se dibuja la cuerda")
		assert_ok(await esperar(func(): return p.body.position.y > 6.8, 4), "Llega al techo  y=%.2f" % p.body.position.y)
		assert_ok(p.gancho_listo > g.stage_time + 2.0, "Recarga replicada")
		assert_ok(g.sala.active and g.mode == "client", "Sigue conectado")
	print("RESULTADO07 lan ", "anfitrion" if anfitrion else "invitado", " fallos=", failures)
	get_tree().quit(1 if failures else 0)

func cerrar(nombre):
	print("RESULTADO07 ", nombre, " fallos=", failures)
	get_tree().quit(1 if failures else 0)
func sala(tipo, mapa, bots, nivel = 1):
	g.sala.map = mapa; g.sala.kind = tipo; g.sala.bots = bots; g.sala.skill = nivel
	g.sala.host("", false)
	g.sala.start()
	await cargar()
	g.timer = 0.04
	while not g.duel.is_live(): await get_tree().process_frame
	p = g.peers[1]
func armas():
	seed(77)
	g.quality.limit = 0
	await sala(2, 6, 1)
	g.set_physics_process(false); g.set_process(false)
	var a = g.armas
	var o = null
	for x in g.peers.values(): if x != p: o = x
	caja(Vector3(0, ALTO - 0.5, 0), Vector3(90, 1, 90))
	await pasos(2)
	# Papel de cada arma: tiempo para derribar a 150 de salud
	var claves = []
	for w in 11:
		var fila = []
		for d in [6.0, 18.0, 35.0]:
			var golpe = a.dano(w, d, false) * (9 if w == 2 else (11 if w == 7 else 1))
			fila.append((ceili(150.0 / golpe) - 1) * g.PERIOD[w])
		claves.append(fila)
		print("ARMA07 %-12s cerca %.2f  medio %.2f  lejos %.2f s  corriendo %.4f" % [g.TYPE[w], fila[0], fila[1], fila[2], a.CORRER[w]])
	assert_ok(claves[3][0] < claves[1][0] and claves[1][2] < claves[3][2], "Subfusil gana de cerca y fusil de lejos")
	assert_ok(claves[9][0] < 0.5 and claves[6][2] <= 0.48, "Silenciado y semiauto ya son utiles")
	# Disparos especiales con dano real
	var arma = func(w):
		poner(Vector3(0, ALTO + 0.02, 20)); a.reiniciar(p)
		p.weapon = w; p.mags = g.CAP.duplicate(); p.load = 0.0; p.delay = 0.0; p.heat = 0.0
		p.unlock = 2047
		o.body.position = Vector3(0, ALTO + 0.02, 0); o.hp = 150; o.dead = 0.0; o.protect = 0.0; o.low = false; g.stance(o, false)
		o.body.collision_layer = 8
	arma.call(2); p.pitch = -0.02
	await pasos(2)
	assert_ok(a.lanzar(1, p) and o.hp <= 60 and o.hp > 0 and p.mags[2] == 4, "Bala unica a 20 m  salud %d  balas %d" % [o.hp, p.mags[2]])
	assert_ok(not a.lanzar(1, p), "Especial con recarga")
	arma.call(7); p.pitch = -1.2; p.weapon = 7
	await pasos(2)
	assert_ok(a.lanzar(1, p) and p.body.velocity.y > 9.0 and p.mags[7] == 0, "Impulso hacia arriba  vy=%.1f" % p.body.velocity.y)
	var top = [0.0]
	await pasos(40, func(_i): top[0] = maxf(top[0], p.body.position.y - ALTO))
	assert_ok(top[0] > 2.0 and top[0] < 4.5, "Altura del impulso %.2f m" % top[0])
	arma.call(8); o.body.position.z = 14; p.pitch = -0.06; o.hp = 9999
	await pasos(2)
	assert_ok(a.lanzar(1, p), "Abanico aceptado")
	for i in 40:
		await get_tree().physics_frame
		p.delay -= DT; a.avanzar(1, p)
	assert_ok(p.mags[8] == 4 and p.esp_cola == 0 and o.hp < 9999 - 140, "Abanico: 4 tiros, dano %d" % (9999 - o.hp))
	arma.call(1)
	assert_ok(not a.lanzar(1, p), "Fusil sin especial")
	# Punteria corriendo: el 90 % de los tiros de subfusil a 12 m debe seguir siendo util
	var medir = func(w, dist):
		var dentro = 0
		for i in 60:
			arma.call(w); p.report_id = i * 7; o.body.position = Vector3(0, ALTO + 0.02, 20 - dist); o.hp = 9999; p.pitch = atan2(-0.35, dist)
			p.body.velocity = Vector3(8, 0, 0)
			g.fire_weapon(1, p, false)
			if o.hp < 9999: dentro += 1
		return dentro * 100 / 60
	await pasos(2)
	var s9 = medir.call(3, 12.0); var f9 = medir.call(1, 12.0); var c9 = medir.call(10, 25.0)
	assert_ok(s9 >= 90 and f9 >= 80 and c9 < 70, "Aciertos corriendo: subfusil %d, fusil %d, cerrojo a 25 m %d por ciento" % [s9, f9, c9])
	cerrar("armas")
func carrera(mapa):
	seed(500 + mapa)
	g.quality.limit = 0
	await sala(4, mapa, 7, 2)
	var c = g.carrera
	assert_ok(c.on and g.war.rule == 7, "Modo activo")
	assert_ok(g.peers.size() == 8, "Ocho jugadores")
	var ok = true
	for o in g.peers.values(): if o.weapon != c.ORDEN[0] or o.unlock != 1 << c.ORDEN[0]: ok = false
	assert_ok(ok, "Todos empiezan con el subfusil")
	var pos = g.peers.values().map(func(o): return o.body.position)
	var junto = 999.0
	for i in 8:
		for j in i: junto = minf(junto, pos[i].distance_to(pos[j]))
	assert_ok(junto > 6.0, "Aparecen separados  %.1f m" % junto)
	assert_ok(g.war.enemy(0, 2) and g.war.enemy(0, 1), "Todos son rivales")
	p.protect = 9999.0
	var t0 = g.timer
	var real = Time.get_ticks_msec()
	var mal = [0]
	while g.duel.is_live() and Time.get_ticks_msec() - real < 38000:
		await get_tree().physics_frame
		for o in g.peers.values():
			if o.dead <= 0 and o.slot != p.slot and o.age < 1.0 and c.nivel[o.slot] < 11 and o.weapon != c.arma(o.slot): mal[0] += 1
	print("CARRERA07 mapa ", mapa, " juego ", roundi(t0 - g.timer), " s  niveles ", c.nivel, "  especiales de bots ", g.armas.usos_bot, "  bajas ", g.peers.values().map(func(o): return o.kills))
	assert_ok(mal[0] < 120, "Arma correcta en cada nivel (%d)" % mal[0])
	assert_ok(c.nivel.max() >= 2, "Los bots progresan")
	if g.duel.is_live():
		# Filo: sube a uno y baja al otro. Luego la ultima baja gana
		var r = null
		for o in g.peers.values(): if o != p and o.dead <= 0: r = o
		c.nivel[p.slot] = 9; c.nivel[r.slot] = 4; c.dar(p)
		g.duel.kill(p, r, "Filo", false)
		assert_ok(c.nivel[p.slot] == 10 and c.nivel[r.slot] == 3 and p.weapon == 0, "El filo sube y hace retroceder; llega a la pistola")
		g.duel.kill(p, r, "Pistola", false)
		await delay(0.2)
		assert_ok(g.duel.phase == g.duel.FINAL and g.war.winner == p.slot and g.war.won(p.slot), "Completar las 11 gana la partida")
	else: assert_ok(g.war.winner >= 0 and c.nivel[g.war.winner] == 11, "Gano un bot")
	await delay(0.6)
	cerrar("carrera%d" % mapa)

func lan_carrera(anfitrion, mapa = 6):
	if anfitrion:
		g.sala.map = mapa; g.sala.kind = 4; g.sala.cap = 4; g.sala.bots = 2; g.sala.skill = 1
		g.sala.host("", false)
		assert_ok(await esperar(func(): return g.roster.keys().any(func(k): return k > 1), 25), "Entra el invitado")
		await delay(0.6)
		g.sala.start()
	else:
		await delay(2.0)
		g.sala.join("127.0.0.1", "")
	assert_ok(await esperar(func(): return g.phase == 5 and not g.busy and not g.pending and g.peers.size() >= 4 and g.duel.enabled, 30), "Partida cargada  jugadores %s  bots %d  plazas %d  ia %d" % [str(g.peers.keys()), g.sala.bots, g.sala.cap, g.sala.count_ai()])
	if anfitrion: g.timer = 0.04
	assert_ok(await esperar(func(): return g.duel.is_live(), 12), "Partida en vivo")
	var c = g.carrera
	assert_ok(c.on and g.war.enemy(0, 1), "Carrera activa en esta copia")
	if anfitrion:
		var inv = null; var bot07 = null
		for k in g.peers:
			g.peers[k].protect = 9999.0
			if k > 1: inv = g.peers[k]
			if k < 0: bot07 = g.peers[k]
		await delay(1.0)
		# Cuatro bajas: el invitado llega a la escopeta (nivel 5)
		for i in 4: g.duel.kill(inv, bot07, "Prueba", false)
		assert_ok(c.nivel[inv.slot] == 4 and inv.weapon == 2, "Invitado con escopeta en el anfitrion")
		inv.protect = 9999.0
		assert_ok(await esperar(func(): return inv.esp_listo > g.stage_time, 8), "Llega el disparo especial del invitado")
		assert_ok(inv.mags[2] == 4, "Gasta dos cartuchos  %d" % inv.mags[2])
		await delay(1.2)
		c.nivel[inv.slot] = 10; c.dar(inv)
		g.duel.kill(inv, bot07, "Pistola", false)
		assert_ok(await esperar(func(): return g.duel.phase == g.duel.FINAL, 3), "Fin de la partida")
		await delay(2.0)
	else:
		p = g.peers[g.local_id]
		assert_ok(await esperar(func(): return p.weapon == 2 and c.nivel[p.slot] == 4, 8), "Recibe la escopeta y su nivel")
		await delay(0.5)
		push_key(KEY_Q, true); push_key(KEY_Q, false)
		assert_ok(await esperar(func(): return p.esp_listo > g.stage_time + 1.0 and p.mags[2] == 4, 3), "Especial y recarga replicados  %d" % p.mags[2])
		assert_ok(await esperar(func(): return g.duel.phase == g.duel.FINAL, 8), "Ve el final")
		assert_ok(g.war.winner == p.slot and g.war.won(p.slot), "Sabe que gano")
	print("RESULTADO07 carrera-lan ", "anfitrion" if anfitrion else "invitado", " fallos=", failures)
	get_tree().quit(1 if failures else 0)
func vista():
	seed(3)
	g.quality.limit = 0
	g.sala.menu.open()
	g.sala.kind = 4
	g.sala.menu.config05.refresh()
	await delay(0.4)
	await foto("modos")
	await sala(4, 6, 7, 2)
	p.protect = 9999.0
	await delay(0.8)
	var c = g.carrera
	for i in 4: c.baja(p, g.peers.values()[1], false)
	for o in g.peers.values(): if o != p: c.nivel[o.slot] = o.slot
	await delay(0.7)
	await foto("carrera")
	push_key(KEY_TAB, true)
	await delay(0.6)
	await foto("tabla")
	push_key(KEY_TAB, false)
	c.nivel[p.slot] = 10; c.dar(p)
	g.duel.kill(p, g.peers.values()[1], "Pistola", false)
	await delay(1.2)
	await foto("final")
	get_tree().quit()

const MIRADORES = [["refugio", 4.0, 106.0, 0.35, -0.05], ["carretera", 1.2, 88.0, 0.0, 0.0], ["cruce", 5.0, 14.0, 0.7, 0.0], ["mercado", 92.0, 118.0, -0.6, 0.0], ["bosque", -38.0, 62.0, 0.9, 0.0], ["hospital", -184.0, 24.0, 0.45, 0.02], ["skyline", 30.0, 100.0, 1.57, 0.06], ["ocaso", 1.0, 82.0, 0.0, 0.02], ["noche", 1.0, 82.0, 0.0, 0.0]]
func valle(nivel):
	# Recorrido por Valle Cero con capturas y carga de dibujo por mirador
	seed(26)
	g.quality.limit = 0
	g.wild.start(false)
	await cargar(7)
	p = g.peers[1]
	g.quality.active = nivel
	g.quality.apply()
	g.wild.elapsed = 330.0
	g.wild.t.rules[16] = 1
	for f in MIRADORES:
		if mide() and not f[0] in ["carretera", "mercado", "bosque"]: continue
		var clima07 = OS.get_cmdline_user_args().has("clima")
		if clima07 and not f[0] in ["carretera", "noche"]: continue
		p.protect = 9999.0
		p.hp = 100
		if f[0] == "ocaso": g.wild.elapsed = g.wild.daylight() * 0.96
		if f[0] == "noche": g.wild.elapsed = g.wild.daylight() + (g.wild.span() - g.wild.daylight()) * 0.5
		p.body.position = g.wild.t.map.at(f[1], f[2]) + Vector3.UP * 0.4
		p.dest = p.body.position
		g.yaw = f[3]; g.pitch = f[4]; p.yaw = f[3]; p.pitch = f[4]
		for m in g.mobs.values(): if m.has("body") and is_instance_valid(m.body): m.body.position.y -= 60.0
		await delay(2.0)
		if mide():
			if OS.get_cmdline_user_args().has("perfil"): await perfil_valle(); get_tree().quit(); return
			await medir(f[0]); continue
		if clima07:
			for c in [[2, "lluvia"], [3, "tormenta"], [4, "niebla"], [5, "nieve"]] if f[0] != "noche" else [[0, "clara"], [2, "lluvia"]]:
				g.wild.t.rules[16] = c[0] + 1
				g.wild.world.biome.ice = 1.0 if c[0] == 5 else 0.0
				g.wild.world.biome.wet = 1.0 if c[0] in [2, 3] else 0.0
				await delay(2.5)
				await foto("%s_%s%d" % [f[0], c[1], nivel])
			continue
		await foto("%s%d" % [f[0], nivel])
		print("FOTO carga %s  dibujos %d  triangulos %d k" % [f[0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	get_tree().quit()

func lan_super(anfitrion):
	# Supervivencia en dos copias: mismo mundo, mismos autos y mismas colisiones
	if anfitrion:
		g.wild.start(true)
		assert_ok(await esperar(func(): return g.roster.size() >= 2, 25), "Entra el invitado")
		await delay(0.5)
		g.wild.begin()
	else:
		await delay(2.0)
		g.ui.address.text = "127.0.0.1"
		g.join()
	assert_ok(await esperar(func(): return g.phase == 7 and not g.busy and not g.pending and g.peers.size() >= 2, 40), "Mundo cargado")
	await delay(1.0)
	var ab = g.wild.world.abandono
	var firma = 0
	for m in ab.chatarra: firma = hash([firma, m.position.snapped(Vector3.ONE * 0.01), m.mesh.get_aabb().size.snapped(Vector3.ONE * 0.01)])
	print("OK Firma del mundo ", firma, " autos ", ab.chatarra.size(), " colisiones ", g.wild.world.a.get_children().filter(func(n): return n is StaticBody3D).size())
	assert_ok(ab.chatarra.size() > 50 and ab.cortinas.size() > 5, "Autos e hiedra puestos")
	var yo = g.peers[g.local_id]
	var sitio = Vector3(6.0, 0.4, 70.0)
	if anfitrion:
		for o in g.peers.values(): o.protect = 9999.0
		var inv = g.peers.values().filter(func(o): return o.slot == 1)[0]
		inv.body.position = sitio
		assert_ok(await esperar(func(): return inv.body.position.z < 66.0, 14), "El anfitrion ve caminar al invitado  %s" % inv.body.position)
		await delay(2.0)
	else:
		assert_ok(await esperar(func(): return yo.body.position.distance_to(sitio) < 2.5, 14), "Recibe su posicion")
		g.yaw = 0.0
		push_key(KEY_W, true)
		assert_ok(await esperar(func(): return yo.body.position.z < 66.0, 10), "El invitado camina  %s" % yo.body.position)
		push_key(KEY_W, false)
		await delay(0.5)
	cerrar("super-lan")

const VISTAS = [["plaza", -2.0, 12.0, 0.0, 0.02], ["oeste", -50.0, 6.0, -1.2, 0.03], ["este", 50.0, 10.0, 1.2, 0.03], ["muelle", 6.0, 20.0, 3.14, 0.0], ["mural", -14.0, -8.0, 0.35, 0.05], ["cerro", 0.0, -31.0, 3.14, -0.08], ["ascensor", 6.0, -26.0, 0.22, 0.2], ["aire", 0.0, 34.0, 0.0, -0.35], ["aire2", -46.0, 30.0, -0.9, -0.3], ["aire3", 0.0, -44.0, 3.14, -0.3]]
func valpo(nivel):
	# Valparaiso desde la calle y desde el aire, sin rivales
	await sala(2, 6, 1, 1)
	g.timer = 0.04
	while not g.duel.is_live(): await get_tree().process_frame
	g.quality.limit = 0
	g.quality.active = nivel
	g.quality.apply()
	p = g.peers[1]
	g.ui.visible = OS.get_cmdline_user_args().has("hud")
	for f in VISTAS:
		if mide() and not f[0] in ["plaza", "oeste", "mural"]: continue
		p.protect = 9999.0; p.hp = 100
		var aire = f[0].begins_with("a")
		p.body.position = Vector3(f[1], ([16.0, 14.0, 18.0][int(f[0].right(1)) - 1 if f[0].length() == 5 else 0] if f[0] != "ascensor" else 9.0), f[2]) if aire else g.arena.free_place(Vector3(f[1], 0, f[2]))
		g.set_physics_process(not aire)
		p.body.velocity = Vector3.ZERO
		g.yaw = f[3]; g.pitch = f[4]; p.yaw = f[3]; p.pitch = f[4]
		await delay(0.9)
		if f[0] == "cerro":
			for m in g.arena.find_children("*", "MeshInstance3D", true, false):
				if m.is_visible_in_tree() and m.global_position.distance_to(g.cam.global_position) < 3.0 and not g.cam.is_ancestor_of(m): print("CERCA ", m.get_path(), " ", m.mesh.get_class(), " ", m.global_position - g.cam.global_position, " ", m.get_aabb().size * m.global_basis.get_scale())
		print("FOTO carga ", f[0], "  dibujos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), "  triangulos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, " k  en ", p.body.position)
		if OS.get_cmdline_user_args().has("apagon"):
			var b07 = g.arena.puente
			for m07 in [b07.material, b07.ornamento04]: m07.set_shader_parameter("apagones299", Vector4(g.duel.SITES[0].z, g.duel.SITES[1].z, 1, 1))
		if mide():
			if OS.get_cmdline_user_args().has("perfil"): await perfil_valpo(); get_tree().quit(); return
			await medir(f[0]); continue
		await foto(f[0] + str(nivel))
	get_tree().quit()

func efectos():
	# Destello, humo e impactos sobre muro, metal y cuerpo
	await sala(2, 6, 1, 1)
	g.quality.active = 1
	p = g.peers[1]
	await get_tree().process_frame
	var otro = g.peers.values().filter(func(o): return o.slot != p.slot)[0]
	var lista = [["muro", Vector3(-24.0, 0, -15.0), 0.0, ""], ["metal", Vector3(-12.6, 0, 9.0), -PI * 0.5, ""], ["cuerpo", Vector3(-24.0, 0, -12.0), 0.0, "bot"]]
	for f in lista:
		p.protect = 9999.0; p.hp = 100
		p.body.position = f[1]; p.body.velocity = Vector3.ZERO
		if f[2] == -PI * 0.5: g.yaw = -PI * 0.5
		else: g.yaw = f[2]
		g.pitch = 0.0; p.yaw = g.yaw; p.pitch = 0.0
		await delay(0.8)
		g.set_physics_process(false)
		var o = g.cam.global_position; var d = -g.cam.global_basis.z
		var hit = g.arena.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + d * 60.0, 1))
		var fin = hit.position if not hit.is_empty() else o + d * 8.0
		var piel = {"muro": "wall", "metal": "steel", "cuerpo": "critical"}[f[0]]
		if f[3] == "bot": otro.body.position = p.body.position + Vector3(0, 0, -4.5); otro.protect = 0.0; await get_tree().process_frame; await get_tree().process_frame; fin = o + d * 4.1
		g.flash = 0.135; g.recoil = 0.6
		p.report_id += 1
		var fx = g.efectos07
		g.shot_fx(g.serial, 1, p.report_id, 0, o, fin, 1 if f[3] else 0, false, 1, piel, hit.normal if not hit.is_empty() else -d, 34, f[3] == "bot", false)
		fx.set_process(false)
		for par in [["_a", 0.02], ["_b", 0.09], ["_c", 0.22]]:
			fx.show()
			fx.mat.set_shader_parameter("ahora", fposmod(fx.reloj + par[1], 8.0))
			await get_tree().process_frame
			await foto(f[0] + par[0])
		fx.set_process(true)
		g.set_physics_process(true)
	g.quality.active = 1
	cerrar("efectos")

func camp(f):
	# qa07-camp<fase>: miradores de cada etapa de la campana (1, 2, 3, 4) sin enemigos encima
	seed(29)
	g.quality.limit = 0
	g.mode = "solo"
	g.roster = {1: 0}
	g.advance(f)
	await cargar(f)
	p = g.peers[1]
	g.quality.active = 1
	g.quality.apply()
	var o = p.body.position
	var lista = {1: [[0, 78, 0.0], [0, 36, 0.4], [3, 0, -0.5], [0, -30, 0.2], [0, -58, 3.0]], 2: [[0, 104, 0.0], [0, 84, 0.3], [0, 60, -0.3], [0, 30, 0.0], [0, 0, 0.4]],
		3: [[o.x, o.z, 0.0], [o.x, o.z, 1.6], [0, 0, 0.0], [0, 20, 3.1], [20, 0, 1.2]], 4: [[o.x, o.z, 0.0], [o.x, o.z, 1.57], [0, 21, 0.0], [90, 21, 1.5], [0, -20, 3.1]]}[f]
	for k in lista.size():
		var q = lista[k]
		p.protect = 9999.0; p.hp = 100
		p.body.position = Vector3(q[0], 0.3, q[1]); p.body.velocity = Vector3.ZERO
		for t in 50:
			p.protect = 9999.0; p.hp = 100
			g.yaw = q[2]; g.pitch = 0.02; p.yaw = q[2]; p.pitch = 0.02
			await get_tree().physics_frame
		await foto("camp%d_%d" % [f, k])
	cerrar("camp")
func gente(m):
	# qa07-gente<mapa>: los rivales y companeros parados delante de la camara, de cerca
	await sala(2, m, 5, 1)
	g.quality.active = 1
	g.quality.apply()
	var w = g.maps25.map
	var o = g.maps25.safe_point(Vector3(-float(w.spawn) * 0.5, 0.1, 3))
	var otros = g.peers.values().filter(func(x): return x != p)
	for k in 2:
		for t in 40:
			p.protect = 9999.0
			p.body.position = o + Vector3.UP * 0.1; p.body.velocity = Vector3.ZERO
			g.yaw = -PI * 0.5; g.pitch = -0.06
			p.yaw = g.yaw; p.pitch = g.pitch
			for i in otros.size():
				var x = otros[i]
				x.protect = 9999.0; x.hp = 100.0
				x.weapon = [1, 2, 4, 5, 10][i % 5]
				x.body.position = o + Vector3(2.6 + 0.5 * absf(i - 2.0) + k * 5.0, 0.1, (i - 2.0) * 1.05); x.body.velocity = Vector3.ZERO
				x.yaw = PI * 0.5 + [0.5, -0.3, 0.1, 0.9, -0.8][i % 5]
			await get_tree().physics_frame
		await foto("gente%d" % k)
	cerrar("gente")
func elenco():
	# qa07-elenco: los cuatro personajes de El Ultimo Tren en reposo, andando y de espaldas
	var sv = SubViewport.new(); sv.size = Vector2i(1600, 900); sv.own_world_3d = true; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	g.add_child(sv)
	var we = WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color("39434a")
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; we.environment.ambient_light_color = Color("9fb0bd"); we.environment.ambient_light_energy = 0.7; sv.add_child(we)
	var sol = DirectionalLight3D.new(); sol.rotation_degrees = Vector3(-38, 35, 0); sol.light_energy = 1.1; sv.add_child(sol)
	var cam = Camera3D.new(); sv.add_child(cam); cam.position = Vector3(0, 1.15, 4.6); cam.look_at(Vector3(0, 0.95, 0)); cam.fov = 42
	var F = []
	for i in 4:
		var f = preload("res://Figura.gd").new(); sv.add_child(f)
		if i < 2: f.dress({}, 1, 1, "ffaa55")
		else: f.dress({}, 3, 0, "ffaa55")
		f.disfraz(["criatura", "habitante", "soldado", "centinela"][i], "" if i < 3 else "eaf6ff")
		f.position = Vector3(-2.1 + i * 1.4, 0, 0); f.set_process(false); F.append(f)
		if i >= 2: f.arm292(1, 0); f.follow(0.01)
	for k in 5:
		for i in 4:
			F[i].rotation.y = [PI, PI + 0.7, 0.3, PI + 1.4, PI][k]
			F[i].weapon.visible = i >= 2 and k != 4; F[i].left.visible = false
			F[i].pose([["Idle", "Idle", "Fusil", "Fusil"][i], "Jog_Fwd", "Walk", "Crouch_Fwd", "Idle"][k])
			F[i].anim.advance(0.33)
		if k == 4: cam.position = Vector3(0, 1.62, 2.1); cam.look_at(Vector3(0, 1.5, 0)); cam.fov = 50; F[1].position.x = -0.35; F[0].position.x = -1.05; F[2].position.x = 0.35; F[3].position.x = 1.05
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		sv.get_texture().get_image().save_png("user://elenco%d.png" % k)
		print("FOTO elenco", k)
	cerrar("elenco")
func costo(m, n):
	# qa07-costo<mapa><calidad>: cuanto tarda el cuadro al quitar cada parte
	await sala(2, m, 1, 1)
	g.quality.active = n
	g.quality.apply()
	p = g.peers[1]
	p.protect = 9999.0
	p.body.position = g.maps25.safe_point(Vector3(-float(g.maps25.map.spawn) * 0.5, 0.1, 3)) + Vector3.UP * 0.1
	g.yaw = -PI / 2; g.pitch = 0.0
	await delay(0.6)
	await medir("todo"); medir_uno("todo")
	var obra = []; var otros = []
	for q in g.arena.find_children("*", "GeometryInstance3D", true, false):
		if not q.is_visible_in_tree(): continue
		if q.name.begins_with("Obra"): obra.append(q)
		else: otros.append(q)
	g.gun.visible = false; await medir("arma"); g.gun.visible = true
	for q in otros: q.visible = false
	await medir("sueltos_%d" % otros.size()); medir_uno("sin sueltos")
	for q in otros: q.visible = true
	for q in obra: q.visible = false
	await medir("obra_%d" % obra.size()); medir_uno("sin obra")
	for q in obra: q.visible = true
	g.ui.visible = false; await medir("interfaz"); g.ui.visible = true
	cerrar("costo")
func mapa08(m, n, tipo = 2):
	# qa07-mapa<mapa><calidad>: seis vistas repartidas, con tiempo por cuadro
	await sala(tipo, m, 1, 1)
	g.quality.active = n
	g.quality.apply()
	p = g.peers[1]
	p.protect = 9999.0
	if OS.get_cmdline_user_args().has("apagon"):
		var b = g.arena.puente
		for mt in [b.material, b.far_mat, b.floor299, b.ornamento04]: mt.set_shader_parameter("apagones299", Vector4(g.duel.SITES[0].z, g.duel.SITES[1].z, 1, 1))
	var w = g.maps25.map
	var s = float(w.spawn)
	var a = float(w.z[0]); var b = float(w.z[1])
	var vistas = {"salida": [Vector3(-s, 0.1, 0), Vector3(-s * 0.4, 2.5, -3)], "sitio_a": [Vector3(11, 0.1, a + 9), Vector3(-1, 2.4, a)], "sitio_b": [Vector3(-11, 0.1, b - 9), Vector3(1, 2.4, b)],
		"centro": [Vector3(-s * 0.5, 0.1, 3), Vector3(6, 3, -4)], "rival": [Vector3(s * 0.3, 0.1, 5), Vector3(s, 5, -4)], "alto": [Vector3(-6, 5.0, a * 0.5), Vector3(s * 0.5, 1.5, b * 0.8)]}
	for k in vistas:
		if mide() and not k in ["sitio_a", "centro", "alto"]: continue
		var q = vistas[k]
		var lugar = q[0] if k == "alto" else g.maps25.safe_point(q[0])
		p.body.position = lugar + Vector3.UP * 0.1; p.body.velocity = Vector3.ZERO
		var d = q[1] - (lugar + Vector3.UP * 1.55)
		g.yaw = atan2(-d.x, -d.z); g.pitch = atan2(d.y, Vector2(d.x, d.z).length())
		p.yaw = g.yaw; p.pitch = g.pitch
		await delay(0.45 if k != "alto" else 0.05)
		if k == "alto": g.set_physics_process(false); g.cam.position = lugar + Vector3.UP * 1.6; g.cam.rotation = Vector3(g.pitch, g.yaw, 0)
		if mide():
			await medir(k); g.set_physics_process(true); continue
		await foto(k)
		medir_uno(k)
		await get_tree().process_frame
		g.set_physics_process(true)
	cerrar("mapa")
func medir_uno(k): print("FOTO ", k, " tri ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), "  llamadas ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
func mira():
	# El fusil apuntando con cada mira y recargando
	await sala(2, 0, 1, 1)
	g.quality.active = 1
	p = g.peers[1]
	p.protect = 9999.0
	p.body.position = Vector3(-55, 0.1, -4)
	g.yaw = -1.35; g.pitch = 0.03
	p.unlock |= 2
	p.weapon = 1
	var base = g.bench292.kit(p)
	await delay(1.0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Input.action_press("aim") if InputMap.has_action("aim") else null
	var ev = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_RIGHT; ev.pressed = true
	Input.parse_input_event(ev)
	await delay(1.0)
	print("ads ", g.ads, " kit ", base)
	await foto("apunta")
	ev = ev.duplicate(); ev.pressed = false
	Input.parse_input_event(ev)
	await delay(0.6)
	p.mags[1] = 5
	p.load = g.reload_period(p)
	for k in 4:
		await delay(0.24)
		await foto("recarga%d" % k)
	cerrar("mira")
func punto(mitad):
	# qa07-punto<0|1>: cada arma apuntando, para ver que la mira quede en el centro; y a media recarga
	await sala(2, 0, 1, 1)
	g.quality.active = 1
	p = g.peers[1]
	p.unlock = 2047
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for w in (range(0, 6) if mitad == 0 else range(6, 11)):
		p.protect = 9999.0
		p.body.position = Vector3(-55, 0.1, -4)
		g.yaw = -1.35; g.pitch = 0.03
		p.weapon = w; p.load = 0.0
		var ev = InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_RIGHT; ev.pressed = true
		Input.parse_input_event(ev)
		await delay(1.3)
		await foto("punto%02d" % w)
		ev = ev.duplicate(); ev.pressed = false
		Input.parse_input_event(ev)
		await delay(0.4)
		p.mags[w] = 1
		p.load = g.reload_period(p)
		await delay(g.reload_period(p) * 0.4)
		await foto("carga%02d" % w)
	cerrar("punto")
func manos(mitad):
	# Las 11 armas con los guantes nuevos: 0 = primeras seis, 1 = el resto
	await sala(2, 0, 1, 1)
	g.quality.active = 1
	p = g.peers[1]
	for w in range(0, 6) if mitad == 0 else range(6, 11):
		p.protect = 9999.0
		p.body.position = Vector3(-9, 0.1, 9); p.body.velocity = Vector3.ZERO
		g.yaw = -0.7; g.pitch = 0.0
		p.unlock |= 1 << w
		p.weapon = w
		await delay(1.2)
		await foto("arma%02d" % w)
	cerrar("manos")

func mide(): return OS.get_cmdline_user_args().has("mide")
func medir(n):
	# Tiempo medio de cuadro con el mundo quieto: sirve para comparar versiones en el mismo equipo
	g.set_physics_process(false)
	for k in 3: await RenderingServer.frame_post_draw
	var lista = []
	for k in 40:
		var t = Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		lista.append((Time.get_ticks_usec() - t) / 1000.0)
	lista.sort()
	print("FOTO medida ", n, "  mediana ", snappedf(lista[20], 0.1), "  minimo ", snappedf(lista[2], 0.1), " ms")
	g.set_physics_process(true)

func perfil_valle():
	var a = g.wild.world.a; var ab = g.wild.world.abandono
	await medir("todo")
	var hz = a.find_children("*", "MultiMeshInstance3D", true, false).filter(func(n): return n.material_override and n.material_override is ShaderMaterial and n.material_override.shader == preload("res://verde/Matas.gdshader") or n.multimesh and n.multimesh.mesh and n.multimesh.mesh.get_surface_count() and n.multimesh.mesh.surface_get_material(0) is ShaderMaterial and n.multimesh.mesh.surface_get_material(0).shader == preload("res://verde/Matas.gdshader"))
	for n in hz: n.visible = false
	await medir("sin plantas (%d)" % hz.size())
	for n in ab.chatarra: n.visible = false
	await medir("y sin autos")
	ab.polen.visible = false
	for m in [a.district294.simple, a.district294.skin]: m.set_shader_parameter("verde", 0.0)
	await medir("y sin hiedra en muros")
	a.atmosphere.background_mode = Environment.BG_COLOR
	await medir("y sin cielo")
	var suelos = a.find_children("*", "MeshInstance3D", true, false).filter(func(n): var m = n.material_override; return m is ShaderMaterial and m.shader == preload("res://atmosfera/SueloLigero.gdshader"))
	for n in suelos: n.visible = false
	await medir("y sin suelo (%d)" % suelos.size())

func perfil_valpo():
	# Oculta una pieza cada vez y la vuelve a mostrar
	await medir("todo")
	var mapa = {}
	for n in g.arena.find_children("*", "GeometryInstance3D", true, false):
		if not n.is_visible_in_tree(): continue
		var k = String(n.name).rstrip("0123456789")
		if k.begins_with("@"): k = "sin nombre"
		if not mapa.has(k): mapa[k] = []
		mapa[k].append(n)
	for k in ["Porteno", "Ropa", "Palmeras", "Vegetacion", "Gaviotas", "sin nombre"]:
		if not mapa.has(k): print("FOTO no hay ", k); continue
		for n in mapa[k]: n.visible = false
		await medir("sin " + k)
		for n in mapa[k]: n.visible = true
	print("FOTO piezas ", mapa.keys())
	var mat = g.arena.find_child("Porteno", true, false).material_override
	var cod = mat.shader.code
	mat.shader.code = cod.replace("	ALBEDO=c;", "	ALBEDO=c;").replace("void fragment(){", "void fragment(){ if(true){ALBEDO=tinte;}else{").rstrip("\n ").trim_suffix("}") + "}}"
	await medir("shader plano")

func volcar(mapa):
	# Vuelca la geometria visible del mapa para trabajarla en Blender
	await sala(2, mapa, 1, 1)
	var a = g.arena
	var salida = FileAccess.open("user://mapa.bin", FileAccess.WRITE)
	var lista = []
	for n in a.find_children("*", "MeshInstance3D", true, false) + a.find_children("*", "MultiMeshInstance3D", true, false):
		var malla = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n.multimesh else null)
		if not malla: continue
		var veces = [n.global_transform] if n is MeshInstance3D else range(n.multimesh.instance_count).map(func(i): return n.global_transform * n.multimesh.get_instance_transform(i))
		for k in malla.get_surface_count():
			var arr = malla.surface_get_arrays(k)
			var v = arr[Mesh.ARRAY_VERTEX]; var c = arr[Mesh.ARRAY_COLOR]; var u = arr[Mesh.ARRAY_TEX_UV]; var ix = arr[Mesh.ARRAY_INDEX]; var w = arr[Mesh.ARRAY_TEX_UV2] if mapa == 6 else null
			var mat = n.material_override if n.material_override else malla.surface_get_material(k)
			var fila = { "nombre": String(n.name), "ruta": String(a.get_path_to(n)), "tipo": n.get_meta("tipo", -1), "v": v.size(), "c": 0 if c == null else c.size(), "u": 0 if u == null else u.size(), "i": 0 if ix == null else ix.size(), "w": 0 if w == null else w.size(), "mat": "" if not mat else (mat.shader.resource_path if mat is ShaderMaterial and mat.shader else ("std " + (mat.albedo_color.to_html() if mat is StandardMaterial3D else ""))), "t": veces.map(func(t): return [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]), "pos": salida.get_position() }
			salida.store_buffer(v.to_byte_array())
			if fila.c: salida.store_buffer(c.to_byte_array())
			if fila.u: salida.store_buffer(u.to_byte_array())
			if fila.i: salida.store_buffer(ix.to_byte_array())
			if fila.w: salida.store_buffer(w.to_byte_array())
			lista.append(fila)
	salida.close()
	var f = FileAccess.open("user://mapa.json", FileAccess.WRITE); f.store_string(JSON.stringify(lista)); f.close()
	print("FOTO mallas ", lista.size())
	get_tree().quit()

func maletin():
	# Plantar no gana: hay 30 s de defensa y el rival puede cortar
	await sala(0, 6, 1)
	var d = g.duel; var m = g.golpe
	var o = null
	for x in g.peers.values(): if x != p: o = x
	g.war.skills = g.war.skills.map(func(_x): return 0)
	var ronda = func():
		if d.phase == d.CORTE: g.timer = 0.0
		await esperar(func(): return d.phase == d.PREVIA, 6)
		g.timer = 0.04
		await esperar(func(): return d.phase == d.VIVA, 3)
		p.protect = 9999.0; o.protect = 9999.0
	var planta = func():
		m.take(p)
		p.body.position = g.arena.free_place(d.SITES[0]); p.body.velocity = Vector3.ZERO
		o.body.position = g.arena.free_place(Vector3(g.maps25.map.w - 6.0, 0, g.maps25.map.h - 6.0))
		for i in 200:
			p.hold = 0.3
			o.hold = 0.0
			await get_tree().physics_frame
			if d.phase != d.VIVA: break
	p.protect = 9999.0; o.protect = 9999.0
	var arma = d.main[p.slot]
	await planta.call()
	assert_ok(d.phase == d.CARGA and d.armed == 0 and g.points == [0.0, 0.0], "Plantar abre la defensa y nadie gana todavia")
	assert_ok(absf(g.timer - 30.0) < 0.5 and m.owner == -1, "Quedan 30 s  %.1f" % g.timer)
	assert_ok(d.attack == g.team[p.slot] and p.weapon == arma, "Quien planta recupera su arma y defiende")
	var t0 = g.timer
	while d.phase == d.CARGA and t0 - g.timer < 31.0:
		o.body.position = g.arena.free_place(Vector3(g.maps25.map.w - 6.0, 0, g.maps25.map.h - 6.0))
		await get_tree().physics_frame
	assert_ok(d.phase >= d.CORTE and g.points[g.team[p.slot]] == 1.0 and d.msg.contains("Detonación"), "A los 30 s explota y gana quien lo planto  " + d.msg)
	await ronda.call()
	assert_ok(d.armed == -1 and m.pos.distance_to(m.start) < 0.1, "Ronda nueva con el maletin en el centro")
	await planta.call()
	assert_ok(d.phase == d.CARGA, "Plantado otra vez")
	o.body.position = g.arena.free_place(d.SITES[0] + Vector3(1.4, 0, 0)); o.body.velocity = Vector3.ZERO
	p.body.position = g.arena.free_place(Vector3(-g.maps25.map.w + 6.0, 0, -g.maps25.map.h + 6.0))
	t0 = g.timer
	await esperar(func(): return d.phase != d.CARGA, 12)
	assert_ok(d.msg.contains("desactivado") and g.points[g.team[o.slot]] == 1.0, "El bot rival lo desactiva y gana  %.1f s  %s" % [t0 - g.timer if g.timer < t0 else 0.0, d.msg])
	cerrar("maletin")
func rondas(tipo, mapa, semilla = 0):
	# Partida completa entre bots: como terminan las rondas y cuanto duran
	seed(900 + mapa + tipo * 10 + semilla * 131)
	g.quality.limit = 0
	await sala(tipo, mapa, 7, 2)
	seed(900 + mapa + tipo * 10 + semilla * 131)
	var d = g.duel
	var ini = 0.0; var plantado = -1.0; var antes = d.phase; var lista = []
	var ticks = 0
	# El jugador humano no se mueve: se aparta junto a un bot rival para que queden 3 contra 3
	var parejos = func():
		p.dead = 99999.0
		for o in g.peers.values():
			if g.team[o.slot] != g.team[p.slot]: o.dead = 99999.0; break
	parejos.call()
	ini = g.stage_time
	while d.phase != d.FINAL and ticks < 60 * 1100:
		await get_tree().physics_frame
		ticks += 1
		if d.phase != antes:
			if d.phase == d.VIVA: ini = g.stage_time; plantado = -1.0
			if d.phase == d.VIVA: parejos.call()
			if d.phase == d.CARGA: plantado = g.stage_time
			if d.phase >= d.CORTE: lista.append([roundi(g.stage_time - ini), roundi(plantado - ini) if plantado >= 0.0 else -1, d.msg])
			if d.phase == d.PREVIA: g.timer = 0.1
			antes = d.phase
	for l in lista: print("RESULTADO07 ronda ", l)
	if tipo == 3: print("RESULTADO07 ronda [capturas %s, bajas %s]" % [d.flag.scores(), g.points])
	assert_ok(d.phase == d.FINAL, "La partida termina")
	cerrar("rondas%d%d" % [tipo, mapa])
func lan_maletin(anfitrion, mapa = 6):
	if anfitrion:
		g.sala.map = mapa; g.sala.kind = 0; g.sala.cap = 4; g.sala.bots = 0
		g.sala.host("", false)
		assert_ok(await esperar(func(): return g.roster.keys().any(func(k): return k > 1), 25), "Entra el invitado")
		await delay(0.6)
		g.sala.start()
	else:
		await delay(2.0)
		g.sala.join("127.0.0.1", "")
	assert_ok(await esperar(func(): return g.phase == 5 and not g.busy and not g.pending and g.peers.size() >= 2 and g.duel.enabled, 30), "Partida cargada")
	if anfitrion: g.timer = 0.04
	assert_ok(await esperar(func(): return g.duel.is_live(), 16), "Partida en vivo")
	assert_ok(g.maps25.grande and g.maps25.current == mapa, "Los dos equipos cargan %s grande" % g.maps25.NAMES[g.maps25.current])
	var d = g.duel
	if anfitrion:
		p = g.peers[1]
		var inv = null
		for k in g.peers: if k > 1: inv = g.peers[k]
		p.protect = 9999.0; inv.protect = 9999.0
		g.golpe.take(p)
		p.body.position = g.arena.free_place(d.SITES[1])
		for i in 200:
			p.hold = 0.3
			await get_tree().physics_frame
			if d.phase != d.VIVA: break
		assert_ok(d.phase == d.CARGA and d.armed == 1, "Plantado en B")
		await delay(1.5)
		inv.body.position = g.arena.free_place(d.SITES[1] + Vector3(1.4, 0, 0))
		assert_ok(await esperar(func(): return d.phase != d.CARGA, 14), "Termina la defensa")
		assert_ok(d.msg.contains("desactivado") and g.points[g.team[inv.slot]] == 1.0, "Lo desactiva el invitado  " + d.msg)
		await delay(1.5)
	else:
		p = g.peers[g.local_id]
		assert_ok(await esperar(func(): return d.phase == d.CARGA and d.armed == 1, 12), "El invitado ve el maletin plantado")
		assert_ok(g.timer > 25.0 and g.timer <= 30.0, "Ve la cuenta  %.1f" % g.timer)
		assert_ok(await esperar(func(): return p.body.position.distance_to(d.SITES[1]) < 4.0, 8), "Llega a B")
		push_key(KEY_E, true)
		assert_ok(await esperar(func(): return d.runner == p.slot and d.action > 0.3, 5), "Ve su avance al desactivar  %.2f" % d.action)
		assert_ok(await esperar(func(): return d.phase >= d.CORTE, 8), "Ve el final  " + d.msg)
		push_key(KEY_E, false)
	cerrar("maletin-lan " + ("anfitrion" if anfitrion else "invitado"))

func oculto(n):
	# Recorre puntos al azar: lo que se ve no puede cambiar por ocultar lo tapado, ni haber pantallas casi negras
	var extra = OS.get_cmdline_user_args()
	g.quality.limit = 0
	await sala(0 if n >= 10 else 2, n % 10, 1)
	g.quality.adaptive = false; g.quality.active = int(extra[1]) if extra.size() > 1 else 1; g.quality.apply()
	await delay(0.4)
	g.set_physics_process(false); g.set_process(false)
	for x in get_tree().root.find_children("*", "CanvasLayer", true, false): x.visible = false
	for x in g.get_children(): if x is CanvasItem: x.visible = false
	if g.gun: g.gun.visible = false
	var rng = RandomNumberGenerator.new(); rng.seed = int(extra[2]) if extra.size() > 2 else 5
	var negro = int(extra[3]) if extra.size() > 3 else 2000
	var m = g.maps25.map; var vp = get_viewport(); var fin = Time.get_ticks_msec() + 40000; var k = 0; var malos = 0; var negros = 0
	while Time.get_ticks_msec() < fin:
		var q = g.arena.free_place(Vector3(rng.randf_range(-m.w, m.w) * 0.97, 0, rng.randf_range(-m.h, m.h) * 0.97)) - Vector3.UP * 1.06
		q += Vector3(rng.randf_range(-0.45, 0.45), 1.55 if rng.randf() < 0.75 else rng.randf_range(1.0, 2.9), rng.randf_range(-0.45, 0.45))
		g.cam.global_position = q
		g.cam.rotation = Vector3(rng.randf_range(-0.25, 0.25), rng.randf() * TAU, 0)
		var im = []
		for on in [true, false]:
			vp.use_occlusion_culling = on
			for i in 2: await RenderingServer.frame_post_draw
			var c = vp.get_texture().get_image(); c.resize(96, 54, Image.INTERPOLATE_BILINEAR); im.append(c)
		var dif = 0; var osc = 0
		for y in 54:
			for x in 96:
				var c0 = im[0].get_pixel(x, y); var c1 = im[1].get_pixel(x, y)
				if absf(c0.r - c1.r) + absf(c0.g - c1.g) + absf(c0.b - c1.b) > 0.25: dif += 1
				if c0.get_luminance() < 0.03: osc += 1
		k += 1
		if dif > 50 or osc > negro:
			malos += int(dif > 50); negros += int(osc > negro)
			print("  nace oculto m%d %s giro %.2f distinto %.1f%% negro %.1f%%" % [n, g.cam.position.snappedf(0.01), g.cam.rotation.y, dif / 51.84, osc / 51.84])
			if malos + negros <= 6:
				vp.use_occlusion_culling = true
				for i in 2: await RenderingServer.frame_post_draw
				await foto("oculto%d" % (malos + negros))
	print("RESULTADO07 oculto%d vistas=%d cambian=%d negras=%d fallos=%d" % [n, k, malos, negros, malos + negros])
	get_tree().quit(0)
func piso(q, alto = 1.2):
	# Distancia del cuerpo al suelo solido que tiene debajo; INF si no hay nada
	var r = PhysicsRayQueryParameters3D.create(q + Vector3.UP * alto, q + Vector3.DOWN * 30.0, 1)
	var h = g.get_world_3d().direct_space_state.intersect_ray(r)
	return INF if h.is_empty() else q.y - h.position.y
func techo_abajo(q):
	# Si el terreno empieza por encima de los pies, el jugador esta enterrado
	var r = PhysicsRayQueryParameters3D.create(q + Vector3.UP * 30.0, q + Vector3.UP * 0.3, 1)
	var h = g.get_world_3d().direct_space_state.intersect_ray(r)
	return 0.0 if h.is_empty() else h.position.y - q.y
func pisos(n):
	# Todas las salidas y reapariciones de cada regla, comparadas con el suelo y los choques reales
	g.quality.limit = 0
	await sala(0 if n >= 10 else 2, n % 10, 9)
	g.set_physics_process(false); g.set_process(false)
	var casos = []
	for o in g.peers.values(): casos.append(["sala%d inicio" % g.sala.kind, o.slot, g.duel.home(o.slot)])
	var gente = g.peers.values(); var antes = gente.map(func(o): return o.body.position)
	for o in gente:
		for quien in gente:
			# un rival parado en cada salida obliga a buscar las alternativas
			if g.team[quien.slot] != g.team[o.slot]: quien.body.position = antes[gente.find(o)]
			casos.append(["sala%d vuelta" % g.sala.kind, o.slot, g.war.safe_spawn(o, g.duel.home(o.slot))])
			quien.body.position = antes[gente.find(quien)]
	g.sala.active = false; var rv = g.rival.on
	for regla in [0, 3, 4, 5, 6, 7]:
		for riv in ([false, true] if regla == 0 else [false]):
			g.war.rule = regla; g.rival.on = riv
			for o in gente:
				if o.slot > 3: continue
				casos.append(["antiguo regla %d%s inicio" % [regla, " riv" if riv else ""], o.slot, g.duel.home(o.slot)])
				for quien in gente:
					if quien == o or quien.slot > 3: continue
					quien.body.position = g.duel.home(o.slot)
					casos.append(["antiguo regla %d%s vuelta" % [regla, " riv" if riv else ""], o.slot, g.war.safe_spawn(o, g.duel.home(o.slot))])
					quien.body.position = antes[gente.find(quien)]
	g.rival.on = rv
	var forma = CapsuleShape3D.new(); forma.radius = 0.3; forma.height = 1.5
	var vistos = {}
	for c in casos:
		var q = c[2]; var clave = "%s %s" % [c[0], q.snappedf(0.1)]
		if vistos.has(clave): continue
		vistos[clave] = 1
		var suelo = g.maps25.suelo(q)
		var pr = PhysicsShapeQueryParameters3D.new(); pr.shape = forma; pr.collision_mask = 1; pr.transform.origin = q + Vector3.UP * 1.1
		var dentro = not g.get_world_3d().direct_space_state.intersect_shape(pr, 1).is_empty()
		if q.y < suelo - 0.15 or dentro or piso(q) > 1.5:
			failures += 1; print("  nace MAL m%d %s slot %d %s suelo %.2f dentro %s piso %.2f" % [n, c[0], c[1], q.snappedf(0.01), suelo, dentro, piso(q)])
	print("RESULTADO07 pisos%d puntos=%d fallos=%d" % [n, vistos.size(), failures])
	get_tree().quit(0)
func vista_lan(anfitrion):
	var orden = OS.get_cmdline_user_args()[1].split(",")  # p. ej. 62,60  mapa y modo
	if anfitrion:
		g.sala.map = int(orden[0][0]); g.sala.kind = int(orden[0][1]); g.sala.cap = 4; g.sala.bots = 1; g.sala.host("", false)
		assert_ok(await esperar(func(): return g.roster.keys().any(func(k): return k > 1) or g.sala.humans.size() > 1, 40), "Entra el invitado")
	else:
		await delay(3.0); g.sala.join("127.0.0.1", "")
	var previa = -1; var k = 0
	for o in orden:
		if anfitrion:
			await delay(1.0)
			g.sala.map = int(o[0]); g.sala.kind = int(o[1]); g.sala.refresh()
			await delay(0.5); g.sala.start()
		var ok = await esperar(func(): return g.serial != previa and g.phase == 5 and not g.busy and not g.pending and g.peers.has(g.local_id), 90)
		assert_ok(ok, "partida %s cargada  codigo %d serie %d  t %.1f  listos %s" % [o, g.maps25.codigo(), g.serial, Time.get_unix_time_from_system() - 1.7e9, g.ack])
		if not ok: break
		previa = g.serial
		if anfitrion:
			for x in g.peers.values(): x.protect = 9999.0
			await esperar(func(): return g.phase < 0, 24)
			g.sala.lobby("")
		else:
			await delay(2.0)
			var me = g.peers[g.local_id]
			print("  nace vista %s codigo %d calidad %d pos %s suelo %.2f cam %s slot %d" % [o, g.maps25.codigo(), g.quality.active, me.body.position, g.maps25.suelo(me.body.position), g.cam.position, me.slot])
			await foto("vista%d_%s" % [k, o])
			await delay(1.0)
			g.yaw += 1.6
			await delay(0.5); await foto("vista%d_%s_b" % [k, o])
			await esperar(func(): return g.phase < 0, 60)
		k += 1
	cerrar("vista")
func vuelve(anfitrion, mapa, pegado):
	# El invitado se corta (o su PC no responde 20 s al cargar). Tiene que quedar en el MISMO mapa y parado en el suelo
	if anfitrion:
		g.sala.map = mapa; g.sala.kind = 0; g.sala.cap = 6; g.sala.bots = 2
		g.sala.host("", false)
		assert_ok(await esperar(func(): return g.sala.humans.size() > 1, 25), "Entra el invitado")
		await delay(0.6); g.sala.start()
	else:
		await delay(2.0); g.sala.join("127.0.0.1", "")
		if pegado:
			await esperar(func(): return g.phase == 5, 20)
			OS.delay_msec(20000)
	assert_ok(await esperar(func(): return g.phase == 5 and not g.busy and not g.pending and g.peers.size() >= 4, 45), "cargado, codigo %d" % g.maps25.codigo())
	if anfitrion:
		for o in g.peers.values(): o.protect = 9999.0
		if pegado: assert_ok(g.sala.humans.size() > 1 and g.ack.size() > 1, "El invitado lento sigue en la sala")
		else:
			assert_ok(await esperar(func(): return g.sala.humans.size() == 1, 25), "El anfitrion nota el corte")
			assert_ok(await esperar(func(): return g.sala.humans.size() > 1 and not (false in g.ack.values()), 30), "El invitado volvio")
	elif not pegado:
		await delay(1.5)
		g.multiplayer.multiplayer_peer.get_peer(1).peer_disconnect_now()
		assert_ok(await esperar(func(): return g.phase < 0 or g.mode != "client", 10), "Corte")
		assert_ok(await esperar(func(): return g.phase == 5 and not g.busy and not g.pending and g.peers.size() >= 4, 40), "De vuelta")
	await delay(1.5)
	assert_ok(g.maps25.codigo() == mapa + 10, "Mapa grande en esta copia: codigo %d" % g.maps25.codigo())
	for o in g.peers.values():
		var q = o.body.position; var d = piso(q)
		assert_ok(d < 1.3 and d > -0.35, "slot %d en el suelo  %s  piso %.2f" % [o.slot, q.snappedf(0.1), d])
	await delay(3.0 if anfitrion else 0.5)
	cerrar("vuelve%d" % mapa)
func culpable():
	var e = OS.get_cmdline_user_args(); var n = int(e[1])
	g.quality.limit = 0
	await sala(0 if n >= 10 else 2, n % 10, 1)
	g.quality.adaptive = false; g.quality.active = 1; g.quality.apply()
	await delay(0.4); g.set_physics_process(false); g.set_process(false)
	for x in get_tree().root.find_children("*", "CanvasLayer", true, false): x.visible = false
	for x in g.get_children(): if x is CanvasItem: x.visible = false
	if g.gun: g.gun.visible = false
	g.cam.global_position = Vector3(float(e[2]), float(e[3]), float(e[4])); g.cam.rotation = Vector3(float(e[6]), float(e[5]), 0)
	get_viewport().use_occlusion_culling = false
	for i in 3: await RenderingServer.frame_post_draw
	await foto("culpable")
	var im = get_viewport().get_texture().get_image(); var pts = []
	for y in range(5, im.get_height(), 14):
		for x in range(5, im.get_width(), 14):
			if im.get_pixel(x, y).get_luminance() < 0.012: pts.append(Vector2i(x, y))
	print("RESULTADO07 puntos negros ", pts.size())
	var nodos = get_tree().root.find_children("*", "GeometryInstance3D", true, false).filter(func(o): return o.is_visible_in_tree())
	var lotes = [nodos]; var fin = Time.get_ticks_msec() + 45000; var hallados = 0
	while not lotes.is_empty() and Time.get_ticks_msec() < fin and hallados < 5:
		var l = lotes.pop_back()
		for o in l: o.visible = false
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		var i2 = get_viewport().get_texture().get_image(); var c = 0
		for q in pts: if i2.get_pixelv(q).get_luminance() > 0.012: c += 1
		for o in l: o.visible = true
		if c < 4: continue
		if l.size() == 1:
			hallados += 1
			var o = l[0]; var m = o.material_override if o.material_override else (o.mesh.surface_get_material(0) if o is MeshInstance3D and o.mesh else null)
			print("  nace culpable ", o.get_path(), " puntos ", c, " caja ", o.get_aabb(), " en ", o.global_position, " material ", m, " ", m.shader.resource_path if m is ShaderMaterial else "")
			if m is BaseMaterial3D: print("  nace    color ", m.albedo_color, " sombra ", m.shading_mode, " cull ", m.cull_mode)
		else: lotes.append(l.slice(0, l.size() / 2)); lotes.append(l.slice(l.size() / 2))
	get_tree().quit(0)
func nacer(anfitrion, mapa):
	# En red: dos personas, cada modo del mapa. Nadie nace bajo el suelo ni en otro mapa, visto desde los dos equipos
	if anfitrion:
		g.sala.map = mapa; g.sala.kind = 2; g.sala.cap = 6; g.sala.bots = 2
		g.sala.host("", false)
		assert_ok(await esperar(func(): return g.roster.keys().any(func(k): return k > 1), 25), "Entra el invitado")
	else:
		await delay(2.0)
		g.sala.join("127.0.0.1", "")
	var previa = -1
	for tipo in [2, 4, 0, 3]:
		if anfitrion:
			await delay(0.7)
			g.sala.kind = tipo; g.sala.refresh()
			await delay(0.5)
			g.sala.start()
		var lista = await esperar(func(): return g.serial != previa and g.phase == 5 and not g.busy and not g.pending and g.peers.size() >= 4 and g.sala.kind == tipo, 40)
		assert_ok(lista, "modo %d: cargado" % tipo)
		if not lista: break
		previa = g.serial
		for vez in 3:
			await delay(0.15 if vez == 0 else 1.1)
			if anfitrion and vez == 1: g.timer = minf(g.timer, 0.04)
			for id in g.peers:
				var o = g.peers[id]
				var q = o.body.position
				var d = piso(q)
				var malo = d > 1.3 or d < -0.35 or q.y < g.maps25.suelo(q) - 0.4
				if id == g.local_id or malo or (id > 1 and vez == 0): print("  nace m%d%s modo %d t%d %s slot %d pos %s piso %.2f suelo %.2f encima %.1f cam %.2f" % [mapa, "G" if g.maps25.grande else "", tipo, vez, "YO" if id == g.local_id else str(signi(id)), o.slot, q.snappedf(0.01), d, g.maps25.suelo(q), techo_abajo(q), g.cam.position.y - q.y])
				if malo: assert_ok(false, "modo %d: slot %d mal parado" % [tipo, o.slot])
		if anfitrion:
			await delay(0.8)
			g.sala.lobby("")
		else: await esperar(func(): return g.phase < 0, 12)
	cerrar("nace%d " % mapa + ("anfitrion" if anfitrion else "invitado"))

class Fin extends Node:
	# Ultimo nodo del cuadro: cierra la medida que abre la senal
	var t0 = 0; var t1 = 0; var fis = []; var pro = []; var g
	func _ready():
		process_priority = 9999; process_physics_priority = 9999
		get_tree().process_frame.connect(func(): t0 = Time.get_ticks_usec())
		get_tree().physics_frame.connect(func(): t1 = Time.get_ticks_usec())
	func _process(_d): pro.append([(Time.get_ticks_usec() - t0) * 0.001, g.stage_time])
	func _physics_process(_d): fis.append([(Time.get_ticks_usec() - t1) * 0.001, g.stage_time])
func cpu(tipo, mapa):
	# Costo de la logica por cuadro, sin dibujar, y momentos en que se dispara
	seed(40 + mapa)
	g.quality.limit = 0
	await sala(tipo, mapa, 7, 2)
	Engine.max_fps = 60
	var m = Fin.new(); m.g = g; get_tree().root.add_child(m)
	var fin = Time.get_ticks_msec() + 32000
	var cambios = []; var fase = -1; var muertos = 0
	while Time.get_ticks_msec() < fin:
		await get_tree().process_frame
		Engine.max_fps = 60
		p.protect = 9999.0
		if g.duel.phase != fase: fase = g.duel.phase; cambios.append([fase, snappedf(g.stage_time, 0.01)])
		if g.duel.phase in [g.duel.CORTE, g.duel.PREVIA]: g.timer = 0.0
		if g.duel.phase == g.duel.FINAL: break
	for par in [["fisica", m.fis], ["proceso", m.pro]]:
		var l = par[1]
		var v = l.map(func(x): return x[0]); v.sort()
		print("RESULTADO07 cpu %d%d %s  n %d  media %.2f  p50 %.2f  p95 %.2f  p99 %.2f  max %.2f ms" % [tipo, mapa, par[0], v.size(), v.reduce(func(x, y): return x + y, 0.0) / v.size(), v[v.size() / 2], v[int(v.size() * 0.95)], v[int(v.size() * 0.99)], v[-1]])
		l.sort_custom(func(x, y): return x[0] > y[0])
		print("RESULTADO07    picos ", l.slice(0, 8).map(func(x): return "%.1f@%.2f" % x))
	print("RESULTADO07    fases ", cambios)
	cerrar("cpu")

func llamadas():
	if DisplayServer.get_name() == "headless": return [0, 0]
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]
func piezas(m, n):
	# qa07-piezas<mapa><calidad>: llamadas de dibujo por grupo, con 8 jugadores a la vista
	printerr("RESULTADO07 inicio ", Time.get_ticks_msec())
	await sala(0, m, 7, 1)
	printerr("RESULTADO07 vivo ", Time.get_ticks_msec())
	g.quality.active = n
	g.quality.apply()
	p.protect = 9999.0
	g.set_physics_process(false)
	p.body.position = g.maps25.safe_point(Vector3(-float(g.maps25.map.spawn) * 0.5, 0.1, 3)) + Vector3.UP * 0.1
	g.yaw = -PI / 2; g.pitch = 0.0; p.yaw = g.yaw
	var i = 0
	for o in g.peers.values():
		if o == p: continue
		o.body.position = p.body.position + Vector3(9.0 + i * 1.6, 0, (i % 3 - 1) * 2.4); i += 1
	await delay(0.8)
	printerr("RESULTADO07 listo ", Time.get_ticks_msec())
	g.cam.position = p.body.position + Vector3.UP * 1.55; g.cam.rotation = Vector3(0, g.yaw, 0)
	get_viewport().scaling_3d_scale = 0.2
	var t = await llamadas()
	printerr("RESULTADO07 piezas %d%d total %d llamadas  %d tri" % [m, n, t[0], t[1]])
	var grupos = {}
	for q in g.find_children("*", "GeometryInstance3D", true, false):
		if not q.is_visible_in_tree(): continue
		var k = "otros"
		var x = q
		while x and x != g:
			if x == g.gun or x == g.cam: k = "arma"; break
			if x.get_script() and x.get_script().resource_path.contains("Figura"): k = "personajes"; break
			if x == g.arena: k = "mapa " + ("Obra" if q.name.begins_with("Obra") else (q.get_class() + ("" if q.name.begins_with("@") else " con nombre")))
			x = x.get_parent()
		if not grupos.has(k): grupos[k] = []
		grupos[k].append(q)
	var tipos = {}
	for q in grupos.get("mapa MeshInstance3D", []):
		var quien = q.get_parent()
		while quien and quien != g.arena and not quien.get_script() and quien.get_parent() != g.arena: quien = quien.get_parent()
		var mt = q.material_override if q.material_override else (q.mesh.surface_get_material(0) if q.mesh and q.mesh.get_surface_count() else null)
		var k = "%s < %s | %s | %s" % [q.mesh.get_class() if q.mesh else "-", "arena" if quien == g.arena else (quien.get_script().resource_path.get_file() if quien.get_script() else quien.name.rstrip("0123456789").left(12)), mt.shader.resource_path.get_file() if mt is ShaderMaterial else str(mt).left(18), "fin %d" % q.visibility_range_end]
		if not tipos.has(k): tipos[k] = [0, ""]
		tipos[k][0] += 1
		if tipos[k][0] < 4: tipos[k][1] += " %s" % (q.global_position.snappedf(0.1) if q.global_position.distance_to(g.cam.global_position) < 300.0 else "lejos")
	var lt = tipos.keys(); lt.sort_custom(func(x, y): return tipos[x][0] > tipos[y][0])
	for k in lt.slice(0, 22): printerr("RESULTADO07  tipo %4d  %s  %s" % [tipos[k][0], k, tipos[k][1]])
	var filas = []
	for k in grupos:
		for q in grupos[k]: q.visible = false
		var r = await llamadas()
		for q in grupos[k]: q.visible = true
		filas.append([t[0] - r[0], t[1] - r[1], k, grupos[k].size()])
	g.ui.visible = false
	var r = await llamadas()
	filas.append([t[0] - r[0], t[1] - r[1], "interfaz", 1])
	filas.sort_custom(func(x, y): return x[0] > y[0])
	for f in filas.slice(0, 12): if f[0] > 1: printerr("RESULTADO07    %4d llamadas %6d tri  %s (%d)" % f)
	cerrar("piezas")

func suave():
	# Regularidad de la camara corriendo en linea recta a distintos FPS (1.0 = paso perfecto)
	g.quality.limit = 0
	await sala(2, 0, 1, 0)
	p.protect = 9999.0
	caja(Vector3(0, ALTO - 0.5, 0), Vector3(500, 1, 30))
	for fps in [60, 50, 45, 37]:
		p.body.position = Vector3(-200, ALTO + 0.05, 0); p.body.velocity = Vector3.ZERO
		g.yaw = -PI / 2; g.pitch = 0.0
		push_key(KEY_W, true)
		await delay(0.8)
		var x0 = g.cam.position.x; var pasos_ = []; var t0 = Time.get_ticks_usec()
		for i in fps * 3:
			Engine.max_fps = fps
			await get_tree().process_frame
			var t = Time.get_ticks_usec()
			pasos_.append((g.cam.position.x - x0) / maxf(0.001, get_process_delta_time()))
			x0 = g.cam.position.x; t0 = t
		push_key(KEY_W, false)
		pasos_ = pasos_.slice(3)
		var m = pasos_.reduce(func(a, b): return a + b, 0.0) / pasos_.size()
		var malos = pasos_.filter(func(v): return absf(v / m - 1.0) > 0.35).size()
		print("RESULTADO07 suave %d FPS  velocidad %.2f m/s  desvio %.0f %%  cuadros a saltos %.0f %%" % [fps, m, 100.0 * sqrt(pasos_.reduce(func(a, b): return a + (b / m - 1.0) ** 2, 0.0) / pasos_.size()), 100.0 * malos / pasos_.size()])
	cerrar("suave")
func primera():
	# Cuanto cuesta en procesador la primera y la segunda vez de cada cosa
	g.quality.limit = 0
	await sala(0, 0, 3, 1)
	p.protect = 9999.0
	var o = null
	for x in g.peers.values(): if x != p: o = x
	var ms = func(f):
		var t = Time.get_ticks_usec(); f.call(); return (Time.get_ticks_usec() - t) * 0.001
	for w in 11:
		var a = [ms.call(func(): g.outfit(w)), ms.call(func(): o.model.arm292(w, g.bench292.kit(o)))]
		g.outfit(0); o.model.arm292(0, g.bench292.kit(o))
		var b = [ms.call(func(): g.outfit(w)), ms.call(func(): o.model.arm292(w, g.bench292.kit(o)))]
		print("RESULTADO07 primera arma %-14s mano %.1f / %.1f ms   rival %.1f / %.1f ms" % [g.TYPE[w], a[0], b[0], a[1], b[1]])
	cerrar("primera")

func trabas(m):
	# Cuadro mas largo cuando algo aparece por primera vez, frente al cuadro normal
	g.quality.limit = 0
	await sala(0, m, 3, 1)
	printerr("RESULTADO07 vivo ", Time.get_ticks_msec())
	g.quality.active = 1; g.quality.apply(); g.quality.auto_next = false
	get_viewport().scaling_3d_scale = 0.3
	p.protect = 9999.0
	g.set_physics_process(false)
	p.body.position = g.maps25.safe_point(Vector3(-float(g.maps25.map.spawn) * 0.5, 0.1, 3)) + Vector3.UP * 0.1
	g.yaw = -PI / 2; g.pitch = 0.0
	var o = null
	for x in g.peers.values(): if x != p: o = x
	o.body.position = p.body.position + Vector3(7, 0, 0)
	var peor = func(n):
		var maxi_ = 0.0
		for i in n:
			var t = Time.get_ticks_usec()
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			maxi_ = maxf(maxi_, (Time.get_ticks_usec() - t) * 0.001)
		return maxi_
	var primero = await peor.call(3)
	await peor.call(6)
	var base = await peor.call(6)
	var f = p.body.position + Vector3(4, 1.5, 0)
	var filas = {"entrar": primero, "normal": base}
	p.weapon = 2; filas["cambiar a escopeta"] = await peor.call(3)
	g.efectos07.disparo(f, Vector3.RIGHT, 2, true, 1); filas["disparo"] = await peor.call(3)
	g.efectos07.golpe(f, Vector3.UP, "flesh", 1, true); filas["impacto"] = await peor.call(3)
	g.duel.smoke.append([f + Vector3(6, 0, 0), g.stage_time - 0.4, 0]); g.duel.phase = 1; filas["granada de humo"] = await peor.call(3)
	g.quality.active = 0; g.quality.apply(); get_viewport().scaling_3d_scale = 0.3; filas["bajar a Minimo"] = await peor.call(3)
	g.quality.active = 1; g.quality.apply(); get_viewport().scaling_3d_scale = 0.3; filas["volver a Bajo"] = await peor.call(3)
	for v in 3:
		for n in [0, 1]:
			var t = Time.get_ticks_usec()
			g.quality.active = n; g.quality.apply(); get_viewport().scaling_3d_scale = 0.3
			var cpu_ = (Time.get_ticks_usec() - t) * 0.001
			var t2 = [await peor.call(1), await peor.call(1), await peor.call(1)]
			printerr("RESULTADO07 cambio a %d  cpu %.1f ms  cuadros %s" % [n, cpu_, t2])
	for k in filas: printerr("RESULTADO07 traba %-20s %.0f ms" % [k, filas[k]])
	await foto("trabas")
	cerrar("trabas")

func fotomale():
	await sala(0, 0, 3, 1)
	g.quality.active = 1; g.quality.apply()
	var d = g.duel; var m = g.golpe
	for o in g.peers.values(): o.protect = 9999.0
	g.golpe.take(p)
	p.body.position = g.arena.free_place(d.SITES[0] + Vector3(-1.5, 0, 2.0))
	for i in 200:
		p.hold = 0.3
		await get_tree().physics_frame
		if d.phase != d.VIVA: break
	g.set_physics_process(false)
	var mirar = func(q):
		p.body.position = g.arena.free_place(q) - Vector3.UP * 0.98
		var v = d.SITES[0] - p.body.position
		g.yaw = atan2(-v.x, -v.z); g.pitch = -0.08
	mirar.call(d.SITES[0] + Vector3(-7, 0, 3))
	await delay(0.4); await foto("defiende")
	d.attack = 1 - g.team[p.slot]; d.runner = p.slot; d.current = 0; d.action = 0.45; p.weapon = 1
	mirar.call(d.SITES[0] + Vector3(-2, 0, 1.5))
	await delay(0.3); await foto("desactiva")
	mirar.call(d.SITES[0] + Vector3(-13, 0, 4))
	d.runner = -1; d.win(d.attack, "Detonación")
	for i in 3: await get_tree().process_frame
	await foto("explota")
	cerrar("fotomale")

func grande10(i = 6):
	# Mapa grande: tamaño segun el modo, todo conectado y bots que llegan a cada punto
	g.quality.limit = 0
	await sala(0, i, 3, 2)
	var m = g.maps25; var d = g.duel; var a = g.arena
	var w = int(m.map.w); var h = int(m.map.h); var sp = int(m.map.spawn)
	assert_ok(m.grande and w > m.details[i].w and m.codigo() == 10 + i, "Golpe y fuga usa el mapa grande de " + m.NAMES[i])
	if i == 6:
		assert_ok(absf(d.SITES[0].y - 3.4) < 0.01 and d.SITES[1].y == 0.0, "A esta en el cerro y B en el puerto")
		for t in [[Vector3(0, 0, -45), 3.4], [Vector3(-54, 0, -24.5), 1.7], [Vector3(0, 0, 0), 0.0]]: assert_ok(absf(m.suelo(t[0]) - t[1]) < 0.01, "Altura del suelo en %s" % t[0])
	var base = Vector3(-sp, 0, 0)
	for q in [["A", d.SITES[0]], ["B", d.SITES[1]], ["rival", Vector3(sp, 0, 0)]]:
		var r = a.path(base, m.safe_point(q[1])); var largo = 0.0
		for k in range(1, r.size()): largo += r[k].distance_to(r[k - 1])
		print("RESULTADO07 camino a %s: %.0f m" % [q[0], largo]); assert_ok(largo > 90.0, "Hay camino a " + q[0])
	# Suelo libre sin acceso: inundacion desde la base
	var libre = 0; var visto = { Vector2i(-sp, 0): 1 }; var cola = [Vector2i(-sp, 0)]
	while not cola.is_empty():
		var c = cola.pop_back()
		for e in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var v = c + e
			if a.red.is_in_boundsv(v) and not a.red.is_point_solid(v) and not visto.has(v): visto[v] = 1; cola.append(v)
	for x in range(-w + 1, w):
		for z in range(-h + 1, h): libre += int(not a.red.is_point_solid(Vector2i(x, z)))
	print("RESULTADO07 celdas %d, con acceso %d" % [libre, visto.size()]); assert_ok(libre - visto.size() < 12, "Todo el suelo libre se alcanza")
	# Un bot sin rivales lleva el maletin a cada punto
	for o in g.peers.values(): o.protect = 99999.0
	var bot = null; var id = 0
	for k in g.peers:
		if k < 0 and bot == null: bot = g.peers[k]; id = k
		elif k < 0: g.peers[k].dead = 99999.0
	p.dead = 99999.0
	for k in 2:
		d.phase = d.VIVA; d.armed = -1; g.timer = 100.0; g.golpe.owner = -1
		for o in g.peers.values(): if o != bot: o.dead = 99999.0
		bot.body.position = a.free_place(Vector3(sp if g.team[bot.slot] == 1 else -sp, 0, 6)) - Vector3.UP * 0.98
		g.golpe.take(bot); g.golpe.route = k; d.orders = [-1, -1]
		var t0 = g.stage_time; var lejos = 0.0
		while d.armed < 0 and g.stage_time - t0 < 60.0:
			for n in 2: control_vivos(bot)
			await get_tree().physics_frame
		print("RESULTADO07 bot planta en %s a los %.1f s, en %s" % ["AB"[k], g.stage_time - t0, bot.body.position]); assert_ok(d.armed == k, "El bot llega y planta en " + "AB"[k])
	cerrar("grande%d" % i)
func control_vivos(bot):
	# que la ronda no termine por falta de rivales
	for o in g.peers.values():
		if g.team[o.slot] != g.team[bot.slot]: o.dead = 0.0; o.hp = 150; o.body.position = Vector3((g.maps25.map.spawn + 2) * (1 if g.team[o.slot] == 1 else -1), 0.1, 5); o.protect = 9999.0; return

func barrio(n, mitad):
	# qa07-barrio<calidad><mitad 0-2>: recorrido por Valparaiso grande, con tiempo por cuadro
	await sala(0, 6, 1, 1)
	print("FOTO grande ", g.maps25.grande)
	g.quality.active = n
	g.quality.apply()
	p = g.peers[1]
	var vistas = {"salida": [Vector3(-96, 0, 0), Vector3(-60, 2.5, -3)], "plaza": [Vector3(-16, 0, 5), Vector3(4, 3.5, -14)], "sitio_a": [Vector3(9, 3.4, -39), Vector3(-1, 5.2, -50)], "sitio_b": [Vector3(-11, 0, 40), Vector3(1, 2.4, 50)],
		"escala": [Vector3(-54, 0, -12), Vector3(-54, 4.5, -28)], "cerro": [Vector3(-60, 3.4, -44), Vector3(-30, 5.5, -48)], "dentro": [Vector3(-60, 3.4, -60), Vector3(-70, 5, -64)], "taller": [Vector3(-39, 0, -9), Vector3(-50, 1.6, -12)],
		"puerto": [Vector3(-70, 0, 40), Vector3(-30, 3, 52)], "calle": [Vector3(-90, 0, 18.5), Vector3(-40, 2.5, 19)], "muelle": [Vector3(30, 0, 62), Vector3(70, 1, 74)], "alto": [Vector3(-70, 30, 70), Vector3(10, 0, -20)]}
	var i = -1
	for k in vistas:
		i += 1
		if i % 3 != mitad: continue
		p.protect = 9999.0
		var q = vistas[k]
		var lugar = q[0]
		if k != "alto": lugar = g.arena.free_place(q[0]) - Vector3.UP * 0.9
		p.body.position = lugar; p.body.velocity = Vector3.ZERO
		var d = q[1] - (p.body.position + Vector3.UP * 1.55)
		g.yaw = atan2(-d.x, -d.z); g.pitch = atan2(d.y, Vector2(d.x, d.z).length())
		p.yaw = g.yaw; p.pitch = g.pitch
		await delay(0.5 if k != "alto" else 0.05)
		if k == "alto": g.set_physics_process(false); g.cam.position = lugar; g.cam.rotation = Vector3(g.pitch, g.yaw, 0)
		if mide(): await medir(k)
		else: await foto(k)
		medir_uno(k)
		g.set_physics_process(true)
	if mitad == 1 and not mide():
		push_key(KEY_M, true); await delay(0.5); await foto("plano"); push_key(KEY_M, false)
	cerrar("barrio")
func menus():
	# Capturas de los menus que muestran los ocho mapas, y del plano con M en uno grande
	await delay(1.0)
	g.maps25.pick = 7; g.maps25.open_menu(); await delay(0.4); await foto("frentes")
	g.maps25.box.hide()
	g.sala.menu.open(); await delay(0.4)
	g.sala.menu.config05.choose(0); g.sala.menu.config05.pick_map(7); await delay(0.3); await foto("sala")
	g.sala.menu.config05.choose(2); await delay(0.3); await foto("sala_corto")
	await sala(0, 7, 5, 1)
	await delay(0.6)
	push_key(KEY_M, true); await delay(0.5); await foto("plano"); push_key(KEY_M, false)
	cerrar("menus")

func postal(m):
	# Vistas altas sin interfaz ni arma, para la foto del mapa en el menu
	g.quality.active = 3; g.quality.adaptive = false; g.quality.limit = 0
	await sala(2, m, 1)
	await delay(0.8)
	g.set_physics_process(false); g.set_process(false)
	for x in get_tree().root.find_children("*", "CanvasLayer", true, false): x.visible = false
	for x in g.get_children(): if x is CanvasItem: x.visible = false
	if g.gun: g.gun.visible = false
	var a = g.maps25.map.w * 0.5; var b = g.maps25.map.h * 0.5; var n = 0
	var vistas = [[-0.62, 6.5, 0.7, 0.0, 0.0], [0.55, 7.5, 0.75, -0.1, 0.0], [-0.7, 5.0, -0.1, 0.4, 0.0], [0.05, 9.0, 0.8, 0.0, -0.3]]
	if m == 2: vistas = [[-0.75, 2.6, 0.02, 0.2, 0.0], [-0.4, 2.8, 0.45, 0.3, 0.0], [0.1, 2.6, 0.5, 0.0, -0.4], [-0.62, 2.4, -0.3, 0.3, -0.2]]
	for v in vistas:
		g.cam.global_position = Vector3(v[0] * a, v[1], v[2] * b)
		g.cam.look_at(Vector3(v[3] * a, 2.4, v[4] * b)); g.cam.fov = 70
		await delay(0.5)
		await foto("postal%d" % n); n += 1
	cerrar("postal")

# ---- El Ultimo Tren: recorre el nivel entero como lo haria una persona
func ir(o, q, mira = null):
	o.body.position = g.arena.free_place(q) - Vector3.UP * 1.0
	o.body.velocity = Vector3.ZERO
	if mira != null:
		var v = mira - o.body.position - Vector3.UP * 1.6
		o.yaw = atan2(-v.x, -v.z); o.pitch = atan2(v.y, Vector2(v.x, v.z).length())
		if o == g.peers.get(g.multiplayer.get_unique_id() if g.mode == "client" else 1): g.yaw = o.yaw; g.pitch = o.pitch
func tren13(modo):
	g.quality.limit = 0
	g.quality.adaptive = false
	var T = g.tren
	if modo == "menu":
		g.quality.active = 1
		await delay(1.0); await foto("m0")
		g.central291.choose(2); await delay(0.5); await foto("m1")
		g.central291.open_profile() if g.central291.has_method("open_profile") else null
		await delay(0.8); await foto("m2")
		g.central291.select_suit(5); await delay(0.5); await foto("m3"); g.central291.close_profile()
		T.abrir(false); await delay(0.4); await foto("m4"); cerrar("menu"); return
	var cli = modo == "-cliente"; var host = modo == "-host"; var fotos13 = modo.begins_with("foto")
	seed(1313)
	if fotos13: g.quality.active = int(OS.get_environment("CAL")) if OS.has_environment("CAL") else 1; g.quality.apply()
	if cli:
		await delay(2.5); g.ui.address.text = "127.0.0.1"; g.join()
	else:
		T.abrir(host); T.empezar(false)
		if host:
			assert_ok(await esperar(func(): return g.roster.size() >= 2, 25), "Entra el invitado")
			await delay(0.6); g.order(25)
	assert_ok(await esperar(func(): return g.phase == 9 and not g.busy and not g.pending and g.peers.size() >= (1 if not (host or cli) else 2) and not g.ui.loadbox.visible, 40), "Cargado")
	if g.peers.is_empty(): cerrar("tren" + modo); return
	var yo = g.multiplayer.get_unique_id() if cli else 1
	p = g.peers[yo]
	await delay(1.0)
	for o in g.peers.values(): assert_ok(absf(piso(o.body.position)) < 1.3, "slot %d en el suelo %s" % [o.slot, o.body.position.snappedf(0.1)])
	assert_ok(g.maps25.codigo() == 15, "Bosque grande")
	if cli:
		# El invitado ve avanzar la historia hasta el final y deja el registro de lo que ve
		var etapas = {}; var maxmob = 0; var fallas = false
		var fin = Time.get_ticks_msec() + 60000
		while Time.get_ticks_msec() < fin and not T.d.get("fin", false):
			etapas[T.d.paso] = true; maxmob = maxi(maxmob, g.mobs.size())
			if g.stage_time - T.d.falla > 0.2 and g.stage_time - T.d.falla < 1.3:
				for m in g.mobs.values(): if m.body.get_meta("rig").persona_id == "habitante": fallas = true
			await get_tree().process_frame
		assert_ok(etapas.size() == 6, "El invitado vio las etapas %s" % [etapas.keys()])
		assert_ok(maxmob > 2, "Vio criaturas: %d" % maxmob)
		assert_ok(fallas, "Vio fallar el visor")
		assert_ok(T.d.fin and T.visor.visible, "Vio el final"); await delay(1.0); cerrar("tren-cliente"); return
	for o in g.peers.values(): o.protect = 9999.0
	var F = func(n, q, mira, espera = 0.5):
		if fotos13:
			ir(p, q, mira); await delay(espera); await foto(n)
	var B = T.Bosque; var t0 = 0
	if not modo.ends_with("2"):
		assert_ok(T.d.paso == 0, "Etapa 0")
		await F.call("a0", Vector3(-99, 0, 7), Vector3(-109, 2.0, -1))
		await F.call("a1", Vector3(-106.5, 0, -5.6), Vector3(-110.5, 2.2, -4))
		if fotos13: p.body.position = Vector3(-109.0, 1.4, -4.0); await delay(0.3); await foto("a2")
		await F.call("a3", Vector3(-101, 0, 1), Vector3(-103.4, 1.1, 0))
		# Caminos: cada objetivo debe ser alcanzable a pie
		var en = Vector3(-103, 1, 2)
		for q in [T.P_PANEL + Vector3(1.5, 0, 0), Vector3(-32, 0, -11), Vector3(-9.7, 0, -60.5), B.ESPEJO[0] + Vector3(-1.5, 0, 0), B.ESPEJO[1] + Vector3(-1.5, 0, 0), T.P_TORNO, Vector3(0, 0, -85), Vector3(0, 0, 50), B.BALIZA + Vector3(0, 0, 2.6), B.SENAL + Vector3(-1.5, 0, 0), Vector3(106, 0, 5.6)]:
			var r = g.arena.path(en, q)
			assert_ok(r.size() > 1 and Vector2(r[-1].x - q.x, r[-1].y - q.z).length() < 3.0, "Camino a %s (%d)" % [q, r.size()])
		var mal = 0
		for l in T.b.botin:
			var r = g.arena.path(en, l[0])
			if r.size() < 2 or Vector2(r[-1].x - l[0].x, r[-1].y - l[0].z).length() > 1.6: mal += 1; print("   provision sin llegada ", l[0])
		assert_ok(mal == 0 and T.b.botin.size() >= 50, "Provisiones alcanzables: %d de %d" % [T.b.botin.size() - mal, T.b.botin.size()])
		# Subir al vagon caminando
		if not host:
			p.body.position = Vector3(-106.6, 0.15, -5.6) if false else g.arena.free_place(Vector3(-105.9, 0, 5.6)) - Vector3.UP
			p.body.position = Vector3(-105.9, 0.1, -5.6); p.body.velocity = Vector3.ZERO; g.yaw = PI / 2
			push_key(KEY_W, true); await esperar(func(): return p.body.position.x < -108.6, 4); push_key(KEY_W, false)
			assert_ok(p.body.position.x < -108.2 and p.body.position.y > 0.9, "Sube al vagon %s" % p.body.position.snappedf(0.01))
			g.yaw = -PI / 2
			push_key(KEY_W, true); await esperar(func(): return p.body.position.x > -106.0, 4); push_key(KEY_W, false)
			assert_ok(p.body.position.x > -106.6, "Baja del vagon %s" % p.body.position.snappedf(0.01))
		var tope13 = T.d.bolsa.duplicate()
		ir(p, T.b.botin[0][0]); await delay(0.2); g.order(1); await delay(0.2)
		assert_ok(T.d.bolsa != tope13 and T.d.tomado != 0, "Recoge %s" % [T.d.bolsa])
		T.d.bolsa = [9, 9, 9, 9, 9]
		var k0 = p.kit; g.order(950); g.order(951); g.order(952); g.order(953); p.hp = 100; g.order(954); await delay(0.3)
		assert_ok(p.kit == k0 + 1 and T.d.sen[0] == 1 and T.d.fuegos.size() == 2 and p.hp >= 145 and p.hp < 152 and T.d.bolsa == [6, 6, 6, 8, 8], "Fabrica %s hp %d" % [T.d.bolsa, p.hp])
		g.order(960); await delay(0.2); assert_ok(T.d.sen[0] == 0 and T.d.marca.y > -50, "Lanza el senuelo")
		ir(p, T.P_PANEL + Vector3(1.4, 0, 0)); await delay(0.2); g.order(1); await delay(0.3)
		assert_ok(T.d.paso == 1, "Visor calibrado")
		if fotos13: await delay(0.7); await foto("b0"); await delay(1.5)
		ir(p, Vector3(-44, 0, -10), Vector3(-29, 1.2, -12)); await delay(0.9)
		if fotos13: await foto("b1")
		assert_ok(await esperar(func(): return T.d.paso == 2, 40), "Contacto %d" % T.d.contacto)
		await F.call("c0", Vector3(-3, 0, -72), Vector3(0, 3, -88))
		await F.call("c1", Vector3(-6, 0, -59), Vector3(-9.7, 1, -63))
		# Carro
		t0 = Time.get_ticks_msec()
		while not T.d.motor and Time.get_ticks_msec() - t0 < 30000:
			ir(p, Vector3(-9.7, 0, T.carro_z() + 1.7), Vector3(-9.7, 1, -90)); T.usa[1] = g.stage_time
			await get_tree().physics_frame
		assert_ok(T.d.motor and g.mobs.size() >= 3, "Generador, criaturas %d" % g.mobs.size())
		if not fotos13:
			await delay(1.0)
			var antes = g.mobs.size()
			for k in g.mobs.keys(): g.hurt_mob(k, 999)
			await delay(0.5); assert_ok(T.d.bajas >= 2, "Cuenta amenazas %d de %d" % [T.d.bajas, antes])
		await F.call("c2", Vector3(3, 0, -76), Vector3(4, 2.2, -85), 1.0)
		for i in 2:
			ir(p, B.ESPEJO[i] + Vector3(-1.4, 0, 0)); await delay(0.15)
			for n in 9:
				if T.d.esp[i] == 0: break
				g.order(1); await delay(0.12)
		await delay(0.5)
		assert_ok(T.d.haz, "El haz llega")
		await F.call("c3", Vector3(-4, 0, -74), Vector3(4, 2.4, -86), 1.0)
		# Dispara a la soga
		ir(p, Vector3(3.3, 0, -77), Vector3(3.3, 4.9, -86.25)); await delay(0.5)
		p.mags[1] = 30; p.weapon = 1
		if not host and not fotos13:
			var h = g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.body.position + Vector3.UP * 1.6, Vector3(3.3, 4.9, -86.25)))
			assert_ok(not h.is_empty() and h.collider.has_meta("pieza13"), "La soga esta a tiro")
			Input.action_press("fire") if InputMap.has_action("fire") else null
		T.disparo(p, "soga")
		assert_ok(await esperar(func(): return T.d.puerta >= 1.0, 10), "Puerta abierta")
		await F.call("c4", Vector3(0, 0, -84), Vector3(0, 1.3, -93), 0.6)
		await F.call("c5", Vector3(0.6, 0, -88.6), Vector3(-0.6, 1.2, -94), 0.6)
		ir(p, Vector3(0, 0, -91.6)); await delay(0.2); g.order(1); await delay(0.3)
		assert_ok(T.d.carga and T.d.paso == 3, "Carga tomada")
	else: T.d.paso = 2; T.d.carga = true; T.avanzar()
	if modo.ends_with("1"): cerrar("tren1"); return
	await F.call("d0", Vector3(0, 0, 12), Vector3(0, 1.5, 40), 4.0)
	ir(p, Vector3(0, 0, 20), Vector3(0, 1.2, 40)); await delay(0.5)
	assert_ok(T.d.niebla.y > -50, "Niebla")
	if modo == "2": g.hurt_mob(30002, 999)  # el caso raro: lo matan de lejos
	else: ir(p, Vector3(0, 0, 30.5), Vector3(0, 1.2, 40))
	assert_ok(await esperar(func(): return g.stage_time - T.d.falla > 0.25 and g.stage_time - T.d.falla < 2.0, 12), "Falla del visor")
	if fotos13: await foto("d1"); await delay(0.3); await foto("d2")
	assert_ok(await esperar(func(): return T.d.falla > 9000, 12), "Emboscada %d" % g.mobs.size())
	if fotos13: await delay(1.5); await foto("d3")
	ir(p, Vector3(0, 0, 52)); await delay(0.5)
	assert_ok(T.d.paso == 4, "Campamento, criaturas %d" % g.mobs.size())
	await F.call("e0", Vector3(0, 0, 66), Vector3(0, 2.5, 88), 5.0)
	await F.call("e1", Vector3(-4, 0, 80), Vector3(-14, 1, 86), 0.7)
	T.mochila = fotos13
	if fotos13: await delay(0.2); await foto("e2"); T.mochila = false
	ir(p, B.BALIZA + Vector3(0, 0, 3.0), B.BALIZA)
	t0 = Time.get_ticks_msec()
	while T.d.paso == 4 and Time.get_ticks_msec() - t0 < 15000:
		T.usa[1] = g.stage_time; await get_tree().physics_frame
	assert_ok(T.d.paso == 5, "Baliza apagada, alarma %s" % T.d.alarma)
	ir(p, B.SENAL + Vector3(-1.5, 0, 0), B.SENAL); await delay(0.3); g.order(1); await delay(0.3)
	assert_ok(T.d.llama >= 0, "Bengala")
	await F.call("f0", Vector3(97, 0, 2), Vector3(104, 1.4, 4), 1.0)
	T.d.llama = 30.0; await delay(1.2)
	await F.call("f1", Vector3(98, 0, 0), Vector3(82, 1, 20), 2.0)
	var salen = g.mobs.size(); assert_ok(salen > 0, "Oleada %d" % salen)
	T.d.llama = 69.5
	ir(p, Vector3(100, 0, 4), Vector3(109, 2, 0)); await delay(3.5)
	if fotos13: await foto("f2")
	assert_ok(await esperar(func(): return T.d.tren >= 1.0, 15), "Llega el tren")
	await F.call("f3", Vector3(99, 0, 8), Vector3(109, 2, 1), 0.8)
	for o in g.peers.values(): o.body.position = Vector3(109.0, 1.4, 5.6 + o.slot * 0.8)
	assert_ok(await esperar(func(): return T.d.fin, 25), "Nivel completo, bajas %d libres %d" % [T.d.bajas, T.d.libres])
	await delay(0.5)
	if fotos13: await foto("g0")
	await delay(1.5 if host else 0.1)
	T.apagar()
	assert_ok(not T.active and not T.visor.visible, "Sale limpio")
	cerrar("tren" + modo)

func trenvista(gr):
	g.quality.limit = 0; g.quality.adaptive = false
	g.quality.active = int(OS.get_environment("CAL")) if OS.has_environment("CAL") else 1; g.quality.apply()
	var T = g.tren; var B = T.Bosque
	if gr == "m": g.central291.palette = 5; g.suits291[0] = 5
	T.abrir(false); T.empezar(false)
	await esperar(func(): return g.phase == 9 and not g.busy and not g.pending and g.peers.has(1) and not g.ui.loadbox.visible, 60)
	p = g.peers[1]; p.protect = 9999.0; await delay(0.3)
	var V = {"c": [["c0", 2, {}, Vector3(-3, 0, -72), Vector3(0, 3, -88)], ["c1", 2, {}, Vector3(-6, 0, -59), Vector3(-9.7, 1, -64)], ["c2", 2, {"motor": true, "carro": 1.0}, Vector3(5, 0, -79), Vector3(-3, 2.4, -85)],
			["c3", 2, {"motor": true, "carro": 1.0, "esp": [0, 0], "haz": true}, Vector3(-5, 0, -77), Vector3(3, 2.6, -86)], ["c4", 2, {"motor": true, "carro": 1.0, "esp": [0, 0], "haz": true, "peso": true, "puerta": 1.0}, Vector3(-4.5, 0, -81.5), Vector3(0.5, 1.9, -88)], ["c5", 2, {"motor": true, "carro": 1.0, "peso": true, "puerta": 1.0}, Vector3(0.6, 0, -89), Vector3(-0.6, 1.0, -94)]],
		"e": [["e0", 4, {}, Vector3(0, 0, 64), Vector3(0, 2.5, 88)], ["e1", 4, {}, Vector3(-4, 0, 79), Vector3(-15, 1, 86)], ["e2", 4, {}, Vector3(3, 0, 85), Vector3(0, 2.5, 89)], ["e3", 4, {"bolsa": [3, 2, 1, 2, 1]}, Vector3(-6, 0, 78), Vector3(0, 2, 92)]],
		"f": [["f0", 5, {}, Vector3(97, 0, 2), Vector3(104, 1.4, 4)], ["f1", 5, {"llama": 40.0}, Vector3(99, 0, 0), Vector3(82, 1, 12)], ["f2", 5, {"llama": 71.0, "tren": 0.35}, Vector3(99, 0, 8), Vector3(109, 2, -4)], ["f3", 5, {"llama": 80.0, "tren": 1.0}, Vector3(99, 0, 8), Vector3(109, 2, 1)], ["g0", 5, {"fin": true, "bajas": 11, "libres": 3, "contacto": 1, "t": 1260.0}, Vector3(99, 0, 8), Vector3(109, 2, 1)]],
		"a": [["a0", 0, {}, Vector3(-99, 0, 7), Vector3(-109, 2.0, -1)], ["a1", 0, {}, Vector3(-105.0, 0, -4.6), Vector3(-110.5, 2.0, -5.5)], ["a3", 1, {}, Vector3(-96, 0, -4), Vector3(-109, 2.2, 3)], ["b1", 1, {}, Vector3(-42, 0, -12), Vector3(-29, 1.2, -12)]],
		"d": [["d0", 3, {}, Vector3(0, 0, 14), Vector3(0, 1.5, 40)], ["d1", 3, {"niebla": Vector3(0, 0, 36)}, Vector3(0, 0, 29.5), Vector3(0, 1.2, 40)]]}.get(gr, [])
	T.visor.inicio = -9.0
	if gr == "m":  # plano con M y el traje Centinela en partida
		T.d.paso = 2; push_key(KEY_M, true); await delay(0.9); await foto("m_plano"); push_key(KEY_M, false)
		ir(p, Vector3(-101, 0, 2), Vector3(-90, 1.5, 2)); await delay(0.5)
		g.set_process(false); g.set_physics_process(false); p.model.show(); g.cam.global_position = p.body.position + Vector3(2.4, 1.5, -0.9); g.cam.look_at(p.body.position + Vector3.UP * 1.0)
		for x in g.cam.get_children(): if x is Node3D and not x is Light3D: x.hide()
		if g.gun: g.gun.hide()
		await delay(0.2); await foto("m_traje"); cerrar("m"); return
	if gr == "p":  # portada del modo
		T.d.paso = 2; T.noche = 0.55
		ir(p, Vector3(-95.5, 0, -6.5), Vector3(-108, 2.6, 1)); await delay(0.5)
		for x in get_tree().root.find_children("*", "CanvasLayer", true, false): x.visible = false
		for x in g.get_children(): if x is CanvasItem: x.visible = false
		var f = preload("res://Figura.gd").new(); g.arena.add_child(f); f.dress({}, 3, 0, "ffae4a"); f.disfraz("soldado", "ffae4a")
		f.position = g.arena.free_place(Vector3(-101.0, 0, 1.0)) - Vector3.UP * 1.06; f.rotation.y = -1.2
		f.arm292(1, 0); await delay(0.4)
		g.set_process(false); g.set_physics_process(false); if g.gun: g.gun.hide()
		for x in g.cam.get_children(): if x is Node3D and not x is Light3D: x.hide()
		g.cam.fov = 58; g.cam.global_position = Vector3(-97.2, 1.5, 7.5); g.cam.look_at(Vector3(-108.0, 2.6, 0.5))
		await delay(0.2); await foto("portada"); cerrar("portada"); return
	for v in V:
		if T.d.paso != v[1]:
			T.d.paso = v[1]; T.noche = T.oscuridad()
			for k in g.mobs.keys(): g.remove_mob(k)
			T.poblar()
		T.d.merge(v[2], true); T.d.hasta = 0.0
		if v[0] == "e3": T.mochila = true
		ir(p, v[3], v[4])
		if v[0] == "b1": await delay(0.9)
		elif v[0] == "d1":
			T.niebla = 1.0; T.criatura(Vector3(0, 0, 38), 3, 4, 30002); await delay(0.3)
			await esperar(func(): return g.stage_time - T.d.falla > 0.25 and g.stage_time - T.d.falla < 1.4, 15); await foto("d1"); await foto("d1b"); await delay(4.0); await foto("d1c"); continue
		else: await delay(0.45)
		await foto(v[0])
		if v[0] == "e2": T.pulso = g.stage_time - 1.0; await delay(0.1); await foto("e2b")
	cerrar("vista")

func trenlisto(seguir = false):
	g.quality.limit = 0
	g.tren.abrir(false); g.tren.empezar(seguir)
	await esperar(func(): return g.phase == 9 and not g.busy and not g.pending and g.peers.has(1) and not g.ui.loadbox.visible, 40)
	p = g.peers[1]; await delay(0.3)
func trensigilo():
	# Una persona agachada rodea el campamento por fuera: cuantas veces llega sin alarma. Despues, cuanto dura alguien quieto frente a tres
	await trenlisto()
	var T = g.tren; var B = T.Bosque; var bien = 0
	var rutas = [[Vector3(-20, 0, 52), Vector3(-33, 0, 62), Vector3(-34, 0, 86), Vector3(-25, 0, 96), Vector3(-6, 0, 96.5), Vector3(0, 0, 92.2)], [Vector3(20, 0, 52), Vector3(33, 0, 62), Vector3(34, 0, 86), Vector3(25, 0, 96), Vector3(6, 0, 96.5), Vector3(0, 0, 92.2)]]
	for n in 6:
		seed(500 + n)
		T.d.paso = 3; T.d.carga = true; T.d.alarma = false; T.d.corte = 0.0; p.protect = 9999.0
		for k in g.mobs.keys(): g.remove_mob(k)
		var R = rutas[n % 2]
		ir(p, R[0]); T.avanzar(); var donde = null
		var t0 = g.stage_time
		for q in R.slice(1):
			var r = g.arena.path(p.body.position, q)
			for c in r:
				var z = Vector3(c.x, p.body.position.y, c.y)
				var vueltas = 0
				while Vector2(p.body.position.x - z.x, p.body.position.z - z.z).length() > 0.3 and vueltas < 60:
					vueltas += 1
					Input.action_press("low") if InputMap.has_action("low") else push_key(KEY_CTRL, true)
					var v = z - p.body.position; v.y = 0
					# Como haria cualquiera: si hay alguien justo adelante, espera a que se vaya
					var quieto = 0
					while quieto < 240 and g.mobs.values().any(func(m): return m.role292 < 2 and m.body.position.distance_to(p.body.position + Vector3.UP + v.normalized() * 2.5) < 4.5):
						quieto += 1; await get_tree().physics_frame
					p.body.position += v.limit_length(2.5 / 60.0); p.body.velocity = Vector3.ZERO
					await get_tree().physics_frame
				if T.d.alarma and donde == null: donde = p.body.position
		if not T.d.alarma: bien += 1
		print("   agachado ", p.low, " ruta ", n % 2, "  ", "limpia" if not T.d.alarma else "alarma en %s" % donde.snappedf(0.1), "  ", roundi(g.stage_time - t0), " s")
	assert_ok(bien >= 3, "Sigilo limpio %d de 6" % bien)
	cerrar("trensigilo")
func trenguarda():
	g.diary.sandbox = true
	for f in ["user://tren13_solo.sav"]: if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	await trenlisto()
	var T = g.tren
	T.d.bolsa = [5, 4, 3, 2, 1]; T.d.bajas = 7; p.kit = 4
	T.d.paso = 2; T.avanzar(); await delay(0.2)
	var s = T.leer(false)
	assert_ok(not s.is_empty() and s.d.paso == 3 and s.d.bajas == 7, "Guarda la etapa 3")
	# Cuanto dura alguien quieto frente a tres, y donde reaparece
	for k in g.mobs.keys(): g.remove_mob(k)
	ir(p, Vector3(0, 0, 14)); p.protect = 0.0; p.hp = 200
	for i in 3: T.criatura(Vector3(-6 + i * 6, 0, 4), 1 if i == 1 else 0, 2).pista = p.body.position
	var t0 = g.stage_time
	assert_ok(await esperar(func(): return p.dead > 0, 30), "Muere a los %.1f s" % (g.stage_time - t0))
	assert_ok(await esperar(func(): return p.dead <= 0, 20), "Reaparece en %s" % p.body.position.snappedf(0.1))
	assert_ok(p.body.position.distance_to(T.d.resp) < 6.0, "En el punto guardado")
	# Muerte silenciosa por la espalda
	for k in g.mobs.keys(): g.remove_mob(k)
	ir(p, Vector3(0, 0, 14)); p.protect = 9999.0
	var m = T.criatura(Vector3(0, 0, 12), 0, 4); m.role292 = 0; m.espera = 99.0
	p.body.position = m.body.position + Vector3(0, -1.0, 1.5); m.body.rotation.y = 0.0; p.yaw = 0.0; p.pitch = -0.1; g.yaw = 0.0
	await get_tree().physics_frame
	var n = T.d.bajas; g.fire_weapon(1, p, true); await delay(0.2)
	assert_ok(T.d.bajas == n + 1, "Filo por la espalda mata de un golpe")
	# Salir y continuar en otra partida
	T.apagar(); g.advance(0) if false else null
	g.mode = "menu"; g.phase = -1
	await trenlisto(true)
	assert_ok(T.d.paso == 3 and T.d.bolsa == [5, 4, 3, 2, 1] and g.peers[1].kit == 4, "Continua: etapa %d bolsa %s kits %d en %s" % [T.d.paso, T.d.bolsa, g.peers[1].kit, g.peers[1].body.position.snappedf(0.1)])
	cerrar("trenguarda")

func trenmide(historia):
	g.quality.limit = 0; g.quality.adaptive = false
	g.quality.active = int(OS.get_environment("CAL")); g.quality.apply()
	if historia: await trenlisto()
	else: await sala(0, 5, 7)
	p = g.peers[1]
	for o in g.peers.values(): o.protect = 9999.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	for v in [[0, Vector3(-99, 0, 7), Vector3(-109, 2, -1)], [2, Vector3(5, 0, -79), Vector3(-3, 2.4, -85)], [4, Vector3(0, 0, 64), Vector3(0, 2.5, 88)], [5, Vector3(99, 0, 8), Vector3(109, 2, 1)]]:
		if historia:
			var T = g.tren
			T.d.paso = v[0]; T.noche = T.oscuridad(); T.d.tren = 1.0 if v[0] == 5 else 0.0
			for k in g.mobs.keys(): g.remove_mob(k)
			T.poblar()
			if v[0] == 5: for i in 7: T.criatura(Vector3(90 + i, 0, -8 + i * 2), 0, 4)
		ir(p, v[1], v[2]); await delay(0.8)
		var l = []
		for i in 24:
			ir(p, v[1], v[2]); var t = Time.get_ticks_usec(); await get_tree().process_frame; l.append((Time.get_ticks_usec() - t) / 1000.0)
		l.sort()
		print("RESULTADO07 mide etapa ", v[0], "  mediana ", snappedf(l[12], 0.1), " ms  dibujos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), "  triangulos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	cerrar("mide")
