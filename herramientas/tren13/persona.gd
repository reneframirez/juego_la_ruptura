extends SceneTree
# Arma tren13/gente.res con lo que deja persona.py. uso: godot --headless --path juego -s ../herramientas/tren13/persona.gd -- <carpeta>
func _init():
	var d = OS.get_cmdline_user_args()[0] + "/"
	var todo = {}
	DirAccess.make_dir_absolute("res://tren13")
	for n in ["criatura", "habitante", "soldado", "centinela"]:
		var f = FileAccess.open(d + n + ".malla", FileAccess.READ)
		var v = f.get_32(); var i = f.get_32(); var k = f.get_32()
		var s = []
		s.resize(Mesh.ARRAY_MAX)
		s[Mesh.ARRAY_VERTEX] = f.get_buffer(v * 12).to_vector3_array()
		s[Mesh.ARRAY_NORMAL] = f.get_buffer(v * 12).to_vector3_array()
		s[Mesh.ARRAY_TEX_UV] = f.get_buffer(v * 8).to_vector2_array()
		s[Mesh.ARRAY_TEX_UV2] = f.get_buffer(v * 8).to_vector2_array()
		var mezcla = f.get_buffer(v * 4).to_float32_array()
		var tono = PackedColorArray()
		for q in mezcla: tono.append(Color(q, 0, 0, 1))
		s[Mesh.ARRAY_COLOR] = tono
		s[Mesh.ARRAY_BONES] = f.get_buffer(v * k * 4).to_int32_array()
		s[Mesh.ARRAY_WEIGHTS] = f.get_buffer(v * k * 4).to_float32_array()
		s[Mesh.ARRAY_INDEX] = f.get_buffer(i * 4).to_int32_array()
		var im = ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, null, n)
		im.generate_lods(60.0, 25.0, [])
		todo[n] = im.get_mesh()
		var img = Image.load_from_file(d + n + ".png")
		img.generate_mipmaps()
		img.compress(Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_GENERIC)
		print(n, " lods ", im.get_surface_lod_count(0), " tri ", i / 3, " tex ", img.get_format(), " ", ResourceSaver.save(ImageTexture.create_from_image(img), "res://tren13/%s.res" % n, ResourceSaver.FLAG_COMPRESS))
	var r = Resource.new()
	r.set_meta("mallas", todo)
	print("gente ", ResourceSaver.save(r, "res://tren13/gente.res", ResourceSaver.FLAG_COMPRESS))
	quit()
