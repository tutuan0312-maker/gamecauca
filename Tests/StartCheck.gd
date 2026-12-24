extends Node
## Đi hết vòng: màn hình chính -> vào chơi -> về màn hình chính -> vào lại.
## godot --headless --fixed-fps 60 --path . res://Tests/StartCheck.tscn

var failed := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var real := FileAccess.get_file_as_string("user://save.json")
	var options := FileAccess.get_file_as_string("user://settings.cfg")
	var kept := Settings.path
	Settings.path = "user://test_settings.cfg"
	Worlds.first = "user://test_first.json"
	var tree := get_tree()
	get_parent().remove_child.call_deferred(self)
	await tree.process_frame
	tree.root.add_child(self)
	for round in 2:
		tree.change_scene_to_file("res://UI/Title.tscn")
		await _until(func() -> bool: return _at_title(tree))
		_check("vòng %d: màn hình chính mở được" % (round + 1), _at_title(tree))
		await _wait(0.5)
		_check("vòng %d: nhạc êm ở màn hình chính" % (round + 1), Sound.playing == "menu")
		tree.current_scene.call("play_world", 0)
		await _until(func() -> bool: return tree.current_scene is SolarSystem)
		_check("vòng %d: vào thế giới" % (round + 1), tree.current_scene is SolarSystem)
		var game := tree.current_scene as SolarSystem
		await _wait(1.5)
		_check("vòng %d: nhân vật đứng trên mặt đất" % (round + 1), game.player.is_on_floor())
		_check("vòng %d: bộ sự kiện đang đếm giờ" % (round + 1), game.events.clock > 0.5 and game.events.state == EventDirector.State.IDLE)
		game.prepare("cat")  # về màn hình chính cả khi đang dựng hành tinh khác
		game.back_to_title()
		await _until(func() -> bool: return _at_title(tree))
		_check("vòng %d: về lại màn hình chính, không treo" % (round + 1), _at_title(tree) and not tree.paused)
	Settings.path = kept
	DirAccess.remove_absolute(Worlds.first)
	if FileAccess.file_exists("user://test_settings.cfg"):
		DirAccess.remove_absolute("user://test_settings.cfg")
	_check("không đụng file lưu và tuỳ chọn thật", FileAccess.get_file_as_string("user://save.json") == real and FileAccess.get_file_as_string("user://settings.cfg") == options)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	tree.quit(failed)


func _at_title(tree: SceneTree) -> bool:
	return tree.current_scene != null and tree.current_scene.scene_file_path == "res://UI/Title.tscn"


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _until(done: Callable) -> void:
	for i in 3000:
		if done.call():
			return
		await get_tree().process_frame


func _check(what: String, ok: bool) -> void:
	print("[%s] %s" % ["OK" if ok else "LỖI", what])
	failed += int(not ok)
