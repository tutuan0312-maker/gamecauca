class_name Vitals
extends Node3D
## Máu, năng lượng đai tên lửa, thân nhiệt; chết và hồi sinh ở Verdant.
## Máu, thân nhiệt và vật phẩm nằm trong Progress để được lưu; năng lượng thì không cần lưu.


const LIFT := 7.0      ## năng lượng mất mỗi giây khi bay lên
const SPRINT := 4.0    ## và khi giữ Shift lúc bay
const REST := 24.0     ## hồi mỗi giây khi đứng dưới đất
const GLIDE := 7.0     ## hồi mỗi giây khi rơi chậm
const RESTART := 15.0  ## cạn sạch thì phải hồi tới mức này đai mới đẩy lên lại
const PICK := 3.6      ## lại gần túi đồ rơi thế này thì nhặt được
const GONE := 0.3      ## gục mà rơi đồ thì mất hẳn chừng này phần, túi rơi giữ phần còn lại
const WEAK := 0.7      ## và tỉnh lại với chừng này phần máu

var energy := 100.0
var god := false       ## bất tử (bảng admin)
var immune := false    ## không dính hiệu ứng nào: choáng, gió, độc, nhiễu, nóng lạnh (bảng admin)
var endless := false   ## năng lượng không hao, thân nhiệt không đổi (bảng admin)
var dead := false
var feels := 0         ## -1: ở lại đây thì sẽ quá lạnh, 1: sẽ quá nóng, 0: chịu được
var burning := false   ## đang mất máu vì nóng hoặc lạnh
var soothe := 0.0      ## thuốc điều nhiệt còn tác dụng bao nhiêu giây
var cloak := 0.0       ## còn tàng hình bao nhiêu giây
var black := 0.0       ## 0..1, màn hình tối đen khi chết
var last_drink := "health"  ## loại thuốc vừa uống, bấm nhanh ~ là uống lại

var _game: SolarSystem
var _p: Player
var _spent := false
var _idle := 0.0
var _flash := 0.0
var _dirty := false
var _save_in := 15.0
var _bag: Node3D
var _bag_home := ""
var _lost := 0         ## lần gục vừa rồi mất hẳn mấy viên ngọc
var _told_full := false ## đã báo túi đầy trong lần tới gần túi rơi này


func setup(game: SolarSystem) -> void:
	_game = game
	_p = game.player
	_p.vitals = self
	if Progress.testing:
		god = true
		endless = true
	if Progress.hp <= 0.0:
		Progress.hp = 100.0


func safe() -> bool:
	return _p.piloting or _p.carried or _game.clips.on


## Còn đủ năng lượng để đai đẩy lên hoặc bay nhanh không.
func can_lift() -> bool:
	return endless or not _spent


func _physics_process(delta: float) -> void:
	if _game == null:
		return
	_flash = move_toward(_flash, 0.0, delta * 1.6)
	if cloak > 0.0:
		if cloak > 5.0 and cloak - delta <= 5.0:
			Sound.ui("ring_low")
			_p.say("Còn 5 giây tàng hình")
		cloak = maxf(cloak - delta, 0.0)
		if cloak == 0.0:
			_p.say("Hết tàng hình, thú dữ lại thấy bạn")
	_p.body.set_ghost(cloak > 0.0)
	black = move_toward(black, float(dead), delta * (0.7 if dead else 1.2))
	if dead:
		_p.stun = 0.5
	else:
		_burn(delta)
		_weather_body(delta)
		_watch_bag()
	var fx := _game.events.fx
	var low := clampf((35.0 - Progress.hp) / 35.0, 0.0, 1.0)
	var beat := 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.005) * float(not Settings.calm)
	fx.levels.hurt = clampf(low * 0.8 * beat + _flash * (0.4 if Settings.calm else 0.8), 0.0, 1.0)
	fx.levels.dim = clampf((15.0 - Progress.hp) / 15.0, 0.0, 1.0)
	_save_in -= delta
	if _dirty and _save_in <= 0.0:
		flush()


