extends CanvasLayer
## Menu tạm dừng (Esc). Chuột được giữ trong cửa sổ khi đang chơi.

@export var player_path: NodePath

var map := BigMap.new()

@onready var _player: Player = get_node(player_path)


func _ready() -> void:
	hide()
	for look: Array in [[%Resume, "play", "Primary"], [%JournalButton, "book", ""], [%BagButton, "bag", ""], [%GuideButton, "help", ""], [%Home, "home", ""], [%OptionsButton, "gear", ""],
			[%TitleButton, "planet", "Quiet"], [%Quit, "exit", "Quiet"], [%Mode, "", ""], [%Keep, "", ""]]:
		var b: Button = look[0]
		if look[1] != "":
			b.icon = Icons.line(look[1])
			b.theme_type_variation = look[2]
		UiKit.lively(b)
	%Resume.pressed.connect(_set_paused.bind(false))
	%GuideButton.pressed.connect(_show_page.bind(%Guide))
	%Guide.closed.connect(_show_page.bind(%List))
	%Guide.lesson.connect(func() -> void:
		_set_paused(false)
		Progress.taught = false
		_player.game.teach())
	%Shop.closed.connect(_set_paused.bind(false))
	%Wardrobe.closed.connect(_set_paused.bind(false))
	%Admin.closed.connect(_set_paused.bind(false))
	%Admin.game = get_parent()
	%Bag.game = get_parent()
	%Wardrobe.game = get_parent()
	map.game = get_parent()
	map.hide()
	%List.get_parent().add_child(map)
	map.closed.connect(_show_page.bind(%List))
	var chart := UiKit.button("Bản đồ", "map", "", 48)
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chart.pressed.connect(_show_page.bind(map))
	%BagButton.get_parent().add_child(chart)
	%Mode.item_selected.connect(_pick_mode)
	%Keep.toggled.connect(func(on: bool) -> void:
		Progress.keep = on
		Progress.save_game())
	%JournalButton.pressed.connect(_show_page.bind(%Journal))
	%Journal.closed.connect(_show_page.bind(%List))
	%BagButton.pressed.connect(_show_page.bind(%Bag))
	%Bag.closed.connect(_show_page.bind(%List))
	%Home.pressed.connect(_go_home)
	%Quit.pressed.connect(func() -> void: (get_parent() as SolarSystem).quit_game())
	%TitleButton.pressed.connect(func() -> void: (get_parent() as SolarSystem).back_to_title())
	%OptionsButton.pressed.connect(_show_page.bind(%Options))
	%Options.closed.connect(_show_page.bind(%List))
	Settings.changed.connect(_tune_mouse)
	_tune_mouse()
	%List.get_node("Title").text = UiKit.game_name()
	var glove := UiKit.button("Đeo găng bảy huy hiệu", "flag", "Primary", 48)
	glove.name = "Glove"
	glove.pressed.connect(func() -> void:
		_set_paused(false)
		(get_parent() as SolarSystem).finale.snap())
	%List.add_child(glove)
	%List.move_child(glove, %Resume.get_index() + 1)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _tune_mouse() -> void:
	_player.mouse_sensitivity = Settings.sensitivity / 1000.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible and not %List.visible:
			_show_page(%List)
		else:
			_set_paused(not visible)
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	var game := get_parent() as SolarSystem
	if not visible and event.is_action_pressed("interact") and not event.is_echo() and (game.shop_open() or game.closet_open()):
		var page: Control = %Shop if game.shop_open() else %Wardrobe
		_set_paused(true)
		_show_page(page)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("admin"):
		if Progress.mode != "cheat":
			if not visible:
				_player.say("B là bảng admin của thế giới Cheat. Túi đồ mở bằng Tab")
			return
		if visible and %Admin.visible:
			_set_paused(false)
		else:
			_set_paused(true)
			_show_page(%Admin)
		return
	for page: Array in [["journal", %Journal], ["bag", %Bag], ["toggle_map", map]]:
		if not event.is_action_pressed(page[0]):
			continue
		if visible and page[1].visible:
			_set_paused(false)
		else:
			_set_paused(true)
			_show_page(page[1])
		get_viewport().set_input_as_handled()


## Mở thẳng một trang: "bag" hoặc "journal".
func open_page(id: String) -> void:
	_set_paused(true)
	_show_page(%Bag if id == "bag" else %Journal)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not visible and not get_tree().paused:
		_set_paused(true)


func _set_paused(on: bool) -> void:
	if on != visible:
		Sound.ui("ui_page" if on else "ui_back")
	visible = on
	get_tree().paused = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		_show_page(%List)


func _show_page(page: Control) -> void:
	if page == %Journal:
		%Journal.here = (get_parent() as SolarSystem).planet.planet_id
	for p: Control in [%List, %Guide, %Journal, %Bag, %Shop, %Wardrobe, %Admin, %Options, map]:
		p.visible = p == page
	if page == %List:
		%List.get_node("Glove").visible = Progress.badges.size() >= FishCatalog.PLANETS.size()
		_show_mode()
		_show_stats()
		%Resume.grab_focus()
	else:
		page.back.grab_focus()


## Dòng tóm tắt dưới tên game: gemi, huy hiệu, bí mật.
func _show_stats() -> void:
	for c in %Stats.get_children():
		c.queue_free()
	%Stats.add_child(UiKit.gemi(str(Progress.gemi), 18))
	%Stats.add_child(UiKit.line("flag", "%d / %d huy hiệu" % [Progress.badges.size(), FishCatalog.PLANETS.size()], UiKit.GOLD))
	%Stats.add_child(UiKit.line("eye", "%d / %d bí mật" % [Progress.secrets_done(), Secret.INFO.size()], Color("c9a4ff")))


## Dễ, Trung bình, Khó đổi qua lại được; thế giới Cheat thì giữ nguyên.
func _show_mode() -> void:
	%Mode.clear()
	for id: String in ["cheat"] if Progress.mode == "cheat" else ["easy", "normal", "hard"]:
		%Mode.add_item(Rules.MODES[id].name)
		%Mode.set_item_metadata(%Mode.item_count - 1, id)
		if id == Progress.mode:
			%Mode.select(%Mode.item_count - 1)
	%Mode.disabled = Progress.mode == "cheat"
	%Keep.set_pressed_no_signal(Rules.keeps_items())
	%Keep.disabled = Progress.mode != "normal"


func _pick_mode(index: int) -> void:
	Progress.mode = %Mode.get_item_metadata(index)
	Progress.save_game()
	_show_mode()


func _go_home() -> void:
	_player.spawn(_player.planet)
	_set_paused(false)
