extends "res://Tests/Checks.gd"
## Sự kiện ngẫu nhiên, tham số là các hành tinh cần kiểm tra:
## godot --headless --fixed-fps 60 --path . res://Tests/EventChecks.tscn -- cat bang

var ev: EventDirector


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	ev = game.events
	var ids := OS.get_cmdline_user_args()
	if ids.is_empty():
		ids = PackedStringArray(EventDirector.KINDS.keys())
	for id in ids:
		if id != game.planet.planet_id:
			game.enter(Planet.create(id))
		await _wait(0.3)
		_home()
		await call("_" + id)
	_check("nghe được đủ thứ tiếng (%d loại)" % Sound.heard.size(), Sound.heard.size() >= 20)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _home() -> void:
	p.place_at(game.planet.spawn_dir, 0.3)
	p.stun = 0.0


## Bắt đầu một sự kiện và nhảy tới lúc mạnh nhất.
func _begin(kind: String) -> void:
	_home()
	await _until(func() -> bool: return p.is_on_floor(), 4.0)
	ev.start(kind)


func _peak() -> void:
	ev._time = EventDirector.WARN
	await _wait(0.1)
	ev.level = 1.0
	await _wait(2.0)


func _finish(kind: String) -> void:
	_check("%s: thời lượng 15-60 giây" % kind, EventDirector.INFO[kind].time >= 15.0 and EventDirector.INFO[kind].time <= 60.0)
	if ev.state == EventDirector.State.ACTIVE:
		ev._time = 999.0
	var t := await _until(func() -> bool: return ev.state == EventDirector.State.IDLE, 12.0)
	await _wait(3.0)
	var left := 0.0
	for key: String in ev.fx.shown:
		left = maxf(left, ev.fx.shown[key])
	_check("%s: xong thì mọi thứ trở lại bình thường (%.0f giây)" % [kind, t], ev.event == null and p.slow == 1.0 and p.push == Vector3.ZERO and not p.jet_broken and game.sky.mist == 0.0 and left < 0.02 and p.body.position == Vector3.ZERO and game.hud.offset == Vector2.ZERO)


## Tốc độ đi bộ trung bình theo bốn hướng: ngược gió, xuôi gió và hai bên.
func _speed(seconds := 1.2) -> float:
	var total := 0.0
	for i in 4:
		_home()
		p._forward = p._forward.rotated(p.global_position.normalized(), i * PI * 0.5)
		await _wait(0.3)
		var from := p.global_position
		_key(KEY_W, true)
		await _wait(seconds)
		_key(KEY_W, false)
		total += from.distance_to(p.global_position) / seconds
	return total / 4.0


func _goc() -> void:
	_check("chưa đủ 3 phút thì chưa có gì", ev.state == EventDirector.State.IDLE and ev.wait == 180.0)
	ev.clock = 178.0
	p.fishing.state = Fishing.State.WAIT
	p.fishing._turn = 999.0
	p.fishing._spot = game.planet.fishing_spot(p.global_position)
	await _wait(4.0)
	_check("đang câu cá thì không bắt đầu", ev.state == EventDirector.State.IDLE)
	p.fishing.cancel()
	await _wait(0.2)
	_check("ở quá 3 phút thì có sự kiện, có báo trước", ev.state == EventDirector.State.WARNING and ev.kind == "drizzle" and ev.fx._title.text != "")
	await _peak()
	_check("mưa nhẹ: giọt nước trên kính (%.2f)" % ev.fx.shown.drops, ev.fx.shown.drops > 0.35)
	ev.event.time = WeatherEvent.DRY + 6.0
	await _wait(1.0)
	var bow: MeshInstance3D = ev.event._bow
	_check("tạnh mưa có cầu vồng", bow != null and bow.material_override.get_shader_parameter("power") > 0.5 and ev.event._fx.level < 0.05)
	await _finish("drizzle")
	_check("sự kiện sau cách 2-4 phút", ev.wait >= 120.0 and ev.wait <= 240.0)
	ev.start("drizzle")
	await _wait(1.0)
	p.place_at(p.global_position, 260.0)
	ev.level = 1.0
	await _wait(1.0)
	_check("bay lên trên mây thì hết mưa", ev.near < 0.01 and ev.event._fx.level < 0.01)
	# Đổi hành tinh giữa chừng.
	game.enter(Planet.create("tau"))
	await _wait(0.5)
	_check("đổi hành tinh thì sự kiện dừng, tính giờ lại", ev.state == EventDirector.State.IDLE and ev.wait == 180.0 and ev.clock < 1.0)


