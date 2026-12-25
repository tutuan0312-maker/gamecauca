class_name WarnMark
extends MeshInstance3D
## Vòng đỏ ôm sát mặt đất báo chỗ có thứ sắp rơi xuống: sét, bom lửa, đá. Đòn của con vật thì không vẽ, xem HitZone.

const SEGS := 26
const ROWS: Array[float] = [0.0, 0.35, 0.7, 0.9, 1.0]

var center := Vector3.ZERO
var radius := 3.0
var quiet := false     ## đòn của con vật: vẫn tính trúng trượt nhưng không vẽ, không kêu

var _mat := ShaderMaterial.new()
var _beep := 0.0       ## fill tới mức này thì kêu tiếng báo kế tiếp


func _init() -> void:
	top_level = true
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mat.shader = preload("res://Shaders/MarkShader.gdshader")
	material_override = _mat


## Đặt vòng quanh một điểm. Mỗi đỉnh dò mặt đất thật bằng tia nên vòng ôm theo bậc đá, lá sen.
func place(at: Vector3, r: float, skip: Array[RID] = []) -> void:
	center = at
	radius = r
	if quiet:
		return
	var up := at.normalized()
	var side := up.cross(Vector3(0.31, 0.83, 0.47)).normalized()
	var space := get_world_3d().direct_space_state
	var pts := PackedVector3Array()
	for row in ROWS:
		for i in SEGS + 1:
			var p := at + side.rotated(up, TAU * i / SEGS) * r * row
			var ray := PhysicsRayQueryParameters3D.create(p + up * 1.6, p - up * 2.4, 1, skip)
			var hit := space.intersect_ray(ray) if i < SEGS else {}
			if i == SEGS:
				pts.append(pts[pts.size() - SEGS])
			else:
				pts.append((hit.position if hit else p) + up * 0.10)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in ROWS.size():
		for i in SEGS + 1:
			st.set_uv(Vector2(ROWS[j], 0))
			st.add_vertex(pts[j * (SEGS + 1) + i])
	for j in ROWS.size() - 1:
		for i in SEGS:
			var a := j * (SEGS + 1) + i
			for k: int in [a, a + 1, a + SEGS + 1, a + 1, a + SEGS + 2, a + SEGS + 1]:
				st.add_index(k)
	mesh = st.commit()
	global_transform = Transform3D()
	_beep = 0.0
	fill(0.0)
	visible = true


func fill(k: float) -> void:
	if quiet:
		return
	_mat.set_shader_parameter("fill", clampf(k, 0.0, 1.0))
	# Càng sắp đánh tiếng báo càng dồn.
	if k >= _beep and k < 1.0:
		_beep = k + lerpf(0.20, 0.07, k)
		Sound.at("mark_last" if k > 0.78 else "mark", center)


## Một điểm có nằm trong vòng không; tall: cao hơn chừng này mét thì coi như né được.
func covers(pos: Vector3, tall := 2.6) -> bool:
	var up := center.normalized()
	var off := pos - center
	var high := off.dot(up)
	return (off - up * high).length() < radius and high > -2.5 and high < tall
