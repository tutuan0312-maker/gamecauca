class_name LowPoly
extends RefCounted
## Dựng mesh low-poly bằng code (mỗi mặt một màu, cạnh sắc).

var verts := PackedVector3Array()
var norms := PackedVector3Array()
var cols := PackedColorArray()
var rng := RandomNumberGenerator.new()
var grad := 0.0  ## mặt hướng lên sáng hơn, hướng xuống tối hơn
var keep_alpha := false  ## true: màu truyền vào tự mang độ phát sáng trong alpha
var glow := 0.0  ## 0..1, phần đang dựng tự phát sáng (ghi vào alpha)


func _init(p_seed := 1) -> void:
	rng.seed = p_seed


## Thêm tam giác, tự xoay mặt ra phía ngoài so với điểm `inside`.
func tri(a: Vector3, b: Vector3, c: Vector3, color: Color, inside: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	if n.dot((a + b + c) / 3.0 - inside) > 0.0:
		var t := b
		b = c
		c = t
	else:
		n = -n
	if grad > 0.0:
		var k := 1.0 + grad * n.y
		color = Color(color.r * k, color.g * k, color.b * k, color.a)
	if not keep_alpha:
		color.a = 1.0 - glow
	for v: Vector3 in [a, b, c]:
		verts.append(v)
		norms.append(n)
		cols.append(color)


func cone(base: Vector3, r0: float, r1: float, h: float, segs: int, hex: String, jitter := 0.0) -> void:
	var color := Color(hex).srgb_to_linear()
	var mid := base + Vector3.UP * h * 0.4
	var lo: Array[Vector3] = []
	var hi: Array[Vector3] = []
	var off := rng.randf() * TAU
	for i in segs:
		var a := off + TAU * i / segs
		var d := Vector3(cos(a), 0, sin(a))
		var j := 1.0 + rng.randf_range(-jitter, jitter)
		lo.append(base + d * r0 * j + Vector3.UP * rng.randf_range(-jitter, jitter) * r0 * 0.5)
		hi.append(base + d * r1 + Vector3.UP * h)
	for i in segs:
		var k := (i + 1) % segs
		var c := vary(color)
		tri(lo[i], lo[k], hi[i], c, mid)
		if r1 > 0.0:
			tri(lo[k], hi[k], hi[i], c, mid)
			tri(hi[i], hi[k], base + Vector3.UP * h, c, mid)
		tri(lo[i], lo[k], base, color * 0.75, mid)


func blob(center: Vector3, size: Vector3, hex: String, jitter := 0.15, segs := 7, rings := 4) -> void:
	var color := Color(hex).srgb_to_linear()
	var grid: Array = []
	for r in rings + 1:
		var row: Array[Vector3] = []
		var phi := PI * r / rings
		for s in segs:
			var a := TAU * (s + 0.5 * (r % 2)) / segs
			var d := Vector3(sin(phi) * cos(a), cos(phi), sin(phi) * sin(a))
			var pole := r == 0 or r == rings
			row.append(center + d * size * (1.0 if pole else 1.0 + rng.randf_range(-jitter, jitter)))
		grid.append(row)
	for r in rings:
		for s in segs:
			var k := (s + 1) % segs
			var a: Vector3 = grid[r][s]
			var b: Vector3 = grid[r][k]
			var c: Vector3 = grid[r + 1][s]
			var d: Vector3 = grid[r + 1][k]
			tri(a, b, c, vary(color), center)
			tri(b, d, c, vary(color), center)


## Ống uốn theo đường gấp khúc, dùng cho cành cây, rễ, ống kim loại.
func tube(points: Array, r0: float, r1: float, segs: int, hex: String) -> void:
	var color := Color(hex).srgb_to_linear()
	var rows: Array = []
	for i in points.size():
		var ahead: Vector3 = points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
		var x := ahead.cross(Vector3(0.31, 0.12, 0.94)).normalized()
		var y := ahead.cross(x).normalized()
		var r := lerpf(r0, r1, float(i) / (points.size() - 1))
		var row: Array[Vector3] = []
		for s in segs:
			var a := TAU * s / segs
			row.append(points[i] + (x * cos(a) + y * sin(a)) * r)
		rows.append(row)
	for i in points.size() - 1:
		var mid: Vector3 = (points[i] + points[i + 1]) * 0.5
		for s in segs:
			var k := (s + 1) % segs
			tri(rows[i][s], rows[i][k], rows[i + 1][s], vary(color), mid)
			tri(rows[i][k], rows[i + 1][k], rows[i + 1][s], vary(color), mid)


func box(center: Vector3, size: Vector3, hex: String) -> void:
	var color := vary(Color(hex).srgb_to_linear())
	for axis in 3:
		for s: float in [-0.5, 0.5]:
			var n := Vector3.ZERO
			var u := Vector3.ZERO
			var v := Vector3.ZERO
			n[axis] = size[axis] * s
			u[(axis + 1) % 3] = size[(axis + 1) % 3] * 0.5
			v[(axis + 2) % 3] = size[(axis + 2) % 3] * 0.5
			var c := center + n
			tri(c - u - v, c + u - v, c + u + v, color, center)
			tri(c - u - v, c + u + v, c - u + v, color, center)


## Lá cỏ hai mặt.
func blade(base: Vector3, tip: Vector3, width: float, hex: String) -> void:
	var color := Color(hex).srgb_to_linear()
	var side := (tip - base).cross(Vector3(rng.randf() - 0.5, 0.2, rng.randf() - 0.5)).normalized() * width
	for order: Array in [[base - side, base + side], [base + side, base - side]]:
		for v: Vector3 in [order[0], order[1], tip]:
			verts.append(v)
			norms.append(Vector3.UP)
			var c := color if v == tip else color * 0.62
			c.a = 1.0 - glow
			cols.append(c)


func vary(c: Color) -> Color:
	var k := rng.randf_range(0.88, 1.12)
	return Color(c.r * k, c.g * k, c.b * k, c.a)


func mesh(material: Material = null) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if material:
		m.surface_set_material(0, material)
	return m
