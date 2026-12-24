class_name Torch
extends SpotLight3D
## Đèn pin trên mũ (phím V). Khi lái tàu thì thành đèn pha ở mũi tàu.

var on := false

var _glow := 0.0


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	light_color = Color("ffeccb")
	light_specular = 0.6
	Settings.changed.connect(_dress)
	_dress()
	shadow_bias = 0.06
	spot_angle_attenuation = 1.7
	hide()


func shine(from: Vector3, dir: Vector3, in_ship: bool, delta: float) -> void:
	_glow = move_toward(_glow, float(on), delta * 8.0)
	visible = _glow > 0.0
	if not visible:
		return
	spot_range = 150.0 if in_ship else 48.0
	spot_angle = 24.0 if in_ship else 38.0
	spot_attenuation = 0.9 if in_ship else 0.55
	light_energy = _glow * (34.0 if in_ship else 7.0)
	var side := Vector3.UP if absf(dir.y) < 0.95 else Vector3.RIGHT
	global_transform = Transform3D(Basis.looking_at(dir, side), from)


func _dress() -> void:
	shadow_enabled = Settings.shadows > 0
