class_name Angler
extends RefCounted
## Người máy chơi hết một trận giằng co: bấm, giữ và bấm liên tục như người thật.


## skill: bấm đúng bao nhiêu phần. react: phản xạ, tính từ lúc nốt hiện ra (giây).
static func play(f: Fishing, skill := 1.0, react := 0.35, limit := 90.0) -> void:
	var tree := f.get_tree()
	var next := 0.0
	var t := 0.0
	while f.state == Fishing.State.REEL and t < limit:
		if not f.notes.is_empty() and t >= next:
			var note := f.notes[0]
			if note.kind == "hold" and note.held >= 0.0:
				pass
			elif note.age > react:
				f.press(note.digit if randf() < skill else note.digit % 4 + 1)
				next = t + 0.13
		await tree.process_frame
		t += f.get_process_delta_time()
