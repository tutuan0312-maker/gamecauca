class_name Soundscape
extends Node
## Đôi tai của màn chơi: nhìn trạng thái mỗi khung hình rồi phát bước chân, đai tên lửa, tàu, tiếng nền
## của từng hành tinh, thời tiết, cơ thể mèo và chọn nhạc. Tiếng của từng sự kiện nằm ngay trong sự kiện đó.

## Tiếng nền: [ban ngày, ban đêm], mỗi bên là các cặp [tiếng, độ to].
const AIR := {
	"goc": [[["air_birds", 1.0], ["wind_soft", 0.25]], [["air_crickets", 1.0], ["wind_soft", 0.2]]],
	"cat": [[["wind_sand", 0.22], ["wind_soft", 0.45]], [["wind_soft", 0.4], ["air_crickets", 0.35]]],
	"bang": [[["wind_snow", 0.35], ["wind_soft", 0.3]], [["wind_snow", 0.5]]],
	"nuoc": [[["air_sea", 1.0]], [["air_sea", 0.8], ["wind_soft", 0.2]]],
	"bun": [[["air_swamp", 0.8]], [["air_swamp", 1.0], ["air_crickets", 0.3]]],
	"lua": [[["air_lava", 1.0]], [["air_lava", 0.9]]],
	"tau": [[["air_wreck", 1.0]], [["air_wreck", 1.0], ["wind_soft", 0.25]]],
	"cuoi": [[["air_eighth", 1.0]], [["air_eighth", 1.0]]],
}
## Tiếng lẻ thỉnh thoảng vọng tới từ một phía bất kỳ.
const STRAY := {
	"goc": [["twig"], ["twig"]],
	"cat": [["creak"], ["twig"]],
	"bang": [["ice_moan", "chime", "drip"], ["ice_moan", "chime"]],
	"nuoc": [["gull", "wave", "gull"], ["wave", "whale"]],
	"bun": [["frog", "fly", "crow", "drip"], ["frog", "frog", "twig", "crow"]],
	"lua": [["blob", "rock_fall"], ["blob", "rock_fall"]],
	"tau": [["creak", "drip"], ["creak", "drip"]],
	"cuoi": [["chime"], ["chime"]],
}
const TUNES := {"goc": "verdant", "cat": "desert", "bang": "snow", "nuoc": "sea", "bun": "swamp", "lua": "fire", "tau": "wreck", "cuoi": "night"}
const ZONE_TUNES := {"goc": "danger", "cat": "danger", "bang": "danger", "nuoc": "danger", "bun": "spooky", "lua": "danger", "tau": "engine"}
const SECRET_TUNES := {"goc": "wonder", "cat": "oasis", "bang": "snow", "nuoc": "danger", "bun": "spooky", "tau": "engine"}
const RAINS := {"sandstorm": [["wind_sand", 1.0], ["wind_hard", 0.5]], "blizzard": [["wind_snow", 1.0], ["wind_hard", 0.6]],
	"snowfall": [["wind_snow", 0.45]], "fog": [["fog", 1.0]], "rain": [["rain_hard", 1.0], ["wind_soft", 0.5]], "drizzle": [["rain_soft", 1.0]],
	"magnetic": [["static", 0.9], ["wind_soft", 0.5]], "tornado": [["wind_sand", 0.35]], "fire_tornado": [["fire", 0.4]],
	"avalanche": [["wind_snow", 0.5]], "eruption": [["air_lava", 0.6]]}

var game: SolarSystem
var p: Player
var threat := 0.0        ## còn bao lâu nhạc nguy hiểm (sâu cát, rồng...)

