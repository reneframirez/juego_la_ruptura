extends RefCounted
# El Ultimo Tren, nivel 1: todo lo que se agrega sobre el Bosque Rojo grande (tren, mina, baliza, provisiones)
const P = preload("res://Pieza13.gd")
const GRIS = "6a7276"; const OXIDO = "8a5a3c"; const MADERA = "8d6a45"; const NEGRO = "2b3033"; const AMBAR = "ffb04a"; const ROJO = "ff4a30"; const CELESTE = "7fe8ff"
const ESPEJO = [Vector3(9.9, 0, -85), Vector3(9.9, 0, -73)]
const LAMPARA = Vector3(-12.6, 2.4, -85)
const CANDADO = Vector3(1.95, 2.4, -86.75)
const CARRO = [-9.7, -62.6, -79.0]
const BALIZA = Vector3(0, 0, 89.4)
const SENAL = Vector3(104.2, 0, 4.0)
# tipo: 0 madera, 1 tela, 2 chatarra, 3 hierba, 4 comida
const EDIFICIOS = [[-65, -81], [-64, 81], [-91, -19], [-91, 37], [65, -81], [64, 81], [91, -19], [91, 37]]
const SUELTAS = [[-99, 8, 0], [-98, -12, 2], [-84, -12, 3], [-70, -8, 0], [-58, -14, 3], [-46, -3, 1], [-30, -18, 3], [-24, -30, 0], [-17, -45, 3], [-6, -56, 0], [14, -66, 3], [18, -90, 2], [-18, -90, 0], [8, -44, 0], [-4, -28, 3], [10, -12, 2], [-9, 6, 1], [13, 22, 0], [-12, 24, 3], [9, 46, 0], [-16, 52, 3], [22, 58, 1], [30, 47, 0], [52, 26, 3], [70, 16, 0], [84, 10, 2], [99, -12, 4], [100, 11, 0]]
const NOMBRE = ["Madera", "Tela", "Chatarra", "Hierba", "Comida"]
const INK = ["d8a86a", "d9cfc0", "9fb7c4", "9ee08a", "ffcf7a"]
var t
var g
var a
var tren1
var tren2
var luz_tren = []
var puerta
var rayos = []
var espejos = []
var lampara
var candado
var carro
var pesa
var soga
var motor
var baliza
var faro
var carga
var botin = []
var hogares = []
var luces = []
var destello
var cesta
var senal
var bengala
func armar(juego):
	t = juego; g = t.g; a = g.arena
	tren1 = tren(Vector3(-109.3, 0, 0), 0.0)
	tren2 = tren(Vector3(109.3, 0, 0), PI)
	tren2.hide()
	via(-109.3); via(109.3)
	P.tapar(a, -111.0, -107.6, -13.4, 13.6)
	P.tapar(a, 107.6, 111.0, -13.4, 13.6)
	estacion()
	mina()
	campamento()
	salida()
	provisiones()
	for i in 4:
		var l = OmniLight3D.new()
		l.light_color = Color("ff9a4c")
		l.omni_range = 11.0
		l.light_energy = 0.0
		a.add_child(l)
		luces.append(l)
	destello = OmniLight3D.new()
	destello.light_color = Color("e6f2ff"); destello.omni_range = 9.0; destello.light_energy = 3.2
	destello.hide()
	a.add_child(destello)
func via(x):
	var p = P.new()
	p.caja(Vector3(0, 0.04, 0), Vector3(3.3, 0.1, 30.6), "4c4a45", 1, Basis(), false, 0.0)
	for i in 41: p.caja(Vector3(0, 0.12, -15.0 + i * 0.75), Vector3(2.5, 0.12, 0.24), "5a4634", 6)
	for s in [-0.72, 0.72]:
		p.caja(Vector3(s, 0.24, 0), Vector3(0.07, 0.13, 30.6), "8b8f92", 8, Basis(), false, 0.01)
	for s in [-1, 1]:
		# Boca del tunel contra la roca
		var z = s * 15.25
		p.caja(Vector3(0, 2.3, z), Vector3(3.5, 4.6, 0.12), "000000", 15, Basis(), false, 0.0)
		for k in [-1, 1]: p.caja(Vector3(k * 2.05, 2.4, z - s * 0.15), Vector3(0.7, 4.8, 0.8), "8f8a80", 7)
		p.caja(Vector3(0, 5.0, z - s * 0.15), Vector3(5.0, 0.8, 0.9), "8f8a80", 7)
		p.caja(Vector3(0, 5.55, z - s * 0.2), Vector3(5.4, 0.3, 1.05), "77746c", 4)
	p.poner(a, Vector3(x, 0, 0))
