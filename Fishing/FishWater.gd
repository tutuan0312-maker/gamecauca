class_name FishWater
extends RefCounted
## Những chỗ đủ sâu để câu trên một hành tinh, xếp theo ô để tìm nhanh chỗ gần nhất.
## Hành tinh Băng thì là tâm các lỗ khoét trên mặt băng.

const CELL := 0.07
const DEEP := 0.7  ## sâu chừng này mét thì có cá

var _cells := {}
var _coarse := PackedVector3Array()  ## mỗi ô một điểm, để tìm khi quanh đây không có nước
var _last := Vector3.ZERO
var _found := Vector3.ZERO


func add(dir: Vector3) -> void:
	var cell := Vector3i((dir / CELL).floor())
	if not _cells.has(cell):
		_cells[cell] = PackedVector3Array()
		_coarse.append(dir)
	_cells[cell].append(dir)


## Hướng của chỗ câu gần nhất, Vector3.ZERO nếu hành tinh không có chỗ nào.
func nearest(dir: Vector3) -> Vector3:
	if dir.distance_squared_to(_last) < 0.00002:
		return _found
	_last = dir
	_found = Vector3.ZERO
	var best := INF
	var home := Vector3i((dir / CELL).floor())
	for x in range(-1, 2):
		for y in range(-1, 2):
			for z in range(-1, 2):
				for d: Vector3 in _cells.get(home + Vector3i(x, y, z), PackedVector3Array()):
					var away := dir.distance_squared_to(d)
					if away < best:
						best = away
						_found = d
	if _found == Vector3.ZERO:
		for d in _coarse:
			var away := dir.distance_squared_to(d)
			if away < best:
				best = away
				_found = d
	return _found


func size() -> int:
	return _coarse.size()
