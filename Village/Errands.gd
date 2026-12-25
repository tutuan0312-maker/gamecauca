class_name Errands
extends Node3D
## Việc dân làng nhờ: nhận, theo dõi, nhặt đồ, giao hàng, trả thưởng. Mỗi lúc chỉ nhận một việc, bỏ lúc nào cũng được.
## Bảng việc ở VillageData.JOBS, tiến độ nằm trong Progress.quest: {id, n, left: các món chưa nhặt, base: số đếm lúc nhận}.

const EXTRA := 3         ## rải dư mấy món cho đỡ phải mò từng cái
const PICK := 1.9
const CLEAR := 0.055     ## con vật phải cao ít nhất chừng này phần khung ảnh
## Những thứ dân làng nhờ chụp: cao bao nhiêu mét, tên gọi. Cực quang tính riêng, xem _sees_aurora().
const SHOTS := {"sheep": [1.3, "Cừu mây"], "bear": [1.9, "Gấu trắng"], "worm": [9.0, "Sâu cát"], "croc": [0.9, "Cá sấu"], "guard": [1.5, "Robot gác"],
	"lizard": [1.1, "Thằn lằn magma"], "whale": [4.0, "Cá voi"], "shark": [1.4, "Cá mập"]}
const THINGS := {"wool": "Búi len", "shard": "Mảnh băng sáng", "shard_pot": "Mảnh gốm", "glowcap": "Nấm sáng", "part": "Linh kiện", "coal": "Than hồng", "pearl": "Ngọc trai"}

var game: SolarSystem

var _items := {}         ## số thứ tự -> hình món đồ đang nằm ngoài đồng
var _laid := ""          ## việc và hành tinh mà _items thuộc về
var _tick := 0.0
var _home := ""
var _signs := {}
var _turn := {}          ## id dân làng -> câu chuyện tiếp theo là câu nào
var _was_ready := false


func setup(p_game: SolarSystem) -> void:
	game = p_game
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	game.player.fishing.caught.connect(_on_fish)
	# File lưu bị lệch (gói hàng mất, bảng việc đã đổi) thì bỏ việc cho sạch.
	if not Progress.quest.is_empty() and (job().is_empty() or job().kind == "deliver" and not _holding() and not Progress.drop.get("parcel", false)):
		Progress.quest = {}
	if job().get("kind", "") != "deliver" and _holding():
		Progress.items.erase(VillageData.PARCEL)
		Progress.tidy()
	_was_ready = ready()


## Việc đang nhận, {} nếu đang rảnh.
func job() -> Dictionary:
	return VillageData.JOBS.get(Progress.quest.get("id", ""), {})


func need() -> int:
	return int(job().get("n", 1))


func _holding() -> bool:
	return Progress.count(VillageData.PARCEL) > 0


## Đã làm xong, chỉ còn quay lại báo. Việc giao hàng thì trả thưởng luôn ở chỗ người nhận.
func ready() -> bool:
	var j := job()
	return not j.is_empty() and j.kind != "deliver" and int(Progress.quest.get("n", 0)) >= need()


func _process(delta: float) -> void:
	if game == null:
		return
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.4
		_watch()
	_pick_up()


func _watch() -> void:
	_signs.clear()
	var j := job()
	if j.is_empty():
		_clear_items()
		return
	match j.kind:
		"zone": _set_n(int(Progress.zones.get(j.planet, 0)) - int(Progress.quest.get("base", 0)))
		"ride": _set_n(int(Progress.tally.get("ride_" + j.planet, 0)) - int(Progress.quest.get("base", 0)))
		"gather": _lay(j)
	if ready() != _was_ready:
		_was_ready = ready()
		if _was_ready:
			_aim(true)
	if _home != game.planet.planet_id:
		_home = game.planet.planet_id
		_aim(Progress.goal.is_empty())
	elif Progress.goal.get("job", false):
		_aim()


func _set_n(n: int) -> void:
	n = clampi(n, 0, need())
	if n == int(Progress.quest.get("n", 0)):
		return
	Progress.quest.n = n
	Progress.save_game()
	if ready():
		Sound.play("win_small")
		game.player.say("Xong việc rồi! Quay lại gặp %s để nhận quà" % VillageData.FOLK[job().by].name)


# ---------------------------------------------------------------- nói chuyện

