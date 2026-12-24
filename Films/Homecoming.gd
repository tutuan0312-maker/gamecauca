class_name Homecoming
extends Film
## Sau khi câu được Cá Cuối Cùng: chú mèo mơ thấy căn phòng cũ và treo tấm ảnh cuối vào khung trống. Kết mở.

var _room := CatRoom.new()
var _cat := CatModel.new()
var _hole: MeshInstance3D


func _build() -> void:
	length = 19.0
	stars()
	stage.add_child(_room)
	_room.setup(self)
	stage.add_child(_cat)
	_hole = hole(CatRoom.WINDOW + Vector3(2.2, 0.1, -6.6))
	veil = 1.0
	veil_color = Color("0b0a1e")
	Sound.music("wonder", 1.5)
	words(1.2, "Đêm đó, chú mèo mơ thấy căn phòng cũ.", 4.0)
	sound(5.6, "ui_wear")
	cue(6.4, func() -> void:
		_room.photo.visible = true
		flash(0.7)
		Sound.play("shutter")
		Sound.play("shine"))
	words(7.2, "Khung ảnh cuối cùng không còn trống nữa.", 4.0)
	sound(9.6, "cat_happy")
	words(12.6, "Ngoài cửa sổ, hố đen vẫn mở. Bà để đèn, chú về lúc nào cũng được.", 4.6)
	sound(12.4, "eighth", -4.0)


func _play(_delta: float) -> void:
	set_ambient(Color(0.22, 0.20, 0.30))
	veil = 1.0 - ease_in(0.2, 2.2) + ease_in(length - 1.6, length - 0.1)
	var reach := ease_in(4.6, 5.6) * (1.0 - ease_in(7.0, 8.0))
	var turn := ease_in(11.0, 12.6)
	_cat.position = Vector3(-0.72, 0, -1.55)
	_cat.rotation.y = lerpf(-0.45, -1.30, turn)
	_cat.pose(Vector3(2.5 * reach, 0, -0.16), Vector3(2.5 * reach, 0, 0.16))
	set_hole(_hole, 1.5 + sin(t * 0.7) * 0.12, ease_in(10.0, 13.0) * 0.95)
	if t < 11.0:
		var k := ease_in(0.0, 9.0)
		look(Vector3(lerpf(1.9, 1.35, k), 1.75, lerpf(2.3, 1.35, k)), Vector3(-0.22, 1.78, -2.4), 42.0)
	else:
		var k := ease_in(11.0, 19.0)
		look(Vector3(1.35, 1.75, 1.35).lerp(Vector3(0.9, 1.7, 2.1), ease_in(11.0, 13.0)).lerp(Vector3(0.95, 1.7, 1.7), k), Vector3(-0.22, 1.78, -2.4).lerp(Vector3(0.80, 1.72, -2.4), ease_in(11.0, 13.0)), 42.0)
