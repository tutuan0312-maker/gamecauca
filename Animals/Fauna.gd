class_name Fauna
extends Node3D
## Động vật của một hành tinh. Thú hiền đi theo đàn; thú dữ săn người chơi, không đánh lại được:
## chạy xa, bay lên hoặc uống thuốc che giấu. Dựng cùng hành tinh, sống dậy khi có `game`.

const FLEE := "Không đánh lại được. Chạy xa, bay lên hoặc uống thuốc che giấu (giữ ~)"

## walk/run: tốc độ. shy: tới gần chừng này mét thì sợ. low/high: chỉ ở vùng cao trong khoảng này. groups x herd: số đàn, số con.
## Thú dữ: sight: nhìn thấy từ xa bao nhiêu. reach: tới gần thế này thì ra đòn. hurt: sát thương. near: vào gần thế này thì dùng đòn gần. tip: cách thoát, nói lúc bị phát hiện.
## moves: ba đòn, xem Hunter._pick(). share: phần của hurt. reach: tầm đánh, bán kính vòng hoặc dải dài nhất. wide: nửa bề ngang của dải. half: nửa góc quạt.
## stop: vồ thì dừng cách mồi bao xa. burn: vệt lửa để lại mấy giây. scar: vết hiện trên màn hình.
const KINDS := {
	"sheep": {planet = "goc", name = "Cừu mây", groups = 9, herd = Vector2i(3, 6), walk = 1.0, run = 5.5, shy = 5.0, turn = 4.0, low = 1.7, high = 12.0, size = 1.15, step = 4.2},
	"butterfly": {planet = "goc", name = "Bướm", groups = 16, herd = Vector2i(5, 8), walk = 1.0, run = 1.0, shy = 0.0, turn = 5.0, low = 1.7, high = 12.0, wide = 7.0, size = 1.5, seen = 55.0},
	"camel": {planet = "cat", name = "Lạc đà", groups = 7, herd = Vector2i(2, 4), walk = 1.3, run = 6.0, shy = 0.0, turn = 1.6, low = 0.8, high = 9.0, wide = 14.0, size = 1.15, step = 1.7, seen = 220.0},
	"penguin": {planet = "bang", name = "Cánh cụt", groups = 10, herd = Vector2i(5, 9), walk = 0.9, run = 6.5, shy = 4.0, turn = 4.0, low = -9.0, high = 5.0, size = 1.25, step = 7.0},
	"crow": {planet = "bun", name = "Quạ", groups = 11, herd = Vector2i(4, 7), walk = 0.7, run = 11.0, shy = 9.0, turn = 5.0, low = 0.4, high = 10.0, size = 1.35, lean = 0.2},
	"scorpion": {planet = "cat", name = "Bọ cạp", hunters = 9, walk = 1.4, run = 7.4, shy = 0.0, turn = 3.0, low = 0.6, high = 12.0, size = 1.25, step = 3.2,
		sight = 23.0, reach = 5.0, near = 3.0, hurt = 18.0, tip = FLEE, moves = {
			"pinch": {share = 1.0, reach = 3.5, half = 0.75, why = "bị bọ cạp kẹp", scar = "bite"},
			"sting": {share = 1.0, reach = 2.7, stop = 1.9, poison = 4.0, why = "bị bọ cạp chích", scar = ""},
			"whirl": {share = 1.0, reach = 3.6, why = "bị bọ cạp quét đuôi", scar = ""},
		}},
	"bear": {planet = "bang", name = "Gấu trắng", hunters = 8, walk = 1.5, run = 7.8, shy = 0.0, turn = 2.4, low = -9.0, high = 14.0, size = 1.2, step = 2.0,
		sight = 26.0, reach = 9.0, near = 3.3, hurt = 30.0, tip = FLEE, moves = {
			"claw": {share = 0.5, twice = true, reach = 3.6, half = 0.85, why = "bị gấu trắng cào", scar = "claw"},
			"pounce": {share = 1.0, reach = 3.0, stop = 1.1, why = "bị gấu trắng vồ", scar = "claw"},
			"slam": {share = 1.0, reach = 3.6, why = "bị gấu trắng đập", scar = ""},
		}},
	"shark": {planet = "nuoc", name = "Cá mập", hunters = 12, walk = 3.0, run = 9.0, shy = 0.0, turn = 1.8, low = -99.0, high = -3.0, size = 1.15, step = 2.0, wide = 26.0,
		sight = 30.0, reach = 12.0, near = 5.0, hurt = 25.0, tip = "Đứng xa mép nước, bay lên hoặc uống thuốc che giấu (giữ ~)", water = true, moves = {
			"ram": {share = 1.0, reach = 7.5, wide = 1.5, why = "bị cá mập húc", scar = ""},
			"leap": {share = 1.0, reach = 2.6, why = "bị cá mập đớp", scar = "bite"},
			"circle": {share = 1.0, reach = 13.0, wide = 1.5, why = "bị cá mập lao vào đớp", scar = "bite"},
		}},
	"croc": {planet = "bun", name = "Cá sấu", hunters = 9, walk = 0.7, run = 8.4, shy = 0.0, turn = 2.6, low = 0.3, high = 6.0, size = 1.15, step = 3.0,
		sight = 4.5, hear = 21.0, reach = 7.5, near = 3.3, hurt = 28.0, tip = FLEE, moves = {
			"bite": {share = 1.0, reach = 3.6, half = 0.7, why = "bị cá sấu đớp", scar = "bite"},
			"lunge": {share = 1.0, reach = 10.0, wide = 1.4, why = "bị cá sấu lao tới đớp", scar = "bite"},
			"tail": {share = 1.0, reach = 3.6, half = PI * 0.5, why = "bị cá sấu quất đuôi", scar = ""},
		}},
	"lizard": {planet = "lua", name = "Thằn lằn magma", hunters = 11, walk = 1.3, run = 6.0, shy = 0.0, turn = 2.4, low = 0.6, high = 16.0, size = 1.3, step = 3.0,
		sight = 27.0, reach = 17.0, near = 3.3, hurt = 20.0, tip = FLEE, moves = {
			"bite": {share = 1.0, reach = 3.5, half = 0.7, why = "bị thằn lằn magma cắn", scar = "bite"},
			"spit": {share = 1.0, reach = 2.9, why = "bị thằn lằn magma khạc lửa", scar = ""},
			"tail": {share = 0.75, reach = 3.7, half = PI * 0.5, burn = 3.0, why = "bị thằn lằn magma quất đuôi", scar = ""},
		}},
	"guard": {planet = "tau", name = "Robot gác", hunters = 11, walk = 1.8, run = 6.6, shy = 0.0, turn = 2.6, low = 0.6, high = 40.0, size = 1.0, step = 1.0, lean = 0.0,
		sight = 28.0, reach = 16.0, near = 3.4, hurt = 18.0, jam = 3.0, tip = "Nấp sau tấm vỏ tàu, chạy xa hoặc uống thuốc che giấu (giữ ~)", moves = {
			"shock": {share = 1.0, reach = 3.6, why = "bị robot gác giật điện", scar = ""},
			"beam": {share = 1.0, reach = 2.2, why = "bị robot gác bắn", scar = ""},
			"sweep": {share = 1.0, reach = 10.0, wide = 1.3, why = "bị tia của robot gác quét trúng", scar = ""},
		}},
}
const REST := 2.2        ## vừa trúng đòn thì được tha chừng này giây
const GUARDS: Array[float] = [0.9, 3.0, 5.1]  ## cá sấu canh hồ riêng ở Mudgrave đứng ở những góc nào, tính từ biển báo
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
var guards: Array[Hunter] = []  ## cá sấu canh hồ
var dust := Puffs.new()
var fire: Puffs           ## lửa của thằn lằn magma, chỉ có ở hành tinh Lửa