func tren(pos, giro):
	# Locomotora blindada y un vagon abierto que sirve de refugio. La puerta mira a +X
	var raiz = Node3D.new()
	raiz.position = pos; raiz.rotation.y = giro
	a.add_child(raiz)
	var p = P.new()
	var casco = "39454b"; var borde = "c98a3a"
	# --- bastidores y ruedas
	for tramo in [[2.3, 12.6], [-12.6, 1.4]]:
		var c = (tramo[0] + tramo[1]) * 0.5; var l = tramo[1] - tramo[0]
		p.caja(Vector3(0, 0.98, c), Vector3(2.5, 0.3, l), NEGRO, 8)
		for s in [-1, 1]: p.caja(Vector3(s * 1.2, 0.74, c), Vector3(0.12, 0.34, l - 0.5), "4a4f50", 9)
		for b in [tramo[0] + 1.9, tramo[1] - 1.9]:
			p.caja(Vector3(0, 0.66, b), Vector3(1.9, 0.34, 2.5), "303638", 8)
			for z in [-0.75, 0.75]:
				for s in [-1, 1]:
					p.tubo(Vector3(s * 0.66, 0.62, b + z), Vector3(s * 0.80, 0.62, b + z), 0.42, 0.42, "70716c", 8, 18)
					p.tubo(Vector3(s * 0.80, 0.62, b + z), Vector3(s * 0.90, 0.62, b + z), 0.15, 0.11, OXIDO, 9, 10)
			for s in [-1, 1]: p.caja(Vector3(s * 0.98, 0.66, b), Vector3(0.14, 0.2, 2.1), OXIDO, 9)
	p.tubo(Vector3(0, 0.8, 1.3), Vector3(0, 0.8, 2.4), 0.12, 0.12, "40423f", 8, 8)
	# --- locomotora
	p.caja(Vector3(0, 2.05, 5.9), Vector3(2.0, 1.85, 6.6), casco, 3, Basis(), true)
	p.caja(Vector3(0, 3.06, 5.9), Vector3(1.55, 0.3, 6.4), "2f393d", 3)
	p.caja(Vector3(0, 2.35, 10.3), Vector3(2.62, 2.5, 2.3), casco, 3, Basis(), true)
	p.caja(Vector3(0, 3.68, 10.3), Vector3(2.78, 0.2, 2.6), "262e31", 8)
	p.caja(Vector3(0, 1.75, 11.95), Vector3(2.35, 1.3, 1.3), casco, 3, Basis(Vector3.RIGHT, 0.10), true)
	p.caja(Vector3(0, 0.72, 12.95), Vector3(2.7, 0.9, 0.5), "50544f", 9, Basis(Vector3.RIGHT, -0.42))
	for s in [-1, 1]:
		p.caja(Vector3(s * 0.66, 2.95, 11.47), Vector3(0.92, 0.62, 0.05), "9fd8e6", 15, Basis(), false, 0.0)
		p.caja(Vector3(s * 0.66, 2.95, 11.44), Vector3(1.1, 0.8, 0.06), "1b2022", 8)
		p.caja(Vector3(s * 1.33, 2.95, 10.3), Vector3(0.05, 0.6, 1.1), "35484d", 15, Basis(), false, 0.0)
		p.tubo(Vector3(s * 0.78, 2.0, 12.55), Vector3(s * 0.78, 2.0, 12.72), 0.24, 0.26, "23282a", 8, 16)
		p.tubo(Vector3(s * 0.78, 2.0, 12.72), Vector3(s * 0.78, 2.0, 12.735), 0.2, 0.2, "fff0c8", 15, 16)
		p.caja(Vector3(s * 1.03, 2.2, 5.9), Vector3(0.05, 0.14, 6.3), borde, 11)
		for i in 7:
			for j in 5: p.caja(Vector3(s * 1.02, 2.5 - j * 0.02, 3.3 + i * 0.86 + j * 0.13), Vector3(0.06, 0.5, 0.05), "1e2628", 8, Basis(), false, 0.0)
		# baranda
		for i in 6: p.tubo(Vector3(s * 1.2, 1.12, 2.8 + i * 1.22), Vector3(s * 1.2, 1.95, 2.8 + i * 1.22), 0.022, 0.022, "b8a070", 8, 6, false)
		p.tubo(Vector3(s * 1.2, 1.95, 2.8), Vector3(s * 1.2, 1.95, 8.9), 0.024, 0.024, "b8a070", 8, 6, false)
		p.tubo(Vector3(s * 1.05, 0.62, 5.0), Vector3(s * 1.05, 0.62, 7.2), 0.32, 0.32, "4b4f4c", 9, 14)
		p.caja(Vector3(s * 1.34, 1.72, 10.3), Vector3(0.04, 0.16, 2.1), borde, 11)
	p.tubo(Vector3(0, 3.55, 11.55), Vector3(0, 3.55, 11.75), 0.3, 0.33, "23282a", 8, 16)
	p.tubo(Vector3(0, 3.55, 11.75), Vector3(0, 3.55, 11.77), 0.26, 0.26, "fff0c8", 15, 16)
	for z in [4.2, 6.6]:
		p.tubo(Vector3(0, 3.1, z), Vector3(0, 3.95, z), 0.2, 0.17, "3a3632", 9, 12)
		p.tubo(Vector3(0, 3.93, z), Vector3(0, 3.96, z), 0.14, 0.14, "000000", 15, 12)
	p.tubo(Vector3(-0.3, 3.2, 8.2), Vector3(-0.3, 3.5, 8.2), 0.3, 0.3, "465257", 3, 12)
	# --- vagon
	var v = "4b3b33"
	p.caja(Vector3(0, 1.16, -5.6), Vector3(2.7, 0.12, 13.6), MADERA, 6, Basis(), true)
	p.caja(Vector3(-1.32, 2.4, -5.6), Vector3(0.1, 2.4, 13.6), v, 9, Basis(), true)
	for tr in [[-12.4, -6.9], [-4.3, 1.2]]:
		p.caja(Vector3(1.32, 2.4, (tr[0] + tr[1]) * 0.5), Vector3(0.1, 2.4, tr[1] - tr[0]), v, 9, Basis(), true)
	p.caja(Vector3(1.32, 3.42, -5.6), Vector3(0.1, 0.36, 2.7), v, 9)
	for z in [-12.36, 1.16]: p.caja(Vector3(0, 2.4, z), Vector3(2.7, 2.4, 0.1), v, 9, Basis(), true)
	p.caja(Vector3(0, 3.72, -5.6), Vector3(2.0, 0.14, 13.9), "33393b", 9, Basis(), true)
	for s in [-1, 1]: p.caja(Vector3(s * 1.12, 3.63, -5.6), Vector3(0.62, 0.1, 13.9), "33393b", 9, Basis(Vector3.BACK, -s * 0.36))
	p.caja(Vector3(1.43, 2.4, -9.0), Vector3(0.1, 2.35, 2.6), "5d4636", 9)  # puerta corrediza abierta
	p.caja(Vector3(1.46, 3.66, -7.0), Vector3(0.1, 0.1, 6.6), "9a9a90", 8)
	for i in 14:
		for s in [-1, 1]:
			var z = -12.2 + i * 1.02
			if s == 1 and z > -6.95 and z < -4.25: continue
			p.caja(Vector3(s * 1.39, 2.4, z), Vector3(0.06, 2.35, 0.08), "3b302a", 8)
	p.caja(Vector3(1.39, 1.9, -1.5), Vector3(0.06, 0.5, 4.6), "a07a3a", 11)
	for i in 3: p.caja(Vector3(1.55 + i * 0.3, 0.98 - i * 0.32, -5.6), Vector3(0.34, 0.12, 1.5), "6a6c66", 8)
	# Se sube por una rampa invisible: los peldanos solo se ven
	p.choques.append([Vector3(2.17, 0.53, -5.6), Vector3(2.06, 0.1, 1.7), Basis(Vector3.BACK, -atan2(1.22, 1.6))])
	# interior: estufa, mesa de trabajo, literas, provisiones
	p.tubo(Vector3(-0.75, 1.22, -1.0), Vector3(-0.75, 1.95, -1.0), 0.3, 0.3, "2a2a2a", 8, 14)
	p.tubo(Vector3(-0.75, 1.95, -1.0), Vector3(-0.75, 3.9, -1.0), 0.08, 0.08, "3a3836", 8, 8)
	p.caja(Vector3(-0.44, 1.55, -1.0), Vector3(0.04, 0.24, 0.26), "ff8a30", 15, Basis(), false, 0.0)
	p.caja(Vector3(-0.9, 2.05, -6.0), Vector3(0.7, 0.07, 2.6), MADERA, 6, Basis(), true)
	for z in [-7.2, -4.8]: p.caja(Vector3(-0.9, 1.63, z), Vector3(0.6, 0.8, 0.08), "5a4634", 6)
	p.caja(Vector3(-0.95, 2.2, -5.4), Vector3(0.3, 0.22, 0.45), "49605a", 8)
	p.caja(Vector3(-0.9, 2.14, -6.6), Vector3(0.36, 0.1, 0.5), "9a3b2c", 11)
	for y in [1.55, 2.55]:
		p.caja(Vector3(-0.85, y, -10.4), Vector3(0.85, 0.08, 2.4), "4a4f50", 8)
		p.caja(Vector3(-0.85, y + 0.1, -10.4), Vector3(0.78, 0.14, 2.3), "6f7a63", 11)
		p.caja(Vector3(-0.85, y + 0.2, -11.3), Vector3(0.55, 0.12, 0.36), "b9b09a", 11)
	for i in 5: p.caja(Vector3(0.9, 1.45 + (0.46 if i > 2 else 0.0), -11.6 + (i % 3) * 0.62), Vector3(0.55, 0.45, 0.52), ["7c6a48", "5b6b5e", "7c6a48", "6a5440", "5b6b5e"][i], 6)
	for z in [-8.9, -2.6]: p.caja(Vector3(0, 3.58, z), Vector3(0.16, 0.05, 0.9), "ffd9a0", 15, Basis(), false, 0.0)
	p.caja(Vector3(0, 2.6, -12.44), Vector3(0.7, 0.16, 0.06), ROJO, 15, Basis(), false, 0.0)
	var m = p.poner(raiz, Vector3.ZERO, 0.0, 0.0, true)
	m.name = "Cuerpo"
	for d in [[Vector3(1.38, 2.0, 5.9), "312", 110, "e8c58a", PI / 2], [Vector3(1.44, 2.55, -1.5), "EL ÚLTIMO TREN", 74, "e8d9b8", PI / 2]]:
		var l = Label3D.new()
		l.text = d[1]; l.font_size = d[2]; l.pixel_size = 0.005; l.modulate = Color(d[3]); l.outline_size = 0
		l.position = d[0] if d[1] != "312" else Vector3(1.04, 1.72, 5.9)
		l.rotation.y = d[4]; l.visibility_range_end = 40.0; l.font = preload("res://OpenSans-CondBold.ttf")
		raiz.add_child(l)
	for q in [Vector3(0.3, 2.6, -3.4), Vector3(1.9, 2.2, -5.6)]:
		var l = OmniLight3D.new()
		l.light_color = Color("ffb06a"); l.omni_range = 6.5; l.light_energy = 1.5; l.position = q
		raiz.add_child(l)
	return raiz
