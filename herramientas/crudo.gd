extends SceneTree
# Guarda sin compresion interna los .res de ocaso08, para que el ZIP los comprima mejor (y cargan mas rapido).
# godot --headless --path juego -s ../herramientas/crudo.gd -- <carpeta extraida/ocaso08> <salida>
func _init():
	var a = OS.get_cmdline_user_args()
	for d in [""] + Array(DirAccess.get_directories_at(a[0])):
		DirAccess.make_dir_recursive_absolute(a[1].path_join(d))
		for f in DirAccess.get_files_at(a[0].path_join(d)):
			if f.get_extension() == "res":
				var e = ResourceSaver.save(ResourceLoader.load(a[0].path_join(d).path_join(f), "", ResourceLoader.CACHE_MODE_IGNORE), a[1].path_join(d).path_join(f))
				if e != OK: printerr("ERROR ", f, e)
	quit()
