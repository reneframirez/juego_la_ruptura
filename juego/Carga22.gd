extends RefCounted


const PACK = {
	0: ["res://Atlas.png", "res://Cordillera.png", "res://MetalPlates004_1K-JPG_Color.jpg", "res://Piedra.png", "res://Senales09.png", "res://castle_brick_01_Diffuse.jpg", "res://castle_brick_01_nor_gl.jpg", "res://pine_bark_Diffuse.jpg", "res://pine_bark_nor_gl.jpg", "res://wooden_barrels_01.glb"],
	1: ["res://Bush_Common_Flowers.gltf", "res://CommonTree_2.gltf", "res://DeadTree_1.gltf", "res://Flower_3_Group.gltf", "res://Fronda.png", "res://Ground024_1K-JPG_Color.jpg", "res://Ground024_1K-JPG_NormalGL.jpg", "res://Luz.png", "res://Mushroom_Common.gltf", "res://TwistedTree_3.gltf", "res://dead_tree_trunk.glb", "res://fern_02.glb", "res://forest_Diffuse.jpg", "res://forest_ground_04_Diffuse.jpg", "res://forest_ground_04_nor_gl.jpg", "res://forest_nor_gl.jpg", "res://pine_roots.glb", "res://rock_moss_set_01.glb", "res://tree_stump_01.glb"],
	2: ["res://Concrete034_1K-JPG_Color.jpg", "res://Concrete034_1K-JPG_NormalGL.jpg", "res://MetalPlates004_1K-JPG_Color.jpg", "res://MetalPlates004_1K-JPG_NormalGL.jpg", "res://MetalPlates006_1K-JPG_Color.jpg", "res://MetalPlates006_1K-JPG_NormalGL.jpg", "res://Tiles074_1K-JPG_Color.jpg", "res://Tiles074_1K-JPG_NormalGL.jpg", "res://cargo_A_stacked.gltf", "res://containers_B.gltf"],
	4: ["res://CommonTree_2.gltf", "res://MetalPlates004_1K-JPG_Color.jpg", "res://MetalPlates004_1K-JPG_NormalGL.jpg", "res://MetalPlates006_1K-JPG_Color.jpg", "res://MetalPlates006_1K-JPG_NormalGL.jpg", "res://banner_patternA_red.glb", "res://cargo_A_stacked.gltf", "res://chest_gold.glb", "res://cobblestone_floor_03_Diffuse.jpg", "res://cobblestone_floor_03_nor_gl.jpg", "res://containers_B.gltf", "res://lights.gltf", "res://structure_tall.gltf", "res://sword_shield_gold.glb", "res://torch_lit.glb"],
	5: ["res://CommonTree_2.gltf", "res://cobblestone_floor_03_Diffuse.jpg", "res://cobblestone_floor_03_nor_gl.jpg"],
	6: ["res://Cordillera.png", "res://MetalPlates004_1K-JPG_Color.jpg", "res://Ocaso.glb", "res://Sol21.png", "res://castle_brick_01_Diffuse.jpg", "res://cobblestone_floor_03_Diffuse.jpg", "res://fern_02.glb"],
}
var pending = { }
var keep = []
var warm = false
var shared = []
func begin05(g):
	var ui = g.ui
	ui.loadbox.move_to_front()
	ui.loadbox.show()
	var quick = g.duel.enabled or g.phase == 8
	var image = "res://Umbral10.jpg"
	var tip = ""
	if quick:
		image = "res://frentes/foto%d.jpg" % clampi(g.maps25.current, 0, 6)
		if g.sala.active:
			tip = g.sala.MODES[g.sala.kind].to_upper() + "    /    " + preload("res://Partida05.gd").RULES[g.sala.kind][0]
		else: tip = "Suelta Ctrl al salir de una cobertura para volver a ponerte de pie."
	elif g.phase == 1:
		image = "res://frentes/foto5.jpg"
		tip = "M    Consulta el mapa. Explora a tu ritmo y pulsa E en el puesto para iniciar la ronda."
	elif g.phase == 2:
		image = "res://frentes/foto2.jpg"
		tip = "Agáchate y avanza en silencio. Los oyentes persiguen el ruido."
	elif g.phase == 7:
		image = "res://valle/portada.jpg"
		tip = "Revisa los puntos de interés en el mapa con M."
	ui.loadbox.get_child(0).texture = load(image)
	ui.tip05.text = tip
func queue_files(list):
	for file in list:
		if pending.has(file) or ResourceLoader.has_cached(file): continue
		if ResourceLoader.load_threaded_request(file) == OK: pending[file] = true
func menu():
	if warm: return
	warm = true
	queue_files(PACK[0])
func enter(game, chapter):
	var ui = game.ui
	var version = game.serial
	warm = true
	queue_files(PACK[0])
	if chapter == 7:
		queue_files(preload("res://Huella294.gd").resources(7, game.wild.town294))
	if chapter == 1 and game.quality.active == 0:

		for file in PACK[1]:
			if file.get_extension() in ["png", "jpg"]: queue_files([file])
	elif chapter == 7:
		queue_files(game.wild.world.assets())
		queue_files([game.wild.world.suelo(game.wild)])
		if game.wild.ridge295: queue_files(["res://atmosfera/abandono.glb", "res://atmosfera/interiores.glb", "res://atmosfera/mina0.glb", "res://atmosfera/mina1.glb", "res://Ground024_1K-JPG_Color.jpg"])
	elif chapter == 6: queue_files(game.maps25.assets())
	else: queue_files(PACK[chapter])
	if game.ecos.active and game.mix09.enabled and chapter in [1, 2, 6]:
		var id = game.ecos.d.c
		queue_files(["res://eco/" + game.ecos.relato.SONGS[id] + "29.wav"])
	var total = pending.size()
	ui.status22.text = "Preparando recursos…"
	ui.fill22.size.x = 2.0
	while not pending.is_empty():
		for name in pending.keys():
			var state = ResourceLoader.load_threaded_get_status(name)
			if state == ResourceLoader.THREAD_LOAD_IN_PROGRESS: continue
			pending.erase(name)
			if state == ResourceLoader.THREAD_LOAD_LOADED:
				var file = ResourceLoader.load_threaded_get(name)
				if name in PACK[0]: shared.append(file)
				else: keep.append(file)
		ui.status22.text = "Recursos   ·   %d de %d" % [total - pending.size(), total]
		ui.fill22.size.x = 359.0 * (total - pending.size()) / maxi(total, 1)
		if not pending.is_empty():
			await game.get_tree().process_frame
			if game.serial != version or game.mode == "menu": return
	ui.status22.text = "Construyendo el escenario y sus rutas…"
	ui.fill22.size.x = 372.0
	await game.get_tree().process_frame
func complete(ui):
	keep.clear()
	ui.status22.text = "Reuniendo a la brigada…"
	ui.fill22.size.x = 472.0
