class_name Touch
extends Node3D
## Những việc nhỏ làm bằng phím F với thứ ở ngay trước mặt: mở rương, nói chuyện, đồ đạc trong làng (Handles.gd), vuốt ve thú hiền, cho quạ ăn, gãi mai rùa,
## và ăn vặt lúc ngồi ghế nghỉ.
## Mỗi lúc chỉ nhắc một việc; lời nhắc nằm trong `prompt`, FishingHud hiện ra.

const NEAR := 2.7        ## tới gần thế này thì vuốt ve được
const CROWS := 17.0      ## quạ nhút nhát nên cho ăn được từ xa
const FRIEND := 28.0     ## được vuốt ve thì đi theo bao nhiêu giây
const GIFT_EVERY := 180.0 ## quạ đền ơn nhiều nhất mỗi chừng này giây một lần
const GIFT := 10
const PETS := {"sheep": "cừu mây", "camel": "lạc đà", "penguin": "cánh cụt"}
const SNACK_EVERY := 180.0
const SNACK_HP := 10.0    ## ăn vặt được thêm chừng này máu, thân nhiệt về gần mức thường một nửa
## hành tinh -> [việc, câu nói sau khi ăn, tiếng]
const SNACKS := {
	"goc": ["ăn bánh mì kẹp cá", "Vỏ bánh giòn rụm. Vụn rơi đầy ria", "drink"],
	"cat": ["uống nước chanh đá", "Mát tới tận chóp đuôi", "drink"],
	"nuoc": ["ăn cơm nắm rong biển", "Mặn vừa đủ. Chắc do gió biển", "drink"],
	"bun": ["húp súp bí đỏ", "Ngọt và ấm. Ngồi giữa nghĩa địa mà thấy như ở nhà", "drink_warm"],
	"bang": ["uống sô cô la nóng", "Khói bay lên mờ cả kính râm", "drink_warm"],
	"lua": ["nướng kẹo dẻo", "Giơ ra một giây là chín. Hơi cháy, nhưng ngon", "fire_hit"],
	"tau": ["ăn đồ hộp phi hành đoàn", "Hạn dùng in trên nắp đã mờ. Thôi, kệ", "drink"],
	"cuoi": ["pha ấm trà cuối cùng", "Rót hai chén. Một chén để bên cạnh", "drink_warm"],
}
const TURTLE: Array[String] = [
	"Con rùa già thở dài một cái, cả mặt đất nhấp nhô theo",
	"Hình như bà rùa đang cười. Lá trên mai rung hết cả lên",
	"Rùa già ngủ gật mất rồi. Gãi khẽ thôi",
	"Từ dưới sâu vọng lên một tiếng ừm rất dài",
]

var prompt := ""
var game: SolarSystem

var _do := Callable()
var _or := Callable()      ## việc của phím E, chỉ có khi nằm trên giường
var _gift := 0.0
var _snack := 0.0
var _scratch := 0.0
var _turn := 0
var _hearts := CPUParticles3D.new()


func setup(p_game: SolarSystem) -> void:
	game = p_game
	top_level = true
	var lp := LowPoly.new(3)
	lp.glow = 0.6
	for s: float in [-1.0, 1.0]:
		lp.blob(Vector3(s * 0.055, 0.03, 0), Vector3(0.075, 0.07, 0.05), "ff6f91", 0.0, 7, 5)
	lp.cone(Vector3(0, -0.12, 0), 0.0, 0.115, 0.14, 7, "ff6f91")
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/PlanetShader.gdshader")
	_hearts.mesh = lp.mesh(mat)
	_hearts.emitting = false
	_hearts.one_shot = true
	_hearts.amount = 7
	_hearts.lifetime = 1.5
	_hearts.explosiveness = 0.55
	_hearts.spread = 38.0
	_hearts.initial_velocity_min = 0.7
	_hearts.initial_velocity_max = 1.4
	_hearts.gravity = Vector3.ZERO
	var fade := Curve.new()
	fade.add_point(Vector2(0, 0.2))
	fade.add_point(Vector2(0.2, 1))
	fade.add_point(Vector2(1, 0))
	_hearts.scale_amount_curve = fade
	add_child(_hearts)