func letrero(pos, giro, txt, tam = 60, color = "efe2c4"):
	var p = P.new()
	var ancho = txt.length() * tam * 0.0026 + 0.5
	for s in [-1, 1]: p.caja(Vector3(s * ancho * 0.42, 1.2, -0.06), Vector3(0.1, 2.4, 0.1), "5b452f", 6)
	p.caja(Vector3(0, 2.1, 0), Vector3(ancho, 0.62, 0.08), "4d5a50", 6)
	var m = p.poner(a, pos, giro, 60.0)
	var l = Label3D.new()
	l.text = txt; l.font_size = tam; l.pixel_size = 0.005; l.modulate = Color(color); l.outline_size = 0
	l.font = preload("res://OpenSans-CondBold.ttf"); l.position = Vector3(0, 2.1, 0.05); l.visibility_range_end = 45.0
	m.add_child(l)
func farol(pos, color = "ffc47a"):
	var p = P.new()
	p.tubo(Vector3.ZERO, Vector3(0, 3.3, 0), 0.07, 0.05, "3a3f40", 8, 8)
	p.caja(Vector3(0.35, 3.3, 0), Vector3(0.8, 0.06, 0.06), "3a3f40", 8)
	p.tubo(Vector3(0.68, 2.9, 0), Vector3(0.68, 3.16, 0), 0.13, 0.11, color, 15, 10)
	p.tubo(Vector3(0.68, 3.16, 0), Vector3(0.68, 3.26, 0), 0.2, 0.06, "2c3132", 8, 10)
	p.poner(a, pos, 0.0, 90.0)
	var l = OmniLight3D.new()
	l.light_color = Color(color); l.omni_range = 13.0; l.light_energy = 2.4; l.position = pos + Vector3(0, 2.9, 0)
	a.add_child(l)
