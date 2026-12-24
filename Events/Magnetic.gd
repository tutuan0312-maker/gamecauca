class_name Magnetic
extends WorldEvent
## Bão điện từ ở Xác Tàu: sét tím đánh liên tục, tia điện bò trên vỏ tàu, đai tên lửa và màn hình chập chờn.

var shocks := 0

var _storm := Storm.new()
var _arcs: Array[MeshInstance3D] = []
var _arc_mat := StandardMaterial3D.new()
var _beat := 0.0
var _numb := 0.0
var _dead := false


func begin() -> void:
	_storm.gap = Vector2(1.6, 3.4) / (1.0 + 0.5 * Rules.crowd())
	_storm.near = Vector2(0.04, 0.42)
	_storm.tint = Color(2.2, 1.5, 3.4)
	_storm.power = 0.45
	_storm.struck.connect(_on_struck)
	planet.add_child(_storm)
	_arc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_arc_mat.albedo_color = Color(1.1, 1.5, 3.2)
	for i in 9:
		var arc := MeshInstance3D.new()
		arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arc.top_level = true
		add_child(arc)
		_arcs.append(arc)


func _exit_tree() -> void:
	if is_instance_valid(_storm):
		_storm.queue_free()


func _on_struck(at: Vector3) -> void:
	var far := p.global_position.distance_to(at)
	d.jolt(0.7 * smoothstep(60.0, 8.0, far))
	if far < 13.0 and _numb <= 0.0 and d.level > 0.5 and d.hit(1.2, Vector3.ZERO):
		shocks += 1
		Sound.play("shock")
		d.harm(15.0, "sét đánh")
		_numb = 12.0
		d.fx.say("Tê liệt!", "Sét đánh sát bên", 1.8)


func run(delta: float, level: float, active: bool) -> void:
	_numb -= delta
	_beat -= delta
	if _beat <= 0.0:
		_beat = rng.randf_range(0.10, 0.20)
		_dead = active and rng.randf() < 0.45
		for arc in _arcs:
			arc.visible = rng.randf() < level * 0.8 and d.near > 0.5
			if arc.visible:
				arc.mesh = _spark()
				if rng.randf() < 0.12:
					Sound.at("zap", p.global_position + TerrainShape.random_dir(rng) * 12.0, -8.0)
		# Chỉ số trên màn hình nhảy lung tung.
		var jump := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 7.0 * level * d.near * Settings.motion()
		game.hud.offset = jump if rng.randf() < 0.5 else Vector2.ZERO
	# Đai tên lửa mất điện từng quãng ngắn, xen kẽ những quãng còn lên được.
	p.jet_broken = active and d.touch > 0.5 and level > 0.5 and fposmod(time, 3.4) < 1.5
	p.slow = 1.0 - 0.12 * level * d.touch
	var surge := 0.55 + 0.45 * float(_dead)
	d.screen("tear", level * surge)
	game.hud.minimap.signal_lost = 0.7 * level * d.near * surge
	game.sky.mist = 0.008 * level * d.near
	game.sky.mist_color = Color("5a4a86")
	game.sky.cover = 0.45 * level * d.near
	game.sky.gloom = 0.30 * level * d.near


func _spark() -> Mesh:
	var a := ground_at(rng.randf() * TAU, rng.randf_range(3.0, 24.0))
	var b := beside(a.normalized(), rng.randf() * TAU, rng.randf_range(2.0, 5.0))
	var up := a.normalized()
	var lp := LowPoly.new(rng.randi())
	var pts: Array = []
	for i in 8:
		var k := i / 7.0
		pts.append(a.lerp(b, k) + up * (0.2 + sin(k * PI) * 1.6) + TerrainShape.random_dir(rng) * 0.35 * float(i % 7 > 0))
	lp.tube(pts, 0.05, 0.03, 3, "ffffff")
	return lp.mesh(_arc_mat)
