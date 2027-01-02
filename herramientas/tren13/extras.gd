extends SceneTree
# extras.gd -- <carpeta con .raw y fotos>: sonidos, retrato de la comandante y portada como .res
func _init():
	var d = OS.get_cmdline_user_args()[0]
	for n in ["silbato", "rieles", "pulso", "falla", "radio", "senuelo"]:
		if not FileAccess.file_exists(d + "/%s.raw" % n): continue
		var s = AudioStreamWAV.new()
		s.format = AudioStreamWAV.FORMAT_16_BITS
		s.mix_rate = 32000
		s.data = FileAccess.get_file_as_bytes(d + "/%s.raw" % n)
		ResourceSaver.save(s, "res://tren13/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
	for n in ["comandante", "portada"]:
		if not FileAccess.file_exists(d + "/%s.png" % n): continue
		var i = Image.load_from_file(d + "/%s.png" % n)
		i.convert(Image.FORMAT_RGB8)
		i.compress(Image.COMPRESS_S3TC)
		ResourceSaver.save(ImageTexture.create_from_image(i), "res://tren13/%s.res" % n, ResourceSaver.FLAG_COMPRESS)
	quit()
