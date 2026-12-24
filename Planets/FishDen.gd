class_name FishDen
extends Node3D
## Cảnh quanh vùng câu riêng của mỗi hành tinh và con cá chủ vùng bơi vòng bên trong.
## Nghĩa địa Bùn có cảnh riêng trong Fishing/CrocPool.gd. Gốc toạ độ ở tâm vùng, Y hướng lên trời.

const GLOW := {"cat": "ffd98a", "bang": "6af0b8", "nuoc": "7fd8ff", "lua": "ff9a3a", "tau": "b070ff", "cuoi": "c8b4ff"}

var away := false  ## con cá chủ vùng đang ở trong phim, đừng bơi dưới hồ nữa

var _planet: Planet
var _boss: MeshInstance3D
var _night := false
var _size := 3.0
var _glow_at := Vector3.ZERO  ## chỉ dùng ở Hồ Cuối, xem _drift()
var _wide := 9.0


func build(planet: Planet) -> void:
	_planet = planet
	var up := planet.shape.pool
	var side := up.cross(planet.spawn_dir).normalized()
	transform = Transform3D(Basis(side, up, side.cross(up)), up * planet.radius)
	var lp := LowPoly.new(17)
	lp.grad = 0.18
	match planet.planet_id:
		"cat": _stars(lp)
		"bang": _crystals(lp)
		"nuoc": _corals(lp)
		"lua": _bones(lp)
		"tau": _tanks(lp)
		"cuoi": _lanterns(lp)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var body := StaticBody3D.new()
	body.collision_layer = 3
	add_child(body)
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(mat)
	body.add_child(mi)
	var solid := ConcavePolygonShape3D.new()
	solid.set_faces(lp.verts)
	solid.backface_collision = true
	var col := CollisionShape3D.new()
	col.shape = solid
	body.add_child(col)
	for i in 3:
		var light := OmniLight3D.new()
		light.position = _rim(i * TAU / 3.0 + 0.4, 3.0) + Vector3.UP * 4.0
		light.light_color = Color(GLOW[planet.planet_id])
		light.light_energy = 1.3
		light.omni_range = 14.0
		light.distance_fade_enabled = true
		light.distance_fade_begin = 100.0
		add_child(light)
	var fish := FishCatalog.pool_fish(planet.planet_id)
	_night = fish.night
	_size = float(fish.get("big", 2.6))
	if fish.id == FishCatalog.LAST.id:
		_boss = _make_glow()
	else:
		_boss = FishModel.create(fish)
	add_child(_boss)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(global_position) > 220.0:
		return
	_boss.visible = not away and not _hooked() and (not _night or _planet.is_night(global_position))
	var t := Time.get_ticks_msec() * 0.001
	if _planet.planet_id == "cuoi":
		_drift(_delta, t)
		return
	var at := _swim(t)
	_boss.transform = Transform3D(Basis.looking_at(_swim(t + 0.1) - at, Vector3.UP).scaled_local(Vector3.ONE * _size), at)


