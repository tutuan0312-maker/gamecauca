class_name Fauna
extends Node3D
## Động vật của một hành tinh. Thú hiền đi theo đàn; thú dữ săn người chơi, không đánh lại được:
## chạy khỏi vòng đỏ, bay lên hoặc uống thuốc che giấu. Dựng cùng hành tinh, sống dậy khi có `game`.

## walk/run: tốc độ. shy: tới gần chừng này mét thì sợ. low/high: chỉ ở vùng cao trong khoảng này. groups x herd: số đàn, số con.
## Thú dữ: sight: nhìn thấy từ xa bao nhiêu. reach: tới gần thế này thì ra đòn. mark: bán kính vòng đỏ. hurt: sát thương.
const KINDS := {
	"sheep": {planet = "goc", name = "Cừu mây", groups = 9, herd = Vector2i(3, 6), walk = 1.0, run = 5.5, shy = 5.0, turn = 4.0, low = 1.7, high = 12.0, size = 1.15, step = 4.2},
	"butterfly": {planet = "goc", name = "Bướm", groups = 16, herd = Vector2i(5, 8), walk = 1.0, run = 1.0, shy = 0.0, turn = 5.0, low = 1.7, high = 12.0, wide = 7.0, size = 1.5, seen = 55.0},
	"camel": {planet = "cat", name = "Lạc đà", groups = 7, herd = Vector2i(2, 4), walk = 1.3, run = 6.0, shy = 0.0, turn = 1.6, low = 0.8, high = 9.0, wide = 14.0, size = 1.15, step = 1.7, seen = 220.0},
	"penguin": {planet = "bang", name = "Cánh cụt", groups = 10, herd = Vector2i(5, 9), walk = 0.9, run = 6.5, shy = 4.0, turn = 4.0, low = -9.0, high = 5.0, size = 1.25, step = 7.0},
	"crow": {planet = "bun", name = "Quạ", groups = 11, herd = Vector2i(4, 7), walk = 0.7, run = 11.0, shy = 9.0, turn = 5.0, low = 0.4, high = 10.0, size = 1.35, lean = 0.2},
	"scorpion": {planet = "cat", name = "Bọ cạp", hunters = 9, walk = 1.4, run = 7.4, shy = 0.0, turn = 3.0, low = 0.6, high = 12.0, size = 1.25, step = 3.2,
		sight = 23.0, reach = 5.0, mark = 2.7, hurt = 18.0, why = "bị bọ cạp chích", style = "pounce", poison = 4.0},
	"bear": {planet = "bang", name = "Gấu trắng", hunters = 8, walk = 1.5, run = 7.8, shy = 0.0, turn = 2.4, low = -9.0, high = 14.0, size = 1.2, step = 2.0,
		sight = 26.0, reach = 8.0, mark = 3.0, hurt = 30.0, why = "bị gấu trắng vồ", style = "pounce"},
	"shark": {planet = "nuoc", name = "Cá mập", hunters = 12, walk = 3.0, run = 9.0, shy = 0.0, turn = 1.8, low = -99.0, high = -3.0, size = 1.15, step = 2.0, wide = 26.0,
		sight = 30.0, reach = 12.0, mark = 2.6, hurt = 25.0, why = "bị cá mập đớp", style = "leap", water = true},
	"croc": {planet = "bun", name = "Cá sấu", hunters = 9, walk = 0.7, run = 8.4, shy = 0.0, turn = 2.6, low = 0.3, high = 6.0, size = 1.15, step = 3.0,
		sight = 4.5, hear = 21.0, reach = 5.0, mark = 2.6, hurt = 28.0, why = "bị cá sấu đớp", style = "pounce"},
	"lizard": {planet = "lua", name = "Thằn lằn magma", hunters = 11, walk = 1.3, run = 6.0, shy = 0.0, turn = 2.4, low = 0.6, high = 16.0, size = 1.3, step = 3.0,
		sight = 27.0, reach = 17.0, mark = 2.9, hurt = 20.0, why = "bị thằn lằn magma khạc lửa", style = "spit"},
	"guard": {planet = "tau", name = "Robot gác", hunters = 11, walk = 1.8, run = 6.6, shy = 0.0, turn = 2.6, low = 0.6, high = 40.0, size = 1.0, step = 1.0, lean = 0.0,
		sight = 28.0, reach = 16.0, mark = 2.2, hurt = 18.0, why = "bị robot gác bắn", style = "beam"},
}
const REST := 2.2        ## vừa trúng đòn thì được tha chừng này giây
const FIRST_NEAR := 30.0 ## đàn thú hiền đầu tiên ở gần chỗ xuất phát

