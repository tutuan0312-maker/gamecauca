class_name Credits
extends RefCounted
## Tên những người làm nhạc và tiếng động. Mọi tệp lấy từ OpenGameArt, giấy phép CC0.

const MUSIC := [
	["pauliuw", "The Field of Dreams"], ["pebonius", "Calm Theme"], ["cynicmusic", "Town Theme, Dark Forest Theme, Happy Lullaby"], ["Tarush Singhal", "Desert Theme"],
	["HaelDB", "Egyptian Meditation Music"], ["Kistol", "Snowfall"], ["CleytonKauffman", "Underwater Theme"], ["beardalaxy", "Swamp Theme"],
	["Spring Spring", "Fire Level"], ["Centurion_of_war", "Space Echo"], ["yd", "Factory Ambiance"], ["wipics", "Outer Space Loop"],
	["CodeManu", "Magic Space"], ["RandomMind", "Rising Moon"], ["Sorth", "Lava Dungeon Battle"],
]
const SOUND := "rubberduck, You're Perfect Studio, Robin Lamb, Kenney, Fantozzi, IgnasD, Peludo, Thimras, Kerzoven, AntumDeluge, Rango Mango, isaiah658, Wolfgang_, EZduzziteh, TinyWorlds, jasinski, Ylmir, WuxiaScrub, SketchMan3, Écrivain, aquinn, BMacZero, Independent.nu, fvcalderan, theMinesAreShakin, qubodup, frosty ham, Oiboo, Bobjt, bart, Spring Spring, Vinrax, Fupi, Cassie-OrbitGames"


## Bảng ghi công, cuộn được.
static func page() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 470)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 7)
	scroll.add_child(box)
	box.add_child(UiKit.label("Nhạc", 18, UiKit.GOLD))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	box.add_child(grid)
	for one: Array in MUSIC:
		grid.add_child(UiKit.label(one[0], 15))
		var what := UiKit.label(one[1], 15, UiKit.SOFT)
		what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		what.custom_minimum_size.x = 340
		grid.add_child(what)
	box.add_child(UiKit.label("Tiếng động", 18, UiKit.GOLD))
	for text: String in [SOUND, "Nhạc và tiếng động lấy từ OpenGameArt.org, giấy phép CC0. Một số tiếng được tạo riêng cho game. Game làm bằng Godot Engine, giấy phép MIT."]:
		var l := UiKit.label(text, 15, UiKit.SOFT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 530
		box.add_child(l)
	var logo := UiKit.picture(Icons.maker(), 128)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(HSeparator.new())
	box.add_child(UiKit.label("Một trò chơi của", 15, UiKit.SOFT, true))
	box.add_child(logo)
	return scroll
