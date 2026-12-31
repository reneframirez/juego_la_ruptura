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
	assert_ok(h.lanzar(p), "Disponible de nuevo")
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
