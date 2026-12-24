class_name RideHud
extends NoteField
## Bảng lúc cưỡi sâu cát hay trượt tuyết: quãng đường, số lần còn chịu được, gemi nhặt được và phím phải bấm để ghì.

var ride: Ride


func _process(_delta: float) -> void:
	visible = ride != null and ride.on()
	if visible:
		queue_redraw()


func _draw() -> void:
	var mid := size.x * 0.5
	var box := Rect2(mid - 210.0, 22.0, 420.0, 12.0)
	draw_style_box(UiKit.panel(0.78, 14, 0), box.grow_individual(18.0, 12.0, 18.0, 44.0))
	draw_rect(box, Color(0.05, 0.08, 0.15, 0.95))
	draw_rect(Rect2(box.position, Vector2(box.size.x * clampf(ride.gone / ride.goal, 0.0, 1.0), box.size.y)), UiKit.GOLD)
	for i in 3:
		var at := Vector2(mid - 185.0 + i * 30.0, 56.0)
		var c := Color("ff7a6a") if i < ride.grip else Color(0.35, 0.38, 0.46)
		draw_circle(at + Vector2(0, 3), 6.5, c, true, -1.0, true)
		for k in 3:
			draw_circle(at + Vector2((k - 1) * 6.5, -6.0 - absf(k - 1.0) * -2.0), 3.0, c, true, -1.0, true)
	_word(Vector2(mid + 130.0, 63.0), "+%d gemi" % (ride.coins * Ride.COIN), Color("8ff0cf"))
	if ride.key == 0:
		return
	var at := Vector2(mid, size.y * 0.36)
	var c := COLORS[ride.key]
	var left := clampf(1.0 - ride.key_age / ride.key_life, 0.0, 1.0)
	draw_colored_polygon(_outline(at, RADIUS, ride.key), Color(c.darkened(0.6), 0.9))
	_ring(at, RADIUS, ride.key, Color.WHITE, 6.0)
	_ring(at, RADIUS * (1.0 + left * 1.1), ride.key, Color("ff5a3c").lerp(c, left), 5.0)
	_letter(at, ride.key, Color.WHITE)
	_word(at + Vector2(0, RADIUS + 40.0), "GHÌ LẠI", UiKit.GOLD)
