class_name Hud
extends CanvasLayer
## Độ cao, trạng thái, bảng phím và màn trắng khi xuyên mây.

var _player: Player
var _sky: SkyController
var minimap := MiniMap.new()
var thermo := ThermoBar.new()
var gravity := GravityBar.new()
var vitals := VitalsBar.new()
var hotbar := Hotbar.new()
var threat := ThreatSign.new()
var _black := ColorRect.new()  ## tối đen khi gục
var _scope := ColorRect.new()
var _help_time := 14.0
var _help_pinned := false

@onready var _white: ColorRect = $White
@onready var _place: Label = $Place
@onready var _help: PanelContainer = $Help


func setup(game: SolarSystem) -> void:
	var player := game.player
	var sky := game.sky
	add_child(minimap)
	minimap.setup(game)
	add_child(thermo)
	thermo.setup(game)
	add_child(gravity)
	gravity.setup(game)
	add_child(vitals)
	vitals.setup(game)
	add_child(hotbar)
	hotbar.setup(game)
	var zone_bar := ZoneBar.new()
	add_child(zone_bar)
	zone_bar.setup(game)
	add_child(threat)
	threat.setup(zone_bar)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	_player = player
	_sky = sky
	_place.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.12, 0.8))
	_place.add_theme_constant_override("outline_size", 6)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/ScopeShader.gdshader")
	_scope.material = mat
	_scope.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scope.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scope)
	move_child(_scope, 1)
	UiKit.deaf(self)


func hide_help() -> void:
	_help_pinned = false
	_help_time = 0.0


func help_shown() -> bool:
	return _help.modulate.a > 0.5


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_help"):
		var showing := help_shown()
		_help_pinned = not showing
		_help_time = 0.0


func _process(delta: float) -> void:
	if _player == null:
		return
	var planet := _player.planet
	_scope.visible = _player.zoom > 0.02 and (_player.boxed or not _player.front)
	if _scope.visible:
		var view := get_viewport().get_visible_rect().size
		_scope.material.set_shader_parameter("amount", _player.zoom)
		_scope.material.set_shader_parameter("aspect", view.x / view.y)
	var black := maxf(_player.vitals.black, smoothstep(0.0, 1.0, _player.perch.dark) * 0.86)
	_black.color = Color(0.01, 0.01, 0.02, black)
	_black.visible = black > 0.0
	_help_time -= delta
	var show_help := _help_pinned or _help_time > 0.0
	_help.modulate.a = move_toward(_help.modulate.a, 1.0 if show_help else 0.0, delta * 2.5)

	var tone := Color(planet.data.night).lerp(Color(planet.data.cloud.lit), _sky.day)
	_white.color = Color(tone, _sky.whiteout * 0.80 * minf(planet.data.cloud.cover * 1.2, 1.0))

	var where := "Mặt đất"
	var cloud := planet.clouds.altitude
	if planet.island_distance(_player.global_position) < 15.0:
		where = "Đảo mây"
	elif _player.altitude > cloud + 60.0:
		where = "Không gian"
		if _player.game.edge_near(_player.global_position) > 0.3:
			where = "Ranh giới hệ sao"
	elif _player.altitude > cloud + 20.0:
		where = "Trên tầng mây"
	elif _player.altitude > cloud - 12.0:
		where = "Trong tầng mây"
	elif _player.riding:
		where = "Đang bị kéo đi"
	elif _player.carried and not _player.piloting:
		where = "Trong luồng sáng"
	elif _player.piloting:
		where = "Đang lái tàu"
	elif _player.mode == Player.Mode.FLY:
		where = "Đang bay" if _player.jet == 2 else "Đang rơi chậm" if _player.jet == 1 else "Đang rơi"
	elif _player.mode == Player.Mode.SWIM:
		where = "Đang bơi"
	_place.text = "%s%s\n%s  ·  %d m" % [planet.planet_name, "   ·   CHEAT" if Progress.mode == "cheat" else "", where, maxi(roundi(_player.altitude), 0)]
