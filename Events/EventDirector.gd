class_name EventDirector
extends Node3D
## Sự kiện ngẫu nhiên: ở một hành tinh quá 3 phút thì bắt đầu, có báo trước, mỗi lần nửa phút tới gần một phút.
## Sự kiện gây sát thương, nhưng một sự kiện không giết được người đang đầy máu (BUDGET); đứng hình lâu nhất 2-3 giây. Lúc đang câu cá thì không bắt đầu sự kiện mới.


enum State { IDLE, WARNING, ACTIVE, FADING }

const FIRST := 180.0                  ## ở đủ lâu thế này thì có sự kiện đầu tiên
const GAP := Vector2(120.0, 240.0)    ## khoảng nghỉ giữa hai sự kiện
const WARN := 4.0
const FADE := 4.0
const BUDGET := 80.0                  ## tổng máu nhiều nhất một sự kiện lấy đi

const KINDS := {
	"lua": ["fire_tornado", "eruption"],
	"cat": ["sandstorm", "tornado", "antlion"],
	"bun": ["fog"],
	"goc": ["drizzle"],
	"tau": ["magnetic"],
	"nuoc": ["rain"],
	"bang": ["blizzard", "snowfall", "avalanche"],
}
const HARSH: Array[String] = ["tornado", "antlion", "avalanche", "fire_tornado", "eruption"]  ## không tới gần làng
const INFO := {
	"sandstorm": {title = "BÃO CÁT", hint = "Gió cản bước và đẩy bạn đi. Nấp sau tảng đá cho đỡ gió", time = 38.0},
	"tornado": {title = "LỐC XOÁY KHẮP NƠI", hint = "Tránh xa chân lốc, nó hút người lên trời", time = 42.0},
	"antlion": {title = "CÁT ĐANG LÚN…", hint = "Có gì đó dưới chân bạn", time = 44.0},
	"blizzard": {title = "BÃO TUYẾT", hint = "Rất khó đi. Nấp sau đá hoặc cây cho đỡ gió", time = 38.0},
	"snowfall": {title = "TUYẾT RƠI", hint = "Tuyết dày làm bước chân chậm lại", time = 42.0},
	"avalanche": {title = "TUYẾT LỞ!", hint = "Giữ Space bay lên cao để tránh. Có thể còn đợt nữa", time = 36.0},
	"fire_tornado": {title = "LỐC LỬA KHẮP NƠI", hint = "Tránh xa các cột lửa đang di chuyển", time = 42.0},
	"eruption": {title = "NÚI LỬA PHUN TRÀO", hint = "Mặt đất rung chuyển. Tránh các vòng đỏ dưới đất", time = 36.0},
	"fog": {title = "BÃO SƯƠNG MÙ", hint = "Mắt mờ đi, bản đồ nhỏ mất tín hiệu", time = 40.0},
	"magnetic": {title = "BÃO ĐIỆN TỪ", hint = "Đai tên lửa chập chờn, màn hình bị nhiễu", time = 36.0},
	"rain": {title = "MƯA GIÔNG", hint = "Nước bắn đầy mặt kính, bước chân trơn trượt", time = 42.0},
	"drizzle": {title = "MƯA NHẸ", hint = "Mưa tạnh là có cầu vồng", time = 56.0},
}

var game: SolarSystem
var fx := ScreenFx.new()
var state := State.IDLE
var kind := ""
var level := 0.0     ## 0..1, độ mạnh hiện tại
var near := 1.0      ## 0 khi người chơi đã lên trên tầng mây
var touch := 1.0     ## near, nhưng bằng 0 khi ngồi trong tàu
var haven := 0.0     ## 0..1, người chơi đang ở trong làng
var event: WorldEvent
var clock := 0.0     ## đã chờ bao lâu ở hành tinh này
var wait := FIRST

var _home: Planet
var _time := 0.0
var _last := ""
var _jolt := 0.0
var _dealt := 0.0
var _rng := RandomNumberGenerator.new()


func setup(p_game: SolarSystem) -> void:
	game = p_game
	_home = game.planet
	_rng.randomize()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(fx)