## Dấu trên đầu một người: "!" là có việc muốn nhờ, "?" là tới nhận quà được rồi.
func sign_of(id: String) -> String:
	if not _signs.has(id):
		_signs[id] = _sign(id)
	return _signs[id]


func _sign(id: String) -> String:
	var j := job()
	if j.is_empty():
		return "!" if offer(id) != "" else ""
	if j.kind == "deliver":
		return "?" if j.to == id and _holding() else ""
	return "?" if j.by == id and ready() else ""


## Việc người này sẽ nhờ lúc này, "" nếu không có. Việc nào đang không làm được thì để sau.
func offer(id: String) -> String:
	if not VillageData.FOLK[id].get("job", false) or not job().is_empty():
		return ""
	return VillageData.next_job(id, func(j: Dictionary) -> bool:
		if j.kind == "zone":
			return game.planet.zone.rest() <= 0.0
		return j.kind != "ride" or Progress.glove and game.ride.at != Vector3.ZERO)


## Bắt chuyện với một người. Trả về {pages, ask: id việc đang mời, drop: có thể bỏ việc}.
func talk(id: String) -> Dictionary:
	var j := job()
	var who: Dictionary = VillageData.FOLK[id]
	if sign_of(id) == "?":
		return {pages = _finish(id)}
	if j.get("by", "") == id:
		return {pages = [j.wait], drop = true}
	var ask := offer(id)
	if ask != "":
		var pages: Array[String] = []
		if Progress.friends.get(who.home, 0) == 0 and not _turn.has(id):
			pages.append(_chat(id))  # lần đầu gặp thì chào trước đã
		pages.append(VillageData.JOBS[ask].ask)
		return {pages = pages, ask = ask}
	return {pages = [_chat(id)]}


## Chuyện trò: câu của độ thân cao nhất trước, rồi lần lượt các câu cũ hơn.
func _chat(id: String) -> String:
	var says: Array = VillageData.FOLK[id].says
	var pool: Array[String] = []
	for i in range(mini(VillageData.level(VillageData.FOLK[id].home), says.size() - 1), -1, -1):
		pool.append_array(says[i])
	var n := int(_turn.get(id, 0))
	_turn[id] = n + 1
	return pool[n % pool.size()]


## Nhận việc. Trả về lý do nếu không nhận được.
func accept(id: String) -> String:
	var j: Dictionary = VillageData.JOBS[id]
	if not job().is_empty():
		return "Bạn đang nhận một việc rồi"
	if j.kind == "deliver" and Progress.room(VillageData.PARCEL) == 0:
		return "Túi đầy, không còn ô nào cho gói hàng. Dọn một ô rồi quay lại"
	Progress.quest = {id = id, n = 0}
	match j.kind:
		"deliver": Progress.add(VillageData.PARCEL, 1)
		"gather": Progress.quest.left = range(need() + EXTRA)
		"zone": Progress.quest.base = int(Progress.zones.get(j.planet, 0))
		"ride": Progress.quest.base = int(Progress.tally.get("ride_" + j.planet, 0))
	_was_ready = false
	_changed(true)
	Sound.play("ui_wear")
	game.player.say("Đã nhận việc: %s" % j.title)
	return ""


## Bỏ việc đang làm, không mất gì.
func give_up(quiet := false) -> void:
	if job().is_empty():
		return
	Progress.quest = {}
	Progress.items.erase(VillageData.PARCEL)
	Progress.drop.erase("parcel")
	if Progress.drop.get("gems", {}).is_empty() and int(Progress.drop.get("gemi", 0)) == 0:
		Progress.drop = {}
	_changed(false)
	if not quiet:
		game.player.say("Đã bỏ việc. Lúc nào rảnh thì quay lại nhận việc khác")