var planet: Planet
var game: SolarSystem
var eye := Vector3.ZERO   ## vị trí camera
var clock := 0.0
var grace := 0.0          ## còn bao lâu thú dữ chưa được ra đòn tiếp
var aiming := 0           ## bao nhiêu con đang vận đòn
var hits := 0
var noise := 0.0          ## vừa có tiếng động lớn (giẫm cành khô), cá sấu nghe thấy
var animals: Array[Node3D] = []
var dust := Puffs.new()

var _rng := RandomNumberGenerator.new()
var _told := {}           ## loài -> lần cuối báo tên
var _rest := 0.0          ## người chơi ngồi ghế nghỉ được bao lâu
var _poison := 0.0
var _jam := 0.0


func build(p_planet: Planet) -> void:
	planet = p_planet
	_rng.seed = PlanetData.seed_of(planet.data) + 70
	process_priority = 4
	add_child(dust)
	dust.setup(80, Color(Color(FishCatalog.planet(planet.planet_id).splash) if planet.planet_id in ["nuoc", "bang", "lua"] else Color(planet.data.low).lightened(0.15), 0.6))
	for kind: String in KINDS:
		var info: Dictionary = KINDS[kind]
		if info.planet != planet.planet_id:
			continue
		if info.has("hunters"):
			_place_hunters(kind, info)
		else:
			_place_herds(kind, info)
	if planet.planet_id == "nuoc":
		for i in 3:
			var whale := Whale.new()
			add_child(whale)
			whale.setup(self, planet.shape.turtles[i].dir, 98.0, i)
			animals.append(whale)


func _place_herds(kind: String, info: Dictionary) -> void:
	for g in info.groups:
		var at := _find(info, planet.spawn_dir if g < 2 else Vector3.ZERO, FIRST_NEAR + g * 14.0, 0.0)
		if at == Vector3.ZERO:
			continue
		var herd := {at = at}
		for i in _rng.randi_range(info.herd.x, info.herd.y):
			for tries in 8:
				var d := beside(at, _rng.randf() * TAU, _rng.randf_range(0.5, info.get("wide", 8.0)))
				if fits(d, info):
					add(kind, d, herd)
					break


func _place_hunters(kind: String, info: Dictionary) -> void:
	var taken: Array[Vector3] = []
	for i in info.hunters * 3:
		var at := _find(info, Vector3.ZERO, 0.0, 75.0)
		if taken.size() < info.hunters and at != Vector3.ZERO and taken.all(func(o: Vector3) -> bool: return o.distance_to(at) * planet.radius > 48.0):
			taken.append(at)
			add(kind, at)


func add(kind: String, at: Vector3, herd := {}) -> Animal:
	var one: Animal = Hunter.new() if KINDS[kind].has("sight") else Flyer.new() if kind in ["crow", "butterfly"] else Animal.new()
	add_child(one)
	if herd.is_empty():
		herd = {at = at}
	one.setup(self, kind, at, herd)
	animals.append(one)
	return one


## Tìm một chỗ hợp: gần `near` khoảng `far` mét, hoặc bất kỳ nơi nào cách chỗ xuất phát ít nhất `apart` mét.
func _find(info: Dictionary, near: Vector3, far: float, apart: float) -> Vector3:
	for i in 160:
		var d := beside(near, _rng.randf() * TAU, far + i * 0.3) if near != Vector3.ZERO else TerrainShape.random_dir(_rng)
		if fits(d, info) and d.distance_to(planet.spawn_dir) * planet.radius > apart:
			return d
	return Vector3.ZERO