func _process(delta: float) -> void:
	_gift -= delta
	_snack -= delta
	_scratch -= delta
	prompt = ""
	_do = Callable()
	_or = Callable()
	var p := game.player
	if game.vitals.dead or game.vitals.safe() or game.clips.on or p.fishing.busy() or p.stun > 0.0 or p.mode != Player.Mode.WALK:
		return
	if game.talk.on:
		return  # phím F đang lật lời thoại
	if p.perch.used:
		_perched()
		return
	if p.chair.used:
		_seated()
		return
	var zone := game.planet.zone
	if zone.at_chest():
		if zone.ready():
			prompt = "F: mở rương"
			_do = zone.open_chest
		elif zone.opened:
			var left := ceili(zone.rest())
			prompt = "Rương đầy lại sau %d:%02d" % [left / 60, left % 60] if left > 0 else "Rương đã đầy lại, ra khỏi khu rồi quay vào để thử thách lần nữa"
		return
	if zone.showing() or game.planet.secret.active or game.planet.secret.prompt != "" or game.shop_open() or game.stash_open() or game.closet_open() or p.ship.can_board():
		return
	if game.ride.near_post():
		prompt = game.ride.hint()
		if game.ride.rest() <= 0.0 and Progress.glove:
			_do = game.ride.call_beast
		return
	var bog: CrocPool = game.planet.find_child("CrocPool", false, false) if game.planet.planet_id == "bun" else null
	if bog and bog.has_gift(p.global_position):
		prompt = "F: lấy bình thuốc che giấu"
		_do = bog.take_gift.bind(p)
		return
	if game.nest.inside():
		prompt = game.nest.prompt()
		if prompt != "":
			_do = game.nest.use
			return
	var folk := game.talk.near()
	var thing := game.planet.village.handles.nearest(p) if game.planet.village else {}
	# Người có việc cần nói thì luôn được trước; không thì tuỳ đang nhìn ai, nhìn gì.
	if folk and (thing.is_empty() or game.errands.sign_of(folk.id) != "" or Handles.score(p, folk.global_position, TalkBox.REACH) <= thing.score + 0.25):
		prompt = "F: nói chuyện với %s" % folk.who.name
		_do = game.talk.open.bind(folk)
		return
	if not thing.is_empty():
		prompt = "F: " + game.planet.village.handles.words(thing)
		_do = game.planet.village.handles.use.bind(thing)
		return
	var pet := _nearest()
	if pet:
		prompt = "F: vuốt ve %s" % PETS[pet.kind]
		_do = _stroke.bind(pet)
	else:
		var crows := _crows()
		if not crows.is_empty():
			prompt = "F: rải vụn bánh cho quạ"
			_do = _feed.bind(crows)
		elif _scratch <= 0.0 and _on_neck():
			prompt = "F: gãi mai cho rùa già"
			_do = _rub


## Đang ngồi, nằm hay leo thang trong làng.
func _perched() -> void:
	var perch := game.player.perch
	prompt = perch.words()
	if perch.kind == "seat":
		if perch.act.has("play"):
			_do = game.planet.village.handles.touch.bind(perch.act)
		elif _snack <= 0.0:
			prompt = "F: %s   ·   Space: đứng dậy" % SNACKS[game.planet.planet_id][0]
			_do = _eat
		else:
			prompt = "Space: đứng dậy"
	elif perch.kind in ["bed", "scope"] and perch.sleep == 0:
		_do = perch.press
		if perch.kind == "bed":
			_or = perch.press.bind(true)


## Đang ngồi ghế: cho quạ ăn hoặc lấy đồ ăn vặt ra.
func _seated() -> void:
	var p := game.player
	if p.chair.sit < 1.0:
		return
	var crows := _crows()
	if not crows.is_empty():
		prompt = "F: rải vụn bánh cho quạ"
		_do = _feed.bind(crows)
	elif _snack <= 0.0:
		prompt = "F: " + SNACKS[game.planet.planet_id][0]
		_do = _eat


