extends SceneTree
# Convierte los brutos de sale.py en recursos del juego: res://ocaso08/*.res
# para los mapas 1 a 6: agregar mapa=<n>, y la carpeta es <trabajo>/m<n>/ocaso/bruto
# uso: godot --headless --path juego -s ../herramientas/ocaso08/arma.gd -- <carpeta bruto> malla|luz|tex|cielo ...
var OUT := "res://ocaso08/"
func _init():
	var args = OS.get_cmdline_user_args()
	var dir = args[0] + "/"
	for q in args:
		if q.begins_with("mapa="):
			OUT += "m" + q.substr(5) + "/"
			DirAccess.make_dir_recursive_absolute(OUT)
	if "malla" in args: malla(dir, "malla", "mallas.res", not ("mapa=6" in args or "mapa=7" in args))
	if "armas" in args:
		malla(dir, "armas", "armas.res", false)
		var ao2 = Image.load_from_file(dir + "../armas_ao.png")
		ao2.convert(Image.FORMAT_L8)
		ao2.generate_mipmaps()
		ResourceSaver.save(ImageTexture.create_from_image(ao2), OUT + "armas_ao.res", ResourceSaver.FLAG_COMPRESS)
	if "pulido" in args: capas(dir + "pulido.rgba", Image.FORMAT_RGBA8, 4, Image.COMPRESS_BPTC, "pulido.res", false, 512)
	if "fusil" in args:
		malla(dir, "fusil", "fusil.res", false)
		capas(dir + "pulido.rgba", Image.FORMAT_RGBA8, 4, Image.COMPRESS_BPTC, "pulido.res", false, 512)
		var ao = Image.load_from_file(dir + "../fusil_ao.png")
		ao.convert(Image.FORMAT_L8)
		ao.generate_mipmaps()
		ResourceSaver.save(ImageTexture.create_from_image(ao), OUT + "fusil_ao.res", ResourceSaver.FLAG_COMPRESS)
	if "luz" in args:
		var img = luz_bruta(dir)
		guarda(img, "luz.res", Image.COMPRESS_BPTC, false)
	if "tex" in args:
		capas(dir + "color.rgb", Image.FORMAT_RGB8, 3, Image.COMPRESS_S3TC, "color.res", true)
		capas(dir + "relieve.rgba", Image.FORMAT_RGBA8, 4, Image.COMPRESS_BPTC, "relieve.res", false)
	if "cielo" in args:
		var img = Image.load_from_file(dir + "../cielo.png")
		img.convert(Image.FORMAT_RGB8)
		guarda(img, "cielo.res", Image.COMPRESS_BPTC, true)
	if "manchas" in args:
		var img = Image.load_from_file(dir + "../manchas.png")
		img.convert(Image.FORMAT_RG8)
		img.generate_mipmaps()
		ResourceSaver.save(ImageTexture.create_from_image(img), OUT + "manchas.res", ResourceSaver.FLAG_COMPRESS)
	quit()
func luz_bruta(dir):
	var b = FileAccess.get_file_as_bytes(dir + "luz.rgba")
	var n = int(sqrt(b.size() / 4))
	return Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, b)
func guarda(img, nombre, modo, mip):
	if mip: img.generate_mipmaps()
	var e = img.compress(modo, Image.COMPRESS_SOURCE_GENERIC)
	print(nombre, " ", e, " ", img.get_format(), " ", img.get_size(), " ", img.get_data().size() / 1048576.0, " MB")
	ResourceSaver.save(ImageTexture.create_from_image(img), OUT + nombre, ResourceSaver.FLAG_COMPRESS)
func capas(ruta, formato, n, modo, nombre, _srgb, lado = 1024):
	var b = FileAccess.get_file_as_bytes(ruta)
	var paso = lado * lado * n
	var l: Array[Image] = []
	for i in b.size() / paso:
		var img = Image.create_from_data(lado, lado, false, formato, b.slice(i * paso, (i + 1) * paso))
		img.generate_mipmaps()
		img.compress(modo, Image.COMPRESS_SOURCE_GENERIC)
		l.append(img)
	var t = Resource.new()  # el editor sin pantalla no guarda Texture2DArray: se guardan las capas y se arma al cargar
	t.set_meta("capas", l)
	print(nombre, " capas ", l.size(), " formato ", l[0].get_format())
	ResourceSaver.save(t, OUT + nombre, ResourceSaver.FLAG_COMPRESS)
func malla(dir, base, sale, compacta):
	var filas = JSON.parse_string(FileAccess.get_file_as_string(dir + base + ".json"))
	var b = FileAccess.get_file_as_bytes(dir + base + ".bin")
	var todo = {}
	for f in filas:
		var o = int(f.pos)
		var n = int(f.v)
		var a = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b.slice(o, o + n * 12).to_vector3_array()
		o += n * 12
		a[Mesh.ARRAY_NORMAL] = b.slice(o, o + n * 12).to_vector3_array()
		o += n * 12
		a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + n * 8).to_vector2_array()
		o += n * 8
		a[Mesh.ARRAY_TEX_UV2] = b.slice(o, o + n * 8).to_vector2_array()
		o += n * 8
		a[Mesh.ARRAY_COLOR] = b.slice(o, o + n * 16).to_color_array()
		o += n * 16
		a[Mesh.ARRAY_INDEX] = b.slice(o, o + int(f.i) * 4).to_int32_array()
		o += int(f.i) * 4
		if f.has("carta"): a[Mesh.ARRAY_CUSTOM0] = b.slice(o, o + n * 8).to_float32_array()
		var st = SurfaceTool.new()
		st.create_from_arrays(a)
		st.optimize_indices_for_cache()
		var m = ArrayMesh.new()
		if f.has("carta"): m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		else: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if compacta else 0)
		todo[int(f.z) if compacta else String(f.z)] = m
	var r = Resource.new()
	r.set_meta("mallas", todo)
	var sitios = JSON.parse_string(FileAccess.get_file_as_string(dir + "../../sitios.json")) if FileAccess.file_exists(dir + "../../sitios.json") else null
	if sitios: r.set_meta("fuego", sitios.fuego)
	print("mallas ", todo.size(), " ", ResourceSaver.save(r, OUT + sale, ResourceSaver.FLAG_COMPRESS))
