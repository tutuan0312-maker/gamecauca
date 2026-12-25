extends Node
## Tuỳ chọn của người chơi, lưu ở user://settings.cfg (autoload "Settings"). Trang chỉnh nằm ở UI/Options.gd.

signal screen_changed
signal changed             ## vừa đổi một mục hình ảnh hay điều khiển

const PATH := "user://settings.cfg"
## Mục nào lưu ở nhóm nào.
const SAVED := {
	screen = ["fullscreen", "sharp", "edges", "shadows", "glow", "depth", "bright", "vivid", "fps", "vsync"],
	comfort = ["calm", "hold_mash", "sensitivity"], audio = ["master", "music", "sfx", "air"], game = ["world"],
}
const PRESETS := {
	"Thấp": {sharp = 0.65, edges = 0, shadows = 1, glow = false, depth = false},
	"Vừa": {sharp = 0.85, edges = 1, shadows = 1, glow = true, depth = false},
	"Cao": {sharp = 1.0, edges = 1, shadows = 2, glow = true, depth = true},
	"Rất cao": {sharp = 1.0, edges = 2, shadows = 3, glow = true, depth = true},
}
const SHADOW_SIZE := [1024, 2048, 4096, 8192]
const SHADOW_SOFT: Array[RenderingServer.ShadowQuality] = [RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW,
	RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH]
const EDGES: Array[Viewport.MSAA] = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X]

var path := PATH
var fullscreen := false
var sharp := 1.0           ## độ nét: phần độ phân giải dùng để vẽ cảnh 3D
var edges := 1             ## khử răng cưa: 0..2
var shadows := 2           ## bóng đổ: 0 tắt .. 3 cao
var glow := true           ## quầng sáng quanh đồ phát sáng
var depth := true          ## bóng tối trong khe, góc
var bright := 1.0          ## độ sáng màn hình
var vivid := 1.0           ## độ rực màu
var fps := 0               ## giới hạn khung hình mỗi giây, 0 = không giới hạn
var vsync := true
var calm := false          ## giảm rung lắc và chớp sáng
var hold_mash := false     ## giữ Space thay cho bấm liên tục
var sensitivity := 2.5
var master := 1.0         ## âm lượng tổng rồi tới ba nhóm, 0..1
var music := 0.7
var sfx := 0.8
var air := 0.8
var world := 0             ## ô lưu đang chơi, xem Fishing/Progress.gd

var _mash := 0.0           ## tới lần bấm tự động kế tiếp


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UiKit.install()
	if Worlds.isolate():
		path = Worlds.folder + "settings.cfg"
	load_file()
	apply()


func load_file() -> void:
	var f := ConfigFile.new()
	if f.load(path) != OK:
		return
	for part: String in SAVED:
		for key: String in SAVED[part]:
			set(key, f.get_value(part, key, get(key)))


func save() -> void:
	var f := ConfigFile.new()
	for part: String in SAVED:
		for key: String in SAVED[part]:
			f.set_value(part, key, get(key))
	f.save(path)


## Mức đồ hoạ đang dùng, "" nếu người chơi đã tự chỉnh khác đi.
func preset() -> String:
	for id: String in PRESETS:
		var want: Dictionary = PRESETS[id]
		if want.keys().all(func(key: String) -> bool: return is_equal_approx(float(get(key)), float(want[key]))):
			return id
	return ""


func use_preset(id: String) -> void:
	for key: String in PRESETS[id]:
		set(key, PRESETS[id][key])
	apply()


## Đưa các mục hình ảnh vào máy vẽ.
func apply() -> void:
	dress_view(get_viewport())
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_SIZE[shadows], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SHADOW_SOFT[shadows])
	RenderingServer.positional_soft_shadow_filter_set_quality(SHADOW_SOFT[shadows])
	Engine.max_fps = fps
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	changed.emit()


## Độ nét và khử răng cưa cho một khung nhìn 3D.
func dress_view(view: Viewport) -> void:
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if sharp < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR
	view.scaling_3d_scale = sharp
	view.msaa_3d = EDGES[edges]


## Quầng sáng, độ sáng và màu cho một bầu không khí. `rich` là độ rực màu gốc của cảnh.
func dress_air(env: Environment, rich := 1.0) -> void:
	env.glow_enabled = glow
	env.adjustment_enabled = true
	env.adjustment_brightness = bright
	env.adjustment_saturation = rich * vivid


## Nhân với độ rung; chế độ dịu mắt chỉ còn một phần nhỏ.
func motion() -> float:
	return 0.2 if calm else 1.0


## Bật "Giữ Space thay cho bấm liên tục" thì đang giữ Space là tự tính bảy lần bấm mỗi giây.
func auto_mash(delta: float) -> bool:
	if not hold_mash or not Input.is_action_pressed("jump"):
		_mash = 0.0
		return false
	_mash += delta * 7.0
	if _mash < 1.0:
		return false
	_mash -= 1.0
	return true


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_MAXIMIZED)
	save()
	screen_changed.emit()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.is_echo() and event.physical_keycode == KEY_F11:
		set_fullscreen(not fullscreen)
