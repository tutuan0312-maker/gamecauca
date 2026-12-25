class_name HardZone
extends Site
## Khu khó, mỗi hành tinh một khu. Luật chung: thắp ba cột đèn theo thứ tự rồi bấm F mở rương ở giữa.
## Trong khu đai tên lửa bị khoá, phải tự đi và nhảy. Rơi hay trượt thì mất máu
## và quay lại cột đèn vừa thắp. Tự bước ra khỏi vòng thì đèn tắt hết, và chỉ vào lại được bằng lối vào.
## Mở rương xong thì khu yên lại một lúc.

## wide: bán kính vòng thử thách, mét.
const INFO := {
	"goc": {name = "Stormcloud Isle", hint = "Mây tan dưới chân, sét đánh vào vòng đỏ, gió đẩy khi đang nhảy", wide = 35.5},
	"cat": {name = "Worm Gulch", hint = "Chạy nhảy trên cát là gọi sâu cát. Đi bộ thôi, đứng trên đá thì an toàn", wide = 35.5},
	"bun": {name = "Snoozing Croc Marsh", hint = "Tai chúng rất thính. Đi thật khẽ, đừng chạy nhảy hay giẫm cành khô", wide = 34.0},
	"tau": {name = "Engine Heart", hint = "Nhảy qua tia đỏ dưới chân, đừng để tia tím trên cao quét trúng", wide = EngineCore.LONG},
	"nuoc": {name = "Eye of the Storm", hint = "Lá sen chìm khi đứng lâu, lá vàng chìm nhanh hơn. Dưới nước có đàn cá mập", wide = 33.2},
	"bang": {name = "Crackle Lake", hint = "Tảng băng nào giẫm lên cũng vỡ, tảng sẫm màu vỡ ngay", wide = TerrainShape.LAKE + 0.5},
	"lua": {name = "The Crater's Maw", hint = "Dung nham dâng lên từng đợt. Chỉ các trụ có đèn là đủ cao", wide = 24.5},
}
const DONE := Color("4dff8a")   ## đèn đã thắp
const TODO := Color("ff4a3a")   ## đèn phải tới
const AGAIN := 180.0    ## rương đầy lại sau chừng này giây, tính theo đồng hồ máy nên đổi hành tinh hay thoát game cũng không lách được
const FIRST_PRIZE := 200
const NEXT_PRIZE := 60
const NEAR := 280.0     ## xa hơn thì khu nằm im
const DOOR := 7.0       ## lối vào rộng chừng này mét về mỗi bên

var opened := false
var calm := false          ## tắt mọi mối nguy (bài kiểm tra)
var lamps: Array[Dictionary] = []   ## {at, orb, light, beam}
var chest := {}                     ## {at, lid, glow, beam}
var safe := Vector3.ZERO            ## rơi thì quay lại đây

var _entry := Vector3.ZERO
var _came := 0.0           ## lúc bước vào khu
var _hinted := -99.0       ## lúc hiện lời dặn gần nhất
var _lost := 0.0           ## >0: vừa mất đèn, cả ba cột đang chớp đỏ


static func create(id: String) -> HardZone:
	match id:
		"goc": return StormIsle.new()
		"cat": return AntlionValley.new()
		"bun": return CrocMarsh.new()
		"tau": return EngineCore.new()
		"nuoc": return StormEye.new()
		"bang": return CrackedLake.new()
		"lua": return Crater.new()
		_: return HardZone.new()


## Dựng hình, chạy được trong luồng phụ.
func build(p_planet: Planet) -> void:
	planet = p_planet
	info = INFO.get(planet.planet_id, {})
	if info.is_empty():
		return
	rng.seed = PlanetData.seed_of(planet.data) + 95
	process_priority = 6
	center = planet.shape.arena
	gate = planet.shape.gate
	level = planet.shape.arena_level
	make()
	_add_common()


func wake(p_game: SolarSystem) -> void:
	game = p_game
	p = game.player
	opened = not info.is_empty() and rest() > 0.0


## Lớp con dựng khu của mình ở đây: gọi add_lamp() ba lần, add_chest() một lần, đặt `safe`.
func make() -> void:
	pass


## Mối nguy của khu, chạy mỗi khung hình khi người chơi ở gần.
func tick(_delta: float) -> void:
	pass


## Người chơi đang ở trong khu không (chưa tính độ cao riêng của từng khu).
func holds(pos: Vector3) -> bool:
	return pos.dot(center) > 0.0 and reach(pos) < info.wide and absf(high(pos)) < 15.0


## Đang chơi: đai tên lửa bị khoá, tàu không gọi được.
func showing() -> bool:
	return inside and not opened


## Vừa bước qua vòng đúng ở lối vào, chứ không phải từ trên trời hay từ phía khác.
func through_gate() -> bool:
	var at := polar(p.global_position)
	return reach(p.global_position) > info.wide - 4.0 and absf(wrapf(at.x - polar(_entry).x, -PI, PI)) * at.y < DOOR and high(p.global_position) < high(_entry) + 6.0