func _eat() -> void:
	var p := game.player
	var what: Array = SNACKS[game.planet.planet_id]
	_snack = SNACK_EVERY
	p.body.yank = 0.6
	Progress.hp = minf(Progress.hp + SNACK_HP, Rules.max_hp())
	Progress.warmth = lerpf(Progress.warmth, Rules.NORMAL, 0.5)
	Progress.note("snack")
	Progress.changed.emit()
	Sound.play(what[2], -3.0)
	Sound.play("cat_purr", -2.0)
	p.say("%s   ·   +%d máu" % [what[1], SNACK_HP])


## Phần mai phía trước, gần cổ rùa.
func _on_neck() -> bool:
	if game.planet.shape.turtles.is_empty() or not game.player.is_on_floor():
		return false
	var at := game.planet.shape.on_turtle(game.player.global_position.normalized())
	return at != Vector2.INF and at.y > 14.0 and absf(at.x) < 12.0


func _rub() -> void:
	var p := game.player
	_scratch = 20.0
	p.body.yank = 0.7
	p.shake = maxf(p.shake, 0.18)
	Sound.at("whale", p.global_position - p.up_direction * 6.0, 0.0, 0.6)
	Progress.note("pet_turtle")
	_hearts.global_position = p.global_position + p.look_direction() + p.up_direction * 0.6
	_hearts.direction = p.up_direction
	_hearts.restart()
	p.say(TURTLE[_turn % TURTLE.size()])
	_turn += 1


func _input(event: InputEvent) -> void:
	if _or.is_valid() and event.is_action_pressed("note_3") and not event.is_echo() and not get_tree().paused:
		get_viewport().set_input_as_handled()
		_or.call()
		return
	if _do.is_valid() and event.is_action_pressed("interact") and not event.is_echo() and not get_tree().paused:
		get_viewport().set_input_as_handled()
		_do.call()


func _nearest() -> Animal:
	var best: Animal = null
	var least := NEAR
	for one: Node3D in game.planet.fauna.animals:
		if one is Animal and one.visible and PETS.has(one.kind) and one.friend < FRIEND - 3.0:
			var far: float = one.global_position.distance_to(game.player.global_position)
			if far < least:
				least = far
				best = one
	return best


func _stroke(pet: Animal) -> void:
	var p := game.player
	var up := p.up_direction
	var to := pet.global_position - p.global_position
	p.face((to - up * to.dot(up)).normalized())
	p.body.yank = 0.8
	pet.friend = FRIEND
	pet.fear = 0.0
	_hearts.global_position = pet.global_position + up * 1.5
	_hearts.direction = up
	_hearts.restart()
	Sound.at(pet.kind, pet.global_position, 2.0)
	Sound.play("cat_happy", -3.0)
	Progress.note("pet_" + pet.kind)
	p.say("%s quý bạn rồi, nó sẽ đi theo một lúc" % Fauna.KINDS[pet.kind].name)


func _crows() -> Array[Animal]:
	var list: Array[Animal] = []
	for one: Node3D in game.planet.fauna.animals:
		if one is Animal and one.kind == "crow" and one.visible and one.friend <= 0.0 and one.global_position.distance_to(game.player.global_position) < CROWS:
			list.append(one)
	return list


func _feed(crows: Array[Animal]) -> void:
	var p := game.player
	p.body.yank = 1.0
	for one in crows:
		one.friend = FRIEND
	Sound.at("crow", crows[0].global_position, 3.0)
	Progress.note("pet_crow")
	if _gift <= 0.0:
		_gift = GIFT_EVERY
		Progress.gemi += GIFT
		Progress.save_game()
		Progress.changed.emit()
		Sound.play("ui_sell")
		p.say("Đàn quạ sà xuống. Một con nhả ra viên gemi sáng bóng: +%d" % GIFT)
	else:
		p.say("Đàn quạ sà xuống quanh chân bạn")
