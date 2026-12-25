class_name TalkBox
extends CanvasLayer
## Hộp thoại nhỏ ở cạnh dưới khi nói chuyện với dân làng, và dòng việc đang nhận ở góc trên bên trái.
## Không dừng game: đi xa là hộp tự đóng.

const REACH := 2.8       ## tới gần thế này thì bắt chuyện được
const LEAVE := 5.0
const WIDE := 700.0
const SPELL := 55.0      ## chữ hiện ra mỗi giây

var on := false
var who: Villager

var _game: SolarSystem
var _pages: Array = []
var _page := 0
var _ask := ""           ## id việc đang mời ở trang cuối
var _drop := false       ## trang cuối cho bỏ việc
var _shown := 0.0
var _box := PanelContainer.new()
var _title := UiKit.label("", 19, UiKit.GOLD)
var _text := UiKit.label("", 20)
var _hint := UiKit.label("", 15, Color("9fe0ff"))
var _keys := KeyPrompt.new()
var _quest := PanelContainer.new()
var _quest_text := UiKit.label("", 17, Color("bff1ff"))


func setup(game: SolarSystem) -> void:
	_game = game
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	column.offset_bottom = -108
	column.offset_left = -240  # lệch sang phải để chừa bản đồ nhỏ và các thang đo
	column.offset_right = column.offset_left + WIDE
	column.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(column)
	_box.add_theme_stylebox_override("panel", UiKit.panel(0.90, 16, 20))
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 8)
	for l: Label in [_title, _text, _hint]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = WIDE - 40.0
		lines.add_child(l)
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_box.add_child(lines)
	column.add_child(_box)
	_keys.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_keys)
	_box.hide()

	var paper := UiKit.panel(0.55, 10, 8)
	paper.content_margin_left = 12
	paper.content_margin_right = 14
	_quest.add_theme_stylebox_override("panel", paper)
	_quest.position = Vector2(28, 92)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var mark := UiKit.picture(Icons.line("flag", "7fe8ff", 36), 18)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(mark)
	row.add_child(_quest_text)
	_quest.add_child(row)
	add_child(_quest)
	UiKit.deaf(self)


func _process(delta: float) -> void:
	if _game == null:
		return
	var p := _game.player
	var line := _game.errands.line()
	_quest.visible = line != "" and not (_game.hud.help_shown() or _game.has_node("Lesson") or _game.vitals.dead or _game.clips.on or p.zoom > 0.4 or p.riding)
	if _quest.visible and _quest_text.text != line:
		_quest_text.text = line
		_quest.reset_size()
	if not on:
		return
	_shown += delta * SPELL
	_text.visible_characters = int(_shown) if _shown < _text.text.length() else -1
	if not _can_talk() or who.global_position.distance_to(p.global_position) > LEAVE:
		close()


## Dòng việc đang hiện, để các nhãn chỉ đường tránh ra.
func quest_shown() -> bool:
	return _quest.visible


func _can_talk() -> bool:
	return is_instance_valid(who) and not _game.vitals.dead and not _game.clips.on and not _game.player.piloting and not _game.player.fishing.busy() and _game.player.mode == Player.Mode.WALK and _game.player.stun <= 0.0


## Người dân đang đứng trong tầm bắt chuyện, null nếu không có ai.
func near() -> Villager:
	var village := _game.planet.village
	if village == null:
		return null
	var best: Villager = null
	var least := REACH
	for one in village.folk:
		var far := one.global_position.distance_to(_game.player.global_position)
		if far < least and one.visible:
			least = far
			best = one
	return best


func open(one: Villager) -> void:
	who = one
	var p := _game.player
	var to := one.global_position - p.global_position
	p.face((to - p.up_direction * to.dot(p.up_direction)).normalized())
	var what := _game.errands.talk(one.id)
	_pages = what.pages
	_ask = what.get("ask", "")
	_drop = what.get("drop", false)
	_page = 0
	on = true
	who.talking = true
	_box.show()
	_show_page()


func _show_page() -> void:
	_shown = 0.0
	_title.text = who.who.name
	_text.text = _pages[_page]
	_text.visible_characters = 0
	var last := _page == _pages.size() - 1
	var offer := last and _ask != ""
	var job: Dictionary = VillageData.JOBS.get(_ask, {})
	_hint.text = "" if not offer else "Quà: %s.  %s" % [reward(job), job.hint]
	if last and _drop:
		_hint.text = _game.errands.job().hint
	_hint.visible = _hint.text != ""
	_keys.text = "F: nhận việc   ·   E: để sau" if offer else "F: đóng   ·   E: bỏ việc này" if last and _drop else "F: đóng" if last else "F: nghe tiếp"
	_box.reset_size()
	Sound.at(who.who.form, who.global_position, -9.0, 1.25 if who.who.size < 1.0 else 0.95)


static func reward(job: Dictionary) -> String:
	var out: Array[String] = ["%d gemi" % job.gemi]
	for id: String in job.get("gift", {}):
		out.append("%d %s" % [job.gift[id], Rules.ITEMS[id].name.to_lower()])
	return ", ".join(out)


## Phím F.
func next() -> void:
	if _shown < _text.text.length():
		_shown = _text.text.length()
		return
	if _page < _pages.size() - 1:
		_page += 1
		_show_page()
	elif _ask != "":
		var wrong := _game.errands.accept(_ask)
		if wrong != "":
			Sound.ui("ui_deny")
			_game.player.say(wrong)
		close()
	else:
		close()


func close() -> void:
	on = false
	_box.hide()
	_keys.text = ""
	if is_instance_valid(who):
		who.talking = false


func _input(event: InputEvent) -> void:
	if not on or get_tree().paused or event.is_echo():
		return
	if event.is_action_pressed("interact"):
		next()
	elif event.is_action_pressed("inlay"):
		if _page == _pages.size() - 1 and _drop:
			_game.errands.give_up()
		close()
	else:
		return
	get_viewport().set_input_as_handled()
