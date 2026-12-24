extends Node
## Chụp màn hình mở đầu: godot --path . res://Tests/TitlePhotos.tscn


func _ready() -> void:
	Settings.path = "user://test_photo_settings.cfg"
	Worlds.path = "user://test_photo_worlds.json"
	Settings.fullscreen = false
	Settings.world = 0
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	var title: Node = load("res://UI/Title.tscn").instantiate()
	add_child(title)
	title.greet()
	await _shot("h0_chao", 1.2)
	await _shot("h1_mo_dau", 2.4)
	title.show_options()
	await _shot("h5_cai_dat", 0.5)
	title.find_children("*", "Options", true, false)[0].closed.emit()
	title.show_credits()
	await _shot("h4_ghi_cong", 0.5)
	title._box.get_child(2).scroll_vertical = 9999
	await _shot("h4b_logo", 0.3)
	title.show_new()
	await _shot("h2_the_gioi_moi", 0.4)
	var made := [Worlds.create("Thế giới 2").id, Worlds.create("Đảo gió").id]
	title.show_list()
	await _shot("h3_chon", 0.4)
	for f in [Settings.path, Worlds.path, Worlds.save_file(made[0]), Worlds.save_file(made[1])]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	get_tree().quit()


func _shot(label: String, wait: float) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % label)
