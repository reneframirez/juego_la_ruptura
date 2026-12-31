extends SceneTree
# Exporta texturas a PNG, sonidos a WAV y modelos a GLB para poder editarlos
func _initialize():
	var out := OS.get_cmdline_user_args()[0]
	var n := {}; var bad := []
	walk("res://", out, n, bad)
	print(n, " fallos=", bad); quit()
func walk(d, out, n, bad):
	for s in DirAccess.get_directories_at(d):
		if not s.begins_with("."): walk(d.path_join(s), out, n, bad)
	for f in DirAccess.get_files_at(d):
		if not f.ends_with(".import"): continue
		var p: String = d.path_join(f.trim_suffix(".import")); var r = load(p)
		var o: String = out.path_join(p.trim_prefix("res://")); DirAccess.make_dir_recursive_absolute(o.get_base_dir())
		var e := FAILED; var k := "otro"
		if r is Texture2D:
			k = "textura"; var im: Image = r.get_image()
			if im.is_compressed(): im.decompress()
			e = im.save_png(o.get_basename() + ".png")
		elif r is AudioStreamWAV: k = "sonido"; e = r.save_to_wav(o.get_basename() + ".wav")
		elif r is PackedScene:
			k = "modelo"; var g := GLTFDocument.new(); var st := GLTFState.new(); var i = r.instantiate()
			e = g.append_from_scene(i, st)
			if e == OK: e = g.write_to_filesystem(st, o.get_basename() + ".glb")
			i.free()
		elif r is FontFile:
			k = "fuente"; var w := FileAccess.open(o, FileAccess.WRITE); w.store_buffer(r.data); e = OK
		if e == OK: n[k] = n.get(k, 0) + 1
		else: bad.append([p, e])
