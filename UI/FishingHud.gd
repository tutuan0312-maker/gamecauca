class_name FishingHud
extends CanvasLayer
## Thanh lực quăng, thẻ cá vừa câu, chỉ đường tới đảo mây.

var _player: Player
var _fishing: Fishing
var _tell_time := 0.0
var _badge_time := 0.0
var _cheer: Array[String] = []  ## tiếng mừng chờ thẻ cá hiện ra

var _tell := UiKit.label("", 22, Color.WHITE, true)
var _prompt := KeyPrompt.new()
var _power := UiKit.bar(Color(0.55, 0.85, 1.0))
var _notes := NoteField.new()
var _alert := UiKit.label("CÁ CẮN CÂU!", 46, UiKit.GOLD, true)
var _card := PanelContainer.new()
var _card_text := VBoxContainer.new()
var _got: Label    ## dòng ngọc trên thẻ cá
var _full: Label   ## dòng báo túi đầy
var _badge := PanelContainer.new()
var _badge_text := UiKit.label("", 26, UiKit.GOLD, true)
var _marker := UiKit.label("", 17, Color.WHITE, true)
var _marker_goal := UiKit.label("", 18, Color("7fe8ff"), true)  ## chỗ đang theo dõi trên bản đồ lớn
var _marker_gale := UiKit.label("", 17, Color("ffe04a"), true)  ## vùng bão ở hành tinh Nước
var _marker_pool := UiKit.label("", 17, UiKit.GOLD, true)  ## vùng câu riêng
var _marker_zone := UiKit.label("", 17, Color("ff8a70"), true)  ## khu khó, chỉ hiện khi đã ở gần


func setup(player: Player) -> void:
	_player = player
	_fishing = player.fishing
	_fishing.message.connect(_say)
	_player.notice.connect(_say)
	_fishing.caught.connect(_show_card)
	_fishing.swapped.connect(_show_swap)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	column.offset_bottom = -108  # chừa chỗ cho thanh đồ và dòng tên phía trên nó
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BEGIN
	column.add_theme_constant_override("separation", 8)
	column.alignment = BoxContainer.ALIGNMENT_END
	add_child(column)
	_notes.fishing = _fishing
	_fishing.judged.connect(_notes.flash)
	_fishing.deeper.connect(func(stage: int, all: int) -> void: _say("Nó lặn sâu hơn! Chặng %d / %d" % [stage, all]))
	add_child(_notes)
	var ride := RideHud.new()
	ride.ride = player.game.ride
	add_child(ride)
	_card.add_theme_stylebox_override("panel", UiKit.panel(0.90, 16, 22))
	_card.add_child(_card_text)
	_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for c: Control in [_card, _tell, _power, _prompt]:
		column.add_child(c)
	_power.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_prompt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for l: Label in [_tell, _alert, _marker, _marker_pool, _marker_gale, _marker_zone, _marker_goal]:
		l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.12, 0.85))
		l.add_theme_constant_override("outline_size", 7)

	_alert.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_alert.offset_top -= 170
	_alert.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_alert)
	_badge.add_theme_stylebox_override("panel", UiKit.panel(0.92, 18, 28))
	_badge.add_child(_badge_text)
	_badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_badge.offset_top = 50
	_badge.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_badge)
	add_child(_marker)
	add_child(_marker_pool)
	add_child(_marker_gale)
	add_child(_marker_goal)
	add_child(_marker_zone)
	UiKit.deaf(self)


