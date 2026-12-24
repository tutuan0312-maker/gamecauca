class_name Cockpit
extends Node3D
## Buồng lái nhìn từ mắt phi công: khung kính, bảng điều khiển, hai tay cầm bánh lái.
## Gốc toạ độ là vị trí mắt, nhìn về -Z.

var turn := 0.0  ## -1..1, bánh lái xoay trái/phải
var pull := 0.0  ## -1..1, đẩy/kéo cần lái

var _yoke := Node3D.new()


func _ready() -> void:
	var lp := LowPoly.new(12)
	lp.grad = 0.10
	# Bảng điều khiển vát về phía người lái.
	var top := Color("d9d3c6").srgb_to_linear()
	var dark := Color("3a4150").srgb_to_linear()
	var core := Vector3(0, -1.2, -1.2)
	var a := [Vector3(-1.5, -0.42, -1.75), Vector3(1.5, -0.42, -1.75), Vector3(-1.25, -0.52, -1.15), Vector3(1.25, -0.52, -1.15), Vector3(-1.15, -1.05, -0.95), Vector3(1.15, -1.05, -0.95)]
	lp.tri(a[0], a[1], a[2], top, core)
	lp.tri(a[1], a[3], a[2], top, core)
	lp.tri(a[2], a[3], a[4], dark, core)
	lp.tri(a[3], a[5], a[4], dark, core)
	lp.box(Vector3(0, -0.50, -1.16), Vector3(2.5, 0.05, 0.07), "e8793e")
	for s: float in [-1.0, 1.0]:
		# Thành bên và khung kính.
		lp.box(Vector3(s * 1.28, -0.85, -0.1), Vector3(0.24, 0.62, 2.4), "cfc8ba")
		lp.box(Vector3(s * 1.28, -0.52, -0.1), Vector3(0.28, 0.06, 2.4), "e8793e")
		lp.tube([Vector3(s * 1.42, -0.45, -1.7), Vector3(s * 1.30, 0.35, -1.25), Vector3(s * 0.75, 0.98, -0.55), Vector3(s * 0.62, 1.10, 0.4)], 0.055, 0.055, 6, "f3efe6")
		lp.tube([Vector3(s * 1.32, -0.5, 0.2), Vector3(s * 1.22, 0.45, 0.1), Vector3(s * 0.62, 1.08, 0.0)], 0.05, 0.05, 6, "f3efe6")
	lp.tube([Vector3(-0.75, 0.98, -0.55), Vector3(0, 1.10, -0.62), Vector3(0.75, 0.98, -0.55)], 0.055, 0.055, 6, "f3efe6")
	lp.tube([Vector3(0, -0.6, -1.25), Vector3(0, -0.50, -1.0), Vector3(0, -0.42, -0.82)], 0.05, 0.04, 7, "4a4d57")
	# Màn hình và nút sáng.
	lp.glow = 0.55
	lp.box(Vector3(-0.72, -0.72, -1.075), Vector3(0.46, 0.24, 0.05), "2fa8c8")
	lp.box(Vector3(0.72, -0.72, -1.075), Vector3(0.46, 0.24, 0.05), "2fa8c8")
	for i in 6:
		lp.box(Vector3(-0.30 + i * 0.12, -0.62, -1.115), Vector3(0.05, 0.05, 0.04), ["ff6a4a", "ffd060", "6affa0"][i % 3])
	_show(self, lp)

	_yoke.position = Vector3(0, -0.40, -0.80)
	add_child(_yoke)
	var w := LowPoly.new(13)
	# Bánh lái hở phía trên, nan ngang ở giữa.
	var rim: Array = []
	for i in 21:
		var k := PI * 0.5 + 0.62 + (TAU - 1.24) * i / 20.0
		rim.append(Vector3(cos(k) * 0.215, sin(k) * 0.185, 0))
	w.tube(rim, 0.021, 0.021, 7, "2f3440")
	w.tube([Vector3(-0.21, 0, 0), Vector3(0, -0.015, 0.0), Vector3(0.21, 0, 0)], 0.017, 0.017, 6, "2f3440")
	w.blob(Vector3(0, -0.01, 0.01), Vector3(0.055, 0.055, 0.03), "e8793e", 0.0, 10, 6)
	for s: float in [-1.0, 1.0]:
		# Găng tay nắm vành, ngón cái gác lên.
		w.blob(Vector3(s * 0.215, 0.02, 0.012), Vector3(0.052, 0.066, 0.052), "3a3142", 0.03, 9, 6)
		w.blob(Vector3(s * 0.185, 0.075, 0.018), Vector3(0.020, 0.036, 0.022), "2c2534", 0.0, 7, 5)
		for f in 3:
			w.blob(Vector3(s * 0.205, 0.045 - f * 0.036, -0.030), Vector3(0.034, 0.017, 0.030), "2c2534", 0.0, 7, 5)
		w.tube([Vector3(s * 0.225, -0.02, 0.05), Vector3(s * 0.27, -0.12, 0.24), Vector3(s * 0.33, -0.27, 0.50)], 0.052, 0.088, 9, "f3efe6")
		w.tube([Vector3(s * 0.222, -0.01, 0.045), Vector3(s * 0.232, -0.035, 0.085)], 0.060, 0.062, 9, "c9c3b8")
	_show(_yoke, w)


func _process(_delta: float) -> void:
	_yoke.rotation = Vector3(-0.22 + pull * 0.12, 0, -turn * 0.5)
	_yoke.position.z = -0.80 + pull * 0.05


func _show(parent: Node3D, lp: LowPoly) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	mat.set_shader_parameter("cloud_shadow", 0.0)
	var mi := MeshInstance3D.new()
	mi.mesh = lp.mesh(mat)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
