class_name CatRoom
extends Node3D
## Căn phòng của chú mèo ở hành tinh quê nhà: tường treo đầy ảnh cá đã câu, chừa đúng một khung trống.

const WALL := -2.4
const EMPTY := Vector3(0.05, 2.12, WALL + 0.05)  ## tâm khung ảnh trống
const WINDOW := Vector3(2.35, 1.85, WALL)
## Cá của hành tinh Mèo, không có trong sổ cá.
const TROPHIES := [
	{form = "round", body = "f2b04e", belly = "fff0c8", fin = "d8703a"}, {form = "slim", body = "7fa8d8", belly = "e6f0fa", fin = "4a6fa8"},
	{form = "moon", body = "e8e0c8", belly = "fffaf0", fin = "c8a868"}, {form = "flat", body = "8a6fb0", belly = "d8c8ea", fin = "5f4a88"},
	{form = "round", body = "78b87a", belly = "e6f4d8", fin = "3f7f56"}, {form = "slim", body = "e0645a", belly = "ffd8c8", fin = "a83a44"},
	{form = "moon", body = "6fc8d0", belly = "d8f6f4", fin = "3a8a98"}, {form = "round", body = "d88ab0", belly = "fbe0ec", fin = "a85080"},
]

var photo: MeshInstance3D                ## con cá trong khung cuối, ẩn cho tới khi có

var _film: Film


func setup(film: Film) -> void:
	_film = film
	_walls()
	_furniture()
	_photos()
	film.lamp(Vector3(-1.4, 2.7, 0.6), Color("ffc88a"), 3.2, 9.0, true, self)
	film.lamp(Vector3(2.3, 1.9, -1.6), Color("7f9cff"), 0.9, 4.5, false, self)


func _thing(lp: LowPoly, at: Vector3) -> MeshInstance3D:
	return _film.mesh(lp, at, 0.0, self)


func _walls() -> void:
	var lp := LowPoly.new(11)
	for i in 14:
		lp.box(Vector3(-4.2 + i * 0.65, -0.05, 0.6), Vector3(0.63, 0.1, 6.4), "8a5f3e")
	# Tường sau chừa ô cửa sổ.
	for part: Array in [[Vector3(-1.5, 1.75, WALL - 0.1), Vector3(6.0, 3.5, 0.2)], [Vector3(3.95, 1.75, WALL - 0.1), Vector3(1.7, 3.5, 0.2)],
			[Vector3(2.35, 0.55, WALL - 0.1), Vector3(1.7, 1.1, 0.2)], [Vector3(2.35, 3.05, WALL - 0.1), Vector3(1.7, 0.9, 0.2)]]:
		lp.box(part[0], part[1], "4f7f86")
	lp.box(Vector3(-4.5, 1.75, 0.6), Vector3(0.2, 3.5, 6.2), "467279")
	lp.box(Vector3(4.8, 1.75, 0.6), Vector3(0.2, 3.5, 6.2), "467279")
	lp.box(Vector3(0.1, 0.42, WALL + 0.03), Vector3(9.2, 0.84, 0.06), "6b4a34")
	lp.box(Vector3(0.1, 0.86, WALL + 0.05), Vector3(9.2, 0.07, 0.10), "8f6545")
	lp.box(Vector3(0.1, 3.42, WALL + 0.05), Vector3(9.2, 0.16, 0.12), "8f6545")
	lp.box(Vector3(0.1, 3.55, 0.6), Vector3(9.4, 0.1, 6.4), "5a4030")
	for x: float in [-4.38, 4.68]:
		lp.box(Vector3(x, 0.42, 0.6), Vector3(0.06, 0.94, 6.2), "6b4a34")
		lp.box(Vector3(x, 0.86, 0.6), Vector3(0.10, 0.07, 6.2), "8f6545")
	for x: float in [-2.6, 0.1, 2.8]:
		lp.box(Vector3(x, 3.42, 0.6), Vector3(0.18, 0.2, 6.2), "7a5238")
	# Khung cửa sổ có hai tai mèo ở trên.
	for x: float in [-0.86, 0.0, 0.86]:
		lp.box(WINDOW + Vector3(x, 0, 0.02), Vector3(0.09 if x != 0.0 else 0.05, 1.55, 0.14), "e8d2a8")
	for y: float in [-0.76, 0.0, 0.76]:
		lp.box(WINDOW + Vector3(0, y, 0.02), Vector3(1.8, 0.09 if y != 0.0 else 0.05, 0.14), "e8d2a8")
	for x: float in [-0.62, 0.62]:
		lp.cone(WINDOW + Vector3(x, 0.78, 0.04), 0.20, 0.0, 0.34, 4, "e8d2a8")
	_thing(lp, Vector3.ZERO)
	# Trăng hình con cá ngoài cửa sổ.
	var moon := FishModel.create({id = "phim_trang", form = "moon", body = "fff2c0", belly = "fffbe8", fin = "f0d890"})
	moon.material_override.set_shader_parameter("brightness", 1.7)
	moon.position = Vector3(5.2, 3.6, -14.0)
	moon.rotation = Vector3(0, 1.75, 0.2)
	moon.scale = Vector3.ONE * 2.4
	add_child(moon)


