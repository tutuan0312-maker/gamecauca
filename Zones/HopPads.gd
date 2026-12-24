class_name HopPads
extends StaticBody3D
## Các bệ nhảy tan, chìm hoặc vỡ khi đứng lâu, một lúc sau hiện lại. Dùng cho mây bão, lá sen, tảng băng.
## Vẽ chung một MultiMesh, mỗi bệ một hình va chạm.

const BACK := 5.0   ## mất bao lâu thì hiện lại

var pads: Array[Dictionary] = []   ## {at, r, firm, hold, t, gone, id, tone}
var tall := 0.7
var standing := -1
var sticky := false   ## đã giẫm lên là chắc chắn vỡ, kể cả khi đi khỏi
var thick := 1.0      ## độ dày khi vẽ
var stuff := "grass"  ## tiếng bước chân: "cloud", "grass", "stone"

var _mm := MultiMesh.new()


func add(at: Transform3D, r: float, firm: bool, hold: float, tone := Color.WHITE) -> void:
	pads.append({at = at, r = r, firm = firm, hold = hold, t = 0.0, gone = -1.0, id = 0, tone = tone})


## mesh: bệ bán kính 1, mặt trên ở y = 0.
func finish(mesh: Mesh) -> void:
	collision_layer = 3
	set_meta("step", stuff)
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = mesh
	_mm.instance_count = pads.size()
	for i in pads.size():
		var pad := pads[i]
		var disc := CylinderShape3D.new()
		disc.radius = pad.r * 0.97
		disc.height = tall
		pad.id = create_shape_owner(self)
		shape_owner_set_transform(pad.id, pad.at * Transform3D(Basis(), Vector3(0, -tall * 0.5, 0)))
		shape_owner_add_shape(pad.id, disc)
		_draw(i, 0.0, 0.0)
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.material_override = AnimalForms.material()
	add_child(node)


func tick(delta: float, p: Player, soft: float, danger: bool) -> void:
	standing = -1
	if p.is_on_floor():
		var best := INF
		for i in pads.size():
			var at: Vector3 = pads[i].at.affine_inverse() * p.global_position
			var far := Vector2(at.x, at.z).length()
			if far < pads[i].r + 0.3 and absf(at.y) < 0.8 and far < best:
				best = far
				standing = i
	for i in pads.size():
		var pad := pads[i]
		if pad.gone >= 0.0:
			pad.gone += delta
			if pad.gone > BACK + 0.6:
				pad.gone = -1.0
				pad.t = 0.0
				shape_owner_set_disabled(pad.id, false)
				_draw(i, 0.0, 0.0)
			else:
				_draw(i, 0.0, clampf(minf(pad.gone, BACK + 0.6 - pad.gone) / 0.6, 0.0, 1.0))
			continue
		if pad.firm:
			continue
		if danger and i == standing and pad.t <= 0.0 and stuff == "stone":
			Sound.at("ice_crack", pad.at.origin)
		if danger and i == standing or pad.t > 0.0:
			pad.t = maxf(pad.t + (delta if danger and (i == standing or sticky) else -delta * 0.6), 0.0)
			_draw(i, clampf(pad.t / (pad.hold * soft), 0.0, 1.0), 0.0)
			if pad.t > pad.hold * soft:
				shatter(i)


## Bệ bắt đầu rạn dù chưa ai giẫm lên (chỉ có tác dụng khi `sticky`).
func crack(i: int) -> void:
	if not pads[i].firm and pads[i].gone < 0.0:
		pads[i].t = maxf(pads[i].t, 0.01)


func reset() -> void:
	for i in pads.size():
		pads[i].t = 0.0
		if pads[i].gone >= 0.0:
			pads[i].gone = maxf(pads[i].gone, BACK)
		else:
			_draw(i, 0.0, 0.0)


## Làm một bệ vỡ ngay.
func shatter(i: int) -> void:
	if pads[i].firm or pads[i].gone >= 0.0:
		return
	pads[i].gone = 0.0
	Sound.at({"cloud": "cloud_gone", "stone": "ice_break"}.get(stuff, "pad_sink"), pads[i].at.origin)
	shape_owner_set_disabled(pads[i].id, true)


## worn: 0..1 sắp vỡ; sunk: 0..1 đã chìm.
func _draw(i: int, worn: float, sunk: float) -> void:
	var pad := pads[i]
	var t := Time.get_ticks_msec() * 0.001
	var shift := Vector3(sin(t * 41.0 + i), 0.0, sin(t * 37.0 + i * 2.0)) * 0.05 * worn - Vector3(0, worn * 0.12 + sunk * 2.2, 0)
	var size: float = pad.r * (1.0 - 0.14 * worn) * maxf(1.0 - sunk, 0.001)
	_mm.set_instance_transform(i, pad.at * Transform3D(Basis.from_scale(Vector3(size, thick * maxf(1.0 - sunk, 0.001), size)), shift))
	_mm.set_instance_color(i, pad.tone.lerp(Color(1.0, 0.45, 0.35), worn * 0.75))
