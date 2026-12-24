extends Node
## Thoát game đúng lúc hành tinh khác đang dựng dở: phải đóng được, mã thoát 0.
## godot --headless --path . res://Tests/QuitCheck.tscn


func _ready() -> void:
	var game: SolarSystem = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(0.3).timeout
	game.prepare("cat")
	await get_tree().create_timer(0.05).timeout
	print("đang dựng khi thoát: ", game.is_loading())
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