func _wind_test(kind: String, key: String) -> void:
	var calm := await _speed()
	await _begin(kind)
	await _peak()
	# Chọn hướng gió không bị vách đá gần đó chắn.
	_home()
	for i in 24:
		var chest := p.global_position + p.global_position.normalized() * 1.1
		if p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(chest, chest - ev.event.wind() * 22.0, 7, [p.get_rid()])).is_empty():
			break
		ev.event._blow += 0.26
	await _wait(1.0)
	var windy := await _speed()
	_check("%s: đi chậm hẳn (%.1f so với %.1f m/s)" % [kind, windy, calm], windy < calm * 0.75)
	_check("%s: phủ lên màn hình (%.2f)" % [kind, ev.fx.shown[key]], ev.fx.shown[key] > 0.4)
	_home()
	await _wait(0.5)
	# Dựng một tảng đá chắn gió ngay phía gió thổi tới.
	var wall := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3.ONE * 5.0
	col.shape = box
	wall.add_child(col)
	add_child(wall)
	for i in 90:
		wall.global_position = p.global_position - ev.event.wind() * 5.0 + p.up_direction
		await get_tree().physics_frame
	_check("%s: nấp sau đá thì đỡ gió (x%.2f)" % [kind, p.slow], p.slow > 0.85 and ev.event.sheltered > 0.8)
	wall.queue_free()
	await _finish(kind)


func _twister_test(kind: String) -> void:
	await _begin(kind)
	var first: float = p.global_position.distance_to(ev.event.at)
	await _peak()
	_check("%s: xuất hiện ở xa (%.0f m)" % [kind, first], first > 45.0)
	var gap := INF
	for a: TwisterColumn in ev.event.columns:
		for b: TwisterColumn in ev.event.columns:
			gap = minf(gap, a.at.distance_to(b.at) if a != b else INF)
	_check("%s: có %d cơn, cách nhau ít nhất %.0f m" % [kind, ev.event.columns.size(), gap], ev.event.columns.size() == 3 + Rules.crowd() and gap > 45.0)
	ev.event.at = ev.event.ground_at(1.0, 11.0)
	var top := 0.0
	var held := 0.0
	var free := false
	for i in 900:
		await get_tree().physics_frame
		top = maxf(top, p.clearance)
		held = maxf(held, ev.event.caught)
		# Lốc hất ra, hoặc người chơi văng ra khỏi lốc trước lúc đó.
		if ev.event._rest > 0.0 or held > 1.0 and ev.event.caught <= 0.0:
			free = true
			break
	_check("%s: hút người lên trời (%.0f m), giữ nhiều nhất %.1f giây rồi nhả ra" % [kind, top, held], free and top > 3.0 and held <= 2.7)
	_check("%s: choáng không quá 2,5 giây" % kind, p.stun <= 2.5)
	# Chạy thì thoát được.
	_home()
	await _wait(0.5)
	ev.event._rest = 0.0
	ev.event.at = ev.event.ground_at(2.0, 34.0)
	var near := INF
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	for i in 360:
		p.look_toward(p.global_position * 2.0 - ev.event.at)
		await get_tree().physics_frame
		near = minf(near, p.global_position.distance_to(ev.event.at))
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	gap = INF
	for a: TwisterColumn in ev.event.columns:
		for b: TwisterColumn in ev.event.columns:
			gap = minf(gap, a.at.distance_to(b.at) if a != b else INF)
	_check("%s: lúc đuổi theo vẫn cách nhau %.0f m" % [kind, gap], gap > 40.0)
	_check("%s: chạy thì không bị hút (gần nhất %.0f m)" % [kind, near], near > 15.0 and ev.event.caught == 0.0)
	await _finish(kind)