func _burn(delta: float) -> void:
	var near := _p.pull()
	var flying := _p.mode == Player.Mode.FLY and not safe() and not _p.free
	var use := 0.0
	if flying and _p.jet == 2:
		use += LIFT
	if flying and _p.sprinting():
		use += SPRINT
	_idle = 0.0 if use > 0.0 else _idle + delta
	if use > 0.0:
		energy -= use * near * (1.0 - Perks.share("jet")) * delta
	elif _idle > 0.5:
		energy += (GLIDE if flying else REST) * delta
	if endless:
		energy = 100.0
	energy = clampf(energy, 0.0, 100.0)
	if energy <= 0.0 and not _spent:
		_spent = true
		Sound.play("jet_off", 5.0)
		_p.say("Hết năng lượng. Thả Space, đai sẽ tự hồi")
	elif energy >= RESTART:
		_spent = false


## Thân nhiệt trôi dần theo trời, vòng điều nhiệt chặn bớt. Quá nóng hoặc quá lạnh thì mất máu.
func _weather_body(delta: float) -> void:
	soothe = maxf(soothe - delta, 0.0)
	var goal := Rules.body_goal(_game.temperature_at(_p.global_position), Rules.block())
	if safe() or endless or immune or soothe > 0.0:
		goal = Rules.NORMAL
	var was := feels
	feels = 1 if goal > Rules.HOT else -1 if goal < Rules.COLD else 0
	var away := absf(goal - Rules.NORMAL) > absf(Progress.warmth - Rules.NORMAL)
	Progress.warmth = lerpf(Progress.warmth, goal, 1.0 - exp(-delta / (26.0 / float(Rules.now().wear) if away else 9.0)))
	_dirty = _dirty or away and feels != 0
	if was == 0 and feels != 0:
		_p.say("%s! Thân nhiệt đang %s dần" % (["Nóng quá", "tăng"] if feels > 0 else ["Lạnh quá", "giảm"]))
	var over := maxf(Progress.warmth - Rules.HOT, Rules.COLD - Progress.warmth)
	var harm := over > 0.0 and not endless and not immune and not safe()
	if harm:
		if not burning:
			_game.events.fx.say("QUÁ NÓNG" if Progress.warmth > Rules.NORMAL else "QUÁ LẠNH", "Đang mất máu. Giữ ~ chọn thuốc điều nhiệt, hoặc lên tàu tránh", 4.5)
		hurt(minf(0.5 + 1.5 * over, 6.0) * delta, "quá nóng" if Progress.warmth > Rules.NORMAL else "quá lạnh", false)
	burning = harm


## Trúng đòn. sharp = một cú đánh (người giật lùi, màn hình chớp đỏ); không thì là mất máu từ từ.
func hurt(amount: float, why: String, sharp := true) -> float:
	if dead or god or safe() or amount <= 0.0:
		return 0.0
	var lost := minf(amount * float(Rules.now().damage), Progress.hp)
	Progress.hp -= lost
	_dirty = true
	if sharp:
		_flash = maxf(_flash, 0.35 + lost / 60.0)
		_p.body.flinch = 1.0
		Sound.play("hit_big" if lost >= 22.0 else "hit")
		if Progress.hp > 0.0:
			Sound.play("cat_hurt")
		Sound.duck(0.5, 0.5)
	if Progress.hp <= 0.0:
		_die(why)
	return lost


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mark_spot") and not event.is_echo() and free_hands() and not _p.piloting and not _p.in_space():
		_game.mark_here()


## Q và E có đang rảnh không: lúc câu hay cưỡi thú chúng là phím giằng co, bấm trễ một nhịp cũng không được làm việc khác.
func free_hands() -> bool:
	return _game != null and not dead and not _game.clips.on and not _p.riding and not _p.carried and not _p.fishing.busy() and not _p.fishing.resting()


