extends Node
## Chụp mọi loài cá và ngọc trên một bảng: godot --path . --resolution 1920x1080 res://Tests/FishPhotos.tscn


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://Tests/out")
	var world := Node3D.new()
	add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.10, 0.15, 0.25)
	world.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 10.4
	cam.position = Vector3(0, 0, 20)
	world.add_child(cam)
	var kinds: Array[Dictionary] = FishCatalog.FISH.duplicate()
	kinds.append(FishCatalog.LAST)
	for gems in [false, true]:
		var row := Node3D.new()
		world.add_child(row)
		for i in kinds.size():
			var f := kinds[i]
			var at := Vector3((i % 8 - 3.5) * 2.25, 3.9 - (i / 8) * 2.6, 0)
			var node := PearlModel.create(f) if gems else FishModel.create(f)
			node.rotation = Vector3(0.15, 0.4, 0) if gems else f.get("pose", Vector3(0.12, 1.15, 0)) as Vector3
			node.scale = Vector3.ONE * (0.95 if gems else 1.45)
			node.position = at
			row.add_child(node)
			var l := Label3D.new()
			l.text = f.gem.name if gems else "%s (%d)" % [f.name, f.level]
			l.font_size = 48
			l.position = at + Vector3(0, -1.2, 1)
			row.add_child(l)
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://Tests/out/%s.png" % ("f2_ngoc" if gems else "f1_ca"))
		row.queue_free()
		await get_tree().process_frame
	get_tree().quit()