func pips() -> int:
	return lamps.size()


func dangerous() -> bool:
	return inside and not opened and not calm


## Chạy cả khi người chơi ở xa khu.
func roam(_delta: float) -> void:
	pass


func _process(delta: float) -> void:
	if game == null or info.is_empty():
		return
	time += delta
	var far := p.global_position.distance_to(middle())
	visible = far < NEAR + 120.0
	var was := inside
	inside = far < NEAR and not game.vitals.safe() and not game.vitals.dead and holds(p.global_position)
	if not opened:
		if inside and not was and not through_gate():
			_send_to_gate()
		elif was and not inside:
			_leave()
	p.no_fly = inside and not opened
	if inside and not was:
		_came = time
		if not opened:
			_welcome()
	roam(delta)
	if far > NEAR:
		return
	if not inside and opened and rest() <= 0.0:
		reset()
	tick(delta)
	_step_common(delta)
	_watch()
	_lost = maxf(_lost - delta, 0.0)
	_draw_lights()


func _welcome() -> void:
	if time - _hinted < 25.0:
		return
	_hinted = time
	Sound.play("zone_in")
	game.events.fx.say(info.name.to_upper(), info.hint + ". Thắp đủ ba cột đèn thì rương ở giữa mở khoá. Ra khỏi vòng là đèn tắt hết", 7.5)


func _send_to_gate() -> void:
	inside = false
	p.put(gate_point())
	p.look_toward(middle())
	p.stun = 0.3
	Sound.play("cloud_gone")
	game.events.fx.say(info.name.to_upper(), "Phải đi vào từ lối vào này", 4.0)


## Vừa ra khỏi vòng, dù tự bước ra hay bị đánh văng ra: mất hết đèn.
func _leave() -> void:
	var had := lit
	reset()
	if had > 0 and not game.vitals.dead:
		_lost = 1.5
		game.events.fx.say("Ra khỏi vòng, đèn tắt hết", "Vào lại từ lối vào rồi thắp từ đèn đầu tiên", 4.0)


func reset() -> void:
	if opened and rest() > 0.0:
		return
	if lit > 0 and not opened:
		Sound.play("lamp_out")
	lit = 0
	opened = false
	safe = _entry
	for l in lamps:
		l.light.visible = false


## Chỗ đứng ở lối vào.
func gate_point() -> Vector3:
	return _entry + _entry.normalized() * 0.4


func set_entry(at: Vector3) -> void:
	_entry = at
	safe = at


# ---------------------------------------------------------------- đèn và rương

func _watch() -> void:
	if not inside or p.stun > 0.0:
		return
	if lit < lamps.size():
		var l := lamps[lit]
		if p.global_position.distance_to(l.at) < 2.4 and p.is_on_floor():
			lit += 1
			Sound.play("lamp_on", 0.0, 0.9 + 0.12 * lit)
			if lit == lamps.size():
				Sound.play("chest_ready")
			safe = p.global_position
			l.light.visible = true
			_shake = 0.3
			game.events.fx.say("Đèn %d / %d" % [lit, lamps.size()], "Rương đã mở khoá, tới giữa khu rồi bấm F" if lit == lamps.size() else "Rơi thì quay lại cột đèn này", 3.0)


## Còn bao nhiêu giây nữa rương mới đầy lại.
func rest() -> float:
	var past := Time.get_unix_time_from_system() - float(Progress.chests.get(planet.planet_id, 0.0))
	return 0.0 if past < 0.0 else maxf(AGAIN - past, 0.0)


## Đang đứng ngay trước rương.
func at_chest() -> bool:
	return not chest.is_empty() and p.global_position.distance_to(chest.at) < 2.7


## Đủ đèn, rương chờ mở.
func ready() -> bool:
	return inside and not opened and not lamps.is_empty() and lit == lamps.size() and p.stun <= 0.0


func open_chest() -> void:
	opened = true
	Progress.chests[planet.planet_id] = Time.get_unix_time_from_system()
	Sound.play("chest")
	Sound.play("cat_happy")
	Sound.duck(0.3, 2.5)
	hush()
	var id := planet.planet_id
	var first := not Progress.zones.has(id)
	var prize := FIRST_PRIZE if first else NEXT_PRIZE
	Progress.zones[id] = int(Progress.zones.get(id, 0)) + 1
	Progress.gemi += prize
	var over := 0
	if first:
		for item: String in ["health", "cloak"]:
			over += Progress.give(item, 1)
	Progress.save_game()
	Progress.changed.emit()
	game.events.fx.say("ĐÃ VƯỢT QUA %s!" % info.name.to_upper(), "+%d gemi%s   ·   %d / %d khu khó" % [prize, ", 1 bình máu, 1 thuốc che giấu%s" % (" (túi đầy, đã vào rương)" if over > 0 else "") if first else "", Progress.zones.size(), INFO.size()], 7.0)