func estacion():
	letrero(Vector3(-101.5, 0, -11.5), PI / 2 - 0.5, "BOSQUE ROJO   ·   KM 312")
	farol(Vector3(-104.6, 0, -11.0)); farol(Vector3(-104.6, 0, 11.6))
	var p = P.new()
	# Panel donde se calibra el visor
	p.caja(Vector3(0, 0.55, 0), Vector3(0.7, 1.1, 0.5), "46535a", 3, Basis(), true)
	p.caja(Vector3(0, 1.2, 0.02), Vector3(0.8, 0.5, 0.1), "20282b", 8, Basis(Vector3.RIGHT, -0.5))
	p.caja(Vector3(0, 1.21, 0.08), Vector3(0.68, 0.38, 0.05), CELESTE, 15, Basis(Vector3.RIGHT, -0.5), false, 0.0)
	p.tubo(Vector3(-0.28, 1.1, -0.2), Vector3(-0.28, 2.6, -0.2), 0.02, 0.01, "808080", 8, 6)
	p.poner(a, t.P_PANEL, PI / 2, 70.0)
	P.tapar(a, t.P_PANEL.x, t.P_PANEL.x, t.P_PANEL.z, t.P_PANEL.z)
func mina():
	var p = P.new()
	var z0 = -87.2; var z1 = -94.9
	# Casa de la bocamina: piedra abajo, vigas y techo de tablas
	for s in [-1, 1]:
		p.caja(Vector3(s * 4.1, 1.7, (z0 + z1) * 0.5), Vector3(0.5, 3.4, z0 - z1), "948a7a", 7, Basis(), true)
		p.caja(Vector3(s * 3.0, 1.7, z0), Vector3(2.4, 3.4, 0.5), "948a7a", 7, Basis(), true)
		p.caja(Vector3(s * 1.72, 1.65, z0 + 0.1), Vector3(0.3, 3.3, 0.7), MADERA, 6)
		p.caja(Vector3(s * 2.3, 4.15, (z0 + z1) * 0.5 + 0.3), Vector3(5.2, 0.16, z0 - z1 + 1.6), "6b4c34", 6, Basis(Vector3.BACK, -s * 0.34))
		p.caja(Vector3(s * 1.75, 4.5, z0 + 0.5), Vector3(0.24, 2.6, 0.24), MADERA, 6)
	p.caja(Vector3(0, 1.7, z1), Vector3(8.6, 3.4, 0.4), "948a7a", 7, Basis(), true)
	p.caja(Vector3(0, 3.5, z0 + 0.1), Vector3(8.8, 0.4, 0.75), MADERA, 6, Basis(), true)
	p.caja(Vector3(0, 5.75, z0 + 0.5), Vector3(7.6, 0.26, 0.3), MADERA, 6)
	p.caja(Vector3(0, 3.5, (z0 + z1) * 0.5), Vector3(8.2, 0.16, z0 - z1), "5b452f", 6)
	for x in [-1.2, 1.2, 3.3]:
		p.tubo(Vector3(x, 5.45, z0 + 0.42), Vector3(x, 5.45, z0 + 0.58), 0.34, 0.34, "6c6f6c", 9, 18)
		p.tubo(Vector3(x, 5.45, z0 + 0.36), Vector3(x, 5.45, z0 + 0.64), 0.07, 0.07, "a5a59a", 8, 8)
	p.tubo(Vector3(-1.2, 5.79, z0 + 0.5), Vector3(3.3, 5.79, z0 + 0.5), 0.03, 0.03, "b39a6a", 6, 6, false)
	# Adentro: un refugio de gente, no un nido
	for d in [[-3.0, -93.6, "8c4a3a"], [-1.5, -93.6, "5d6e58"], [2.9, -93.6, "6d5c7a"], [2.9, -91.0, "8a7a4a"]]:
		p.caja(Vector3(d[0], 0.12, d[1]), Vector3(1.0, 0.16, 1.9), "a59a82", 11)
		p.caja(Vector3(d[0], 0.22, d[1] + 0.3), Vector3(1.04, 0.1, 1.2), d[2], 11)
		p.caja(Vector3(d[0], 0.26, d[1] - 0.72), Vector3(0.6, 0.12, 0.34), "cfc6b0", 11)
	p.caja(Vector3(-3.2, 0.45, -89.6), Vector3(1.0, 0.07, 1.5), MADERA, 6)
	for z in [-90.2, -89.0]: p.caja(Vector3(-3.2, 0.22, z), Vector3(0.9, 0.42, 0.07), "5b452f", 6)
	for i in 4: p.tubo(Vector3(-3.4 + i % 2 * 0.4, 0.49, -90.0 + i * 0.28), Vector3(-3.4 + i % 2 * 0.4, 0.6, -90.0 + i * 0.28), 0.09, 0.12, "a5683f", 4, 10)
	p.caja(Vector3(0, 0.4, -92.9), Vector3(0.9, 0.8, 0.7), "40484a", 8, Basis(), true)
	p.poner(a)
	for i in 6:
		# Dibujos pegados en la pared: el visor los llama "marcas"
		var l = Label3D.new()
		l.text = ["☼", "⌂", "♥", "✿", "⌂", "☺"][i]
		l.font_size = 90; l.pixel_size = 0.004; l.outline_size = 0
		l.modulate = Color(["ffb84a", "7fb0d8", "e0685a", "9ccf78", "d8a86a", "ffd88a"][i])
		l.position = Vector3(-1.4 + i * 0.55, 1.45 + 0.25 * (i % 2), -94.66); l.rotation.z = 0.1 * (i % 3 - 1)
		l.visibility_range_end = 16.0
		a.add_child(l)
		var q = P.new()
		q.caja(Vector3.ZERO, Vector3(0.44, 0.52, 0.015), "d8cfb8", 11, Basis(), false, 0.0)
		q.poner(a, l.position - Vector3(0, 0, 0.02), 0.0, 20.0)
	for r in [[-4.3, -4.0, z1, z0], [4.0, 4.3, z1, z0], [-4.3, 4.3, z1 - 0.3, z1], [-4.3, -2.2, z0, z0], [2.2, 4.3, z0, z0]]: P.tapar(a, r[0], r[1], r[2], r[3])
	P.tapar(a, 0, 0, -92.9, -92.9)
	# Puerta que sube
	p = P.new()
	for i in 5: p.caja(Vector3(-1.24 + i * 0.62, 1.55, 0), Vector3(0.58, 3.1, 0.16), "4b4f4e", 9)
	for y in [0.5, 1.6, 2.7]: p.caja(Vector3(0, y, 0.1), Vector3(3.1, 0.2, 0.08), "2f3434", 8)
	p.caja(Vector3(0, 1.6, 0.16), Vector3(0.5, 0.5, 0.06), "c98a3a", 11, Basis(Vector3.BACK, PI / 4))
	puerta = p.poner(a, Vector3(0, 0, z0), 0.0, 0.0)
	P.choque(puerta, Vector3(0, 1.55, 0), Vector3(3.1, 3.1, 0.3))
	# Contrapeso colgado: se le dispara a la soga o se usa el torno
	p = P.new()
	p.caja(Vector3(0, -0.55, 0), Vector3(1.0, 1.1, 0.9), "7d7568", 7)
	for s in [-1, 1]: p.caja(Vector3(s * 0.3, -0.55, 0), Vector3(0.09, 1.16, 0.96), "3a3836", 8)
	pesa = p.poner(a, Vector3(3.3, 4.2, z0 + 0.95))
	p = P.new()
	p.tubo(Vector3(0, 0, 0), Vector3(0, 1.3, 0), 0.05, 0.05, "c9a86a", 6, 8)
	soga = p.poner(a, Vector3(3.3, 4.2, z0 + 0.95))
	var blanco = P.choque(a, Vector3(3.3, 4.4, z0 + 0.95), Vector3(1.3, 3.2, 1.2), Basis(), 2)
	blanco.set_meta("pieza13", "soga")
	p = P.new()
	p.tubo(Vector3(-0.5, 0.8, 0), Vector3(0.5, 0.8, 0), 0.2, 0.2, MADERA, 6, 12)
	for s in [-1, 1]: p.caja(Vector3(s * 0.55, 0.5, 0), Vector3(0.1, 1.0, 0.4), "5b452f", 6)
	p.tubo(Vector3(0.6, 0.8, 0), Vector3(0.75, 0.8, 0), 0.03, 0.03, "808080", 8, 6)
	p.tubo(Vector3(0.75, 0.8, 0), Vector3(0.75, 1.15, 0), 0.03, 0.03, "808080", 8, 6)
	p.poner(a, t.P_TORNO, 0.0, 60.0)
	# Generador, lampara y espejos
	p = P.new()
	p.caja(Vector3(0, 0.7, 0), Vector3(2.0, 1.1, 1.5), "5d6a52", 3, Basis(), true)
	p.caja(Vector3(0, 0.1, 0), Vector3(2.3, 0.2, 1.8), "3b3f3c", 8)
	p.tubo(Vector3(-0.6, 1.2, 0), Vector3(-0.6, 2.1, 0), 0.12, 0.1, OXIDO, 9, 10)
	p.tubo(Vector3(1.0, 0.7, 0), Vector3(1.2, 0.7, 0), 0.42, 0.42, "6c6f6c", 8, 18)
	p.caja(Vector3(0.3, 1.32, 0), Vector3(0.9, 0.2, 0.9), "2c3030", 8)
	p.poner(a, Vector3(-12.4, 0, -80.6))
	P.tapar(a, -13.5, -11.4, -81.5, -79.8)
	p = P.new()
	p.caja(Vector3(0.3, 1.0, 0.77), Vector3(0.5, 0.26, 0.03), "7dff9a", 15, Basis(), false, 0.0)
	p.caja(Vector3(-0.5, 1.0, 0.77), Vector3(0.12, 0.12, 0.03), AMBAR, 15, Basis(), false, 0.0)
	motor = p.poner(a, Vector3(-12.4, 0, -80.6), 0.0, 0.0, true)
	p = P.new()
	p.tubo(Vector3.ZERO, Vector3(0, 2.1, 0), 0.09, 0.07, "3a3f40", 8, 8)
	p.tubo(Vector3(-0.35, 2.4, 0), Vector3(0.1, 2.4, 0), 0.26, 0.34, "2c3132", 8, 16)
	p.poner(a, Vector3(LAMPARA.x, 0, LAMPARA.z))
	p = P.new()
	p.tubo(Vector3(0.1, 2.4, 0), Vector3(0.13, 2.4, 0), 0.29, 0.29, "fff2cc", 15, 16)
	lampara = p.poner(a, Vector3(LAMPARA.x, 0, LAMPARA.z), 0.0, 0.0, true)
	for i in 2:
		p = P.new()
		p.tubo(Vector3.ZERO, Vector3(0, 1.75, 0), 0.1, 0.08, "4a4f4e", 8, 10)
		p.tubo(Vector3.ZERO, Vector3(0, 0.12, 0), 0.5, 0.45, "77746c", 4, 14)
		p.poner(a, ESPEJO[i], 0.0, 80.0)
		P.tapar(a, ESPEJO[i].x, ESPEJO[i].x, ESPEJO[i].z, ESPEJO[i].z)
		p = P.new()
		p.tubo(Vector3(0, 2.4, -0.05), Vector3(0, 2.4, 0.0), 0.62, 0.62, "6a5233", 8, 22)
		p.tubo(Vector3(0, 2.4, 0.0), Vector3(0, 2.4, 0.03), 0.54, 0.54, "9fc4d0", 15, 22)
		p.caja(Vector3(0, 1.72, 0), Vector3(0.9, 0.08, 0.14), "4a4f4e", 8)
		for s in [-1, 1]: p.caja(Vector3(s * 0.66, 2.05, 0), Vector3(0.07, 0.72, 0.12), "4a4f4e", 8)
		var m = p.poner(a, ESPEJO[i], 0.0, 90.0, true)
		m.material_override.set_shader_parameter("encendido", 0.18)
		espejos.append(m)
	p = P.new()
	p.caja(Vector3.ZERO, Vector3(0.5, 0.5, 0.16), "2c3132", 8)
	p.tubo(Vector3(0, 0, 0.08), Vector3(0, 0, 0.12), 0.18, 0.18, "8dffb0", 15, 16)
	candado = p.poner(a, CANDADO, 0.0, 0.0, true)
	for i in 3:
		var r = MeshInstance3D.new()
		r.mesh = BoxMesh.new(); r.mesh.size = Vector3(0.09, 0.09, 1)
		r.material_override = StandardMaterial3D.new()
		r.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		r.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		r.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		r.material_override.albedo_color = Color(1.0, 0.86, 0.55, 0.6)
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.hide()
		a.add_child(r); rayos.append(r)
	# Carro con carbon y sus rieles
	p = P.new()
	for s in [-0.4, 0.4]: p.caja(Vector3(s, 0.07, 0), Vector3(0.06, 0.1, CARRO[1] - CARRO[2] + 2.4), "8b8f92", 8, Basis(), false, 0.01)
	for i in 22: p.caja(Vector3(0, 0.03, -8.9 + i * 0.85), Vector3(1.3, 0.06, 0.18), "5a4634", 6)
	p.poner(a, Vector3(CARRO[0], 0, (CARRO[1] + CARRO[2]) * 0.5))
	p = P.new()
	p.caja(Vector3(0, 0.75, 0), Vector3(1.1, 0.75, 1.5), "6b5240", 9)
	for s in [-1, 1]:
		p.caja(Vector3(s * 0.57, 1.14, 0), Vector3(0.08, 0.08, 1.6), "3a3836", 8)
		for z in [-0.45, 0.45]: p.tubo(Vector3(s * 0.36, 0.24, z), Vector3(s * 0.46, 0.24, z), 0.2, 0.2, "70716c", 8, 12)
	for i in 9: p.caja(Vector3(-0.3 + (i % 3) * 0.3, 1.16, -0.45 + int(i / 3) * 0.45), Vector3(0.34, 0.26, 0.4), "1b1b1e", 1, Basis(Vector3(1, 0.4, 0.2).normalized(), i * 0.9))
	carro = p.poner(a, Vector3(CARRO[0], 0, CARRO[1]))
	P.choque(carro, Vector3(0, 0.7, 0), Vector3(1.1, 1.3, 1.5))
	# Lo que buscan adentro
	p = P.new()
	p.caja(Vector3(0, 0, 0), Vector3(0.46, 0.2, 0.3), "c98a3a", 3)
	p.tubo(Vector3(-0.1, 0.1, 0), Vector3(-0.1, 0.3, 0), 0.04, 0.03, ROJO, 15, 8)
	p.tubo(Vector3(0.1, 0.1, 0), Vector3(0.1, 0.2, 0), 0.06, 0.06, "202020", 8, 8)
	carga = p.poner(a, Vector3(0, 0.92, -92.9), 0.3)
