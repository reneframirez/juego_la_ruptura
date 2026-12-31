extends Node
# La fisica avanza a 60 pasos por segundo y la pantalla a los que pueda. Este nodo guarda los dos ultimos
# pasos de cada jugador para dibujarlo en el punto intermedio: sin esto, a 45 FPS un cuadro de cada tres va a saltos.
var g
var on = true
func setup(game):
	g = game
	process_physics_priority = 1000
	Engine.physics_jitter_fix = 0.0
	g.add_child(self)
func _physics_process(_dt):
	if g.mode == "client": return
	for p in g.peers.values():
		var q = p.body.position
		var antes = p.get("paso10", q)
		p.previo10 = antes if antes.distance_squared_to(q) < 4.0 else q
		p.paso10 = q
# Diferencia entre donde se dibuja y donde esta de verdad. En el invitado la red ya se suaviza aparte.
func desfase(p):
	if not on or g.mode == "client" or not p.has("previo10"): return Vector3.ZERO
	if p.paso10 != p.body.position: return Vector3.ZERO
	return (p.previo10 - p.paso10) * (1.0 - Engine.get_physics_interpolation_fraction())