func _process(delta: float) -> void:
	if _player == null:
		return
	_tell_time -= delta
	_badge_time -= delta
	var s := _fishing.state
	var at_island := _player.planet.at_spot(_player.global_position)
	_tell.visible = _tell_time > 0.0
	_badge.visible = _badge_time > 0.0
	_power.visible = s == Fishing.State.CHARGE
	_power.value = _fishing.power
	_alert.visible = s == Fishing.State.BITE
	_card.visible = s == Fishing.State.SHOW
	if _card.visible and not _cheer.is_empty() and visible:
		_celebrate()

	match s:
		Fishing.State.IDLE:
			var cast := "Giữ %s rồi thả để quăng câu" % KeyPrompt.CLICK if at_island and _player.mode == Player.Mode.WALK and not _fishing.barred() and not _player.carried and not _player.piloting else ""
			_prompt.text = ""
			if _player.game.talk.on:
				cast = ""
			elif _player.planet.secret.prompt != "":
				_prompt.text = _player.planet.secret.prompt
			elif _player.game.touch.prompt != "":
				_prompt.text = _player.game.touch.prompt
			elif _player.game.stash_open():
				_prompt.text = "F: mở rương đồ"
			elif _player.game.shop_open():
				_prompt.text = "F: xem quầy hàng" if _player.game.stall_open() else "F: vào cửa hàng"
			elif _player.game.closet_open():
				_prompt.text = "F: mở tủ đồ"
			elif _player.piloting or _player.carried or _player.in_space():
				_prompt.text = ""
			elif _player.ship.can_board():
				_prompt.text = "F: lên tàu   ·   G: cất tàu vào nhẫn"
			# F và chuột không giành nhau nữa nên hai lời nhắc đứng cạnh nhau được.
			if cast != "":
				_prompt.text = cast if _prompt.text == "" else "%s   ·   Giữ %s: quăng câu" % [_prompt.text, KeyPrompt.CLICK]
		Fishing.State.CHARGE: _prompt.text = "Thả %s để quăng" % KeyPrompt.CLICK
		Fishing.State.WAIT: _prompt.text = "Chờ phao chìm…   ·   Bấm %s: thu dây" % KeyPrompt.CLICK
		Fishing.State.BITE: _prompt.text = "Giật cần rồi! Đặt tay lên %s" % FishCatalog.keys_text(_fishing.fish) if _fishing.snatched else "Space: giật cần   ·   Đặt tay lên %s" % FishCatalog.keys_text(_fishing.fish)
		Fishing.State.REEL: _prompt.text = ""
		Fishing.State.SHOW: _prompt.text = ("E: bỏ ô đang chọn, lấy ngọc mới   ·   " if _fishing.spare > 0 else "") + "Bấm %s: câu tiếp" % KeyPrompt.CLICK
		_: _prompt.text = ""
	_place_markers(at_island)


## Chỉ đường tới chỗ câu chung gần nhất, vùng câu riêng của hành tinh và khu khó.
func _place_markers(at_spot: bool) -> void:
	var planet := _player.planet
	var here := planet.fishing_spot(_player.global_position)
	var show := not _player.piloting and _player.altitude < 450.0 and _player.zoom < 0.5 and not _fishing.busy() and not _player.riding
	_place(_marker, here, show and not at_spot and not here.is_empty())
	var special: bool = planet.shape.pool != Vector3.ZERO and here.get("zone", "") != "pool"
	_place(_marker_pool, planet.pool_spot() if special else {}, show and special)
	var windy: bool = planet.gale != null and here.get("zone", "") != "gale"
	_place(_marker_gale, planet.gale_spot() if windy else {}, show and windy)
	var goal := _player.game.goal_here()
	var aim := {} if goal.is_empty() else {name = goal.name, at = goal.dir * planet.floor_radius(goal.dir)}
	_place(_marker_goal, aim, not aim.is_empty() and _player.zoom < 0.5 and not _fishing.busy() and _player.global_position.distance_to(aim.at) > 7.0)
	var zone := planet.zone
	_place(_marker_zone, {name = "Khu khó: " + zone.info.get("name", ""), at = zone.middle()}, show and not zone.info.is_empty() and not zone.inside and not zone.opened and _player.global_position.distance_to(zone.middle()) < 240.0)
	_spread([_marker_goal, _marker, _marker_pool, _marker_gale, _marker_zone])


## Các nhãn đè lên nhau thì xếp chồng lên trên, hết chỗ thì xếp xuống dưới. Nhãn đứng trước trong danh sách giữ nguyên chỗ.
func _spread(list: Array[Label]) -> void:
	var taken: Array[Rect2] = []
	for l in list:
		if not l.visible:
			continue
		var home := l.position.y
		for way: float in [-1.0, 1.0]:
			l.position.y = home
			for lap in taken.size():
				for r in taken:
					if l.get_rect().intersects(r):
						l.position.y = r.position.y - l.size.y - 6.0 if way < 0.0 else r.end.y + 6.0
			if l.position.y > 80.0:
				break
		taken.append(l.get_rect())


