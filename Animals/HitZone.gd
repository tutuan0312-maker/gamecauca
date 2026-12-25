class_name HitZone
extends RefCounted
## Chỗ đòn của một con vật sẽ rơi xuống: vòng tròn, quạt (hay nửa vòng) hoặc dải dài.
## Không vẽ ra, chỉ để tính trúng hay trượt; người chơi nhìn dáng lấy đà mà né.

var center := Vector3.ZERO   ## tâm vòng, đỉnh quạt hoặc đầu dải
var radius := 3.0            ## bán kính, hoặc chiều dài của dải
var way := Vector3.FORWARD   ## hướng đánh, nằm ngang
var half := PI               ## nửa góc quạt, PI là vòng tròn
var wide := 0.0              ## nửa bề ngang của dải, 0 là không phải dải
var sea := 0.0               ## mặt nước cách tâm hành tinh bao xa, 0 là không tính nước

var _ray := Callable()       ## dò mặt đất giữa hai điểm, như Animal._ray


func _init(ray := Callable()) -> void:
	_ray = ray


func circle(at: Vector3, r: float) -> void:
	fan(at, r, at.cross(Vector3(0.31, 0.83, 0.47)), PI)


## Quạt mở `p_half` về mỗi bên của hướng `p_way`.
func fan(at: Vector3, r: float, p_way: Vector3, p_half: float) -> void:
	_lay(at, r, p_way)
	half = p_half


## Dải dài từ `at` về phía `p_way`.
func strip(at: Vector3, length: float, p_way: Vector3, p_wide: float) -> void:
	_lay(at, length, p_way)
	wide = p_wide


func _lay(at: Vector3, r: float, p_way: Vector3) -> void:
	center = at
	radius = r
	half = PI
	wide = 0.0
	var up := at.normalized()
	way = (p_way - up * p_way.dot(up)).normalized()


## Một điểm có trúng đòn không; tall: cao hơn chừng này mét thì coi như né được.
func covers(pos: Vector3, tall := 2.6) -> bool:
	var up := center.normalized()
	var off := pos - center
	var high := off.dot(up)
	var flat := Vector2(off.dot(way), off.dot(way.cross(up)))
	if wide <= 0.0 and half >= PI:
		return flat.length() < radius and high > -2.5 and high < tall
	if wide > 0.0:
		if flat.x < 0.0 or flat.x > radius or absf(flat.y) > wide:
			return false
	elif flat.length() > radius or absf(flat.angle()) > half:
		return false
	# Vùng trải dài theo dốc nên phải đo từ mặt nước hoặc mặt đất ngay dưới chân.
	if absf(high) > 6.0:
		return false
	return sea > 0.0 and pos.length() - sea < tall or not _ray.call(pos + up * 0.6, pos - up * tall).is_empty()
