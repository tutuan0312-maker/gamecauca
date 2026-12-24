class_name Glove
extends Node3D
## Găng câu cá bằng da có bảy ổ gắn huy hiệu. Mu bàn tay quay về +Z, ngón tay chỉ lên +Y.

const SOCKETS := [Vector3(-0.30, 0.20, 0.235), Vector3(-0.10, 0.27, 0.250), Vector3(0.11, 0.27, 0.250), Vector3(0.31, 0.19, 0.235),
	Vector3(-0.21, -0.02, 0.255), Vector3(0.21, -0.02, 0.255), Vector3(0, -0.23, 0.245)]
const LEATHER := "a8683a"
const DARK := "6b3f26"
const GOLD := "ffcf5a"

var medals: Array[Node3D] = []
var starts: Array[Transform3D] = []  ## chỗ huy hiệu nằm trước khi bay vào ổ, tính theo găng
var pinch := 0.0        ## 0 = xoè tay, 1 = ngón cái chạm ngón giữa
var glow := 0.0         ## độ sáng của các huy hiệu
var _fingers: Array[Node3D] = []
var _thumb := Node3D.new()
var _lamp := OmniLight3D.new()


func setup() -> void:
	var palm := LowPoly.new(61)
	palm.grad = 0.14
	palm.blob(Vector3(0, 0.02, 0), Vector3(0.46, 0.44, 0.24), LEATHER, 0.0, 14, 9)
	palm.tube([Vector3(0, -0.34, 0), Vector3(0, -0.58, 0)], 0.33, 0.38, 14, LEATHER)
	palm.tube([Vector3(0, -0.56, 0), Vector3(0, -0.72, 0)], 0.42, 0.44, 14, DARK)
	palm.tube([Vector3(0, -0.40, 0), Vector3(0, -0.46, 0)], 0.355, 0.365, 14, GOLD)
	# Chỉ khâu quanh mu bàn tay.
	for i in 18:
		var a := TAU * i / 18.0
		palm.box(Vector3(cos(a) * 0.40, 0.02 + sin(a) * 0.38, 0.135), Vector3(0.035, 0.02, 0.03), "f0dcb0")
	for at: Vector3 in SOCKETS:
		palm.tube([at + Vector3(0, 0, -0.06), at + Vector3(0, 0, 0.030)], 0.100, 0.092, 12, GOLD)
		palm.tube([at, at + Vector3(0, 0, 0.034)], 0.070, 0.070, 10, "2a1c18")
	Film.piece(self, palm)
	for i in 4:
		var joint := Node3D.new()
		joint.position = Vector3([-0.31, -0.105, 0.105, 0.31][i], [0.30, 0.36, 0.36, 0.28][i], 0)
		joint.rotation.z = [0.16, 0.05, -0.05, -0.18][i]
		add_child(joint)
		var tall: float = [0.34, 0.42, 0.42, 0.32][i]
		var lp := LowPoly.new(62 + i)
		lp.grad = 0.14
		lp.tube([Vector3(0, -0.05, 0), Vector3(0, tall * 0.5, 0), Vector3(0, tall, 0)], 0.125, 0.105, 9, LEATHER)
		lp.blob(Vector3(0, tall, 0), Vector3(0.108, 0.10, 0.108), DARK, 0.0, 9, 6)
		Film.piece(joint, lp)
		_fingers.append(joint)
	_thumb.position = Vector3(0.40, -0.08, 0.02)
	add_child(_thumb)
	var lp := LowPoly.new(68)
	lp.grad = 0.14
	lp.tube([Vector3(0, -0.05, 0), Vector3(0, 0.20, 0), Vector3(0, 0.36, 0)], 0.135, 0.11, 9, LEATHER)
	lp.blob(Vector3(0, 0.36, 0), Vector3(0.115, 0.105, 0.115), DARK, 0.0, 9, 6)
	Film.piece(_thumb, lp)
	_lamp.position = Vector3(0, 0.05, 0.9)
	_lamp.omni_range = 4.0
	_lamp.light_color = Color("ffe2b0")
	add_child(_lamp)
	for p: Dictionary in FishCatalog.PLANETS:
		medals.append(_medal(p))
	pose()


func _medal(p: Dictionary) -> Node3D:
	var node := Node3D.new()
	add_child(node)
	var lp := LowPoly.new(hash(p.id))
	lp.glow = 0.30
	lp.blob(Vector3.ZERO, Vector3(0.082, 0.082, 0.03), p.color, 0.0, 14, 5)
	Film.piece(node, lp)
	var face := Sprite3D.new()
	face.texture = Icons.medal(p.id, true)
	face.pixel_size = 0.215 / face.texture.get_width()
	face.position.z = 0.036
	face.shaded = false
	node.add_child(face)
	return node


## Huy hiệu thứ i đang bay tới đâu: 0 = còn nằm trong hộp, 1 = đã vào ổ.
func place(i: int, k: float) -> void:
	var home: Vector3 = SOCKETS[i] + Vector3(0, 0, 0.035)
	var e := 1.0 - pow(1.0 - clampf(k, 0.0, 1.0), 3.0)
	if e >= 1.0 or starts.is_empty():
		medals[i].transform = Transform3D(Basis.IDENTITY, home)
		return
	var from := starts[i]
	medals[i].position = from.origin.lerp(home, e) + Vector3(0, 0.35, 0.45) * sin(e * PI)
	medals[i].basis = from.basis.orthonormalized().slerp(Basis.IDENTITY, e) * Basis(Vector3.UP, sin(e * PI) * PI)


func pose() -> void:
	for i in 4:
		var bend: float = pinch * ([0.5, 0.75, 1.25, 1.5][i])
		_fingers[i].rotation.x = -bend
	_thumb.rotation = Vector3(-0.9 * pinch, 0, lerpf(-0.75, 0.10, pinch))
	_lamp.light_energy = glow * 0.55


## Chỉ hiện những huy hiệu đã có, nằm sẵn trong ổ.
func wear(owned: Array) -> void:
	for i in medals.size():
		place(i, 1.0)
		medals[i].visible = FishCatalog.PLANETS[i].id in owned


## Chiếc găng ngoài thế giới, lúc mắc ở lưỡi câu và lúc nằm trên tay mèo.
static func toy() -> MeshInstance3D:
	var lump := MeshInstance3D.new()
	var glove := Glove.new()
	glove.setup()
	glove.wear([])
	glove.scale = Vector3.ONE * 0.62
	lump.add_child(glove)
	return lump


## Ảnh chiếc găng với các huy hiệu đã gắn, cho sổ cá.
static func picture(owned: Array, size: Vector2) -> SubViewportContainer:
	var holder := SubViewportContainer.new()
	holder.custom_minimum_size = size
	holder.stretch = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	holder.add_child(view)
	var glove := Glove.new()
	view.add_child(glove)
	glove.setup()
	glove.wear(owned)
	glove.rotation = Vector3(-0.08, 0.22, 0)
	var cam := Camera3D.new()
	cam.position = Vector3(0.02, 0.06, 4.6)
	cam.fov = 24.0
	view.add_child(cam)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.6, 0.6, 0)
	sun.light_energy = 3.0
	view.add_child(sun)
	return holder