func _finish(at: String) -> Array[String]:
	var id: String = Progress.quest.id
	var j := job()
	var home := VillageData.village_of(j)
	var was := VillageData.level(home)
	Progress.items.erase(VillageData.PARCEL)
	Progress.quest = {}
	Progress.gemi += int(j.gemi)
	Progress.done_jobs[id] = int(Progress.done_jobs.get(id, 0)) + 1
	Progress.friends[home] = int(Progress.friends.get(home, 0)) + 1
	Progress.rests[j.by] = Time.get_unix_time_from_system()
	Progress.tidy()
	var got: Array[String] = ["+%d gemi" % j.gemi]
	for what: String in j.get("gift", {}):
		var over := Progress.give(what, j.gift[what])
		got.append("+%d %s%s" % [j.gift[what], Rules.ITEMS[what].name.to_lower(), " (túi đầy nên đã vào rương ở Verdant)" if over > 0 else ""])
	_changed(false)
	Sound.play("ui_sell")
	Sound.play("win_small")
	game.player.say("   ·   ".join(got))
	var pages: Array[String] = [j.done]
	var now := VillageData.level(home)
	if now > was:
		_closer(home, now)
		if now == VillageData.LEVELS.size() - 1 and VillageData.FOLK[at].home == home:
			pages.append("À, còn cái này. Cả làng góp vào làm đấy. Đội thử đi, xem có vừa tai không.")
	return pages


## Thân hơn với một ngôi làng.
func _closer(home: String, now: int) -> void:
	var place: String = VillageData.PLACES[home].name
	var hint := "Dân làng có thêm chuyện để kể"
	if now == VillageData.LEVELS.size() - 1:
		hint = "Quà của làng: %s, đang nằm trong tủ đồ trên đảo mây. Trang Nồi cá kho có thêm một dòng" % Looks.item(VillageData.GIFTS[home]).name
	elif VillageData.JOBS.values().any(func(j: Dictionary) -> bool: return VillageData.village_of(j) == home and int(j.get("level", 0)) == now):
		hint += ", và vài việc mới muốn nhờ"
	game.events.fx.say("%s CỦA %s" % [VillageData.LEVEL_NAMES[now].to_upper(), place.to_upper()], hint, 6.5)


func _changed(fresh: bool) -> void:
	if Progress.goal.get("job", false):
		Progress.goal = {}
	_signs.clear()
	_clear_items()
	if fresh:
		_aim(true)
	Progress.save_game()
	Progress.changed.emit()


# ---------------------------------------------------------------- dòng việc và mũi chỉ

## Một dòng ngắn cho màn hình chơi.
func line() -> String:
	var j := job()
	if j.is_empty():
		return ""
	if ready():
		return "Xong việc, quay lại gặp %s%s" % [VillageData.FOLK[j.by].name, _abroad(VillageData.FOLK[j.by].home)]
	if j.kind == "deliver":
		return j.title + _abroad(VillageData.FOLK[j.to].home) if _holding() else "Gói hàng đang nằm trong túi rơi" + _abroad(Progress.drop.get("planet", _home))
	return "%s%s%s" % [j.title, "   %d / %d" % [Progress.quest.get("n", 0), need()] if need() > 1 else "", _abroad(where(j))]


## Việc này làm ở hành tinh nào.
static func where(j: Dictionary) -> String:
	return FishCatalog.fish(j.fish).planet if j.has("fish") else j.get("planet", j.get("home", VillageData.FOLK[j.by].home))


func _abroad(planet: String) -> String:
	return "" if planet == game.planet.planet_id else "  ·  ở %s" % FishCatalog.planet(planet).name


## Đặt mũi chỉ tới chỗ cần tới. Người chơi tự theo dõi chỗ khác thì để yên, trừ lúc việc vừa đổi (`force`).
func _aim(force := false) -> void:
	if not force and not Progress.goal.get("job", false):
		return
	var to := _target()
	if to.is_empty():
		if Progress.goal.get("job", false):
			Progress.goal = {}
		return
	var d: Vector3 = to.dir
	Progress.goal = {planet = game.planet.planet_id, name = to.name, at = [d.x, d.y, d.z], job = true}


## Chỗ cần tới ở hành tinh này: {name, dir}, {} nếu không có chỗ nào cụ thể.
func _target() -> Dictionary:
	var j := job()
	var planet := game.planet
	if j.is_empty():
		return {}
	if ready():
		return _person(j.by)
	match j.kind:
		"deliver":
			if not _holding():
				return {name = "Túi đồ bị rơi", dir = game.vitals.drop_point().normalized()} if game.vitals.drop_here() else {}
			return _person(j.to)
		"gather":
			var best := {}
			var least := INF
			for i: int in _items:
				var far: float = _items[i].global_position.distance_to(game.player.global_position)
				if far < least:
					least = far
					best = {name = THINGS[j.what], dir = _items[i].global_position.normalized()}
			return best
		"zone":
			return {name = "Khu khó: " + planet.zone.info.name, dir = planet.zone.center} if planet.planet_id == j.planet else {}
		"ride":
			return {name = "Cọc gọi %s" % game.ride.info.foe, dir = game.ride.at.normalized()} if planet.planet_id == j.planet and game.ride.at != Vector3.ZERO else {}
		"fish":
			if j.has("fish") and where(j) == planet.planet_id and FishCatalog.fish(j.fish) == FishCatalog.pool_fish(planet.planet_id):
				return {name = FishCatalog.planet(planet.planet_id).pool, dir = planet.shape.pool}
		"photo":
			var best := {}
			var least := INF
			for at in _subjects(j.what, false):
				if at.distance_to(game.player.global_position) < least:
					least = at.distance_to(game.player.global_position)
					best = {name = "%s gần nhất" % SHOTS[j.what][1], dir = at.normalized()}
			return best
	return {}


