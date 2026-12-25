extends CanvasLayer
## Menu tạm dừng, chỉ hiện khi bấm Esc. Trang mở bằng phím tắt thì đóng lại là chơi tiếp luôn, trang mở từ trong menu thì về menu.
## Chuột được giữ trong cửa sổ khi đang chơi.

const WAKE := 0.15  ## quay lại cửa sổ bao lâu thì game chạy tiếp, để cú bấm chuột chọn cửa sổ không thành quăng câu

@export var player_path: NodePath

var map := BigMap.new()
var stash := StashPanel.new()

var _quick := false    ## trang đang xem được mở thẳng từ lúc chơi
var _asleep := false   ## game đang dừng vì cửa sổ mất tiêu điểm, không hiện menu
var _wake := 0.0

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
	%Guide.closed.connect(_leave_page)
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
	map.closed.connect(_leave_page)
	stash.hide()
	map.add_sibling(stash)
	stash.closed.connect(_set_paused.bind(false))
	var chart := UiKit.button("Bản đồ", "map", "", 48)
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chart.pressed.connect(_show_page.bind(map))
	%BagButton.get_parent().add_child(chart)
	%Mode.item_selected.connect(_pick_mode)
	%Keep.toggled.connect(func(on: bool) -> void:
		Progress.keep = on
		Progress.save_game())
	%JournalButton.pressed.connect(_show_page.bind(%Journal))
	%Journal.closed.connect(_leave_page)
	%BagButton.pressed.connect(_show_page.bind(%Bag))
	%Bag.closed.connect(_leave_page)
	%Home.pressed.connect(_go_home)
	%Quit.pressed.connect(func() -> void: (get_parent() as SolarSystem).quit_game())
	%TitleButton.pressed.connect(func() -> void: (get_parent() as SolarSystem).back_to_title())
	%OptionsButton.pressed.connect(_show_page.bind(%Options))
	%Options.closed.connect(_leave_page)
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
			_leave_page()
		else:
			_set_paused(not visible)
		get_viewport().set_input_as_handled()


## Rời một trang: mở từ lúc chơi thì chơi tiếp, mở từ menu thì về menu.
func _leave_page() -> void:
	if _quick:
		_set_paused(false)
	else:
		_show_page(%List)


## Mở thẳng một trang từ lúc đang chơi. Đang ở trong menu thì vẫn tính là mở từ menu.
func _open_quick(page: Control) -> void:
	var quick := not visible or _quick
	_set_paused(true)
	_quick = quick
	_show_page(page)


func _input(event: InputEvent) -> void:
	var game := get_parent() as SolarSystem
	if not visible and event.is_action_pressed("interact") and not event.is_echo() and (game.stash_open() or game.shop_open() or game.closet_open()):
		var page: Control = stash if game.stash_open() else %Shop if game.shop_open() else %Wardrobe
		%Shop.stall = game.planet.village.info.stall if game.stall_open() else {}
		_open_quick(page)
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
			_open_quick(%Admin)
		return
	for page: Array in [["journal", %Journal], ["bag", %Bag], ["toggle_map", map]]:
		if not event.is_action_pressed(page[0]):
			continue
		if visible and page[1].visible:
			_set_paused(false)
		else:
			_open_quick(page[1])
		get_viewport().set_input_as_handled()


## Mở thẳng một trang: "bag" hoặc "journal".
func open_page(id: String) -> void:
	_open_quick(%Bag if id == "bag" else %Journal)


## Chuyển sang cửa sổ khác thì game đứng yên và thả chuột ra, quay lại thì tự chạy tiếp. Đang mở menu hay xem phim thì giữ nguyên.
func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_wake = 0.0
		if not visible and not get_tree().paused:
			_asleep = true
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and _asleep:
		_wake = WAKE


func _process(delta: float) -> void:
	if _wake > 0.0:
		_wake -= delta
		if _wake <= 0.0 and _asleep:
			_asleep = false
			get_tree().paused = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _set_paused(on: bool) -> void:
	_asleep = false
	_quick = false
	if on != visible:
		Sound.ui("ui_page" if on else "ui_back")
	visible = on
	get_tree().paused = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		_show_page(%List)


func _show_page(page: Control) -> void:
	if page == %List:
		_quick = false
	if page == %Journal:
		%Journal.here = (get_parent() as SolarSystem).planet.planet_id
	for p: Control in [%List, %Guide, %Journal, %Bag, %Shop, %Wardrobe, %Admin, %Options, map, stash]:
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