func _cat() -> void:
	await _wind_test("sandstorm", "dust")
	await _twister_test("tornado")
	# Kiến sư tử: không bấm gì thì vẫn được thả ra.
	for mash: bool in [false, true]:
		await _begin("antlion")
		ev._time = EventDirector.WARN
		await _until(func() -> bool: return ev.event.trapped, 6.0)
		await _wait(0.3)
		var stuck := p.global_position
		_key(KEY_W, true)
		await _wait(0.4)
		_key(KEY_W, false)
		_check("kiến sư tử: bị kẹp, không đi được", ev.event.trapped and p.stun > 0.0 and stuck.distance_to(p.global_position) < 0.05)
		var t := 0.0
		while ev.event and ev.event.trapped and t < 20.0:
			if mash:
				_key(KEY_SPACE, true)
				await _wait(0.08)
				_key(KEY_SPACE, false)
				await _wait(0.08)
				t += 0.16
			else:
				await get_tree().physics_frame
				t += 1.0 / 60.0
		if mash:
			_check("kiến sư tử: bấm Space liên tục thì thoát nhanh (%.1f giây)" % t, t < 4.0)
		else:
			_check("kiến sư tử: không bấm cũng được thả (%.1f giây)" % t, t < 9.5)
		await _wait(0.5)
		_check("kiến sư tử: bật khỏi hố", p.clearance > 1.0 and p.stun <= 0.0)
		await _finish("antlion")
	await _begin("antlion")
	ev._time = EventDirector.WARN - 0.5
	_key(KEY_SPACE, true)
	await _wait(0.05)
	_key(KEY_SPACE, false)
	await _wait(0.1)
	_key(KEY_SPACE, true)
	var caught := false
	for i in 900:
		await get_tree().physics_frame
		caught = caught or (ev.event != null and ev.event.trapped)
	_key(KEY_SPACE, false)
	_check("kiến sư tử: đang bay thì vồ hụt", not caught)
	await _finish("antlion")


func _bang() -> void:
	await _wind_test("blizzard", "frost")
	var calm := await _speed()
	await _begin("snowfall")
	await _peak()
	var slow := await _speed()
	_check("tuyết rơi: đi chậm vừa phải (%.1f / %.1f m/s)" % [slow, calm], slow < calm * 0.92 and slow > calm * 0.6)
	_check("tuyết rơi: tuyết bám kính (%.2f)" % ev.fx.shown.frost, ev.fx.shown.frost > 0.25)
	await _finish("snowfall")
	for fly: bool in [false, true]:
		await _begin("avalanche")
		ev._time = EventDirector.WARN
		if fly:
			p.place_at(p.global_position, 14.0)
			_key(KEY_SPACE, true)
		var longest := 0.0
		var hold := 0.0
		for i in 600:
			await get_tree().physics_frame
			hold = hold + 1.0 / 60.0 if p.stun > 0.0 else 0.0
			longest = maxf(longest, hold)
			if ev.event == null or (ev.event.front >= Avalanche.PAST and p.stun <= 0.0):
				break
		if fly:
			_key(KEY_SPACE, false)
			_check("tuyết lở: bay lên thì tránh được", ev.event != null and not ev.event.struck and longest == 0.0)
		else:
			_check("tuyết lở: đứng yên thì bị vùi %.1f giây rồi đi tiếp được" % longest, ev.event != null and ev.event.struck and longest > 1.0 and longest <= 2.5)
		await _finish("avalanche")


