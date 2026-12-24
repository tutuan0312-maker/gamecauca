class_name Twister
extends WorldEvent
## Lốc xoáy cát và lốc lửa, mỗi lần 3-5 cột tuỳ chế độ chơi: cột gần nhất đuổi theo người chơi, các cột kia canh ở xa.
## Các cột giữ khoảng cách với nhau nên luôn còn đường né. Lại gần thì bị hút rồi nhấc lên trời.

const COUNT := 3      ## ở chế độ Dễ; Trung bình thêm một, Khó thêm hai
const REACH := 27.0   ## bắt đầu bị hút từ khoảng cách này
const APART := 62.0   ## hai cột lốc không lại gần nhau hơn mức này

## Chân của cột gần người chơi nhất; gán vào thì dời chính cột đó.
var at: Vector3:
	get:
		return nearest().at
	set(value):
		nearest().at = value
var columns: Array[TwisterColumn] = []
var caught := 0.0          ## đã bị cuốn bao lâu
var fire := false

var _rest := 0.0           ## sau khi hất người chơi ra thì tha một lúc
var _grain := WeatherFx.new()


func begin() -> void:
	fire = d.kind == "fire_tornado"
	var mesh: Array[Mesh] = [TwisterColumn.funnel(1.0), TwisterColumn.funnel(0.62)]
	var first := rng.randf() * TAU
	var count := COUNT + Rules.crowd()
	for i in count:
		var column := TwisterColumn.new()
		add_child(column)
		column.setup(self, first + TAU * i / count, 64.0 + 9.0 * i, mesh)
		columns.append(column)
	add_child(_grain)
	if fire:
		_grain.setup(900, Color("ff8a2c"), 5.0, 0.0, 0.03, true)
	else:
		_grain.setup(1500, Color(Color("e6b876"), 0.5), 17.0, 0.4, 0.014, false)


func nearest() -> TwisterColumn:
	var best := columns[0]
	for c in columns:
		if c.far(p.global_position) < best.far(p.global_position):
			best = c
	return best


func run(delta: float, level: float, active: bool) -> void:
	_rest = maxf(_rest - delta, 0.0)
	var lead := nearest()
	var me := p.global_position
	if active:
		for c in columns:
			# Vừa hất ai xong thì cột dẫn đầu cũng đi ra xa.
			c.walk(me if c == lead and _rest <= 0.0 else ground_at(c.slot, APART + 6.0), columns, delta)
	for i in columns.size():
		columns[i].draw(delta, level)
		Sound.keep("twister_fire" if fire else "twister", level, 0.92 + 0.07 * i, columns[i].at * 1.03, str(i))
	var up := lead.at.normalized()
	var to := me - lead.at
	to -= up * to.dot(up)
	var far := lead.far(me)

	# Sức hút: càng gần càng mạnh, cao quá đỉnh lốc thì hết.
	var tall := smoothstep(TwisterColumn.HIGH + 8.0, TwisterColumn.HIGH - 10.0, p.clearance)
	var pull := smoothstep(REACH, 5.0, far) * level * tall * d.touch * float(_rest <= 0.0)
	var inward := -to.normalized() if far > 0.3 else Vector3.ZERO
	var around := up.cross(-inward)
	p.push = (inward * 17.0 + around * 24.0) * pull + up * 34.0 * smoothstep(9.0, 3.0, far) * pull
	p.slow = 1.0 - 0.45 * pull
	p.shake = maxf(p.shake, pull * 0.8)
	if far < 9.0 and pull > 0.3:
		caught += delta
		if caught > 2.6:
			caught = 0.0
			_rest = 7.0
			if d.hit(0.6, -inward * 15.0 + up * 9.0):
				Sound.play("swing", 6.0, 0.7)
				d.harm(15.0, "lốc lửa" if fire else "lốc xoáy")
			d.fx.say("Thoát ra rồi!", "Chạy xa cột lốc trước khi nó quay lại", 3.0)
	else:
		caught = maxf(caught - delta, 0.0)

	var close := smoothstep(75.0, 12.0, far) * level
	_grain.way = (up * 0.8 + around * 0.6).normalized() if fire else (around + inward * 0.5 + up * 0.12).normalized()
	_grain.level = close * d.near
	_grain.step(delta, light() if not fire else 2.0)
	game.sky.mist = 0.010 * level * d.near
	game.sky.mist_color = Color("5a3a34") if fire else Color("d9ae72")
	game.sky.cover = 0.35 * level * d.near
	game.sky.gloom = 0.25 * level * d.near
	d.fx.set_look(Color("6a4030") if fire else Color("d9a865"), light())
	if fire:
		d.screen("heat", 0.25 * level + 0.75 * smoothstep(34.0, 6.0, far) * level)
		d.screen("dust", 0.25 * close)
	else:
		d.screen("dust", 0.70 * close)