## Chỗ đứng của những con vật cần chụp. seen: chỉ những con đang hiện rõ, chụp được.
func _subjects(what: String, seen: bool) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var planet := game.planet
	if what == "worm":
		if planet.zone is AntlionValley:
			var at: Vector3 = planet.zone.worm.shown()
			if at != Vector3.ZERO:
				out.append(at)
		return out
	if not SHOTS.has(what):
		return out
	for one in planet.fauna.animals:
		if one is Whale and what == "whale" and (not seen or one.shown()) or one is Animal and one.kind == what and (not seen or one.visible):
			out.append(one.global_position)
	return out


func _person(id: String) -> Dictionary:
	if VillageData.FOLK[id].home != game.planet.planet_id or game.planet.village == null:
		return {}
	var one := game.planet.village.villager(id)
	return {name = VillageData.FOLK[id].name, dir = one.global_position.normalized() if one else game.planet.shape.village}


# ---------------------------------------------------------------- câu cá, nhặt đồ, chụp ảnh

func _on_fish(fish: Dictionary, size_cm: float, _result: Dictionary) -> void:
	var j := job()
	if j.get("kind", "") != "fish" or ready():
		return
	if j.has("fish") and fish.id == j.fish or j.has("kilos") and fish.get("planet", "") == j.home and FishCatalog.kilos(size_cm) >= j.kilos:
		_set_n(int(Progress.quest.get("n", 0)) + 1)


## Rải các món cần nhặt quanh làng. Chỗ rải tính lại được từ số thế giới nên không cần lưu.
func _lay(j: Dictionary) -> void:
	var planet := game.planet
	var key := "%s/%s" % [Progress.quest.id, planet.planet_id]
	if _laid == key or VillageData.village_of(j) != planet.planet_id or planet.village == null:
		if _laid != key:
			_clear_items()
		return
	_clear_items()
	_laid = key
	var spots := places(planet, Progress.quest.id, int(Progress.done_jobs.get(Progress.quest.id, 0)), need() + EXTRA)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var mesh := _thing(j.what).mesh(mat)
	for i: Variant in Progress.quest.get("left", []):
		if int(i) >= spots.size():
			continue
		var d := spots[int(i)]
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.position = d * (planet.floor_radius(d) + 0.45)
		mi.quaternion = Quaternion(Vector3.UP, d) if d.y > -0.999 else Quaternion(Vector3.RIGHT, PI)
		add_child(mi)
		_items[int(i)] = mi
	_aim(Progress.goal.is_empty())


## Những chỗ trống trải quanh làng, đi bộ tới được.
static func places(planet: Planet, id: String, round_no: int, n: int) -> Array[Vector3]:
	var rng := RandomNumberGenerator.new()
	rng.seed = PlanetData.seed_of(planet.data) + hash(id) % 100000 + round_no * 31
	var shape := planet.shape
	var out: Array[Vector3] = []
	if shape._style == "ocean":
		return _on_pads(planet, rng, n)
	for i in 900:
		if out.size() >= n:
			break
		var side := shape.village.cross(Vector3(0.31, 0.83, 0.47)).normalized().rotated(shape.village, rng.randf() * TAU)
		var d := (shape.village + side * (42.0 + rng.randf() * (38.0 + i * 0.12)) / planet.radius).normalized()
		if shape.reserved(d, 3.0) or planet.near_shop(d, 3.0) or shape.liquid_depth(d) > 0.02 or shape.normal(d).dot(d) < 0.86:
			continue
		if shape.height(d) > shape.village_level + 9.0 or out.any(func(o: Vector3) -> bool: return o.distance_to(d) * planet.radius < 11.0):
			continue
		out.append(d)
	return out


