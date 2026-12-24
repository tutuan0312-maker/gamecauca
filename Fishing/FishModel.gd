class_name FishModel
extends RefCounted
## Dựng cá low-poly, dài khoảng 1 đơn vị, đầu quay về -Z.

static var _cache := {}


static func create(fish: Dictionary) -> MeshInstance3D:
	if fish.id == FishCatalog.GLOVE.id:
		return Glove.toy()
	if not _cache.has(fish.id):
		_cache[fish.id] = _build(fish)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/FishShader.gdshader")
	mat.set_shader_parameter("wag", fish.get("wag", 0.12))
	var mi := MeshInstance3D.new()
	mi.mesh = _cache[fish.id]
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static func _build(f: Dictionary) -> ArrayMesh:
	var lp := LowPoly.new(hash(f.id))
	if FishForms.build(lp, f):
		return lp.mesh()
	match f.form:
		"round":
			lp.blob(Vector3.ZERO, Vector3(0.36, 0.36, 0.42), f.body, 0.07, 10, 7)
			lp.blob(Vector3(0, -0.10, -0.04), Vector3(0.32, 0.30, 0.38), f.belly, 0.04, 9, 6)
			_tail(lp, 0.34, 0.30, 0.26, f.fin)
			_fin(lp, Vector3(0, 0.30, -0.10), Vector3(0, 0.30, 0.18), Vector3(0, 0.52, 0.16), f.fin)
			_side_fins(lp, 0.33, 0.24, f.fin)
			_eyes(lp, Vector3(0.24, 0.08, -0.30), 0.075)
		"flat":
			lp.blob(Vector3.ZERO, Vector3(0.24, 0.12, 0.44), f.body, 0.05, 10, 6)
			lp.blob(Vector3(0, -0.05, 0), Vector3(0.20, 0.09, 0.38), f.belly, 0.04, 9, 5)
			for s: float in [-1.0, 1.0]:
				_fin(lp, Vector3(s * 0.12, 0.02, -0.28), Vector3(s * 0.12, 0.02, 0.26), Vector3(s * 0.78, 0.12, 0.10), f.body)
				_fin(lp, Vector3(s * 0.55, 0.09, -0.02), Vector3(s * 0.52, 0.085, 0.13), Vector3(s * 0.90, 0.17, 0.20), f.fin)
			_tail(lp, 0.38, 0.55, 0.10, f.fin)
			_eyes(lp, Vector3(0.13, 0.08, -0.32), 0.05)
		"slim":
			lp.blob(Vector3.ZERO, Vector3(0.12, 0.16, 0.56), f.body, 0.05, 9, 8)
			lp.blob(Vector3(0, -0.06, -0.03), Vector3(0.10, 0.12, 0.48), f.belly, 0.04, 8, 7)
			_tail(lp, 0.48, 0.28, 0.24, f.fin)
			_fin(lp, Vector3(0, 0.12, -0.10), Vector3(0, 0.12, 0.24), Vector3(0, 0.34, 0.26), f.fin)
			_side_fins(lp, 0.11, 0.18, f.fin)
			_eyes(lp, Vector3(0.09, 0.05, -0.40), 0.045)
		"croc":
			Props._croc(lp)
			for i in lp.verts.size():
				lp.verts[i] = (lp.verts[i] - Vector3(0, 0.2, 0)) * 0.24
		"moon":
			lp.blob(Vector3.ZERO, Vector3(0.15, 0.46, 0.44), f.body, 0.04, 11, 8)
			lp.blob(Vector3(0, -0.06, -0.06), Vector3(0.13, 0.36, 0.36), f.belly, 0.03, 10, 7)
			_fin(lp, Vector3(0, 0.34, -0.02), Vector3(0, 0.30, 0.26), Vector3(0, 0.86, 0.38), f.fin)
			_fin(lp, Vector3(0, -0.34, -0.02), Vector3(0, -0.30, 0.26), Vector3(0, -0.86, 0.38), f.fin)
			_tail(lp, 0.38, 0.22, 0.34, f.fin)
			_side_fins(lp, 0.14, 0.20, f.fin)
			_eyes(lp, Vector3(0.12, 0.10, -0.32), 0.065)
	return lp.mesh()


## Tam giác hai mặt.
static func _fin(lp: LowPoly, a: Vector3, b: Vector3, tip: Vector3, hex: String) -> void:
	var c := Color(hex).srgb_to_linear()
	var n := (b - a).cross(tip - a).normalized()
	var mid := (a + b + tip) / 3.0
	lp.tri(a, b, tip, c, mid - n)
	lp.tri(a, b, tip, c, mid + n)


static func _tail(lp: LowPoly, z: float, length: float, spread: float, hex: String) -> void:
	_fin(lp, Vector3(0, 0.05, z - 0.06), Vector3(0, -0.02, z + length * 0.6), Vector3(0, spread, z + length), hex)
	_fin(lp, Vector3(0, -0.05, z - 0.06), Vector3(0, 0.02, z + length * 0.6), Vector3(0, -spread, z + length), hex)


static func _side_fins(lp: LowPoly, x: float, length: float, hex: String) -> void:
	for s: float in [-1.0, 1.0]:
		_fin(lp, Vector3(s * x * 0.9, -0.04, -0.12), Vector3(s * x * 0.85, -0.08, 0.06), Vector3(s * (x + length), -0.14, 0.12), hex)


static func _eyes(lp: LowPoly, at: Vector3, r: float) -> void:
	for s: float in [-1.0, 1.0]:
		var p := Vector3(at.x * s, at.y, at.z)
		lp.blob(p, Vector3.ONE * r, "ffffff", 0.0, 8, 5)
		lp.blob(p + Vector3(s * r * 0.55, 0, -r * 0.35), Vector3.ONE * r * 0.68, "1b2233", 0.0, 7, 4)
