class_name WorldEvent
extends Node3D
## Khung chung của một sự kiện. EventDirector gọi begin() lúc báo trước, rồi run() mỗi khung hình.

var d: EventDirector
var game: SolarSystem
var p: Player
var planet: Planet
var rng := RandomNumberGenerator.new()
var time := 0.0     ## đã diễn ra bao lâu, tính cả lúc báo trước
var over := false   ## đặt true để kết thúc sớm


func setup(director: EventDirector) -> void:
	d = director
	game = d.game
	p = game.player
	planet = game.planet
	rng.randomize()
	name = "Event"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	begin()


func begin() -> void:
	pass


## level: 0..1, độ mạnh hiện tại. active: đã qua lúc báo trước.
func run(_delta: float, _level: float, _active: bool) -> void:
	pass


## Độ sáng ban ngày tại chỗ người chơi, cho khói và hạt.
func light() -> float:
	return lerpf(0.22, 1.0, game.sky.day)


## Điểm trên mặt đất cách người chơi `far` mét theo góc `a`.
func ground_at(a: float, far: float) -> Vector3:
	return beside(p.global_position.normalized(), a, far)


func beside(dir: Vector3, a: float, far: float) -> Vector3:
	var side := dir.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(dir, a)
	return on_ground((dir + side * far / planet.radius).normalized())


func on_ground(dir: Vector3) -> Vector3:
	return dir * planet.floor_radius(dir)


## Dò đúng mặt đất thật bằng tia, vì vách và bậc đá lệch chút ít so với công thức độ cao.
func snap(at: Vector3) -> Vector3:
	var up := at.normalized()
	var ray := PhysicsRayQueryParameters3D.create(at + up * 7.0, at - up * 9.0, 1, [p.get_rid()])
	var hit := p.get_world_3d().direct_space_state.intersect_ray(ray)
	var ground: Vector3 = hit.position if hit else at
	return up * maxf(ground.length(), planet.radius + planet.shape.liquid_level(up))


## Dải tròn ôm sát mặt đất.
func ring(center: Vector3, inner: float, outer: float, lift := 0.12) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector3] = []
	for i in 37:
		for r: float in [inner, outer]:
			var g := snap(beside(center.normalized(), TAU * i / 36.0, r))
			pts.append(g + g.normalized() * lift)
	for i in 36:
		for k: int in [0, 1, 2, 1, 3, 2]:
			st.add_vertex(pts[i * 2 + k])
	return st.commit()


func stand(at: Vector3, yaw := 0.0) -> Transform3D:
	var up := at.normalized()
	var f := up.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(up, yaw)
	return Transform3D(Basis.looking_at(f, up), at)


func solid(glow := 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	if glow > 0.0:
		mat.set_shader_parameter("glow_color", Color("ff7a2a"))
		mat.set_shader_parameter("glow_energy", glow)
	return mat
