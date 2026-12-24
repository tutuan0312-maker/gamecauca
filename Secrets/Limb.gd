class_name Limb
extends MultiMeshInstance3D
## Chi dài uốn được (xúc tu Kraken, cổ rồng): một chuỗi đốt vẽ theo đường cong Bezier.

var r0 := 1.0   ## bán kính ở gốc
var r1 := 0.1   ## bán kính ở ngọn

var _parts := 16


func setup(count: int, thick: float, thin: float, hex: String, spot_hex := "") -> void:
	_parts = count
	r0 = thick
	r1 = thin
	var lp := LowPoly.new(3)
	lp.grad = 0.15
	lp.tube([Vector3(0, -0.62, 0), Vector3(0, 0.62, 0)], 1.0, 0.94, 8, hex)
	if spot_hex != "":
		for s: float in [-0.42, 0.42]:
			lp.blob(Vector3(s, 0, -0.86), Vector3(0.24, 0.24, 0.22), spot_hex, 0.05, 6, 4)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = lp.mesh()
	mm.instance_count = count
	multimesh = mm
	material_override = AnimalForms.material()
	top_level = true
	visible = false
	custom_aabb = AABB(Vector3.ONE * -700.0, Vector3.ONE * 1400.0)


## a: gốc, d: ngọn, b và c kéo đường cong. inner: phía có giác hút.
func bend(a: Vector3, b: Vector3, c: Vector3, d: Vector3, inner := Vector3.UP) -> void:
	visible = true
	var last := a
	for i in _parts:
		var t := (i + 1.0) / _parts
		var at := a.bezier_interpolate(b, c, d, t)
		var way := at - last
		var long := maxf(way.length(), 0.01)
		var y := way / long
		var x := y.cross(inner)
		x = x.normalized() if x.length() > 0.05 else y.cross(Vector3(0.31, 0.83, 0.47)).normalized()
		var z := x.cross(y)
		var r := lerpf(r0, r1, pow((i + 0.5) / _parts, 0.8))
		multimesh.set_instance_transform(i, Transform3D(Basis(x * r, y * long, z * r), (at + last) * 0.5))
		last = at