var _rng := RandomNumberGenerator.new()
var _phase := 0.0
var _grounded := true
var _air := 0.0          ## đã ở trên không bao lâu
var _fell := 0.0         ## tốc độ rơi lúc chạm đất
var _jet := 0
var _ship := Ship.State.STOWED
var _aim := ""
var _wet := 0.0          ## gần nước bao nhiêu, 0..1
var _wet_at := Vector3.ZERO
var _look_wet := 0.0
var _stray := 6.0
var _beat := 0.0
var _alert := 0.0        ## chờ tiếng báo nhiệt kế tiếp
var _burning := false
var _cloak := 0.0
var _stun := 0.0
var _still := 0.0
var _purr := 14.0
var _torch := false
var _zoom := false
var _hot := 0            ## lần trước nóng hay lạnh
var _hp := 100.0
var _want := ""
var _since := 9.0


func setup(p_game: SolarSystem) -> void:
	game = p_game
	p = game.player
	name = "Soundscape"
	process_priority = 20
	_rng.randomize()
	_hp = Progress.hp


func _exit_tree() -> void:
	Sound.hush()


func _process(delta: float) -> void:
	if game == null or p.planet == null:
		return
	if Sound.film:
		return
	_feet()
	_jets()
	_fly_ship()
	_body(delta)
	_nature(delta)
	_weather()
	threat = maxf(threat - delta, 0.0)
	_choose(delta)


# ---------------------------------------------------------------- bước chân

func _feet() -> void:
	var ground := p.is_on_floor()
	var walking := p.mode == Player.Mode.WALK and not p.piloting and not p.carried
	var up := p.up_direction
	if walking and ground and not _grounded and _air > 0.18:
		var id := surface()
		Sound.play("step_" + id, 3.0)
		Sound.play("land_hard" if _fell > 11.0 else "land", 0.0 if _fell > 6.0 else -5.0)
	elif walking and not ground and _grounded and p.velocity.dot(up) > 3.0:
		Sound.play("jump")
	if walking and ground and int(p._walk_phase / PI) != int(_phase / PI) and p.velocity.length() > 0.8:
		Sound.play("step_" + surface(), 1.5 if p.sprinting() else -2.0)
	if p.mode == Player.Mode.SWIM and int(p._walk_phase / 4.0) != int(_phase / 4.0):
		Sound.play("swim")
	_phase = p._walk_phase
	_air = 0.0 if ground or not walking else _air + get_process_delta_time()
	if not ground:
		_fell = -p.velocity.dot(up)
	_grounded = ground or not walking


## Đang giẫm lên gì: vật có ghi chú "step" thì theo vật đó, không thì theo mặt đất hành tinh.
func surface() -> String:
	var up := p.up_direction
	var at := p.global_position
	var ray := PhysicsRayQueryParameters3D.create(at + up * 0.6, at - up * 1.0, 3, [p.get_rid()])
	var hit := p.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit and hit.collider.has_meta("step"):
		var kind: String = hit.collider.get_meta("step")
		if kind == "island":
			return "wood" if hit.collider.to_local(at).z < -3.6 else "grass"
		return kind
	return ground_of(game.planet, up)


static func ground_of(planet: Planet, dir: Vector3) -> String:
	var shape := planet.shape
	if not planet.data.liquid.solid and shape.liquid_depth(dir) > 0.03:
		return "wet"
	var steep := shape.normal(dir).dot(dir) < 0.86
	match planet.planet_id:
		"goc", "cuoi":
			var h := shape.height(dir)
			return "sand" if h < 1.1 else "snow" if h > 24.0 and planet.planet_id == "goc" else "stone" if steep else "grass"
		"cat": return "stone" if steep else "sand"
		"bang": return "snow"
		"bun": return "wet" if shape.height(dir) < 1.3 else "grass"
		"lua": return "ash"
		"tau": return "metal"
	return "stone"


# ---------------------------------------------------------------- đai tên lửa và tàu