## Dùng một vật phẩm trong túi. Trả về true nếu đã dùng.
func use(id: String) -> bool:
	var item: Dictionary = Rules.ITEMS[id]
	var full: bool = {health = Progress.hp >= Rules.max_hp(), thermo = soothe > item.gives - 5.0, cloak = cloak > item.gives - 3.0}[id]
	if Progress.item_count(id) <= 0:
		Sound.ui("ui_deny")
		_p.say("Hết %s. Mua ở cửa hàng trên Verdant" % item.name.to_lower())
		return false
	if full:
		Sound.ui("ui_deny")
		_p.say({health = "Máu đang đầy", thermo = "Thuốc vẫn còn tác dụng", cloak = "Bạn đang tàng hình"}[id])
		return false
	Progress._put(Progress.items, id, Progress.item_count(id) - 1)
	Progress.tidy()
	match id:
		"health": Progress.hp = minf(Progress.hp + item.gives, Rules.max_hp())
		"thermo":
			Progress.warmth = Rules.NORMAL
			soothe = item.gives
		"cloak": cloak = item.gives
	last_drink = id
	Sound.ui({health = "drink", thermo = "drink_warm", cloak = "cloak_on"}[id])
	_p.say("Đã dùng %s" % item.name.to_lower())
	flush()
	Progress.changed.emit()
	return true


## Lưu lại nếu có gì vừa đổi.
func settle() -> void:
	if _dirty:
		flush()


func flush() -> void:
	_dirty = false
	_save_in = 15.0
	Progress.save_game()


# ---------------------------------------------------------------- chết và hồi sinh

func _die(why: String) -> void:
	dead = true
	cloak = 0.0
	Progress.hp = 0.0
	_game.events.stop()
	_p.fishing.cancel()
	_p.body.fallen = 1.0
	Sound.play("cat_die")
	Sound.play("faint")
	var dropped := _drop_items()
	flush()
	_game.events.fx.say("BẠN ĐÃ GỤC", "Vì %s. Đang đưa về Verdant…" % why, 3.4)
	await get_tree().create_timer(3.0, false).timeout
	await _game.jump_to("goc")
	if not is_inside_tree():
		return
	Progress.hp = Rules.max_hp() * (WEAK if dropped else 1.0)
	Progress.warmth = Rules.NORMAL
	energy = 100.0
	_p.body.fallen = 0.0
	_p.stun = 0.0
	dead = false
	flush()
	Sound.play("reborn")
	_game.events.fx.say("BẠN TỈNH LẠI Ở VERDANT", "%sPhần còn lại nằm trong túi rơi ở %s, tới đó sẽ thấy trên bản đồ nhỏ" % ["Mất hẳn %d viên ngọc. " % _lost if _lost > 0 else "", PlanetData.find(Progress.drop.planet).name] if dropped else "Đồ đạc vẫn còn đủ", 6.0)


## Rơi hết ngọc (trừ Ngọc Thế Giới) và nửa số gemi. Trong đó GONE phần mất hẳn, phần còn lại nằm trong túi rơi tại chỗ.
## Viên nào mất là ngẫu nhiên. Gói hàng đang giao cũng nằm trong túi rơi. Thuốc và đồ trong rương không bao giờ rơi. Túi cũ chưa nhặt thì gộp vào túi mới.
func _drop_items() -> bool:
	var half := Progress.gemi / 2
	var pile: Array[String] = []
	for id: String in Progress.gems:
		for i in Progress.gem_count(id) if id != FishCatalog.LAST.id else 0:
			pile.append(id)
	if Rules.keeps_items() or (half == 0 and pile.is_empty() and Progress.count(VillageData.PARCEL) == 0):
		return false
	pile.shuffle()
	_lost = floori(pile.size() * GONE + 0.001)
	var gems := {}
	for id in pile.slice(_lost):
		gems[id] = int(gems.get(id, 0)) + 1
	var old: Dictionary = Progress.drop.get("gems", {})
	for id: String in old:
		gems[id] = int(gems.get(id, 0)) + int(old[id])
	var dir := _p.global_position.normalized()
	var high := _p.global_position.length() if _p.is_on_floor() else _game.planet.floor_radius(dir)
	var at := dir * high
	var parcel: bool = Progress.count(VillageData.PARCEL) > 0 or Progress.drop.get("parcel", false)
	Progress.items.erase(VillageData.PARCEL)
	Progress.drop = {planet = _game.planet.planet_id, at = [at.x, at.y, at.z], gems = gems, gemi = half - floori(half * GONE + 0.001) + int(Progress.drop.get("gemi", 0))}
	if parcel:
		Progress.drop.parcel = true
	Progress.gemi -= half
	for id: String in Progress.gems.keys():
		if id != FishCatalog.LAST.id:
			Progress.gems.erase(id)
	Progress.tidy()
	_bag_home = ""
	return true


