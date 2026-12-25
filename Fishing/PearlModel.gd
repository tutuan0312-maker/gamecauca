class_name PearlModel
extends RefCounted
## Ngọc trong bụng cá. Mỗi loài một hình (gem.shape) và màu riêng, khai báo trong FishCatalog.


static func create(fish: Dictionary) -> MeshInstance3D:
	var g: Dictionary = fish.gem
	var lp := LowPoly.new(hash(fish.id))
	if not PearlForms.build(lp, g):
		_verdant(lp, g)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PearlShader.gdshader")
	mat.set_shader_parameter("sheen", Color(g.sheen))
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh()
	mi.material_override = mat
	return mi


## Ngọc của bốn loài Verdant và cá sấu.
static func _verdant(lp: LowPoly, g: Dictionary) -> void:
	match g.shape:
		"puff": _puff(lp, g)
		"kite": _kite(lp, g)
		"drop": _drop(lp, g)
		"moon": _moon(lp, g)
		"fang": _fang(lp, g)
		_: lp.blob(Vector3.ZERO, Vector3.ONE * 0.6, g.color, 0.0, 14, 9)


## Khung hình nhỏ có viên ngọc xoay chậm, dùng trong túi đồ và thẻ cá.
static func picture(fish: Dictionary, known: bool, size: Vector2) -> SubViewportContainer:
	var holder := SubViewportContainer.new()
	holder.custom_minimum_size = size
	holder.stretch = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	var gem := create(fish)
	gem.material_override.set_shader_parameter("shadow_only", 0.0 if known else 1.0)
	gem.rotation = Vector3(0.15, 0.4, 0)
	view.add_child(gem)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0, 3.4)
	cam.fov = 32.0
	view.add_child(cam)
	holder.add_child(view)
	if known:
		gem.ready.connect(func() -> void:
			var spin := gem.create_tween().set_loops()
			spin.tween_property(gem, "rotation:y", TAU, 7.0).as_relative())
	else:
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
	return holder


## Chụp viên ngọc thành một tấm hình nhỏ rồi gọi `ready` với tấm hình đó. Vẽ đúng một lần nên thanh đồ không tốn máy.
static func icon(fish: Dictionary, ready: Callable) -> void:
	if DisplayServer.get_name() == "headless":
		ready.call(Icons.line("gem", fish.gem.color, 48))
		return
	var tree := Engine.get_main_loop() as SceneTree
	var holder := picture(fish, true, Vector2(128, 128))
	var view: SubViewport = holder.get_child(0)
	holder.remove_child(view)
	holder.free()
	view.size = Vector2i(128, 128)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tree.root.add_child.call_deferred(view)
	for i in 3:
		await RenderingServer.frame_post_draw
	var face := view.get_texture().get_image()
	face.generate_mipmaps()
	view.queue_free()
	ready.call(ImageTexture.create_from_image(face))


## Cá Bông: viên tròn mềm như cụm mây.
static func _puff(lp: LowPoly, g: Dictionary) -> void:
	lp.blob(Vector3.ZERO, Vector3.ONE * 0.50, g.color, 0.0, 14, 9)
	for i in 5:
		var a := TAU * i / 5.0
		lp.blob(Vector3(cos(a) * 0.42, -0.10 + 0.12 * (i % 2), sin(a) * 0.42), Vector3.ONE * 0.27, g.color2, 0.0, 10, 6)


## Cá Diều: hình con diều, cắt cạnh như kim cương.
static func _kite(lp: LowPoly, g: Dictionary) -> void:
	var a := Color(g.color).srgb_to_linear()
	var b := Color(g.color2).srgb_to_linear()
	var top := Vector3(0, 0.72, 0)
	var low := Vector3(0, -0.92, 0)
	var ring: Array[Vector3] = [Vector3(0.62, 0.18, 0), Vector3(0, 0.18, 0.34), Vector3(-0.62, 0.18, 0), Vector3(0, 0.18, -0.34)]
	for i in 4:
		var k := (i + 1) % 4
		lp.tri(ring[i], ring[k], top, a if i % 2 == 0 else a.lerp(b, 0.5), Vector3.ZERO)
		lp.tri(ring[i], ring[k], low, b if i % 2 == 0 else a, Vector3.ZERO)


## Cá Mưa: giọt nước.
static func _drop(lp: LowPoly, g: Dictionary) -> void:
	var a := Color(g.color).srgb_to_linear()
	var b := Color(g.color2).srgb_to_linear()
	var rows := [[-0.68, 0.0], [-0.58, 0.28], [-0.32, 0.48], [0.0, 0.46], [0.32, 0.28], [0.62, 0.11], [0.88, 0.0]]
	for r in rows.size() - 1:
		for i in 12:
			var p: Array[Vector3] = []
			for c: Vector2i in [Vector2i(r, i), Vector2i(r, i + 1), Vector2i(r + 1, i), Vector2i(r + 1, i + 1)]:
				var ang := TAU * c.y / 12.0
				p.append(Vector3(cos(ang) * rows[c.x][1], rows[c.x][0], sin(ang) * rows[c.x][1]))
			var col := a.lerp(b, float(r) / rows.size())
			if r > 0:
				lp.tri(p[0], p[1], p[2], col, Vector3.ZERO)
			if r < rows.size() - 2:
				lp.tri(p[1], p[3], p[2], col, Vector3.ZERO)
			elif r > 0:
				lp.tri(p[0], p[1], p[2], col, Vector3.ZERO)


## Cá Sấu: chiếc nanh cong bọc chân bằng đá rêu.
static func _fang(lp: LowPoly, g: Dictionary) -> void:
	var pts: Array = []
	for i in 7:
		var k := i / 6.0
		pts.append(Vector3(0.30 - 0.75 * k * k, 0.62 - 1.45 * k, 0))
	lp.tube(pts, 0.36, 0.03, 10, g.color)
	lp.blob(Vector3(0.30, 0.66, 0), Vector3(0.46, 0.24, 0.46), g.color2, 0.06, 9, 5)


## Cá Trăng: lưỡi liềm ôm một viên tròn nhỏ.
static func _moon(lp: LowPoly, g: Dictionary) -> void:
	var color := Color(g.color).srgb_to_linear()
	var rings: Array = []
	for i in 15:
		var k := i / 14.0
		var a := lerpf(0.75, TAU - 0.75, k)
		var thick := sin(k * PI) * 0.25 + 0.012
		var mid := Vector3(cos(a), sin(a), 0) * 0.60
		var out := mid.normalized()
		var ring: Array[Vector3] = []
		for s in 8:
			var b := TAU * s / 8.0
			ring.append(mid + (out * cos(b) + Vector3.BACK * sin(b)) * thick)
		rings.append([ring, mid])
	for i in 14:
		var core: Vector3 = (rings[i][1] + rings[i + 1][1]) * 0.5
		for s in 8:
			var n := (s + 1) % 8
			lp.tri(rings[i][0][s], rings[i][0][n], rings[i + 1][0][s], color, core)
			lp.tri(rings[i][0][n], rings[i + 1][0][n], rings[i + 1][0][s], color, core)
	lp.blob(Vector3(0.12, 0, 0), Vector3.ONE * 0.22, g.color2, 0.0, 12, 8)