func _place(label: Label, spot: Dictionary, on: bool) -> void:
	var cam := get_viewport().get_camera_3d()
	label.visible = on and cam != null
	if not label.visible:
		return
	var target: Vector3 = spot.at + spot.at.normalized() * 2.0
	label.text = "%s\n%d m" % [spot.name, roundi(_player.global_position.distance_to(target))]
	var view := get_viewport().get_visible_rect().size
	var at := cam.unproject_position(target)
	if cam.is_position_behind(target):
		at = Vector2(view.x - at.x, view.y - 200.0)
	label.reset_size()
	var half := label.size * 0.5
	at = at.clamp(half + Vector2(30, 90), view - half - Vector2(30, 118))
	# Không đè lên tên hành tinh ở góc trên bên trái.
	if at.x < 330.0 + half.x:
		at.y = maxf(at.y, (150.0 if _player.game.talk.quest_shown() else 120.0) + half.y)
	# Không đè lên lời nhắc ở giữa phía dưới.
	if at.y > view.y - 300.0 and absf(at.x - view.x * 0.5) < 300.0 + half.x:
		at.x = view.x * 0.5 + (300.0 + half.x) * (1.0 if at.x >= view.x * 0.5 else -1.0)
	# Không đè lên mini map, nhiệt kế và các thanh máu ở góc dưới bên trái.
	if at.x < 540.0 + half.x and at.y > view.y - 390.0:
		at.x = 540.0 + half.x
	label.position = at - half


func _say(text: String) -> void:
	_tell.text = text
	_tell_time = 3.2


## Tiếng mừng theo thành tích; có nhiều thành tích cùng lúc thì kêu lần lượt.
func _celebrate() -> void:
	var list := _cheer
	_cheer = []
	Sound.duck(0.35, 1.2 * list.size())
	for i in list.size():
		if i > 0:
			await get_tree().create_timer(1.15, false).timeout
		Sound.play(list[i])


func _show_card(fish: Dictionary, size_cm: float, result: Dictionary) -> void:
	_tell_time = 0.0
	_cheer = ["win_new" if result.is_new else "win_record" if result.is_record else "win_small"]
	if result.badge:
		_cheer.append("win_badge")
	for c in _card_text.get_children():
		c.queue_free()
	if fish.id == FishCatalog.GLOVE.id:
		_card_text.add_child(UiKit.label("THREADBARE GAUNTLET", 28, UiKit.GOLD, true))
		_card_text.add_child(UiKit.label("Găng da của một người câu cá nào đó, trên mu có bảy ổ trống.", 18, Color.WHITE, true))
		_card_text.add_child(UiKit.label("Mỗi huy hiệu bạn nhận được sẽ nằm vào một ổ. Mở sổ tay (J) để ngắm găng.", 16, UiKit.SOFT, true))
		return
	var top: String = fish.name + ("   MỚI!" if result.is_new else "   KỶ LỤC!" if result.is_record else "")
	_card_text.add_child(UiKit.label(top, 28, UiKit.GOLD, true))
	_card_text.add_child(UiKit.label("%s  ·  %s%s" % [FishCatalog.stars(fish), FishCatalog.weight_text(size_cm), "" if fish.size.x == fish.size.y else "  ·  " + FishCatalog.build_text(fish, size_cm)], 18, Color.WHITE, true))
	_card_text.add_child(UiKit.label(fish.note, 16, UiKit.SOFT, true))
	var gem := HBoxContainer.new()
	gem.alignment = BoxContainer.ALIGNMENT_CENTER
	gem.add_child(PearlModel.picture(fish, true, Vector2(64, 64)))
	_got = UiKit.label("", 18, Color("9fe0ff"))
	gem.add_child(_got)
	_card_text.add_child(gem)
	_full = UiKit.label("Túi đầy nên viên ngọc còn nằm ngoài. Bấm 1-9 chọn một ô rồi bấm E: đồ trong ô đó mất hẳn", 16, UiKit.GOLD, true)
	_full.visible = result.get("left", 0) > 0
	_card_text.add_child(_full)
	_count_gem(fish, int(result.get("gems", 1)) - int(result.get("left", 0)))
	UiKit.deaf(_card)
	if result.badge:
		_badge_text.text = "%s đã nằm vào găng\nĐã câu đủ cá của %s  ·  %d / %d huy hiệu" % [
			FishCatalog.planet(fish.planet).badge, FishCatalog.planet(fish.planet).name, Progress.badges.size(), FishCatalog.PLANETS.size()]
		_badge_time = 8.0


func _count_gem(fish: Dictionary, n: int) -> void:
	_got.text = "%s%s   (đang có %d%s)" % ["+%d " % n if n > 0 else "", fish.gem.name, Progress.gem_count(fish.id), ", rương %d" % Progress.stored(fish.id) if Progress.stored(fish.id) > 0 else ""]


## Vừa bỏ một ô để lấy viên ngọc mới.
func _show_swap(id: String) -> void:
	_count_gem(_fishing.fish, 1)
	_full.text = "Đã bỏ một ô %s" % Hotbar.name_of(id) if id != "" else ""