func _lua() -> void:
	await _twister_test("fire_tornado")
	await _begin("eruption")
	await _peak()
	var shake := 0.0
	for i in 420:
		await get_tree().physics_frame
		shake = maxf(shake, p.shake)
	_check("núi lửa: đá rơi quanh người (%d viên), đất rung (%.2f)" % [ev.event.landed, shake], ev.event.landed >= 3 and shake > 0.4)
	_home()
	await _wait(0.5)
	var before: int = ev.event.hits
	for i in 300:
		for b in ev.event._bombs:
			if b.t >= 0.0:
				b.to = ev.event.on_ground(p.global_position.normalized())
		await get_tree().physics_frame
		if ev.event.hits > before:
			break
	_check("núi lửa: đứng trong vòng đỏ thì bị hất, choáng %.1f giây" % p.stun, ev.event.hits > before and p.stun > 0.0 and p.stun <= 1.1)
	await _finish("eruption")


func _bun() -> void:
	var calm := await _speed()
	await _begin("fog")
	await _peak()
	var slow := await _speed()
	_check("sương mù: màn hình mờ (%.2f), bản đồ mất sóng (%.2f)" % [ev.fx.shown.blur, game.hud.minimap.signal_lost], ev.fx.shown.blur > 0.6 and game.hud.minimap.signal_lost > 0.8)
	_check("sương mù: đi chậm (%.1f / %.1f m/s)" % [slow, calm], slow < calm * 0.9)
	p.fishing.fish = FishCatalog.fish("ca_sau")
	p.fishing._spot = game.planet.fishing_spot(p.global_position)
	p.fishing._float_dir = ev.event.ground_at(0.0, 10.0).normalized()
	p.fishing._hook()
	await _wait(1.5)
	_check("sương mù: đang kéo cá thì bớt mờ (%.2f)" % ev.fx.shown.blur, ev.fx.shown.blur < 0.45)
	p.fishing.cancel()
	await _finish("fog")


func _tau() -> void:
	await _begin("magnetic")
	await _peak()
	p.place_at(game.planet.spawn_dir, 14.0)
	_key(KEY_SPACE, true)
	var broken := 0
	var worst := 0.0
	var from := p.altitude
	for i in 204:
		await get_tree().physics_frame
		broken += int(p.jet_broken)
		worst = maxf(worst, ev.fx.shown.tear)
	_key(KEY_SPACE, false)
	_check("điện từ: đai chập chờn (hỏng %d%% thời gian) nhưng vẫn lên được %.0f m" % [broken * 100 / 204, p.altitude - from], broken > 60 and broken < 140 and p.altitude - from > 10.0)
	_check("điện từ: màn hình nhiễu (%.2f)" % worst, worst > 0.5)
	_home()
	ev.event._numb = 0.0
	p.stun = 0.0
	await _wait(0.3)
	ev.event._on_struck(p.global_position + p.up_direction.cross(Vector3.RIGHT).normalized() * 5.0)
	_check("điện từ: sét đánh sát bên thì tê liệt %.1f giây" % p.stun, ev.event.shocks > 0 and p.stun > 0.0 and p.stun <= 2.5)
	Settings.calm = true
	await _wait(3.0)
	_check("bật giảm rung/chớp thì nhiễu nhẹ hẳn (%.2f)" % ev.fx.shown.tear, ev.fx.shown.tear < 0.3)
	Settings.calm = false
	await _finish("magnetic")


func _nuoc() -> void:
	await _begin("rain")
	await _peak()
	_check("mưa: giọt nước trên kính (%.2f), đi chậm x%.2f" % [ev.fx.shown.drops, p.slow], ev.fx.shown.drops > 0.6 and p.slow < 0.9)
	var flash := 0.0
	for i in 700:
		await get_tree().process_frame
		flash = maxf(flash, game.planet.flash)
	_check("mưa: có sấm chớp (%.2f)" % flash, flash > 0.3)
	await _finish("rain")
	_check("tạnh mưa thì hết chớp", game.planet.flash == 0.0)
