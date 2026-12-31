extends Node
func start(game, mode):
	if mode == "test-solo": game.start_solo()
	if mode == "test-host": game.start_host()
	if mode == "test-client":
		game.ui.address.text = "127.0.0.1"
		game.join()
	if mode == "test-capture":
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../menu.png"))
		game.start_solo()
		await get_tree().create_timer(3.1).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../vista.png"))
		get_tree().quit()
	if mode == "test-solo":
		await get_tree().create_timer(0.3).timeout
		game.fire = true
		await get_tree().create_timer(0.3).timeout
		verify(game.targets.size() == 5 and game.peers[1].ammo == 11, "Impacto y munición")
		game.reload_now = true
		await get_tree().create_timer(1.4).timeout
		verify(game.peers[1].ammo == 12, "Recarga")
		game.jump = true
		await get_tree().create_timer(0.25).timeout
		verify(game.peers[1].body.position.y > 0.5, "Salto")
		await get_tree().create_timer(0.55).timeout
		for target in game.targets.duplicate():
			game.peers[1].body.position = target.position + Vector3(0, -target.position.y + 0.03, 1.6)
			game.fire = true
			await get_tree().create_timer(0.35).timeout
		verify(game.targets.size() == 0 and game.finished > 0, "Victoria de entrenamiento")
		game.finished = 0.08
		await get_tree().create_timer(0.3).timeout
		verify(game.targets.size() == 6 and game.peers[1].ammo == 12, "Reinicio")
		game.leave()
		await get_tree().create_timer(0.3).timeout
		verify(game.mode == "menu", "Menú")
		get_tree().quit()
	if mode == "test-host" or mode == "test-client":
		for i in 80:
			if game.peers.size() == 4: break
			await get_tree().create_timer(0.1).timeout
		verify(game.peers.size() == 4, "Cuatro jugadores")
		var id = game.local_id
		var me = game.peers[id]
		var opponent
		for p in game.peers.values():
			if p.slot == 1: opponent = p
		if me.slot == 1:
			await get_tree().create_timer(0.45).timeout
			for i in 4:
				game.fire = true
				await get_tree().create_timer(0.32).timeout
		else:
			if me.slot == 2: game.jump = true
			await get_tree().create_timer(1.8).timeout
		verify(game.peers[1].dead > 0 and game.peers[1].hp == 0 and opponent.kills == 1, "Daño y baja sincronizados")
		await get_tree().create_timer(3.35).timeout
		verify(game.peers[1].hp == 100 and game.peers[1].dead <= 0, "Reaparición")
		if mode == "test-host":
			game.peers[1].kills = 4
			for i in 4:
				game.fire = true
				await get_tree().create_timer(0.33).timeout
		else: await get_tree().create_timer(1.5).timeout
		verify(game.finished > 0 and game.result == "Victoria de Cielo", "Resultado compartido")
		if mode == "test-host":
			await get_tree().create_timer(0.8).timeout
			verify(game.peers.size() == 1, "Desconexión de clientes")
		else:
			game.leave()
			await get_tree().create_timer(0.08).timeout
		get_tree().quit()

func verify(ok, what):
	if ok:
		print("OK ", what)
	else:
		push_error("FALLO " + what)
		get_tree().quit(1)
