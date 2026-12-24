extends Node
## Bộ phát âm thanh chung (autoload "Sound"). Bảng tiếng và nhạc nằm trong SoundBank.
## play(): tiếng một lần, không có hướng. at(): tiếng một lần phát ra từ một chỗ trong thế giới.
## keep(): tiếng kéo dài; chỗ nào cần thì gọi mỗi khung hình, thôi gọi là tiếng tự nhỏ dần rồi tắt.
## music(): đổi nhạc nền, bài cũ nhỏ dần trong lúc bài mới to lên.

const GAP := 0.045       ## một tiếng không phát lại nhanh hơn chừng này giây
const SAME := 5          ## nhiều nhất bấy nhiêu tiếng cùng loại một lúc
const FLAT := 20         ## số loa không hướng
const ROUND := 34        ## số loa có hướng
const FADE := 0.35       ## tiếng kéo dài to lên và nhỏ đi trong chừng này giây
const PAUSED := 0.35     ## nhạc còn bấy nhiêu phần khi tạm dừng

var heard := {}          ## tiếng -> đã phát mấy lần
var playing := ""        ## bài nhạc đang chọn
var film := false        ## đang chiếu phim: phim tự chọn nhạc, game không đổi

var _streams := {}
var _last := {}          ## tiếng -> {time, pick}
var _world := Node.new() ## loa trong game, dừng theo game
var _flat: Array[AudioStreamPlayer] = []
var _round: Array[AudioStreamPlayer3D] = []
var _menu: Array[AudioStreamPlayer] = []  ## loa giao diện, vẫn chạy khi tạm dừng
var _loops := {}         ## khoá -> {player, level, want, base, seen}
var _tick := 0
var _decks: Array[AudioStreamPlayer] = []
var _deck := 0
var _gain: Array[float] = [0.0, 0.0]
var _on_deck: Array[String] = ["", ""]
var _left_at := {}       ## bài -> dừng ở giây thứ mấy
var _cross := 2.0
var _duck := 1.0         ## 0..1, nhạc đang bị hạ xuống còn bao nhiêu
var _duck_to := 1.0
var _duck_left := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	for bus: String in ["Music", "Sfx", "Air"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Nhiều tiếng cùng lúc cũng không vỡ loa.
	var limit := AudioEffectHardLimiter.new()
	limit.ceiling_db = -0.8
	AudioServer.add_bus_effect(0, limit)
	_world.name = "World"
	_world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_world)
	for i in 2:
		var deck := AudioStreamPlayer.new()
		deck.bus = "Music"
		add_child(deck)
		_decks.append(deck)
	for i in FLAT:
		_flat.append(_speaker(_world))
	for i in 5:
		_menu.append(_speaker(self))
	for i in ROUND:
		_round.append(_speaker_3d())
	mix()


func _speaker(home: Node) -> AudioStreamPlayer:
	var s := AudioStreamPlayer.new()
	home.add_child(s)
	return s


func _speaker_3d() -> AudioStreamPlayer3D:
	var s := AudioStreamPlayer3D.new()
	s.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	s.area_mask = 0
	_world.add_child(s)
	return s


## Đặt lại âm lượng tổng và ba nhóm theo tuỳ chọn.
func mix() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(Settings.master * Settings.master, 0.0001)))
	AudioServer.set_bus_mute(0, Settings.master <= 0.0)
	for pair: Array in [["Music", Settings.music], ["Sfx", Settings.sfx], ["Air", Settings.air]]:
		var bus := AudioServer.get_bus_index(pair[0])
		var amount: float = pair[1]
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(amount * amount * 1.6, 0.0001)))
		AudioServer.set_bus_mute(bus, amount <= 0.0)


# ---------------------------------------------------------------- tiếng một lần

func play(id: String, db := 0.0, pitch := 1.0) -> void:
	_fire(id, Vector3.INF, db, pitch, _flat)


## Tiếng của giao diện, nghe được cả khi đang tạm dừng.
func ui(id: String, db := 0.0, pitch := 1.0) -> void:
	_fire(id, Vector3.INF, db, pitch, _menu)


func at(id: String, pos: Vector3, db := 0.0, pitch := 1.0) -> void:
	if SoundBank.SFX[id].far > 0.0 and pos.distance_to(ear()) > SoundBank.SFX[id].far:
		return
	_fire(id, pos, db, pitch, _flat)


