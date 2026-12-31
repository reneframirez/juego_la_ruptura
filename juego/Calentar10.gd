extends RefCounted
# Mientras se ve la pantalla de carga, dibuja una vez todo lo que aparecera despues: armas, efectos y las dos
# versiones del material del mapa. Asi la grafica los prepara antes y no se traba en medio del combate.
static func hacer(g):
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("sincalentar") or not g.peers.has(g.local_id): return
	var arena = g.arena
	var cam = g.cam
	var antes = cam.global_transform
	var muestras = Node3D.new()
	cam.add_child(muestras)
	muestras.position = Vector3(0, 0, -1.2)
	var mats = []
	if g.duel.enabled and arena.get("puente") and arena.puente.material is ShaderMaterial and arena.puente.arena08:
		for corto in [true, false]:
			var m = arena.puente.material.duplicate()
			m.shader = preload("res://Ocaso08.gd").sombreado(corto)
			mats.append(m)
	var niebla = ShaderMaterial.new(); niebla.shader = preload("res://Niebla.gdshader"); mats.append(niebla)
	for modo in [BaseMaterial3D.SHADING_MODE_PER_PIXEL, BaseMaterial3D.SHADING_MODE_UNSHADED]: mats.append(preload("res://Juntar10.gd").color(modo))
	for i in mats.size():
		var q = MeshInstance3D.new()
		q.mesh = BoxMesh.new(); q.mesh.size = Vector3.ONE * 0.04
		q.material_override = mats[i]
		q.position = Vector3(i * 0.06 - 0.2, 0, 0)
		muestras.add_child(q)
	var visto = g.gun.visible
	g.gun.show()
	var rival = null
	for id in g.peers: if id != g.local_id: rival = g.peers[id]
	var arma = g.display_weapon
	var sitios = [antes.origin]
	if g.duel.enabled:
		for s in g.duel.SITES: sitios.append(s + Vector3(9.0, 1.6, 0))
	var paso = 0
	if g.duel.enabled: arena.set_detail(0)
	for s in sitios:
		if paso == 4: arena.set_detail(g.quality.active)
		for giro in 4:
			cam.global_transform = Transform3D(Basis(Vector3.UP, giro * PI * 0.5), s)
			if paso < 11: g.outfit(paso)
			var f = cam.global_position - cam.global_basis.z * 2.0
			if rival:
				rival.model.show(); rival.model.set_active(true)
				rival.model.arm292(paso % 11, 0)
			if g.efectos07:
				g.efectos07.disparo(f, -cam.global_basis.z, 1, true, 1)
				g.efectos07.golpe(f, Vector3.UP, ["stone", "flesh", "steel", "critical"][giro], 1, true)
				if paso == 1: g.efectos07.explosion(f)
			await RenderingServer.frame_post_draw
			if not is_instance_valid(g) or not is_instance_valid(cam) or g.arena != arena or g.mode == "menu": return
			paso += 1
	g.outfit(arma if arma >= 0 else 0)
	if rival: rival.model.gun_code292 = -1
	g.gun.visible = visto
	muestras.queue_free()
	cam.global_transform = antes
