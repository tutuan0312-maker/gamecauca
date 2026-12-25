extends "res://Tests/Checks.gd"
## Nhảy trong khu cấm bay (bấm sớm, bấm trễ), nhảy rồi bay ở ngoài, và mưa của thử thách không bị kẹt lại khi đi xa.
## godot --headless --fixed-fps 60 --path . res://Tests/JumpChecks.tscn

var zone: HardZone


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = load("res://SolarSystem/SolarSystem.tscn").instantiate()
	add_child(game)
	p = game.player
	zone = game.planet.zone
	await _wait(1.0)
	await _stand()
	_check("đứng trong khu cấm bay", p.is_on_floor() and p.no_fly)
	_check("bấm sớm trước khi chạm đất: vừa đáp là nhảy", await _press_early(0.10))
	await _stand()
	_check("bấm quá sớm thì không tự nhảy", not await _press_early(0.35))
	await _stand()
	_check("vừa hụt chân vẫn nhảy được", await _press_late(3))
	await _stand()
	_check("hụt chân lâu rồi thì không nhảy được", not await _press_late(15))
	_check("không lúc nào bật đai trong khu cấm bay", p.mode == Player.Mode.WALK)

	p.place_at(game.planet.spawn_dir, 0.3)
	await _wait(0.6)
	_check("ra ngoài thì hết cấm bay", p.is_on_floor() and not p.no_fly)
	await _tap(KEY_SPACE)
	await _wait(0.1)
	_check("bên ngoài: Space lần đầu là nhảy", p.mode == Player.Mode.WALK and p.velocity.dot(p.up_direction) > 3.0)
	await _tap(KEY_SPACE)
	await _wait(0.05)
	_check("Space lần nữa trên không là bay", p.mode == Player.Mode.FLY)

	game.enter(Planet.create("nuoc"))
	zone = game.planet.zone
	await _wait(0.3)
	for home: Node3D in [zone, game.planet.secret]:
		var rain: WeatherFx = home._rain
		var middle: Vector3 = home.middle()
		if home == zone:
			await _into_zone(zone, middle)
		p.put(middle)
		await _wait(0.2)
		rain.level = 0.9
		await get_tree().process_frame
		await get_tree().process_frame
		var seen := rain.is_visible_in_tree()
		p.put(middle.rotated(middle.cross(Vector3(0.3, 0.8, 0.5)).normalized(), 2.0 * asin(330.0 * 0.5 / middle.length())))
		await _wait(0.2)
		_check("%s: đi xa đột ngột thì mưa tắt hẳn (cách %.0f m)" % [home.info.name, p.global_position.distance_to(middle)], seen and not rain.is_visible_in_tree() and p.global_position.distance_to(middle) > 280.0)
	print("KẾT QUẢ: ", "ĐẠT" if failed == 0 else "%d lỗi" % failed)
	game.quit_game(failed)


func _stand() -> void:
	await _into_zone(zone, zone.lamps[0].at + zone.lamps[0].at.normalized() * 0.3)
	await _wait(0.6)


## Nhảy lên, bấm lại khi còn `before` giây nữa mới chạm đất. Trả về có nhảy tiếp không.
func _press_early(before: float) -> bool:
	await _tap(KEY_SPACE)
	await _wait(0.1)
	var ground := zone.lamps[0].at.length() as float
	var g: float = game.planet.gravity * p.pull()
	for i in 240:
		await get_tree().physics_frame
		var fall := -p.velocity.dot(p.up_direction)
		var high := p.global_position.length() - ground
		if fall > 0.0 and high < fall * before + 0.5 * g * before * before:
			break
	await _tap(KEY_SPACE)
	return await _rises(before + 0.3)


## Nhấc khỏi mặt đất như vừa bước hụt, đợi chừng này khung hình rồi mới bấm.
func _press_late(frames: int) -> bool:
	p.global_position += p.up_direction * 1.5
	p.velocity = Vector3.ZERO
	p.stun = 0.0  # sét ở đảo bão có thể vừa làm choáng
	for i in frames:
		await get_tree().physics_frame
	await _tap(KEY_SPACE)
	return await _rises(0.1)


func _rises(time: float) -> bool:
	for i in int(time * 60.0):
		await get_tree().physics_frame
		if p.velocity.dot(p.up_direction) > 4.0:
			return true
	return false