## Ở Lilymere không có đất: đồ nằm trên những lá sen gần làng.
static func _on_pads(planet: Planet, rng: RandomNumberGenerator, n: int) -> Array[Vector3]:
	var shape := planet.shape
	var near: Array = shape.pads.filter(func(p: Dictionary) -> bool: return p.group != TerrainShape.ROCK and p.r > 1.6 and not shape.reserved(p.dir, 3.0))
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.dir.dot(shape.village) > b.dir.dot(shape.village))
	var out: Array[Vector3] = []
	for skip: float in [0.45, 0.0]:
		for p: Dictionary in near:
			# Lượt đầu bỏ bớt cho mỗi lần một khác, nhưng không vì thế mà phải đi xa.
			if skip > 0.0 and p.dir.distance_to(shape.village) * planet.radius > 110.0:
				break
			if out.size() < n and rng.randf() >= skip and out.all(func(o: Vector3) -> bool: return o.distance_to(p.dir) * planet.radius > 11.0):
				out.append(p.dir)
	return out


static func _thing(what: String) -> LowPoly:
	var lp := LowPoly.new(5)
	match what:
		"wool":
			lp.glow = 0.16
			for i in 6:
				var a := i * 2.4
				lp.blob(Vector3(cos(a) * 0.17, 0.05 * sin(i * 3.0), sin(a) * 0.17), Vector3.ONE * (0.20 - 0.012 * i), "fff6ea", 0.12, 8, 6)
		"shard_pot":
			lp.glow = 0.12
			for i in 3:
				var a := i * 2.1
				var at := Vector3(cos(a) * 0.15, -0.10 + 0.16 * i, sin(a) * 0.15)
				lp.tube([at + Vector3(0, -0.02, 0), at + Vector3(0.01, 0.20, 0.02)], 0.24 - 0.04 * i, 0.15 - 0.02 * i, 5, ["2f9a9a", "c97a4c", "3fb4b4"][i])
				lp.blob(at + Vector3(0, 0.10, 0), Vector3(0.10, 0.03, 0.22 - 0.03 * i), "f3e4c4", 0.0, 6, 3)
		"glowcap":
			for i in 3:
				var a := i * 2.2
				var at := Vector3(cos(a) * 0.15, -0.42, sin(a) * 0.15) * float(i > 0) + Vector3(0, -0.42 * float(i == 0), 0)
				var tall := 0.62 - 0.15 * i
				lp.tube([at, at + Vector3(0.02, tall, 0)], 0.055, 0.04, 6, "cfe8dc")
				lp.glow = 0.6
				lp.cone(at + Vector3(0.02, tall - 0.06, 0), 0.25 - 0.05 * i, 0.03, 0.20 - 0.03 * i, 9, "5ff0d0")
				lp.glow = 0.0
		"part":
			lp.glow = 0.10
			for i in 8:
				var a := i * TAU / 8.0
				lp.box(Vector3(cos(a) * 0.27, 0.0, sin(a) * 0.27), Vector3(0.14, 0.12, 0.14), "b8a06a")
			lp.tube([Vector3(0, -0.07, 0), Vector3(0, 0.07, 0)], 0.27, 0.27, 12, "c9b27a")
			lp.tube([Vector3(0, -0.09, 0), Vector3(0, 0.26, 0)], 0.09, 0.07, 8, "7f8390")
			lp.glow = 0.8
			lp.blob(Vector3(0, 0.30, 0), Vector3.ONE * 0.075, "7dffcf", 0.0, 7, 5)
		"coal":
			for i in 5:
				var a := i * 2.4
				lp.glow = 0.55 if i % 2 == 0 else 0.0
				lp.blob(Vector3(cos(a) * 0.16, -0.10 + 0.07 * i, sin(a) * 0.16), Vector3.ONE * (0.20 - 0.015 * i), "ff7a2a" if i % 2 == 0 else "3a2c2e", 0.22, 6, 4)
		"pearl":
			for s: float in [-1.0, 1.0]:
				lp.blob(Vector3(0, 0.03 + s * 0.09, 0.05 + 0.07 * float(s > 0.0)), Vector3(0.30, 0.07, 0.26), "d9a0b8" if s > 0.0 else "c98aa6", 0.06, 10, 4)
			lp.glow = 0.5
			lp.blob(Vector3(0, 0.06, -0.10), Vector3.ONE * 0.11, "fdf4ff", 0.0, 10, 7)
		_:
			lp.glow = 0.42
			for i in 4:
				var a := i * TAU / 4.0
				var tall := 0.62 - 0.11 * i
				lp.tube([Vector3(cos(a) * 0.05, -0.25, sin(a) * 0.05), Vector3(cos(a) * (0.05 + 0.07 * i), tall - 0.25, sin(a) * (0.05 + 0.07 * i))], 0.11, 0.01, 5, "8fe8ff")
	return lp