## Chỗ người chơi đang nghe: camera.
func ear() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return cam.global_position if cam else Vector3.ZERO


func _fire(id: String, pos: Vector3, db: float, pitch: float, flat: Array[AudioStreamPlayer]) -> void:
	var info: Dictionary = SoundBank.SFX[id]
	var now := Time.get_ticks_msec() * 0.001
	var last: Dictionary = _last.get_or_add(id, {time = -9.0, pick = -1})
	if now - float(last.time) < GAP:
		return
	last.time = now
	heard[id] = int(heard.get(id, 0)) + 1
	# Không phát hai lần liền cùng một biến thể.
	var n: int = info.n
	last.pick = (int(last.pick) + 1 + _rng.randi() % maxi(n - 1, 1)) % n
	var s: Node = null
	if pos != Vector3.INF and info.far > 0.0:
		s = _free_one(_round, id)
		_place(s, pos, info.far)
	else:
		s = _free_one(flat, id)
	s.stream = stream(id, last.pick)
	s.bus = "Air" if info.has("air") else "Sfx"
	s.volume_db = info.db + db
	s.pitch_scale = maxf(pitch * (1.0 + _rng.randf_range(-info.vary, info.vary)), 0.05)
	s.set_meta("id", id)
	s.play()


func _place(s: AudioStreamPlayer3D, pos: Vector3, far: float) -> void:
	s.global_position = pos
	s.max_distance = far
	s.unit_size = maxf(far / 7.0, 6.0)


## Một loa rảnh. Hết loa, hoặc đã quá nhiều tiếng cùng loại, thì lấy loa đã phát lâu nhất.
func _free_one(list: Array, id: String) -> Node:
	var free: Node = null
	var oldest: Node = null
	var twin: Node = null
	var twins := 0
	for s: Node in list:
		if not s.playing:
			if free == null:
				free = s
			continue
		if oldest == null or s.get_playback_position() > oldest.get_playback_position():
			oldest = s
		if s.get_meta("id", "") == id:
			twins += 1
			if twin == null or s.get_playback_position() > twin.get_playback_position():
				twin = s
	return twin if twins >= SAME else free if free else oldest


func stream(id: String, pick := 0) -> AudioStream:
	var info: Dictionary = SoundBank.SFX[id]
	var file := id if info.n == 1 else "%s_%d" % [id, pick + 1]
	if not _streams.has(file):
		var s: AudioStreamWAV = load("res://Audio/sfx/%s.wav" % file)
		if info.has("loop"):
			_wrap(s)
		_streams[file] = s
	return _streams[file]


func _wrap(s: AudioStreamWAV) -> void:
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD


# ---------------------------------------------------------------- tiếng kéo dài

## level: 0..1. key: phân biệt nhiều chỗ cùng phát một tiếng (các cột lốc).
func keep(id: String, level := 1.0, pitch := 1.0, pos := Vector3.INF, key := "") -> void:
	key = id + key
	if level <= 0.003 and not _loops.has(key):
		return
	var info: Dictionary = SoundBank.SFX[id]
	if not _loops.has(key):
		var s: Node = _speaker_3d() if pos != Vector3.INF and info.far > 0.0 else _speaker(_world)
		s.stream = stream(id)
		s.bus = "Air" if info.has("air") else "Sfx"
		s.volume_db = -80.0
		s.set_meta("id", id)
		_loops[key] = {player = s, level = 0.0, want = 0.0, base = info.db, seen = 0}
		heard[id] = int(heard.get(id, 0)) + 1
	var one: Dictionary = _loops[key]
	one.want = clampf(level, 0.0, 1.5)
	one.seen = _tick
	one.player.pitch_scale = maxf(pitch, 0.05)
	if one.player is AudioStreamPlayer3D and pos != Vector3.INF:
		_place(one.player, pos, info.far)
	if not one.player.playing:
		one.player.play(_rng.randf() * one.player.stream.get_length() * 0.9)


## Độ to hiện tại của một tiếng kéo dài, 0 nếu không phát.
func level(key: String) -> float:
	return _loops[key].level if _loops.has(key) else 0.0


## Tắt hết tiếng trong game (rời màn chơi).
func hush() -> void:
	for key: String in _loops:
		_loops[key].player.queue_free()
	_loops.clear()
	for s: Node in _flat + _round:
		s.stop()
	_duck_left = 0.0


