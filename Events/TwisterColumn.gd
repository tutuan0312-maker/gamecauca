class_name TwisterColumn
extends Node3D
## Một cột lốc: hình phễu xoáy, bụi dưới chân và đèn (lốc lửa). Twister điều khiển đường đi.

const HIGH := 46.0
const PACE := 5.5     ## chậm hơn người chạy, nên chạy là thoát

var at := Vector3.UP       ## vị trí chân lốc
var slot := 0.0            ## phía mà cột này canh quanh người chơi khi không phải cột dẫn đầu

var _event: Twister
var _head := Vector3.FORWARD
var _cones: Array[ShaderMaterial] = []
var _dust := Puffs.new()
var _lamp := OmniLight3D.new()
var _phase := 0.0


func setup(event: Twister, p_slot: float, far: float, mesh: Array[Mesh]) -> void:
	_event = event
	slot = p_slot
	_phase = p_slot * 3.0
	top_level = true
	at = event.ground_at(slot, far)
	var fire := event.fire
	for i in 2:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://Shaders/TwisterShader.gdshader")
		mat.set_shader_parameter("dark", Color("3a2422") if fire else Color("87592a"))
		mat.set_shader_parameter("light", Color("8a4a30") if fire else Color("dcb074"))
		mat.set_shader_parameter("fire", 1.0 if fire else 0.0)
		mat.set_shader_parameter("turn", [2.4, -3.3][i])
		var mi := MeshInstance3D.new()
		mi.mesh = mesh[i]
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_cones.append(mat)
	add_child(_dust)
	_dust.setup(80, Color(Color("6a3a2a") if fire else Color("d6a869"), 0.55), 0.9 if fire else 0.0)
	_lamp.visible = fire
	_lamp.light_color = Color("ff7a2a")
	_lamp.omni_range = 34.0
	_lamp.position = Vector3(0, 6, 0)
	add_child(_lamp)


static func funnel(wide: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 18
	var segs := 30
	for j in rows + 1:
		var h := float(j) / rows
		var r := (1.7 + 1.6 * h + 11.0 * pow(h, 2.1)) * wide
		for i in segs + 1:
			var a := TAU * i / segs
			st.set_uv(Vector2(float(i) / segs, h))
			st.set_normal(Vector3(cos(a), 0, sin(a)))
			st.add_vertex(Vector3(cos(a) * r, h * HIGH - 0.6, sin(a) * r))
	for j in rows:
		for i in segs:
			var a := j * (segs + 1) + i
			for k: int in [a, a + 1, a + segs + 1, a + 1, a + segs + 2, a + segs + 1]:
				st.add_index(k)
	return st.commit()


## Khoảng cách từ chân lốc tới một điểm, đo dọc mặt đất.
func far(pos: Vector3) -> float:
	return pos.normalized().angle_to(at.normalized()) * _event.planet.radius


## Đi về phía goal, tránh xa các cột khác.
func walk(goal: Vector3, others: Array[TwisterColumn], delta: float) -> void:
	var up := at.normalized()
	var way := goal - at
	way = (way - up * way.dot(up)).limit_length(1.0)
	way = way.rotated(up, sin(_event.time * 0.7 + _phase) * 0.7)
	for o in others:
		if o == self:
			continue
		var gap := at - o.at
		gap -= up * gap.dot(up)
		way += gap.normalized() * 2.0 * smoothstep(Twister.APART + 12.0, Twister.APART - 6.0, gap.length())
	if way.length() < 0.05:
		return
	way = way.normalized()
	_head = (_head - up * _head.dot(up)).normalized()
	_head = _head.slerp(way, minf(delta * 0.9, 1.0)).normalized() if _head.is_normalized() and _head.dot(way) > -0.95 else way
	at = _event.on_ground((at + _head * PACE * delta).normalized())


func draw(delta: float, level: float) -> void:
	var up := at.normalized()
	var bright := maxf(_event.light(), 0.55) if _event.fire else _event.light()
	global_transform = _event.stand(at)
	for mat in _cones:
		mat.set_shader_parameter("power", smoothstep(0.02, 0.6, level) * 0.92)
		mat.set_shader_parameter("bright", bright)
	_lamp.light_energy = 3.2 * level * (0.85 + 0.15 * sin(_event.time * 17.0 + _phase))
	if _event.rng.randf() < delta * 34.0 * level:
		var a := _event.rng.randf() * TAU
		var out := global_basis.x * cos(a) + global_basis.z * sin(a)
		_dust.emit(at + out * _event.rng.randf_range(1.5, 4.5) + up * 0.6, out * 4.0 + up.cross(out) * 11.0 + up * _event.rng.randf_range(0.5, 5.0), _event.rng.randf_range(1.2, 2.8), _event.rng.randf_range(1.0, 2.0))
	_dust.step(delta, bright)