func campamento():
	var p = P.new()
	for d in [[-18, 85, 0.3], [18, 85, -0.3], [-18.5, 91, 0.0], [18.5, 91, 0.1], [-10.5, 91.5, 0.2]]:
		var c = Vector3(d[0], 0, d[1]); var b = Basis(Vector3.UP, d[2])
		var q = func(x, y, z): return c + b * Vector3(x, y, z)
		var tela = ["8d8064", "7a6a52", "6f7a63", "8a6a52", "75705c"][int(absf(d[0] + d[1])) % 5]
		for s in [-1, 1]: p.panel([q.call(s * 1.5, 0, -1.7), q.call(s * 1.5, 0, 1.7), q.call(0, 2.1, 1.7), q.call(0, 2.1, -1.7)], tela, 11)
		p.panel([q.call(-1.5, 0, 1.7), q.call(1.5, 0, 1.7), q.call(0, 2.1, 1.7)], tela, 11)
		p.tubo(q.call(0, 2.1, -1.9), q.call(0, 2.1, 1.9), 0.04, 0.04, MADERA, 6, 6)
		for z in [-1.8, 1.8]: p.tubo(q.call(0, 0, z), q.call(0, 2.3, z), 0.05, 0.04, MADERA, 6, 6)
		p.choques.append([c + Vector3.UP * 0.8, Vector3(2.2, 1.6, 3.4), b])
		P.tapar(a, d[0] - 1.5, d[0] + 1.5, d[1] - 1.7, d[1] + 1.7)
	# Tendedero, ollas y juguetes: señales de que aqui vive gente
	for z in [95.0]:
		p.tubo(Vector3(-4, 0, z), Vector3(-4, 2.2, z), 0.05, 0.04, MADERA, 6, 6); p.tubo(Vector3(4, 0, z), Vector3(4, 2.2, z), 0.05, 0.04, MADERA, 6, 6)
		p.tubo(Vector3(-4, 2.1, z), Vector3(4, 2.1, z), 0.012, 0.012, "d8cfb8", 11, 4, false)
		for i in 6: p.panel([Vector3(-3.4 + i * 1.2, 2.08, z), Vector3(-2.7 + i * 1.2, 2.08, z), Vector3(-2.72 + i * 1.2, 1.2 + 0.2 * (i % 2), z + 0.06), Vector3(-3.38 + i * 1.2, 1.2 + 0.2 * (i % 2), z + 0.06)], ["8c3a30", "c9bfa6", "5d6e78", "c9bfa6", "8c3a30", "7a6a52"][i], 11)
	for d in [[-9, 79.5], [9, 79.5]]:
		for i in 4:
			var v = Vector3(1.9, 0.2, 0).rotated(Vector3.UP, i * 1.6 + 0.4) + Vector3(d[0], 0, d[1])
			p.tubo(v - Vector3(0.5, 0, 0.1), v + Vector3(0.5, 0, 0.1), 0.19, 0.17, "6b5138", 6, 9)
		P.tapar(a, d[0], d[0], d[1], d[1])
	# Torre de la baliza
	var c = BALIZA
	for x in [-1, 1]:
		for z in [-1, 1]: p.tubo(c + Vector3(x * 1.1, 0, z * 1.1), c + Vector3(x * 0.35, 7.4, z * 0.35), 0.1, 0.06, "6b5138", 6, 8)
	for i in 4:
		var y = 1.2 + i * 1.7; var w = 1.1 - 0.75 * y / 7.4
		for s in [-1, 1]:
			p.caja(c + Vector3(0, y, s * w), Vector3(w * 2.1, 0.1, 0.1), "7a5d3e", 6)
			p.caja(c + Vector3(s * w, y, 0), Vector3(0.1, 0.1, w * 2.1), "7a5d3e", 6)
	p.caja(c + Vector3(0, 7.45, 0), Vector3(1.3, 0.12, 1.3), "5b452f", 6)
	p.tubo(c + Vector3(0, 7.5, 0), c + Vector3(0, 7.7, 0), 0.4, 0.4, "4a4f4e", 8, 14)
	p.caja(c + Vector3(0, 0.6, 1.2), Vector3(0.9, 1.2, 0.5), "4a564f", 3, Basis(), true)
	for i in 6: p.caja(c + Vector3(0.5 * cos(i * 1.05), 1.25 + i * 0.1, 1.3 + 0.1 * sin(i)), Vector3(0.05, 0.3, 0.05), "b04a3a", 11)  # cintas
	p.choques.append([c + Vector3(0, 1.5, 0), Vector3(1.9, 3.0, 1.9), Basis()])
	P.tapar(a, -1.2, 1.2, c.z - 1.2, c.z + 1.5)
	p.poner(a)
	p = P.new()
	p.tubo(Vector3(0, 7.7, 0), Vector3(0, 8.3, 0), 0.34, 0.34, "ffd28a", 15, 14)
	p.caja(Vector3(0, 0.85, 1.46), Vector3(0.6, 0.3, 0.03), "ffd28a", 15, Basis(), false, 0.0)
	baliza = p.poner(a, c, 0.0, 0.0, true)
	faro = OmniLight3D.new()
	faro.position = c + Vector3.UP * 7.9; faro.light_color = Color("ffcf86"); faro.omni_range = 24.0; faro.light_energy = 2.0
	a.add_child(faro)
