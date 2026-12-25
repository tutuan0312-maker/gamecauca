class_name PhotoCam
extends CanvasLayer
## Phím P, hoặc ô Chụp ảnh trong vòng chọn: chụp ở mọi góc nhìn, kể cả khi đang giữ R soi ống nhòm.
## Ảnh không dính bảng điều khiển hay chữ.

const FOLDER := "Fishing Angler"

var last := ""          ## đường dẫn ảnh vừa lưu
var _game: SolarSystem
var _busy := false
var _flash := ColorRect.new()
var _card := PanelContainer.new()
var _photo := TextureRect.new()
var _note := UiKit.label("", 14, Color("26324a"), true)
var _left := 0.0


func setup(game: SolarSystem) -> void:
	_game = game
	layer = 4
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 0)
	add_child(_flash)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("fbf7ee")
	paper.set_corner_radius_all(5)
	paper.set_content_margin_all(10)
	paper.shadow_color = Color(0, 0, 0, 0.35)
	paper.shadow_size = 12
	_card.add_theme_stylebox_override("panel", paper)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_card.offset_right = -34
	_card.offset_bottom = -34
	_card.rotation = -0.04
	var box := VBoxContainer.new()
	_photo.custom_minimum_size = Vector2(272, 153)
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	box.add_child(_photo)
	box.add_child(_note)
	_card.add_child(box)
	add_child(_card)
	_card.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo") and not event.is_echo():
		shoot()


## Nơi để ảnh: thư mục Ảnh của máy. Bài kiểm tra thì để chỗ riêng.
static func home() -> String:
	var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if Progress.testing or pictures == "":
		return Worlds.folder.path_join("anh")
	return pictures.path_join(FOLDER)


func shoot() -> void:
	if _busy or _game.clips.on or _game.vitals.dead:
		return
	_busy = true
	var about := _game.errands.judge(get_viewport().get_camera_3d())
	if about != "":
		_game.player.say(about)
	# Giấu mọi lớp chữ và bảng trong đúng một khung hình; giữ lại lớp kính vì đó là thứ mắt mèo thấy.
	var hid: Array[Node] = []
	for one: Node in _game.find_children("*", "CanvasLayer", true, false):
		if one.visible and one != _game.events.fx:
			one.visible = false
			hid.append(one)
	_game.events.fx.words.hide()
	var blind := DisplayServer.get_name() == "headless"  # chạy không màn hình thì không có gì để chụp
	if blind:
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	var image: Image = null if blind else get_viewport().get_texture().get_image()
	for one in hid:
		if is_instance_valid(one):
			one.visible = true
	_game.events.fx.words.show()
	Sound.play("ui_toggle", 0.0, 1.5)
	get_tree().create_timer(0.07).timeout.connect(Sound.play.bind("ui_toggle", -3.0, 1.15))
	_flash.color.a = 0.25 if Settings.calm else 0.75
	if image == null:
		_busy = false
		return
	var folder := home()
	DirAccess.make_dir_recursive_absolute(folder)
	var file := folder.path_join("%s_%03d.jpg" % [Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_"), Time.get_ticks_msec() % 1000])
	var small := image.duplicate() as Image
	small.resize(544, roundi(544.0 * image.get_height() / image.get_width()), Image.INTERPOLATE_BILINEAR)
	_photo.texture = ImageTexture.create_from_image(small)
	WorkerThreadPool.add_task(func() -> void: _saved.call_deferred(file, image.save_jpg(file, 0.95)))


func _saved(file: String, error: Error) -> void:
	_busy = false
	last = file if error == OK else ""
	_note.text = "Đã lưu vào thư mục Ảnh / " + FOLDER if error == OK else "Không lưu được ảnh, xem lại ổ đĩa còn chỗ không"
	_left = 2.6
	if error == OK:
		Progress.note("photo_" + _game.planet.planet_id)
	_card.show()


func _process(delta: float) -> void:
	_flash.color.a = move_toward(_flash.color.a, 0.0, delta * 3.5)
	_left -= delta
	_card.modulate.a = move_toward(_card.modulate.a, 1.0 if _left > 0.0 else 0.0, delta * 5.0)
	if _card.modulate.a <= 0.0 and _left <= 0.0:
		_card.hide()
