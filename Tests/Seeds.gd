extends "res://Tests/Checks.gd"
## Thế giới ngẫu nhiên nào cũng phải có đủ chỗ cưỡi thú, ổ nhện, khu khó, bia đá. Tham số: từ thế giới số mấy, tới số mấy.
## godot --headless --fixed-fps 60 --path . res://Tests/Seeds.tscn -- 1 4

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	for w in range(int(args[0]), int(args[1]) + 1):
		PlanetData.world = w * 7919
		for id: String in args.slice(2):
			game.enter(Planet.create(id))
			p.place_at(game.planet.spawn_dir, 0.5)
			await _wait(0.5)
			var took := await _until(func() -> bool: return not game.ride._looking and not game.nest._looking, 60.0)
			var good := game.planet.zone.lamps.size() == 3 and game.planet.clue_dir != Vector3.ZERO and p.is_on_floor()
			var more := ""
			if id in ["cat", "bang"]:
				good = good and game.ride.at != Vector3.ZERO and game.ride._road.size() >= 45
				more = "tìm %.0f giây, đường cưỡi %d m, cọc cách %.0f m" % [took, game.ride._road.size() * Ride.STEP, game.ride.at.distance_to(p.global_position)]
			elif id == "bun":
				good = good and game.nest.at != Vector3.ZERO and game.nest._best_hits <= 3
				more = "ổ nhện cách %.0f m, vướng %d cây" % [game.nest.at.distance_to(p.global_position), game.nest._best_hits]
			if not good:
				await _wait(2.0)
				print("   đèn %d, bia %s, sàn %s, cách đất %.2f, cao %.2f, vận tốc %.2f, chế độ %d, chất lỏng sâu %.2f, dốc %.2f, hành tinh %s" % [game.planet.zone.lamps.size(), game.planet.clue_dir != Vector3.ZERO, p.is_on_floor(), p.clearance, p.altitude, p.velocity.length(), p.mode, game.planet.shape.liquid_depth(p.global_position.normalized()), game.planet.shape.normal(p.global_position.normalized()).dot(p.up_direction), game.planet.planet_id])
			_check("thế giới %d, %s: đứng được, đủ khu khó và bia. %s" % [w, id, more], good)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)