func salida():
	letrero(Vector3(101.5, 0, 11.5), -PI / 2 - 0.5, "ANDÉN ESTE   ·   KM 318")
	farol(Vector3(104.6, 0, -11.0)); farol(Vector3(104.6, 0, 11.6))
	var p = P.new()
	p.tubo(Vector3.ZERO, Vector3(0, 1.3, 0), 0.06, 0.05, "3a3f40", 8, 8)
	p.caja(Vector3(0, 1.3, 0), Vector3(0.5, 0.5, 0.3), "8c3a30", 3)
	p.tubo(Vector3(0, 1.55, 0), Vector3(0, 1.95, 0), 0.09, 0.07, "d8cfb8", 11, 10)
	p.poner(a, SENAL)
	p = P.new()
	p.tubo(Vector3(0, 1.95, 0), Vector3(0, 2.1, 0), 0.12, 0.03, "ff3a20", 15, 10)
	bengala = p.poner(a, SENAL, 0.0, 0.0, true)
	bengala.hide()
func provisiones():
	for e in EDIFICIOS.size():
		for i in 4:
			var q = EDIFICIOS[e]
			punto(Vector3(q[0] + (3.0 if i % 2 else -3.0), 0, q[1] + (2.2 if i > 1 else -2.2)), [2, 1, 4, 0, 2, 3][(e * 2 + i) % 6])
	for q in SUELTAS: punto(Vector3(q[0], 0, q[1]), q[2])