func _jets() -> void:
	var flying := p.mode == Player.Mode.FLY and not p.piloting and not p.carried
	var jet := p.jet if flying else 0
	if jet > 0 and _jet == 0:
		Sound.play("jet_on")
	elif jet == 0 and _jet > 0:
		Sound.play("jet_off")
	_jet = jet
	var thin := lerpf(1.0, 0.45, smoothstep(200.0, 420.0, p.altitude))  # ngoài không gian nghe như qua mũ kín
	var pace := p.velocity.length()
	var cough := 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.06) if p.jet_broken else 1.0
	if jet > 0:
		Sound.keep("jet_1", (1.0 if jet == 1 else 0.6) * thin * cough)
	if jet == 2 or flying and p.free and pace > 20.0:
		Sound.keep("jet_2", (0.8 + 0.2 * smoothstep(0.0, 200.0, pace)) * thin, 1.0 + 0.25 * smoothstep(20.0, 260.0, pace))
	if not p.piloting and not p.carried:
		Sound.keep("rush", smoothstep(12.0, 48.0, pace) * (1.0 - 0.85 * smoothstep(200.0, 420.0, p.altitude)), 0.85 + 0.4 * smoothstep(12.0, 90.0, pace))
	if p.carried and not p.riding:
		Sound.keep("rush", 0.15)


func _fly_ship() -> void:
	var ship := game.ship
	var at := ship.global_position
	var now := ship.state
	if now != _ship:
		match now:
			Ship.State.GROWING:
				Sound.play("hole_open")
				Sound.at("ship_grow", at)
			Ship.State.SHRINKING: Sound.play("hole_close")
			Ship.State.HOVER: Sound.at("land_hard", at, -2.0, 0.7)
			Ship.State.LIFTING: Sound.play("hatch")
			Ship.State.LOWERING: Sound.play("hatch_out")
			Ship.State.TRIP: Sound.play("warp")
			Ship.State.FLYING: Sound.play("arrive" if _ship == Ship.State.TRIP else "launch")
		_ship = now
	if ship.target != _aim:
		_aim = ship.target
		if _aim != "" and now == Ship.State.FLYING:
			Sound.play("lock_on")
	var hole: float = ship.fx.ring
	Sound.keep("hole_hum", hole, 0.8 + 0.3 * hole, at)
	Sound.keep("beam_hum", ship.fx.beam)
	if now == Ship.State.STOWED:
		return
	var inside: bool = p.piloting
	var push := smoothstep(0.0, ship.cruise_speed(), ship.speed)
	if inside:
		Sound.keep("engine", 0.45 + 0.4 * ship.model.power + 0.35 * push, 0.75 + 0.35 * ship.model.power + 0.5 * push)
		Sound.keep("lift", ship.model.lift * 0.9, 0.9 + 0.2 * ship.model.lift)
	else:
		Sound.keep("engine_idle", 1.0 if now in [Ship.State.HOVER, Ship.State.LIFTING, Ship.State.LOWERING] else 0.0, 1.0, at)
		Sound.keep("engine", ship.model.power, 0.9, at, " ngoài")
		Sound.keep("lift", ship.model.lift, 1.0, at, " ngoài")


# ---------------------------------------------------------------- cơ thể mèo