func add_lamp(at: Vector3) -> void:
	var root := Node3D.new()
	root.transform = upright(at, rng.randf() * TAU)
	add_child(root)
	var lp := LowPoly.new(lamps.size() + 3)
	lp.grad = 0.2
	lp.cone(Vector3(0, -0.2, 0), 0.42, 0.30, 0.45, 6, "4a4654")
	lp.cone(Vector3(0, 0.2, 0), 0.13, 0.09, 1.5, 6, "6b6474")
	lp.cone(Vector3(0, 1.62, 0), 0.10, 0.34, 0.22, 6, "4a4654")
	_mesh(lp, root)
	var orb := LowPoly.new(5)
	orb.blob(Vector3(0, 2.08, 0), Vector3(0.24, 0.30, 0.24), "ffffff", 0.0, 8, 6)
	var ball := _mesh(orb, root, true)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.3, 0)
	light.light_color = DONE
	light.light_energy = 2.0
	light.omni_range = 11.0
	light.visible = false
	root.add_child(light)
	lamps.append({at = at, orb = ball.material_override, light = light, beam = _beam(root)})


func add_chest(at: Vector3, yaw := 0.0) -> void:
	var root := Node3D.new()
	root.transform = upright(at, yaw)
	add_child(root)
	var lp := LowPoly.new(9)
	lp.box(Vector3(0, 0.35, 0), Vector3(1.3, 0.7, 0.85), "8a5530")
	for x: float in [-0.45, 0.45]:
		lp.box(Vector3(x, 0.36, 0), Vector3(0.14, 0.74, 0.89), "e0b04a")
	_mesh(lp, root)
	var top := LowPoly.new(10)
	top.box(Vector3(0, 0.12, -0.42), Vector3(1.34, 0.26, 0.89), "9c6238")
	top.box(Vector3(0, 0.29, -0.42), Vector3(1.10, 0.12, 0.60), "9c6238")
	for x: float in [-0.45, 0.45]:
		top.box(Vector3(x, 0.13, -0.42), Vector3(0.14, 0.30, 0.93), "e0b04a")
	top.box(Vector3(0, 0.02, -0.88), Vector3(0.22, 0.26, 0.08), "ffd75a")
	var lid := _mesh(top, root)
	lid.position = Vector3(0, 0.70, 0.42)
	var gold := LowPoly.new(11)
	gold.blob(Vector3(0, 0.62, 0), Vector3(0.52, 0.16, 0.32), "ffffff", 0.2, 8, 4)
	var shine := _mesh(gold, root, true)
	chest = {at = at, lid = lid, glow = shine.material_override, beam = _beam(root)}


## Đèn kế tiếp có cột sáng đỏ gọi tới, đèn đã thắp thì xanh; đủ ba đèn thì rương sáng lên.
func _draw_lights() -> void:
	var beat := 0.65 + 0.35 * sin(time * 4.0)
	for i in lamps.size():
		var on := i < lit
		var next := i == lit and not opened
		var tone := DONE if on else TODO if next or _lost > 0.0 else Color("6a6478")
		lamps[i].orb.set_shader_parameter("tint", tone)
		lamps[i].orb.set_shader_parameter("glow_color", tone)
		lamps[i].orb.set_shader_parameter("glow_energy", 1.8 if on else 3.0 * float(fmod(_lost, 0.3) > 0.12) if _lost > 0.0 else 1.4 * beat if next else 0.0)
		lamps[i].beam.albedo_color = Color(tone, 0.10 if on else 0.42 * beat if next else 0.0)
	var ready := lit == lamps.size()
	chest.lid.rotation.x = lerpf(chest.lid.rotation.x, 1.9 if opened else 0.0, 0.08)
	chest.glow.set_shader_parameter("tint", Color("ffd75a"))
	chest.glow.set_shader_parameter("glow_color", Color("ffb83c"))
	chest.glow.set_shader_parameter("glow_energy", 1.2 if opened else 0.0)
	chest.beam.albedo_color = Color(Color("ffd75a"), 0.5 * beat if ready and not opened else 0.0)


# ---------------------------------------------------------------- sát thương

## Rơi xuống nước, dung nham...: mất máu rồi quay lại chỗ an toàn gần nhất.
func dunk(amount: float, why: String, text: String) -> void:
	if game.vitals.safe() or game.vitals.dead:
		return
	_shake = 0.6
	Sound.play({"lua": "fire_hit", "goc": "cloud_gone"}.get(planet.planet_id, "splash_big"))
	if time - _came > 4.0:  # vừa bay lạc vào khu nên bị rơi thì không trừ máu
		game.vitals.hurt(amount, why)
	if game.vitals.dead:
		return
	p.put(safe + safe.normalized() * 0.3)
	p.stun = 0.4
	p.say(text)