func _furniture() -> void:
	var rug := LowPoly.new(12)
	rug.cone(Vector3.ZERO, 1.75, 1.72, 0.03, 20, "b8493f")
	rug.cone(Vector3(0, 0.03, 0), 1.35, 1.33, 0.012, 20, "f0d9a8")
	rug.cone(Vector3(0, 0.042, 0), 0.95, 0.93, 0.012, 20, "b8493f")
	_thing(rug, Vector3(0.4, 0, 0.1))
	var chair := LowPoly.new(13)
	chair.blob(Vector3(0, 0.35, 0), Vector3(0.62, 0.26, 0.55), "c8763a", 0.02, 12, 6)
	chair.blob(Vector3(0, 0.80, 0.42), Vector3(0.62, 0.62, 0.22), "c8763a", 0.02, 12, 7)
	for s: float in [-1.0, 1.0]:
		chair.blob(Vector3(s * 0.58, 0.55, 0.05), Vector3(0.16, 0.20, 0.48), "a85c2c", 0.02, 10, 6)
		chair.cone(Vector3(s * 0.40, 1.26, 0.42), 0.17, 0.0, 0.30, 5, "c8763a")
	_thing(chair, Vector3(-2.3, 0, -0.6)).rotation.y = 2.3
	var desk := LowPoly.new(14)
	desk.box(Vector3(0, 0.78, 0), Vector3(1.5, 0.08, 0.62), "9a6a44")
	for x: float in [-0.66, 0.66]:
		for z: float in [-0.22, 0.22]:
			desk.box(Vector3(x, 0.38, z), Vector3(0.09, 0.76, 0.09), "7a5238")
	_thing(desk, Vector3(2.35, 0, WALL + 0.45))
	var books := LowPoly.new(15)
	for i in 6:
		books.box(Vector3(i * 0.09, 0.13 + (i % 3) * 0.015, 0), Vector3(0.075, 0.26 + (i % 3) * 0.03, 0.20), ["c0453a", "e8c675", "3f8f8a", "6a5fa8", "d88a4a", "5a8ac0"][i])
	_thing(books, Vector3(1.75, 0.82, WALL + 0.42))
	var globe := LowPoly.new(16)
	globe.cone(Vector3.ZERO, 0.13, 0.05, 0.08, 8, "7a5238")
	globe.blob(Vector3(0, 0.25, 0), Vector3.ONE * 0.17, "7fb86a", 0.03, 10, 7)
	for s: float in [-1.0, 1.0]:
		globe.cone(Vector3(s * 0.09, 0.37, 0), 0.06, 0.0, 0.13, 4, "e8954a")
	_thing(globe, Vector3(2.75, 0.82, WALL + 0.45))
	var mug := LowPoly.new(17)
	mug.tube([Vector3.ZERO, Vector3(0, 0.15, 0)], 0.07, 0.075, 9, "f4f1e8")
	mug.box(Vector3(0.09, 0.08, 0), Vector3(0.04, 0.08, 0.02), "f4f1e8")
	_thing(mug, Vector3(2.35, 0.82, WALL + 0.60))
	# Kệ cúp và cần câu dựng bên trái.
	var shelf := LowPoly.new(18)
	shelf.box(Vector3.ZERO, Vector3(1.5, 0.06, 0.30), "9a6a44")
	_thing(shelf, Vector3(-3.55, 1.45, WALL + 0.2))
	for i in 3:
		var cup := LowPoly.new(30 + i)
		cup.box(Vector3(0, 0.03, 0), Vector3(0.18, 0.06, 0.16), "5a4030")
		cup.cone(Vector3(0, 0.06, 0), 0.03, 0.05, 0.08, 7, "ffcf5a")
		cup.tube([Vector3(0, 0.13, 0), Vector3(0, 0.20, 0), Vector3(0, 0.32 + i * 0.03, 0)], 0.05, 0.12, 9, "ffcf5a")
		for s: float in [-1.0, 1.0]:
			cup.box(Vector3(s * 0.13, 0.24, 0), Vector3(0.05, 0.10, 0.02), "f0b24a")
		_thing(cup, Vector3(-4.0 + i * 0.44, 1.48, WALL + 0.2))
	for i in 3:
		var rod := LowPoly.new(40 + i)
		rod.tube([Vector3.ZERO, Vector3(0, 0.5, 0)], 0.035, 0.03, 6, "80593a")
		rod.tube([Vector3(0, 0.5, 0), Vector3(0, 2.3, 0)], 0.018, 0.008, 5, ["c0453a", "3f8f8a", "ffcf5a"][i])
		_thing(rod, Vector3(3.75 + i * 0.22, 0, WALL + 0.35)).rotation.z = -0.10 - i * 0.03
	var bulb := LowPoly.new(19)
	bulb.tube([Vector3(0, 0.35, 0), Vector3(0, 0.8, 0)], 0.012, 0.012, 4, "3a3142")
	bulb.cone(Vector3(0, 0.10, 0), 0.30, 0.10, 0.26, 10, "c0453a")
	bulb.glow = 1.0
	bulb.blob(Vector3(0, 0.10, 0), Vector3(0.12, 0.10, 0.12), "ffe0a0", 0.0, 8, 5)
	_thing(bulb, Vector3(-1.4, 2.65, 0.6))


