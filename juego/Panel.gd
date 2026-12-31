extends CanvasLayer
const AMBER = Color("ffbc68")
const PAPER = Color("f4f4e9")
const GRAY = Color("adc4c8")
const INK = Color("041016b5")
var menu = Control.new()
var hud = Control.new()
var pause = Control.new()
var status
var address
var notice
var hp
var ammo
var title
var score
var hint
var net
var aim
var damage
var buttons = []
var bold = FontVariation.new()
var mono = FontVariation.new()

func panel(parent, pos, sz, tint):
	var c = ColorRect.new()
	c.position = pos
	c.size = sz
	c.color = tint
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c

func label(parent, txt, x, y, w, h, fs, tint = PAPER, heavy = false, align = 0):
	var l = Label.new()
	l.text = txt
	l.position = Vector2(x, y)
	l.size = Vector2(w, h)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", tint)
	l.add_theme_font_size_override("font_size", fs)
	if heavy:
		l.add_theme_font_override("font", bold)
	parent.add_child(l)
	return l

func style(tint):
	var s = StyleBoxFlat.new()
	s.bg_color = tint
	s.set_corner_radius_all(1)
	s.content_margin_left = 15
	s.content_margin_right = 15
	return s

func button(parent, txt, x, y, w, action, primary = false):
	var b = Button.new()
	b.text = txt
	b.position = Vector2(x, y)
	b.size = Vector2(w, 49)
	b.add_theme_stylebox_override("normal", style(AMBER if primary else Color("16303bf0")))
	b.add_theme_stylebox_override("hover", style(Color("ffd08a") if primary else Color("3d6070")))
	b.add_theme_stylebox_override("pressed", style(Color("d89941") if primary else Color("1e343e")))
	b.add_theme_color_override("font_color", INK if primary else PAPER)
	b.add_theme_color_override("font_hover_color", INK if primary else PAPER)
	b.add_theme_font_override("font", bold)
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func setup(game):
	bold.base_font = preload("res://OpenSans-Bold.ttf")
	bold.variation_embolden = 0.04
	add_child(menu)
	add_child(hud)
	add_child(pause)
	var cover = TextureRect.new()
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	cover.texture = preload("res://Umbral10.jpg")
	cover.material = ShaderMaterial.new()
	cover.material.shader = preload("res://Portada.gdshader")
	cover.size = Vector2(1280, 720)
	menu.add_child(cover)
	panel(menu, Vector2.ZERO, Vector2(480, 720), Color("07171c24"))
	panel(menu, Vector2(54, 71), Vector2(33, 4), AMBER)
	label(menu, "ESTACIÓN  04     /     VALLE GRIS", 100, 55, 360, 34, 15, AMBER, true)
	var wordmark = label(menu, "LA RUPTURA", 49, 79, 455, 104, 80, PAPER, true)
	wordmark.add_theme_font_override("font", preload("res://OpenSans-CondBold.ttf"))
	label(menu, "Campo de tiro   •   1 a 4 jugadores", 54, 173, 395, 32, 19, GRAY)
	buttons.append(button(menu, "Entrenar solo", 54, 255, 362, game.start_solo, true))
	buttons.append(button(menu, "Crear partida LAN", 54, 316, 362, game.start_host))
	label(menu, "UNIRTE A UNA PARTIDA", 54, 403, 360, 26, 14, AMBER, true)
	address = LineEdit.new()
	address.position = Vector2(54, 441)
	address.size = Vector2(235, 49)
	address.placeholder_text = "IP del anfitrión"
	address.max_length = 15
	address.add_theme_font_size_override("font_size", 18)
	address.add_theme_stylebox_override("normal", style(Color("152a33")))
	address.text_submitted.connect(func(_s): game.join())
	menu.add_child(address)
	buttons.append(button(menu, "Unirme", 299, 441, 117, game.join))
	status = label(menu, "Conéctense a la misma red de la casa.", 54, 500, 377, 68, 15, GRAY)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(menu, "Salir", 54, 607, 104, func(): get_tree().quit())
	button(menu, "Volver a campaña", 175, 607, 241, func(): get_tree().change_scene_to_file("res://Campana.tscn"))
	label(menu, "C O R D I L L E R A    D E    L O S    A N D E S     /     0 4", 811, 661, 429, 35, 13, PAPER, true, 2)
	damage = panel(hud, Vector2.ZERO, Vector2(1280, 720), Color("ed472f00"))
	panel(hud, Vector2(28, 24), Vector2(306, 78), Color("08141b92"))
	panel(hud, Vector2(28, 24), Vector2(4, 78), AMBER)
	title = label(hud, "", 48, 30, 296, 28, 15, AMBER, true)
	score = label(hud, "", 48, 55, 296, 37, 21, PAPER, true)
	net = label(hud, "", 365, 25, 550, 40, 17, PAPER, true, 1)
	net.add_theme_constant_override("outline_size", 5)
	net.add_theme_color_override("font_outline_color", Color("0c1921"))
	panel(hud, Vector2(928, 24), Vector2(324, 78), Color.TRANSPARENT)
	hint = label(hud, "", 940, 31, 297, 63, 16, PAPER, false, 1)
	for x in [28, 1052]:
		panel(hud, Vector2(x, 607), Vector2(200, 84), INK)
	label(hud, "SALUD", 47, 614, 177, 23, 14, GRAY, true)
	label(hud, "PISTOLA   /   12", 1071, 614, 170, 23, 14, GRAY, true)
	hp = label(hud, "", 46, 635, 155, 47, 33, PAPER, true)
	ammo = label(hud, "", 1070, 635, 174, 47, 28, AMBER, true)
	notice = label(hud, "", 240, 175, 800, 82, 28, PAPER, true, 1)
	notice.add_theme_constant_override("outline_size", 7)
	notice.add_theme_color_override("font_outline_color", Color("111c24"))
	aim = Control.new()
	hud.add_child(aim)
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var s = d.abs() * 7 + Vector2(2, 2)
		var p = Vector2(640, 360) + d * 10 - s * 0.5
		panel(aim, p - Vector2.ONE, s + Vector2(2, 2), INK)
		panel(aim, p, s, PAPER)
	panel(aim, Vector2(638, 358), Vector2(4, 4), AMBER)
	panel(pause, Vector2.ZERO, Vector2(1280, 720), Color("06121bc7"))
	panel(pause, Vector2(390, 145), Vector2(500, 430), INK)
	label(pause, "LA RUPTURA", 430, 170, 420, 49, 32, PAPER, true, 1)
	label(pause, "WASD   Moverse      •      Ratón   Mirar\nClic   Disparar      •      R   Recargar\nEspacio   Saltar      •      Mayús   Correr\nF11   Pantalla completa", 415, 220, 450, 142, 17, GRAY, false, 1)
	button(pause, "Continuar", 465, 370, 350, game.resume, true)
	button(pause, "Volver al inicio", 465, 433, 350, game.leave)
	label(pause, "En LAN la partida sigue mientras estás aquí.", 410, 503, 460, 39, 15, AMBER, false, 1)
	pause.hide()
	hud.hide()

func waiting(on):
	for b in buttons:
		b.disabled = on
	address.editable = not on