## Bật khi chiếu phim: tiếng của game nhỏ dần rồi tắt, tiếng của phim vẫn chạy dù game đang dừng.
func stage(on: bool) -> void:
	film = on
	_world.process_mode = Node.PROCESS_MODE_ALWAYS if on else Node.PROCESS_MODE_PAUSABLE


func _process(delta: float) -> void:
	_mix_music(delta)
	if get_tree().paused and not film:
		return
	_tick += 1
	for key: String in _loops.keys():
		var one: Dictionary = _loops[key]
		if _tick - int(one.seen) > 3:
			one.want = 0.0
		one.level = move_toward(one.level, one.want, delta / FADE)
		if one.level <= 0.0 and one.want <= 0.0:
			one.player.queue_free()
			_loops.erase(key)
			continue
		one.player.volume_db = one.base + linear_to_db(maxf(one.level, 0.0001))


# ---------------------------------------------------------------- nhạc

## Đổi nhạc nền; "" là im lặng. Quay lại bài cũ thì phát tiếp từ chỗ đã dừng.
func music(id: String, cross := 2.0) -> void:
	if id == playing:
		return
	playing = id
	_cross = maxf(cross, 0.05)
	if id == "":
		return
	_leave(1 - _deck)
	_deck = 1 - _deck
	_on_deck[_deck] = id
	_gain[_deck] = 0.0
	var deck := _decks[_deck]
	deck.stream = tune(id)
	deck.volume_db = -80.0
	deck.play(float(_left_at.get(id, 0.0)))


## Phát nhạc giằng co từ đúng giây `from`, dù bài đó vừa mới phát.
func song(id: String, from: float) -> void:
	playing = ""
	_left_at[id] = from
	music(id, 0.08)


## Tai đang nghe tới giây thứ mấy của bài; -1 nếu bài không phát hoặc chạy không có loa.
func song_time(id: String) -> float:
	var deck := _decks[_deck]
	if playing != id or not deck.playing or deck.stream_paused or DisplayServer.get_name() == "headless":
		return -1.0
	return deck.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()


func tune(id: String) -> AudioStream:
	if not _streams.has("music " + id):
		var s: AudioStream = load("res://Audio/music/" + String(SoundBank.MUSIC[id].file))
		if s is AudioStreamWAV:
			_wrap(s)
			if SoundBank.MUSIC[id].has("bpm"):
				s.loop_begin = 2 * roundi(240.0 / SoundBank.MUSIC[id].bpm * s.mix_rate)
		else:
			s.loop = true
		_streams["music " + id] = s
	return _streams["music " + id]


## Hạ nhạc xuống còn `amount` phần trong `seconds` giây, để nghe rõ tiếng khác.
func duck(amount: float, seconds: float) -> void:
	_duck_to = minf(amount, _duck_to) if _duck_left > 0.0 else amount
	_duck_left = maxf(_duck_left, seconds)


func _leave(i: int) -> void:
	if _on_deck[i] != "" and _decks[i].playing and not SoundBank.MUSIC[_on_deck[i]].has("bpm"):
		_left_at[_on_deck[i]] = _decks[i].get_playback_position()
	_decks[i].stop()
	_decks[i].stream_paused = false
	_on_deck[i] = ""
	_gain[i] = 0.0


func _mix_music(delta: float) -> void:
	_duck_left -= delta
	var calm := _duck_to if _duck_left > 0.0 else 1.0
	if get_tree().paused and not film:
		calm = minf(calm, PAUSED)
	_duck = move_toward(_duck, calm, delta * (3.5 if calm < _duck else 0.7))
	for i in 2:
		if _on_deck[i] == "":
			continue
		var on := i == _deck and playing != ""
		# Nhạc giằng co dừng hẳn khi tạm dừng, để quay lại vẫn khớp với vòng số.
		_decks[i].stream_paused = SoundBank.MUSIC[_on_deck[i]].has("bpm") and get_tree().paused and not film
		_gain[i] = move_toward(_gain[i], float(on), delta / _cross)
		if _gain[i] <= 0.0 and not on:
			_leave(i)
			continue
		_decks[i].volume_db = SoundBank.MUSIC[_on_deck[i]].db + linear_to_db(maxf(sin(_gain[i] * PI * 0.5) * _duck, 0.0001))