func _clear_items() -> void:
	for i: int in _items:
		_items[i].queue_free()
	_items.clear()
	_laid = ""


func _pick_up() -> void:
	var p := game.player
	var t := Time.get_ticks_msec() * 0.001
	for i: int in _items.keys():
		var one: MeshInstance3D = _items[i]
		one.rotate(one.position.normalized(), 0.012)
		one.scale = Vector3.ONE * (1.0 + 0.07 * sin(t * 2.6 + i))
		if one.global_position.distance_to(p.global_position + p.up_direction * 0.5) > PICK or game.vitals.dead or p.piloting:
			continue
		one.queue_free()
		_items.erase(i)
		Progress.quest.left = _items.keys()
		Sound.play("ui_wear", 0.0, 1.0 + 0.06 * int(Progress.quest.get("n", 0)))
		_set_n(int(Progress.quest.get("n", 0)) + 1)
		if ready():
			_clear_items()
			return
		p.say("%s  %d / %d" % [THINGS[job().what], Progress.quest.n, need()])


## Gọi lúc bấm máy: ảnh này có đúng thứ người ta nhờ không. Trả về lời nhắn, "" nếu không liên quan.
func judge(cam: Camera3D) -> String:
	var j := job()
	if j.get("kind", "") != "photo" or ready():
		return ""
	if j.what == "aurora":
		if where(j) != game.planet.planet_id:
			return ""
		var why := _sees_aurora(cam)
		if why == "":
			_set_n(1)
		return why
	var tall: float = SHOTS[j.what][0]
	var best := "Trong ảnh chưa có %s" % SHOTS[j.what][1].to_lower()
	for at in _subjects(j.what, true):
		var up := at.normalized()
		var mid := at + up * tall * 0.55
		if not _framed(cam, mid):
			continue
		var share := tall / (2.0 * cam.global_position.distance_to(mid) * tan(deg_to_rad(cam.fov) * 0.5))
		if share < CLEAR:
			best = "Xa quá, chưa nhìn rõ mặt. Lại gần hoặc giữ R để phóng to"
		elif not _open(cam.global_position, mid, 1.2) and not _open(cam.global_position, mid + up * 0.6, 1.2):
			best = "Bị che mất rồi, đổi chỗ đứng thử xem"
		else:
			_set_n(1)
			return ""
	return best


## Nằm trong khung hình, không sát mép quá.
func _framed(cam: Camera3D, at: Vector3) -> bool:
	if cam.is_position_behind(at):
		return false
	var view := cam.get_viewport().get_visible_rect().size
	return Rect2(view * 0.04, view * 0.92).has_point(cam.unproject_position(at))


func _open(from: Vector3, to: Vector3, short: float) -> bool:
	var ask := PhysicsRayQueryParameters3D.create(from, to - (to - from).normalized() * short, 1, [game.player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ask).is_empty()


## Cực quang chỉ sáng ban đêm; tìm vài điểm trên dải sáng, có đủ điểm nằm trong khung và không bị che là được.
func _sees_aurora(cam: Camera3D) -> String:
	var planet := game.planet
	if game.sky.day > 0.35:
		return "Trời còn sáng, cực quang chưa hiện. Giữ T cho đêm tới nhanh"
	var seen := 0
	for band in 3:
		for i in 120:
			var d := Landmarks.aurora_dir(band, TAU * i / 120.0)
			var at := d * (planet.radius + 48.0)
			if at.distance_to(cam.global_position) < 330.0 and d.dot(planet.sun_dir) < 0.0 and _framed(cam, at) and _open(cam.global_position, at, 0.0):
				seen += 1
	return "" if seen >= 4 else "Trong ảnh chưa có dải sáng nào. Ngẩng lên trời, tìm vệt xanh rồi chụp lại"