var _rng := RandomNumberGenerator.new()
var _told := {}           ## loài -> lần cuối báo tên
var _rest := 0.0          ## người chơi ngồi ghế nghỉ được bao lâu
var _poison := 0.0
var _bog := false         ## đã nhắc về cá sấu canh hồ trong lần tới này
var _jam := 0.0
var _flames: Array[Vector3] = []  ## vệt lửa còn đang cháy dưới đất
var _burning := 0.0
var _scorch := 0.0        ## vệt lửa này còn làm mất bao nhiêu máu, bén một lần là hết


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
	if planet.planet_id == "bun":
		_guard_pool()
	if planet.planet_id == "lua":
		fire = Puffs.new()
		add_child(fire)
		fire.setup(90, Color("ff8a3a"), 1.6)
	if planet.planet_id == "nuoc":
		for i in 3:
			var whale := Whale.new()
			add_child(whale)
			whale.setup(self, planet.shape.turtles[i].dir, 98.0, i)
			animals.append(whale)


## Ba con cá sấu thật nằm quanh hồ câu riêng, chỗ mà fits() vốn để trống.
func _guard_pool() -> void:
	var pool := planet.shape.pool
	var way := (planet.spawn_dir - pool * planet.spawn_dir.dot(pool)).normalized()
	for a in GUARDS:
		for i in 12:
			var at := (pool + way.rotated(pool, a + 0.05 * i) * (TerrainShape.POOL + 3.0) / planet.radius).normalized()
			if planet.shape.liquid_depth(at) < 0.1:
				var one: Hunter = add("croc", at)
				one.guard = true
				guards.append(one)
				break


