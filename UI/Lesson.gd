class_name Lesson
extends CanvasLayer
## Hướng dẫn từng bước ở thế giới mới: đi lại, bay lên đảo mây, quăng câu, bấm phím theo nhịp,
## rồi câu lên chiếc găng bảy ổ. Làm được bước nào thì tự sang bước sau, Enter để bỏ qua.

const WALK := 6.0    ## đi được chừng này mét là xong bước đầu
const FLY := 1.0     ## bay lên được chừng này giây
const LAST := 14.0   ## lời dặn cuối hiện bao lâu
const STEPS := [
	["Nhìn quanh và đi lại", "WASD để đi   ·   rê chuột để nhìn   ·   Shift để chạy"],
	["Bay bằng hai tên lửa", "Space để nhảy   ·   đang trên không thì giữ Space để bay lên"],
	["Tới chỗ câu", "Bay theo chữ chỉ đường tới %s   ·   thả Space để đáp nhẹ"],
	["Quăng câu", "Giữ chuột trái lấy đà   ·   thả chuột trái để quăng ra xa"],
	["Chờ cá cắn", "Phao chìm hẳn là có thứ gì đó đã cắn câu"],
	["Giằng co", "Bấm Q W E R đúng lúc vòng ngoài khép lại, theo nhịp nhạc   ·   nốt tím to thì giữ   ·   cuối trận bấm Space liên tục"],
	["Găng có bảy ổ, còn thiếu bảy huy hiệu", "Câu đủ các loài của một hành tinh là được huy hiệu   ·   G gọi tàu   ·   Giữ G lấy đồ trong nhẫn   ·   J sổ tay   ·   M bản đồ"],
]

var step := 0
var _game: SolarSystem
var _done := 0.0      ## đã làm được bao nhiêu của bước đang chỉ
var _away := 9.0      ## rời chỗ câu được bao lâu
var _seen := false    ## đã câu lên một thứ gì đó
var _box := PanelContainer.new()
var _count := UiKit.label("", 15, UiKit.SOFT, true)
var _title := UiKit.label("", 24, UiKit.GOLD, true)
var _keys := KeyPrompt.new()


func setup(game: SolarSystem) -> void:
	_game = game
	_box.add_theme_stylebox_override("panel", UiKit.panel(0.86, 16, 18))
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_box.offset_top = 40
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	_box.add_child(rows)
	_keys.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for c: Control in [_count, _title, _keys]:
		rows.add_child(c)
	game.player.fishing.caught.connect(func(_fish: Dictionary, _size: float, _result: Dictionary) -> void: _seen = true)
	_go(0)


func _go(to: int) -> void:
	if to > step:
		Sound.play("ui_join")
	step = to
	_done = 0.0
	_count.text = "HƯỚNG DẪN  %d / %d   ·   Enter: bỏ qua" % [step + 1, STEPS.size()]
	_title.text = STEPS[step][0]
	_keys.text = STEPS[step][1].replace("%s", _spot_name())
	_box.reset_size()


func _spot_name() -> String:
	return String(_game.planet.fishing_spot(_game.player.global_position).get("name", "chỗ câu"))


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	Progress.taught = true
	Progress.save_game()
	queue_free()


func _process(delta: float) -> void:
	var p := _game.player
	var fishing := p.fishing
	visible = not _game.clips.on and not _game.vitals.dead and fishing.state != Fishing.State.SHOW
	if not visible:
		return
	_box.position.y = 340.0 if _game.hud.help_shown() else 40.0
	var next := _wanted(p, fishing, delta)
	if next != step:
		_go(next)
	elif step == STEPS.size() - 1 and _done > LAST:
		_finish()


## Người chơi đang ở bước nào. Câu hụt thì quay lại bước quăng câu, bay đi chỗ khác thì quay lại bước tìm chỗ câu.
func _wanted(p: Player, fishing: Fishing, delta: float) -> int:
	if _seen:
		_done += delta
		return STEPS.size() - 1
	match fishing.state:
		Fishing.State.CHARGE: return 3
		Fishing.State.CAST, Fishing.State.WAIT: return 4
		Fishing.State.BITE, Fishing.State.REEL: return 5
	# Đã đứng ở chỗ câu thì phải rời đi hẳn một lúc mới chỉ đường lại, nhảy hay hụt chân không tính.
	var landed := p.mode == Player.Mode.WALK and p.is_on_floor()
	_away = 0.0 if landed and _game.planet.at_spot(p.global_position) else _away + delta
	if _away < (1.2 if step == 3 else 0.05):
		return 3
	match step:
		0:
			_done += p.velocity.length() * delta
			return 1 if _done > WALK else 0
		1:
			_done += delta * float(p.mode == Player.Mode.FLY and p.jet == 2)
			return 2 if _done > FLY else 1
	return 2
