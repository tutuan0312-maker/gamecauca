class_name Stash
extends Node3D
## Rương đồ cạnh cửa hàng ở Verdant: cất ngọc và thuốc không giới hạn, đồ trong đây không bao giờ rơi.
## Mở bằng F, bảng cất và lấy là UI/StashPanel.gd, số lượng nằm trong Progress.store.

const REACH := 2.3
const AT := Vector2(-5.1, -0.9)  ## chỗ đứng so với tâm nhà


func build(planet: Planet, shop: Shop) -> void:
	# Đặt đúng mặt đất ở chỗ đó, không theo nền nhà.
	var spot := shop.transform * Vector3(AT.x, 0, AT.y)
	var d := spot.normalized()
	position = shop.transform.affine_inverse() * (d * (planet.radius + planet.shape.height(d)))
	rotation.y = 0.35
	var lp := LowPoly.new(17)
	lp.grad = 0.2
	lp.box(Vector3(0, 0.32, 0), Vector3(1.30, 0.78, 0.86), "8a5a34")
	lp.box(Vector3(0, 0.80, 0), Vector3(1.38, 0.20, 0.94), "a8703f")
	lp.box(Vector3(0, 0.95, 0), Vector3(1.26, 0.14, 0.70), "b67d48")
	for x: float in [-0.48, 0.48]:
		lp.box(Vector3(x, 0.50, 0), Vector3(0.14, 1.08, 0.97), "ffc84a")
	lp.box(Vector3(0, 0.66, -0.47), Vector3(0.26, 0.30, 0.08), "ffdf8a")
	lp.glow = 0.7
	lp.blob(Vector3(0, 0.66, -0.52), Vector3(0.06, 0.08, 0.04), "7fe8ff", 0.0, 7, 5)
	lp.glow = 0.0
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var box := MeshInstance3D.new()
	box.mesh = lp.mesh(mat)
	add_child(box)
	var body := StaticBody3D.new()
	body.set_meta("step", "wood")
	body.collision_layer = 3
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.38, 1.3, 0.94)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 0.4
	body.add_child(col)
	add_child(body)
	var text := Label3D.new()
	text.text = "RƯƠNG"
	text.font_size = 72
	text.pixel_size = 0.005
	text.outline_size = 18
	text.modulate = Color("fff3d6")
	text.outline_modulate = Color("5a3020")
	text.position = Vector3(0, 1.45, 0)
	text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(text)


func in_reach(pos: Vector3) -> bool:
	return is_inside_tree() and pos.distance_to(global_position) < REACH
