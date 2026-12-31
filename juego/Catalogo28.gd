extends RefCounted
const ITEM = ["Hambre", "Sed", "Ración", "Agua", "Repuestos", "Madera", "Piedra", "Tela", "Metal", "Cuerda", "Chips", "Gasolina", "Semillas", "Carne cruda", "Hierbas", "Botella turbia", "Plástico", "Cuero", "Venda", "Antiséptico", "Férula", "Antibiótico", "Analgésico", "Abrigo", "Armadura", "Hacha", "Pico", "Martillo", "Sierra", "Llave", "Pala", "Caña", "Bate", "Machete", "Palanca", "Cuchillo", "Lanza", "Arco", "Ballesta", "Flechas", "Batería", "Neumático", "Filtro", "Lata de guiso", "Suero", "Café", "Botiquín", "Cargador", "Granada", "Silenciador", "Mira", "Mochila", "Pescado", "Piel curtida", "Vidrio", "Carbón", "Clavos", "Circuito", "Lona", "Resorte", "Harina", "Pan", "Cebo", "Chaleco", "Linterna extra", "Manual técnico", "Sal", "Conserva", "Trampa", "Escudo", "Leña", "Tablón", "Perno", "Viga", "Cable", "Cantimplora", "Fósforos", "Tónico", "Mochila grande", "Hilo", "Azada", "Resina", "Correa", "Pólvora", "Tornillos"]
const STRUCT = ["Cimiento", "Pared", "Puerta", "Ventana", "Piso alto", "Escalera", "Techo", "Cerca", "Estacada", "Barrera", "Cofre", "Cama", "Banco", "Fogata", "Huerto", "Depósito de lluvia", "Generador", "Foco", "Alarma", "Panel solar", "Torre", "Portón", "Armario", "Carpa", "Muro de metal", "Muro de hormigón", "Estantería", "Estación mecánica", "Cocina", "Saco de dormir", "Poste", "Reflector"]
const DIM = [[3, 0.18, 3], [3, 2.8, 0.18], [3, 2.8, 0.19], [3, 2.8, 0.13], [3, 0.16, 3], [1.5, 2.8, 3], [3, 0.2, 3], [3, 1.08, 0.12], [3, 1.9, 0.28], [3, 1.3, 0.52], [1.35, 0.8, 0.73], [1.35, 0.55, 2.3], [1.9, 1, 0.8], [1, 0.46, 1], [2, 0.33, 2], [1.05, 1.27, 1.05], [1.28, 0.96, 0.81], [0.28, 2.82, 0.28], [0.3, 1.8, 0.3], [2, 1.5, 1.2], [3, 4, 3], [3, 2.8, 0.24], [1.3, 2, 0.68], [2.5, 1.8, 2.6], [3, 2.8, 0.26], [3, 2.8, 0.4], [1.8, 1.9, 0.6], [2.6, 1.15, 1.2], [1.8, 1, 0.8], [1, 0.18, 2.1], [0.25, 3, 0.25], [0.44, 3.4, 0.44]]
const COST = [{ 5: 4, 6: 2 }, { 5: 4 }, { 5: 4, 8: 1 }, { 5: 3, 54: 1 }, { 5: 4 }, { 5: 6 }, { 5: 4, 7: 1 }, { 5: 2 }, { 5: 4, 9: 1 }, { 5: 3, 8: 1 }, { 5: 3, 4: 1 }, { 7: 3, 5: 3 }, { 5: 5, 8: 2 }, { 6: 3, 5: 2 }, { 5: 3, 12: 1 }, { 16: 2, 7: 1 }, { 4: 4, 10: 2, 8: 3 }, { 10: 1, 8: 1 }, { 4: 1, 10: 1 }, { 10: 3, 54: 2, 8: 2 }, { 5: 10, 9: 2 }, { 8: 5, 4: 2 }, { 5: 4, 8: 1 }, { 7: 4, 9: 1 }, { 8: 5, 56: 2 }, { 6: 8, 8: 3 }, { 5: 4 }, { 4: 3, 8: 3, 5: 3 }, { 8: 2, 6: 4 }, { 7: 3 }, { 5: 1 }, { 8: 2, 10: 1, 54: 1 }]
const SKILL = ["Resistencia", "Fuerza", "Puntería", "Construcción", "Mecánica", "Medicina", "Cocina", "Agricultura", "Sigilo", "Supervivencia"]
const CARS = ["Camioneta", "Automóvil", "Bicicleta", "Moto", "Furgón", "Todoterreno"]
const PROF = ["Explorador", "Mecánica", "Paramédico", "Carpintera", "Guardabosques", "Agricultora"]
const LABEL = ["Experiencia", "Luz de día", "Noche", "Infectados", "De día", "Velocidad", "Suministros", "Reposición", "Necesidades", "Infección", "Asedios", "Construcción", "Al morir", "Fuego amigo", "Habitantes", "Profesión", "Clima", "Autoguardado", "Heridas", "Mundo", "Apariencia"]
const OPTIONS = [["Explorador", "Superviviente", "Apocalipsis", "Pesadilla"], ["7 min", "15 min", "30 min", "60 min"], ["3 min", "7 min", "15 min", "30 min"], ["Pocos", "Normal", "Muchos", "Extremos"], ["Ninguno", "Residuales", "Activos"], ["Lentos", "Mixtos", "Rápidos"], ["Escasos", "Normales", "Abundantes"], ["Nunca", "3 días", "7 días", "14 días", "Cada día"], ["Sin consumo", "Suaves", "Normales"], ["No", "Sí"], ["Nunca", "Cada 3", "Cada 7", "Cada 14"], ["Con coste", "Libre"], ["Conservar", "Mitad", "Todo", "Permanente"], ["No", "Sí"], ["No", "Sí"], PROF, ["Variable", "Despejado", "Nublado", "Lluvia", "Tormenta", "Niebla", "Frío"], ["No", "3 min", "5 min", "10 min"], ["No", "Sí"], ["Valle 1", "Valle 2", "Valle 3"], ["Pino", "Óxido", "Marino", "Nieve"]]
const DEFAULT = [1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 2, 0, 1, 0, 1, 0, 0, 2, 1, 0, 0]
const WEATHER = ["Despejado", "Nublado", "Lluvia", "Tormenta", "Niebla", "Frío"]
const WORK = ["A mano", "Banco", "Fuego", "Taller"]
const REC = [
[18, 2, { 7: 1 }, 0], [19, 1, { 3: 1, 14: 2 }, 0], [20, 1, { 5: 1, 7: 1 }, 0], [21, 1, { 19: 1, 14: 3 }, 1], [22, 1, { 14: 2, 3: 1 }, 0], [23, 1, { 7: 3, 17: 1 }, 0], [24, 1, { 17: 2, 8: 2 }, 1],
[25, 1, { 5: 2, 6: 2 }, 0], [26, 1, { 5: 2, 8: 1 }, 0], [27, 1, { 5: 1, 6: 1 }, 0], [28, 1, { 8: 2, 5: 1 }, 1], [29, 1, { 8: 2, 4: 1 }, 0], [30, 1, { 8: 1, 5: 1 }, 0], [31, 1, { 5: 2, 9: 1 }, 0],
[32, 1, { 5: 2 }, 0], [33, 1, { 8: 2, 5: 1 }, 1], [34, 1, { 8: 2 }, 0], [35, 1, { 6: 1, 5: 1 }, 0], [36, 1, { 5: 2, 6: 1 }, 0], [37, 1, { 5: 3, 9: 1 }, 0], [38, 1, { 5: 2, 59: 1, 9: 1 }, 1], [39, 6, { 5: 1, 6: 1 }, 0],
[40, 1, { 10: 2, 4: 3 }, 3], [41, 1, { 16: 3, 8: 1 }, 3], [42, 1, { 55: 1, 7: 1 }, 0], [43, 2, { 13: 1, 3: 1 }, 2], [44, 1, { 3: 1, 66: 1 }, 0], [45, 1, { 14: 1, 3: 1 }, 2],
[46, 1, { 4: 3 }, 0], [47, 1, { 4: 2 }, 0], [48, 1, { 8: 2, 83: 1 }, 1], [49, 1, { 8: 1, 7: 1, 4: 1 }, 1], [50, 1, { 54: 1, 8: 1 }, 1], [51, 1, { 7: 3, 9: 1 }, 0],
[53, 1, { 17: 1, 66: 1 }, 0], [55, 2, { 5: 1 }, 2], [56, 5, { 8: 1 }, 1], [57, 1, { 10: 1, 74: 1 }, 1], [58, 1, { 7: 2, 16: 1 }, 0], [59, 1, { 8: 1, 4: 1 }, 1],
[60, 1, { 12: 2 }, 0], [61, 3, { 60: 1, 3: 1 }, 2], [62, 3, { 14: 1 }, 0], [63, 1, { 53: 2, 7: 1 }, 1], [64, 1, { 4: 1, 10: 1 }, 1], [67, 3, { 52: 1, 66: 1 }, 2], [68, 1, { 59: 1, 5: 1 }, 1], [69, 1, { 5: 3, 8: 1 }, 1],
[70, 3, { 5: 1 }, 0], [71, 2, { 5: 2 }, 0], [72, 3, { 8: 1 }, 1], [73, 1, { 71: 2, 56: 1 }, 1], [74, 2, { 10: 1 }, 0], [75, 1, { 16: 2, 7: 1 }, 0], [76, 3, { 70: 1, 81: 1 }, 0], [77, 1, { 14: 2, 45: 1 }, 2], [78, 1, { 51: 1, 53: 1, 82: 1 }, 1],
[79, 2, { 7: 1 }, 0], [80, 1, { 5: 1, 8: 1 }, 0], [81, 1, { 5: 2 }, 0], [82, 1, { 79: 2, 17: 1 }, 0], [83, 1, { 55: 2, 4: 1 }, 1], [84, 3, { 8: 1 }, 1], [9, 1, { 7: 2 }, 0], [7, 1, { 79: 2 }, 0], [4, 2, { 84: 1, 72: 1 }, 1], [3, 2, { 15: 2 }, 2], [2, 2, { 52: 1 }, 2], [3, 1, { 15: 1, 42: 1 }, 0], [10, 1, { 57: 1 }, 0], [4, 1, { 73: 1 }, 0], [8, 1, { 56: 5 }, 1], [2, 1, { 13: 1 }, 2], [48, 1, { 83: 1, 68: 1 }, 0]]
static func cost_tex(cost):
	var lines = []
	for k in cost: lines.append(ITEM[k] + " ×" + str(cost[k]))
	return "  ·  ".join(lines)
static func kg(k):
	if k in [5, 6, 8, 40, 41, 73]: return 0.85
	if k in [2, 3, 11, 15, 13, 43, 52]: return 0.58
	if k in [25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38]: return 1.2
	return 0.14
static func weight(b):
	var w = 0.0
	for i in range(2, b.size()): w += kg(i) * b[i]
	return w