func _body(delta: float) -> void:
	var v := game.vitals
	if v.dead:
		_hp = Progress.hp
		return
	# Máu thấp thì nghe tim đập, càng thấp càng nhanh.
	var weak := clampf((35.0 - Progress.hp) / 35.0, 0.0, 1.0)
	_beat -= delta
	if weak > 0.0 and _beat <= 0.0 and not v.safe():
		_beat = lerpf(1.15, 0.6, weak)
		Sound.play("heartbeat", lerpf(-6.0, 3.0, weak))
		Sound.duck(0.6, 0.5)
	# Mất máu từ từ (nóng, lạnh, bão): cứ mỗi 8 máu kêu một tiếng nhỏ.
	if Progress.hp > _hp:
		_hp = Progress.hp
	elif _hp - Progress.hp > 8.0:
		_hp = Progress.hp
		Sound.play("cat_hurt", -7.0)
	# Vòng điều nhiệt kêu khi thân nhiệt sắp ra ngoài mức an toàn.
	_alert -= delta
	if v.feels != 0 and _alert <= 0.0:
		_alert = 2.6 if v.burning else 7.0
		Sound.play("ring_low" if v.burning else "ring_beep")
		if v.burning or _hot != v.feels:
			Sound.play("cold" if v.feels < 0 else "hot")
	_hot = v.feels
	if v.burning and not _burning:
		Sound.play("ring_dead")
	_burning = v.burning
	if v.cloak <= 0.0 and _cloak > 0.0:
		Sound.play("cloak_off")
	_cloak = v.cloak
	if p.stun > 0.7 and _stun <= 0.1:
		Sound.play("cat_dizzy")
	_stun = p.stun
	if p._torch.on != _torch:
		_torch = p._torch.on
		Sound.play("torch")
	if (p.zoom > 0.3) != _zoom:
		_zoom = not _zoom
		if _zoom:
			Sound.play("zoom")
	# Đứng yên lâu thì mèo gừ gừ, thỉnh thoảng kêu một tiếng.
	var idle := p.mode == Player.Mode.WALK and p.velocity.length() < 0.4 and not v.safe() and not p.fishing.busy() and weak <= 0.0 and v.feels == 0
	_still = _still + delta if idle else 0.0
	if _still > 9.0:
		Sound.keep("cat_purr", smoothstep(9.0, 12.0, _still) * 0.8)
		_purr -= delta
		if _purr <= 0.0:
			_purr = _rng.randf_range(16.0, 34.0)
			Sound.play("cat_meow")


# ---------------------------------------------------------------- tiếng nền

func _nature(delta: float) -> void:
	var planet := game.planet
	var id := planet.planet_id
	var high := Sound.ear().length() - planet.radius
	var space := smoothstep(150.0, 420.0, high)
	var low := 1.0 - smoothstep(35.0, 190.0, high)
	var cabin := 0.35 if p.piloting else 1.0
	Sound.keep("air_space", space)
	var dark := 1.0 - game.sky.day
	var busy := 1.0 if game.events.state == EventDirector.State.IDLE else 1.0 - 0.7 * game.events.level
	if planet.zone.inside or planet.secret.active:
		busy *= 0.5
	for side in 2:
		var amount := (dark if side == 1 else 1.0 - dark) * low * cabin * busy
		for one: Array in AIR.get(id, [[], []])[side]:
			Sound.keep(one[0], one[1] * amount, 1.0, Vector3.INF, " ngày" if side == 0 else " đêm")
	# Trên cao thì chỉ còn gió.
	Sound.keep("wind_soft", smoothstep(18.0, 70.0, high) * (1.0 - space) * cabin, 0.9, Vector3.INF, " cao")
	_near_water(delta, planet, low * cabin)
	_stray -= delta
	if _stray <= 0.0 and low > 0.6 and not p.piloting and busy > 0.6:
		_stray = _rng.randf_range(5.0, 13.0)
		var list: Array = STRAY.get(id, [[], []])[1 if dark > 0.5 else 0]
		if not list.is_empty():
			var what: String = list[_rng.randi() % list.size()]
			if SoundBank.SFX.has(what):
				var up := p.up_direction
				var way := up.cross(TerrainShape.random_dir(_rng)).normalized()
				Sound.at(what, p.global_position + way * _rng.randf_range(14.0, 34.0) + up * _rng.randf_range(1.0, 7.0), -4.0)


