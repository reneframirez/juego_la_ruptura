extends SceneTree
# godot --headless --script empaquetar.gd -- <carpeta base extraida> <carpeta nueva extraida> <salida.pck>
# Base: contenido del .pck anterior. Encima: scripts y ajustes exportados, y todo archivo nuevo.
func lista(raiz, sub = ""):
	var r = []
	var d = DirAccess.open(raiz.path_join(sub))
	d.include_hidden = true
	for f in d.get_files(): r.append(sub.path_join(f) if sub != "" else f)
	for c in d.get_directories(): r.append_array(lista(raiz, sub.path_join(c) if sub != "" else c))
	return r
func _init():
	var a = OS.get_cmdline_user_args()
	var final = { }
	for f in lista(a[0]):
		if not f.ends_with(".so"): final[f] = a[0].path_join(f)
	var cambios = 0
	for f in lista(a[1]):
		if f.ends_with(".gdc") or f.ends_with(".gdshader") or f == "project.binary" or f.contains("imported/foto") or not final.has(f):  # fotos del menu renovadas en la 0.12
			if f.get_extension() == "txt" and not f.contains("/"): continue
			final[f] = a[1].path_join(f); cambios += 1
	# Suelos y escenas de los mapas anteriores a la 0.9: Mapas08 y Ocaso08 los reemplazan y ya nada los carga
	var fuera = 0
	for i in 6:
		var imp = "frente296/piso%d.png.import" % i
		if final.has(imp):
			var c = ConfigFile.new(); c.load(final[imp])
			final.erase(c.get_value("remap", "path").trim_prefix("res://")); final.erase(imp); fuera += 1
		final.erase("frente296/zona%d.scn" % i)
	print("suelos antiguos fuera ", fuera)
	var p = PCKPacker.new()
	assert(p.pck_start(a[2]) == OK)
	for f in final:
		if p.add_file("res://" + f, final[f]) != OK: printerr("ERROR ", f); quit(1); return
	print("archivos ", final.size(), " nuevos o cambiados ", cambios, " ", error_string(p.flush()))
	quit()