func _process(delta: float) -> void:
	if game == null:
		return
	var p := game.player
	_relax(delta)
	fx.levels.edge = game.edge_near(p.global_position)
	if _home != game.planet:
		stop()
		_home = game.planet
		clock = 0.0
		wait = FIRST
	var top: float = _home.clouds.altitude
	near = 1.0 - smoothstep(top - 25.0, top + 8.0, p.altitude)
	# Trong nhà thì chỉ còn nghe gió; trong làng thì bão yếu đi và không làm đau ai.
	var village := _home.village
	haven = move_toward(haven, float(village != null and village.inside(p.global_position)), delta)
	if village:
		near *= 1.0 - 0.85 * village.shelter
	touch = 0.0 if p.piloting or p.carried else near * (1.0 - 0.7 * haven)
	if haven > 0.5 and kind in HARSH and state in [State.WARNING, State.ACTIVE]:
		_enter(State.FADING)
	if state == State.IDLE:
		if not p.in_space() and Progress.taught:
			clock += delta
		if clock >= wait and near > 0.9 and touch > 0.0 and not p.fishing.busy() and not game.planet.zone.inside and not game.planet.secret.active and KINDS.has(_home.planet_id):
			var what := _choose()
			if what != "":
				start(what)
		return

	_time += delta
	var info: Dictionary = INFO[kind]
	match state:
		State.WARNING:
			level = move_toward(level, 0.25, delta * 0.12)
			if _time > WARN:
				_enter(State.ACTIVE)
		State.ACTIVE:
			level = move_toward(level, 1.0, delta * 0.35)
			if _time > info.time or event.over:
				_enter(State.FADING)
		State.FADING:
			level = move_toward(level, 0.0, delta / FADE)
			if _time > FADE:
				stop()
				return
	event.time += delta
	event.run(delta, level, state == State.ACTIVE)
	p.shake = maxf(p.shake, _jolt)


func _enter(next: State) -> void:
	state = next
	_time = 0.0
	var gentle := kind in ["drizzle", "snowfall"]
	if next == State.WARNING:
		Sound.play("gust" if gentle else "danger")
		Sound.duck(0.4, 2.0)
	elif next == State.FADING and not gentle:
		Sound.play("relief")


## "" là lúc này không có sự kiện nào hợp.
func _choose() -> String:
	var list: Array = KINDS[_home.planet_id].duplicate()
	if list.size() > 1:
		list.erase(_last)
	if haven > 0.0:
		list = list.filter(func(k: String) -> bool: return k not in HARSH)
		if list.is_empty():
			return ""
	return list[_rng.randi() % list.size()]


## Bắt đầu một sự kiện ngay (cũng dùng khi kiểm tra).
func start(what: String) -> void:
	stop()
	kind = what
	_last = what
	_dealt = 0.0
	match what:
		"tornado", "fire_tornado": event = Twister.new()
		"antlion": event = Antlion.new()
		"avalanche": event = Avalanche.new()
		"eruption": event = Eruption.new()
		"magnetic": event = Magnetic.new()
		_: event = WeatherEvent.new()
	add_child(event)
	event.setup(self)
	_enter(State.WARNING)
	fx.say(INFO[what].title, INFO[what].hint, WARN + 2.5)


func stop() -> void:
	if event:
		event.queue_free()
		event = null
	state = State.IDLE
	kind = ""
	level = 0.0
	clock = 0.0
	wait = _rng.randf_range(GAP.x, GAP.y)
	fx.progress(-1.0)
	_relax(0.0)


## Trả mọi thứ về bình thường; sự kiện đang chạy sẽ đặt lại ngay sau đó.
func _relax(delta: float) -> void:
	_jolt = maxf(_jolt - delta * 1.1, 0.0)
	var p := game.player
	p.slow = 1.0
	p.push = Vector3.ZERO
	p.shake = 0.0
	p.jet_broken = false
	game.sky.mist = 0.0
	game.sky.cover = 0.0
	game.sky.gloom = 0.0
	game.hud.offset = Vector2.ZERO
	game.hud.minimap.signal_lost = 0.0
	for key: String in ["drops", "frost", "dust", "blur", "tear", "heat"]:
		fx.levels[key] = 0.0
	if game.planet.gale:
		game.planet.gale.weather(game.sky)
	if game.planet.zone.inside:
		game.planet.zone.weather(game.sky)
	if game.planet.secret.inside or game.planet.secret.active:
		game.planet.secret.weather(game.sky)


## Hiệu ứng trên mặt kính. Đang giằng co với cá thì giảm bớt để còn nhìn thấy các vòng số.
func screen(key: String, amount: float) -> void:
	var busy := 0.3 if game.player.fishing.state == Fishing.State.REEL else 1.0
	fx.levels[key] = maxf(fx.levels[key], amount * near * busy * (1.0 - game.player.ward()))


func jolt(amount: float) -> void:
	_jolt = maxf(_jolt, amount * touch)


## Sự kiện làm mất máu. sharp: một cú đánh, không thì là mất máu từ từ. Đang giằng co với cá thì không tính.
func harm(amount: float, why: String, sharp := true) -> void:
	if touch < 0.5 or game.player.fishing.state == Fishing.State.REEL:
		return
	var left := (BUDGET - _dealt) / float(Rules.now().damage)
	_dealt += game.vitals.hurt(minf(amount, left), why, sharp)


## Người chơi trúng đòn: đứng hình một lúc và bị hất đi. Đang câu hay ở trong tàu thì không sao.
func hit(seconds: float, kick: Vector3) -> bool:
	var p := game.player
	var soft := 1.0 - p.ward()
	if touch < 0.5 or p.fishing.busy() or soft <= 0.0:
		return false
	kick *= soft
	p.stun = maxf(p.stun, minf(seconds, 2.5))
	if kick.dot(p.up_direction) > 3.0:
		p._set_fly(true, 0.0)
	p.velocity += kick
	return true