func punto(v, tipo):
	var lugar = a.free_place(v) - Vector3.UP * 1.06
	lugar += Vector3(0.2 * sin(v.x), 0, 0.2 * cos(v.z))
	var p = P.new()
	match tipo:
		0:
			for i in 5: p.tubo(Vector3(-0.5, 0.1 + 0.17 * int(i / 3), -0.22 + (i % 3) * 0.21 + 0.1 * int(i / 3)), Vector3(0.5, 0.1 + 0.17 * int(i / 3), -0.2 + (i % 3) * 0.21 + 0.1 * int(i / 3)), 0.1, 0.09, "8a6844", 6, 8)
		1:
			p.caja(Vector3(0, 0.16, 0), Vector3(0.6, 0.3, 0.42), "a89a7c", 11)
			p.caja(Vector3(0.05, 0.36, 0), Vector3(0.5, 0.12, 0.36), "8c4a3a", 11)
			p.caja(Vector3(0, 0.2, 0), Vector3(0.08, 0.34, 0.45), "5b452f", 6)
		2:
			p.caja(Vector3(0, 0.22, 0), Vector3(0.7, 0.42, 0.46), "5d6a66", 3)
			p.caja(Vector3(0, 0.45, 0), Vector3(0.74, 0.06, 0.5), "3b4340", 8)
			p.caja(Vector3(0, 0.3, 0.24), Vector3(0.14, 0.12, 0.04), "c98a3a", 8)
			p.tubo(Vector3(0.2, 0.5, -0.1), Vector3(-0.25, 0.52, 0.1), 0.05, 0.05, OXIDO, 9, 8)
		3:
			for i in 9:
				var d = Vector3(0.24, 0, 0).rotated(Vector3.UP, i * 2.4) * (0.4 + 0.07 * i)
				p.tubo(d * 0.4, d + Vector3.UP * (0.34 + 0.03 * (i % 4)), 0.02, 0.012, "5f8a44", 14, 4, false)
				p.caja(d + Vector3.UP * (0.38 + 0.03 * (i % 4)), Vector3(0.09, 0.05, 0.09), ["e8d9ff", "c9a0ff"][i % 2], 11, Basis(Vector3.UP, i), false, 0.01)
		4:
			for i in 3: p.tubo(Vector3(-0.2 + i * 0.2, 0, 0.06 * (i % 2)), Vector3(-0.2 + i * 0.2, 0.24, 0.06 * (i % 2)), 0.09, 0.09, ["b0543a", "c9bfa6", "6f7a4a"][i], 8, 12)
			p.caja(Vector3(0.05, 0.1, 0.25), Vector3(0.4, 0.2, 0.22), "a5744a", 11)
	var m = p.poner(a, lugar, v.x * 0.7, 48.0)
	botin.append([lugar, tipo, m])
func hoguera(q):
	var p = P.new()
	for i in 9:
		var d = Vector3(0.62, 0.09, 0).rotated(Vector3.UP, i * 0.7)
		p.caja(d, Vector3(0.26, 0.2, 0.22), "77746c", 7, Basis(Vector3.UP, i * 1.3))
	for i in 5:
		var d = Vector3(0.42, 0, 0).rotated(Vector3.UP, i * 1.26)
		p.tubo(d + Vector3.UP * 0.05, Vector3.UP * 0.62 - d * 0.2, 0.07, 0.05, "3a2a20", 6, 7)
	p.caja(Vector3(0, 0.1, 0), Vector3(0.6, 0.1, 0.6), "ff6a20", 15, Basis(), false, 0.0)
	var m = p.poner(a, q, 0.0, 110.0)
	var f = P.O.placa(a, "Fuego.gdshader", q + Vector3.UP * 0.1, Vector2(1.1, 1.5))
	f.visibility_range_end = 110.0
	hogares.append([q, m, f])