## Hồ Cuối: cả hồ chỉ có một con nên không ai thấy nó bơi. Chỉ có một quầng sáng rất sâu, trôi thật chậm.
## Có phao thả xuống thì quầng sáng tìm tới, lượn quanh phao rồi mới cắn.
func _make_glow() -> MeshInstance3D:
	var spot := GradientTexture2D.new()
	spot.fill = GradientTexture2D.FILL_RADIAL
	spot.fill_from = Vector2(0.5, 0.5)
	spot.fill_to = Vector2(1.0, 0.5)
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(1.0, 0.95, 0.70, 1.0), Color(1.0, 0.80, 0.42, 0.55), Color(1.0, 0.86, 0.6, 0.0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	spot.gradient = ramp
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = spot
	mat.render_priority = 2  # vẽ sau mặt nước
	mat.disable_fog = true
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	plane.material = mat
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _drift(delta: float, t: float) -> void:
	var goal := Vector3(cos(t * 0.07) * 9.0, 0, sin(t * 0.05) * 9.0)
	var wide := 9.0 + sin(t * 0.8) * 1.2
	var fishing := _planet.secret.game.player.fishing if _planet.secret and _planet.secret.game else null
	var pace := 0.25
	if fishing and fishing.state == Fishing.State.WAIT:
		goal = to_local(fishing._bobber.global_position) + Vector3(cos(t * 1.3), 0, sin(t * 1.3)) * 2.2
		wide = 6.0
		pace = 0.9
	_glow_at = _glow_at.lerp(goal, 1.0 - exp(-pace * delta))
	_wide = lerpf(_wide, wide, 1.0 - exp(-delta))
	var flat := Vector2(_glow_at.x, _glow_at.z).limit_length(TerrainShape.POOL - 5.0)
	_boss.transform = Transform3D(Basis.from_scale(Vector3(_wide, 1.0, _wide)), Vector3(flat.x, 0.42 - flat.length_squared() * 0.5 / _planet.radius, flat.y))


## Đang có người câu chính con này thì nó ở đầu dây, không bơi dưới hồ nữa.
func _hooked() -> bool:
	var game := _planet.secret.game if _planet.secret else null
	if game == null:
		return false
	var fishing := game.player.fishing
	return fishing.state in [Fishing.State.BITE, Fishing.State.REEL, Fishing.State.SHOW] and fishing.fish.get("zone", "") == "pool"


## Bơi vòng rộng, chốc chốc lặn mất rồi trồi lên.
func _swim(t: float) -> Vector3:
	var a := t * 0.16
	var far := 12.0 + sin(t * 0.23) * 4.0
	var sink := smoothstep(0.35, 0.95, sin(t * 0.31)) * 2.6
	return Vector3(cos(a) * far, 0.18 - far * far * 0.5 / _planet.radius - sink, sin(a) * far)


## Một điểm trên bờ: góc a, cách mép vùng `out` mét, nằm đúng trên mặt đất.
func _rim(a: float, out: float) -> Vector3:
	var flat := transform.basis * Vector3(cos(a), 0, sin(a)) * (TerrainShape.POOL + out)
	var d := (transform.origin + flat).normalized()
	var low := _planet.shape.height(d)
	if _planet.planet_id in ["bang", "nuoc"]:
		low = maxf(low, 0.0)
	return transform.affine_inverse() * (d * (_planet.radius + low))


## Hành tinh Cát: trụ đá đội ngôi sao sáng.
func _stars(lp: LowPoly) -> void:
	for i in 9:
		var a := TAU * i / 9.0 - 0.175  # chừa trống phía gần chỗ xuất phát
		var at := _rim(a, 3.2 + (i % 2) * 1.6)
		var tall := 3.4 + (i % 3) * 1.5
		lp.glow = 0.0
		lp.cone(at - Vector3.UP, 1.0, 0.55, tall + 1.0, 5, "c08a4e", 0.08)
		lp.box(at + Vector3.UP * (tall + 0.1), Vector3(1.4, 0.3, 1.4), "e0b478")
		lp.glow = 0.75
		_star(lp, at + Vector3.UP * (tall + 1.35), a, 0.95)


	for i in 40:
		var at := _rim(TAU * i / 40.0, 0.7 + 0.5 * sin(i * 2.3))
		lp.blob(at + Vector3.UP * 0.05, Vector3.ONE * (0.14 + 0.07 * (i % 3)), "ffe9a0", 0.1, 6, 4)
	lp.glow = 0.0


func _star(lp: LowPoly, at: Vector3, turn: float, size: float) -> void:
	var gold := Color("ffd65a").srgb_to_linear()
	var side := Vector3(-sin(turn), 0, cos(turn))
	var out := Vector3(cos(turn), 0, sin(turn)) * 0.28
	for k in 10:
		var pts: Array[Vector3] = []
		for n in 2:
			var b := TAU * (k + n) / 10.0 + PI * 0.5
			pts.append(at + (side * cos(b) + Vector3.UP * sin(b)) * size * (1.0 if (k + n) % 2 == 0 else 0.45))
		for s: float in [-1.0, 1.0]:
			lp.tri(pts[0], pts[1], at + out * s, gold, at)


## Hành tinh thứ Tám: bảy cây đèn đá quanh hồ, mỗi cây mang màu một huy hiệu, đốm sáng bay lên từ mép nước.
func _lanterns(lp: LowPoly) -> void:
	for i in 7:
		var at := _rim(TAU * i / 7.0 + 0.2, 3.4)
		lp.glow = 0.0
		lp.cone(at - Vector3.UP * 0.5, 1.0, 0.75, 0.9, 6, "8a84a8", 0.06)
		lp.cone(at + Vector3.UP * 0.4, 0.34, 0.26, 2.0, 6, "a49dc4", 0.05)
		lp.cone(at + Vector3.UP * 2.4, 0.42, 0.72, 0.35, 6, "8a84a8", 0.05)
		lp.cone(at + Vector3.UP * 3.75, 0.95, 0.10, 0.75, 6, "6f688f", 0.05)
		lp.glow = 0.95
		lp.blob(at + Vector3.UP * 3.2, Vector3(0.44, 0.52, 0.44), FishCatalog.PLANETS[i].color, 0.0, 8, 6)
	for i in 46:
		var a := i * 2.4
		lp.blob(_rim(a, -2.0 + (i % 7) * 1.3) + Vector3.UP * (0.3 + (i % 5) * 0.55), Vector3.ONE * (0.05 + 0.03 * (i % 3)), ["ffffff", "c8b4ff", "8fe6ff"][i % 3], 0.0, 5, 3)
	lp.glow = 0.0


## Hành tinh Băng: cụm tinh thể xanh, tím phát sáng quanh hồ.
func _crystals(lp: LowPoly) -> void:
	for i in 11:
		var at := _rim(TAU * i / 11.0 + 0.143, 2.4 + (i % 3))
		lp.glow = 0.0
		lp.blob(at, Vector3(1.7, 0.5, 1.5), "e8f4fb", 0.2, 7, 4)
		for k in 4:
			var lean := Vector3(lp.rng.randf_range(-0.7, 0.7), 0, lp.rng.randf_range(-0.7, 0.7))
			var tall := lp.rng.randf_range(1.6, 5.4) if k else 5.8
			lp.glow = 0.55
			lp.tube([at + lean - Vector3.UP * 0.4, at + lean * 1.7 + Vector3.UP * tall * 0.75, at + lean * 2.0 + Vector3.UP * tall], 0.42, 0.03, 6, ["5cf0b0", "8f7cff", "7fdcff"][(i + k) % 3])
	lp.glow = 0.0


## Hành tinh Nước: cột san hô mọc giữa các lá sen.
func _corals(lp: LowPoly) -> void:
	for i in 9:
		var at := _rim(TAU * (i + 0.5) / 9.0, 6.0)
		at.y = -((TerrainShape.POOL + 6.0) ** 2) * 0.5 / _planet.radius
		var hex: String = ["ff7f8f", "ffb35c", "c98aff"][i % 3]
		lp.blob(at, Vector3(1.9, 0.7, 1.7), "8f8a80", 0.2, 7, 4)
		for k in 5:
			var way := Vector3(cos(k * 1.9), 0, sin(k * 1.9))
			var tall := lp.rng.randf_range(1.6, 3.6)
			lp.tube([at + way * 0.4, at + way * 0.9 + Vector3.UP * tall * 0.6, at + way * 1.0 + Vector3.UP * tall], 0.30, 0.17, 6, hex)
			lp.glow = 0.5
			lp.blob(at + way * 1.0 + Vector3.UP * tall, Vector3.ONE * 0.3, "fff0c8", 0.0, 7, 5)
			lp.glow = 0.0


## Hành tinh Lửa: bộ xương rồng cuộn quanh hồ, sọ quay vào giữa.
func _bones(lp: LowPoly) -> void:
	var spine: Array = []
	for i in 40:
		var a := 0.5 + i * 0.128
		var at := _rim(a, 5.2) + Vector3.UP * (0.05 + 0.45 * sin(i * 0.7))
		spine.append(at)
		if i % 3 == 1 and i < 36:
			var out := Vector3(cos(a), 0, sin(a))
			var tall := 4.6 * sin(clampf(i / 34.0, 0.0, 1.0) * PI) + 1.2
			for s: float in [-1.0, 1.0]:
				lp.tube([at, at + out * s * 1.5 + Vector3.UP * tall * 0.55, at + out * s * 0.7 + Vector3.UP * tall], 0.26, 0.05, 5, "e6d9bd")
	lp.tube(spine, 0.62, 0.12, 7, "d9c9a6")
	var head: Vector3 = _rim(0.22, 3.6) + Vector3.UP * 1.3
	var inward := -Vector3(head.x, 0, head.z).normalized()
	var across := inward.cross(Vector3.UP)
	lp.blob(head, Vector3(1.9, 1.3, 1.9), "e6d9bd", 0.08, 9, 6)
	lp.blob(head + inward * 1.9 - Vector3.UP * 0.35, Vector3(1.2, 0.7, 1.4), "e6d9bd", 0.08, 8, 5)
	for s: float in [-1.0, 1.0]:
		lp.tube([head + across * s * 1.0 + Vector3.UP * 0.8, head + across * s * 2.0 - inward * 1.0 + Vector3.UP * 2.2, head + across * s * 2.2 - inward * 0.2 + Vector3.UP * 3.9], 0.40, 0.04, 6, "8f7a5c")
		for k in 3:
			lp.cone(head + inward * (1.7 + k * 0.5) + across * s * 0.8 - Vector3.UP * 1.3, 0.0, 0.13, 0.6, 5, "fff4dc")
		lp.glow = 0.9
		lp.blob(head + across * s * 0.95 + inward * 1.25 + Vector3.UP * 0.35, Vector3.ONE * 0.36, "ff8a2a", 0.0, 8, 5)
		lp.glow = 0.0


## Xác Tàu: bình ấp vỡ, dịch tím còn sáng, dây cáp chạy xuống hồ.
func _tanks(lp: LowPoly) -> void:
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var at := _rim(a, 3.6)
		var inward := -Vector3(cos(a), 0, sin(a))
		lp.cone(at - Vector3.UP * 0.8, 1.5, 1.25, 1.5, 9, "6a5f66")
		var broken := i % 3 == 0
		lp.glow = 0.7
		lp.cone(at + Vector3.UP * 0.7, 0.95, 0.95, 1.1 if broken else 3.0, 9, "9a5cf0")
		lp.glow = 0.0
		for k in 4:
			var post := Vector3(cos(k * PI * 0.5), 0, sin(k * PI * 0.5)) * 1.15
			lp.tube([at + post + Vector3.UP * 0.6, at + post + Vector3.UP * (2.0 + float(k) * 0.5 if broken else 3.9)], 0.12, 0.10, 5, "8f8288")
		if not broken:
			lp.cone(at + Vector3.UP * 3.8, 1.3, 0.8, 0.8, 9, "7a6e74")
		lp.tube([at + Vector3.UP * 0.2 + inward * 1.2, at + inward * 2.6 + Vector3.UP * 0.5, at + inward * 4.6 - Vector3.UP * 1.2], 0.20, 0.16, 6, "3a3440")