## Khung gỗ, nền màu, hình con cá nằm trong. Khung giữa để trống.
func _photos() -> void:
	var spots := [Vector2(-3.3, 2.45), Vector2(-2.25, 2.55), Vector2(-1.2, 2.65), Vector2(-2.35, 1.62), Vector2(-1.25, 1.62), Vector2(1.10, 2.32), Vector2(-0.30, 1.30), Vector2(0.62, 1.32)]
	for i in spots.size():
		var small := i >= 5
		var fish: Dictionary = TROPHIES[i].merged({id = "phim_anh_%d" % i, wag = 0.0})
		var one := _picture(Vector2(0.56, 0.42) if small else Vector2(0.86, 0.62), FishModel.create(fish), ["f0e2c0", "d8e6ea", "f4d8c0", "e0ecd0"][i % 4])
		one.position = Vector3(spots[i].x, spots[i].y, WALL + 0.05)
		one.rotation.z = [0.03, -0.02, 0.0, -0.04, 0.02, 0.05, -0.03, 0.02][i]
	var last := _picture(Vector2(1.30, 0.92), FishModel.create(FishCatalog.LAST), "2c2838", "ffcf5a")
	photo = last.get_child(1)
	last.position = EMPTY
	photo.visible = false


func _picture(size: Vector2, fish: MeshInstance3D, paper: String, wood := "7a4d32") -> Node3D:
	var node := Node3D.new()
	add_child(node)
	var lp := LowPoly.new(50)
	lp.box(Vector3.ZERO, Vector3(size.x, size.y, 0.02), paper)
	for s: float in [-0.5, 0.5]:
		lp.box(Vector3(0, s * size.y, 0.02), Vector3(size.x + 0.09, 0.075, 0.06), wood)
		lp.box(Vector3(s * size.x, 0, 0.02), Vector3(0.075, size.y + 0.09, 0.06), wood)
	_film.mesh(lp, Vector3.ZERO, 0.0, node)
	node.add_child(_print(size - Vector2(0.16, 0.14), fish))
	return node


## In con cá thành một tấm hình phẳng. Cá dựng khối mà ép dẹt thì vây và thân dính sát nhau, nhìn sẽ nhấp nháy.
func _print(size: Vector2, fish: MeshInstance3D) -> MeshInstance3D:
	var room := SubViewport.new()
	room.own_world_3d = true
	room.transparent_bg = true
	room.msaa_3d = Viewport.MSAA_8X
	room.size = Vector2i(size * 900.0)
	room.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(room)
	room.add_child(fish)
	fish.material_override.set_shader_parameter("wag", 0.0)
	fish.rotation.y = PI * 0.5
	# Vừa khít cả đuôi lẫn vây.
	var box := fish.mesh.get_aabb()
	var fit := minf(size.x / box.size.z, size.y / box.size.y) * 0.97
	var middle := box.get_center()
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = size.y / fit
	eye.position = Vector3(middle.z, middle.y, 10.0)
	room.add_child(eye)
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.blend_mode = BaseMaterial3D.BLEND_MODE_PREMULT_ALPHA
	ink.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	ink.albedo_texture = room.get_texture()
	var quad := QuadMesh.new()
	quad.size = size
	var sheet := MeshInstance3D.new()
	sheet.mesh = quad
	sheet.material_override = ink
	sheet.position.z = 0.02
	_develop(room, ink)
	return sheet


## Hình chụp xong thì chép ra thành ảnh có nhiều cỡ, để nhìn xa hay máy quay lướt qua đều không rung.
func _develop(room: SubViewport, ink: StandardMaterial3D) -> void:
	await RenderingServer.frame_post_draw
	var image := room.get_texture().get_image()
	if image == null or image.is_empty():
		return
	image.generate_mipmaps()
	ink.albedo_texture = ImageTexture.create_from_image(image)
	room.queue_free()