func drop_point() -> Vector3:
	var a: Array = Progress.drop.at
	var at := Vector3(a[0], a[1], a[2])
	# Túi rơi từ trước khi có làng: nền làng san lại thì nhấc túi lên mặt đất.
	var shape := _game.planet.shape
	if drop_here() and (shape.in_village(at.normalized(), 17.0) or shape.in_spot(at.normalized(), 9.0)):
		at = at.normalized() * maxf(at.length(), _game.planet.floor_radius(at))
	return at


func drop_here() -> bool:
	return not Progress.drop.is_empty() and Progress.drop.planet == _game.planet.planet_id


func _watch_bag() -> void:
	if not drop_here():
		if _bag:
			_bag.queue_free()
			_bag = null
		_bag_home = ""
		return
	if _bag == null or _bag_home != _game.planet.planet_id:
		if _bag:
			_bag.queue_free()
		_bag = _make_bag()
		add_child(_bag)
		_bag_home = _game.planet.planet_id
	if safe() or _p.global_position.distance_to(drop_point()) > PICK:
		_told_full = false
		return
	var count := 0
	var rest := 0
	var parcel := 0
	if Progress.drop.get("parcel", false):
		parcel = 1 - Progress.add(VillageData.PARCEL, 1)
		if parcel == 1:
			Progress.drop.erase("parcel")
		else:
			rest += 1
	for id: String in Progress.drop.gems.keys():
		var n := int(Progress.drop.gems[id])
		var left := Progress.add(id, n)
		count += n - left
		rest += left
		Progress.drop.gems[id] = left
		if left == 0:
			Progress.drop.gems.erase(id)
	var coins := int(Progress.drop.gemi)
	Progress.gemi += coins
	Progress.drop.gemi = 0
	# Túi không đủ chỗ thì phần dư nằm lại, chỉ báo một lần mỗi khi tới gần.
	if rest > 0 and count == 0 and coins == 0 and parcel == 0 and _told_full:
		return
	_told_full = rest > 0
	if count > 0 or coins > 0 or parcel > 0:
		Sound.play("ui_sell")
		_p.say("Nhặt lại được %d viên ngọc và %d gemi%s%s" % [count, coins, ", cùng gói hàng" if parcel > 0 else "", "   ·   túi đầy, còn %d món nằm lại" % rest if rest > 0 else ""])
	else:
		Sound.ui("ui_deny")
		_p.say("Túi đầy, còn %d món nằm trong túi rơi" % rest)
	if rest == 0:
		Progress.drop = {}
	flush()
	Progress.changed.emit()


func _make_bag() -> Node3D:
	var root := Node3D.new()
	var at := drop_point()
	root.transform = Transform3D(Basis(Quaternion(Vector3.UP, at.normalized())) if at.normalized().y > -0.9999 else Basis(Vector3.RIGHT, PI), at)
	var lp := LowPoly.new(8)
	lp.blob(Vector3(0, 0.36, 0), Vector3(0.46, 0.40, 0.40), "b5713f", 0.05, 9, 6)
	lp.cone(Vector3(0, 0.66, 0), 0.16, 0.24, 0.24, 8, "8a5230")
	lp.box(Vector3(0, 0.70, 0), Vector3(0.40, 0.08, 0.40), "ffcf5a")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	var sack := MeshInstance3D.new()
	sack.mesh = lp.mesh(mat)
	root.add_child(sack)
	# Cột sáng để thấy từ xa.
	var tube := CylinderMesh.new()
	tube.top_radius = 0.05
	tube.bottom_radius = 0.35
	tube.height = 26.0
	tube.cap_top = false
	tube.cap_bottom = false
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = Color(1.0, 0.75, 0.3, 0.35)
	glow.disable_fog = true
	tube.material = glow
	var beam := MeshInstance3D.new()
	beam.mesh = tube
	beam.position.y = 13.0
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(beam)
	return root