func fits(d: Vector3, info: Dictionary) -> bool:
	var h := planet.shape.height(d)
	if h < info.low or h > info.high or planet.shape.reserved(d, 14.0) or planet.near_shop(d, 5.0):
		return false
	if info.has("water"):
		return planet.shape.pad_at(d).is_empty()
	return planet.shape.liquid_depth(d) < 0.1 and planet.shape.normal(d).dot(d) > 0.86


## Hướng cách `d` chừng `far` mét theo góc `a`.
func beside(d: Vector3, a: float, far: float) -> Vector3:
	return (d + d.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(d, a) * far / planet.radius).normalized()


func _process(delta: float) -> void:
	if game == null:
		return
	clock += delta
	grace = maxf(grace - delta, 0.0)
	noise = maxf(noise - delta, 0.0)
	eye = game.player.camera.global_position
	_gather(delta)
	dust.step(delta, lerpf(0.22, 1.0, game.sky.day))
	# Nọc bọ cạp làm chậm chân, tia của robot làm đai tên lửa chập chờn.
	_poison = maxf(_poison - delta, 0.0)
	_jam = maxf(_jam - delta, 0.0)
	if _poison > 0.0:
		game.player.slow = minf(game.player.slow, 0.62)
	if _jam > 0.0:
		game.player.jet_broken = true


## Ngồi ghế nghỉ một lúc thì các đàn thú hiền ở quanh đó tò mò lại gần.
func _gather(delta: float) -> void:
	var p := game.player
	_rest = _rest + delta if p.chair.used else 0.0
	if _rest < 5.0:
		return
	_rest = 0.0
	var here := p.global_position.normalized()
	for one in animals:
		if one is Animal and not one is Hunter and not one.herd.is_empty() and one.dir.distance_to(here) * planet.radius < 55.0:
			one.herd.at = here


## Thú có để ý thấy người chơi không (đang tàng hình hoặc ngồi trong tàu thì không).
func noticed() -> bool:
	return game.vitals.cloak <= 0.0 and not game.vitals.safe() and not game.vitals.dead


## Thú dữ được phép săn lúc này không. Đang giằng co với cá thì được để yên.
func prey() -> bool:
	var p := game.player
	return noticed() and not game.calm_beasts and not p.in_space() and p.fishing.state not in [Fishing.State.BITE, Fishing.State.REEL, Fishing.State.SHOW]


## Người chơi trúng đòn của thú. Trả về false nếu lúc này không đánh được.
func strike(info: Dictionary, kick: Vector3) -> bool:
	if not prey():
		return false
	var p := game.player
	if p.fishing.busy():
		p.fishing.cancel()  # đang chờ cá mà bị đánh thì tuột cần
	hits += 1
	grace = REST
	game.events.jolt(0.8)
	game.events.hit(0.45, kick)
	game.vitals.hurt(info.hurt, info.why)
	if info.has("poison") and not game.vitals.god:
		_poison = info.poison * (1.0 - p.ward())
		Sound.play("poison")
		p.say("Trúng nọc, chân bạn nặng trĩu")
	if info.style == "beam" and not game.vitals.god:
		_jam = 3.0 * (1.0 - p.ward())
		Sound.play("shock")
		p.say("Đai tên lửa bị nhiễu điện")
	return true


## Lần đầu bị một loài phát hiện thì báo tên và cách thoát.
func shout(info: Dictionary) -> void:
	if clock - _told.get(info.name, -99.0) < 75.0:
		return
	_told[info.name] = clock
	game.events.fx.say(info.name.to_upper() + "!", {
		"pounce": "Không đánh lại được. Chạy khỏi vòng đỏ, bay lên hoặc bấm X để tàng hình",
		"leap": "Nó nhảy lên từ dưới nước. Rời khỏi vòng đỏ, đứng xa mép nước",
		"spit": "Nó khạc lửa vào vòng đỏ. Chạy ngang để né, hoặc bấm X để tàng hình",
		"beam": "Nó ngắm rồi mới bắn. Nấp sau tấm vỏ tàu, hoặc bấm X để tàng hình"}[info.style], 5.0)
