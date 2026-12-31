extends Control
var index = 0
func _draw():
	var gold = Color("f6bc64")
	var mint = Color("92d8bc")
	var fog = Color("aacbd4")
	var ink = Color("132e39")
	var tan = Color("c88754")
	if index >= 100:
		var b = index - 100
		if b in [1, 2, 3, 7, 8, 9, 21, 24, 25]:
			for i in 4: draw_rect(Rect2(4, 5 + i * 8, 33, 7), tan if i % 2 else gold)
			draw_line(Vector2(8, 4), Vector2(8, 39), fog, 3)
		elif b in [13, 28]:
			for i in 3: draw_circle(Vector2(12 + i * 9, 23 - i % 2 * 9), 7, gold)
			draw_line(Vector2(4, 34), Vector2(36, 34), tan, 6)
		else:
			draw_rect(Rect2(5, 18, 29, 20), mint)
			draw_colored_polygon(PackedVector2Array([Vector2(0, 19), Vector2(20, 3), Vector2(40, 19)]), gold)
			draw_rect(Rect2(15, 25, 8, 13), ink)
	elif index in [3, 11, 15, 19, 44, 45, 75]:
		draw_rect(Rect2(16, 4, 11, 7), mint)
		draw_rect(Rect2(10, 12, 23, 27), fog)
		draw_rect(Rect2(12, 19, 19, 12), Color("4489ac"))
	elif index in [18, 20, 21, 22, 46]:
		draw_rect(Rect2(3, 8, 35, 29), Color("cc5a40"))
		draw_rect(Rect2(10, 20, 21, 6), Color.WHITE)
		draw_rect(Rect2(18, 13, 6, 20), Color.WHITE)
	elif index in [5, 70, 71, 73]:
		for i in 3: draw_line(Vector2(3, 17 + i * 9), Vector2(34, 6 + i * 9), tan, 7, true)
	elif index in [2, 43, 61, 67]:
		draw_rect(Rect2(8, 8, 26, 29), gold)
		for i in [7, 34]: draw_rect(Rect2(7, i, 28, 4), fog)
		draw_rect(Rect2(13, 17, 16, 8), ink)
	elif index in [6, 8, 4, 10, 16, 40, 41, 59]:
		draw_circle(Vector2(20, 22), 16, fog)
		draw_circle(Vector2(20, 22), 8, ink)
		draw_circle(Vector2(20, 22), 4, gold)
	elif index in [12, 14]:
		for i in 4: draw_circle(Vector2(10 + i * 6, 15 + i % 2 * 9), 7, mint)
		draw_line(Vector2(21, 34), Vector2(14, 10), gold, 3)
	else:
		draw_line(Vector2(9, 37), Vector2(30, 7), tan, 5, true)
		draw_line(Vector2(15, 5), Vector2(37, 19), fog, 9, true)