## Đang câu ở hồ có cá sấu canh.
func bog_fishing() -> bool:
	var fishing := game.player.fishing
	return fishing.busy() and fishing._spot.get("zone", "") == "pool"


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
	if planet.planet_id == "bun":
		_warn_bog()
	dust.step(delta, lerpf(0.22, 1.0, game.sky.day))
	if fire:
		_blaze(delta)
	# Nọc bọ cạp làm chậm chân, tia của robot làm đai tên lửa chập chờn.
	_poison = maxf(_poison - delta, 0.0)
	_jam = maxf(_jam - delta, 0.0)
	if _poison > 0.0:
		game.player.slow = minf(game.player.slow, 0.62)
	if _jam > 0.0:
		game.player.jet_broken = true


## Đuôi thằn lằn magma quét qua thì để lại một vệt lửa hình vòng cung.
func burn(at: Vector3, way: Vector3, move: Dictionary) -> void:
	var up := at.normalized()
	_flames.clear()
	for i in 7:
		var d := (at + way.rotated(up, lerpf(-1.3, 1.3, i / 6.0)) * 2.8).normalized()
		_flames.append(d * planet.floor_radius(d))
	_burning = move.burn
	_scorch = KINDS.lizard.hurt * (1.0 - float(move.share))


func _blaze(delta: float) -> void:
	_burning = maxf(_burning - delta, 0.0)
	fire.step(delta, 1.0)
	if _burning <= 0.0:
		return
	Sound.keep("fire", minf(_burning, 1.0), 1.1, _flames[3])
	for at in _flames:
		if _rng.randf() < delta * 14.0:
			fire.emit(at + at.normalized() * 0.2, at.normalized() * _rng.randf_range(0.8, 2.2), _rng.randf_range(0.5, 1.0), 0.6)
		if _scorch > 0.0 and grace < REST - 0.8 and prey() and game.player.global_position.distance_to(at) < 1.1:
			game.vitals.hurt(_scorch, "bén vệt lửa của thằn lằn magma")
			_scorch = 0.0


## Tới gần hồ cá sấu thì nhắc một lần, đi xa rồi quay lại mới nhắc nữa.
func _warn_bog() -> void:
	var gap := game.player.global_position.distance_to(planet.shape.pool * planet.radius)
	if gap > TerrainShape.POOL + 45.0:
		_bog = false
	elif gap < TerrainShape.POOL + 12.0 and not _bog and noticed() and not game.calm_beasts:
		_bog = true
		game.events.fx.say("CÁ SẤU CANH HỒ", "Nghe tiếng quăng câu là chúng bò tới. Uống thuốc che giấu (giữ ~) rồi hãy câu", 6.0)


## Ngồi ghế nghỉ một lúc thì các đàn thú hiền ở quanh đó tò mò lại gần.
func _gather(delta: float) -> void:
	var p := game.player
	_rest = _rest + delta if p.chair.used or p.perch.used else 0.0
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


## Thú dữ được phép săn lúc này không. Trong làng và trong nhà thì không. Đang chờ cá thì vẫn bị đánh; chỉ lúc giằng co và vài giây sau đó là được để yên.
func prey() -> bool:
	var p := game.player
	return noticed() and not game.calm_beasts and not p.in_space() and not p.fishing.sheltered() and not game.safe_place()


## Người chơi trúng đòn của thú. Trả về false nếu lúc này không đánh được.
func strike(info: Dictionary, kick: Vector3, move: Dictionary) -> bool:
	if not prey():
		return false
	var p := game.player
	var why: String = move.why
	if p.fishing.busy():
		p.fishing.interrupt("%s, tuột mất dây" % (why.left(1).to_upper() + why.substr(1)))
	hits += 1
	grace = REST
	game.events.jolt(0.8)
	game.events.hit(0.2 if move.get("twice", false) else 0.45, kick)
	game.vitals.hurt(info.hurt * float(move.share), why)
	if move.scar != "" and not game.vitals.god:
		game.events.fx.scar(move.scar)
	if move.has("poison") and not game.vitals.god:
		_poison = move.poison * (1.0 - p.ward())
		Sound.play("poison")
		p.say("Trúng nọc, chân bạn nặng trĩu")
	if info.has("jam") and not game.vitals.god:
		_jam = info.jam * (1.0 - p.ward())
		Sound.play("shock")
		p.say("Đai tên lửa bị nhiễu điện")
	return true


## Lần đầu bị một loài phát hiện thì báo tên và cách thoát.
func shout(info: Dictionary) -> void:
	if clock - _told.get(info.name, -99.0) < 75.0:
		return
	_told[info.name] = clock
	game.events.fx.say(info.name.to_upper() + "!", info.tip, 5.0)
