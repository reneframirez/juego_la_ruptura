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
	if arg.begins_with("qa07-fotos"):
		await fotos(int(arg.right(1)))
		return
	var mapa = int(arg.right(1)) if arg.begins_with("qa07-gancho") else 6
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
func cargar():
	# Con --fixed-fps el reloj del juego corre mas que la carga; se espera en tiempo real
	var tope = Time.get_ticks_msec() + 45000
	while g.phase != 5 or g.busy or g.pending or g.ui.loadbox.visible or not g.peers.has(1):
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