## Dò quanh người tám hướng tìm mép nước gần nhất; mỗi hành tinh có tiếng riêng của chất lỏng.
func _near_water(delta: float, planet: Planet, low: float) -> void:
	var id := planet.planet_id
	var sound: String = {"goc": "water_near", "cuoi": "water_near", "lua": "lava", "bun": "bubbles", "cat": "bubbles", "tau": "water_near"}.get(id, "")
	if id == "cat" and planet.shape.in_pool(p.up_direction, 16.0):
		sound = "water_near"  # ốc đảo
	if sound == "":
		return
	_look_wet -= delta
	if _look_wet <= 0.0:
		_look_wet = 0.4
		_wet = 0.0
		var up := p.up_direction
		var side := up.cross(Vector3(0.31, 0.83, 0.47)).normalized()
		for r: float in [0.0, 5.0, 11.0, 19.0]:
			for i in 8 if r > 0.0 else 1:
				var d := (up + side.rotated(up, TAU * i / 8.0) * r / planet.radius).normalized()
				if planet.shape.liquid_depth(d) > 0.05:
					_wet = 1.0 - r / 26.0
					_wet_at = d * planet.radius
					break
			if _wet > 0.0:
				break
	Sound.keep(sound, _wet * low, 1.0, _wet_at)


func _weather() -> void:
	var events := game.events
	var out := events.near * (0.45 if p.piloting else 1.0)
	if RAINS.has(events.kind):
		var k := events.level * out
		if events.event is WeatherEvent:
			k *= 1.0 - 0.45 * events.event.sheltered  # nấp sau đá thì gió bớt rít
			if events.kind == "drizzle":
				k *= smoothstep(WeatherEvent.DRY + 5.0, WeatherEvent.DRY, events.event.time)
		for one: Array in RAINS[events.kind]:
			Sound.keep(one[0], one[1] * k, 1.0, Vector3.INF, " bão")
	var gale := game.planet.gale
	if gale and gale.strength() > 0.02:
		Sound.keep("rain_hard", 0.75 * gale.strength(), 1.0, Vector3.INF, " vùng bão")
		Sound.keep("wind_hard", 0.45 * gale.strength(), 1.0, Vector3.INF, " vùng bão")
	var zone := game.planet.zone
	if zone.inside:
		match game.planet.planet_id:
			"goc", "nuoc":
				Sound.keep("rain_hard", 0.7, 1.0, Vector3.INF, " khu")
				Sound.keep("wind_hard", 0.55 + 0.45 * smoothstep(0.0, 5.0, p.push.length()), 1.0, Vector3.INF, " khu")
			"bang": Sound.keep("wind_snow", 0.6, 0.9, Vector3.INF, " khu")
			"lua": Sound.keep("lava", 0.8, 0.9, Vector3.INF, " khu")
			"bun": Sound.keep("fog", 0.7, 1.0, Vector3.INF, " khu")


# ---------------------------------------------------------------- nhạc

func _choose(delta: float) -> void:
	if p.fishing.state in [Fishing.State.BITE, Fishing.State.REEL]:
		return  # nhạc giằng co do Fishing.gd tự bật cho khớp vòng số
	var id := tune()
	if id != _want:
		_want = id
		_since = 0.0
	_since += delta
	# Đứng ở ranh giới hai nơi thì nhạc không đổi qua đổi lại.
	if _want != Sound.playing and (_since > 1.4 or _want == "danger" or Sound.playing == "" or not SoundBank.MUSIC.has(Sound.playing)):
		Sound.music(_want, 0.7 if _want == "danger" or Sound.playing.begins_with("fight") else 5.0 if Sound.playing == "menu" else 2.5)


## Bài nhạc hợp với chỗ này lúc này.
func tune() -> String:
	var planet := game.planet
	var id := planet.planet_id
	if game.vitals.dead:
		return ""
	if threat > 0.0:
		return "danger"
	if planet.secret.active:
		if id == "lua":
			return "danger" if planet.secret.get("phase") == 1 else ""  # rón rén bên rồng thì im phăng phắc
		return SECRET_TUNES.get(id, "wonder")
	if planet.zone.showing():
		return ZONE_TUNES[id]
	if p.altitude > 260.0:
		return "space"
	if planet.shop and p.global_position.distance_to(planet.shop.global_position) < 16.0:
		return "shop"
	if id == "cat" and planet.shape.in_pool(p.up_direction, 14.0):
		return "oasis"
	if id == "goc" and game.sky.day < 0.25 and p.altitude < planet.clouds.altitude:
		return "night"
	return TUNES[id]
