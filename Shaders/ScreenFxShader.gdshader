shader_type canvas_item;
// Hiệu ứng trên mặt kính mũ phi hành gia: giọt nước, tuyết bám, bụi, sương mờ, nhiễu điện, hơi nóng, ranh giới hệ sao.
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float drops = 0.0;
uniform float frost = 0.0;
uniform float dust = 0.0;
uniform vec4 dust_color : source_color = vec4(0.80, 0.58, 0.30, 1.0);
uniform float blur = 0.0;
uniform float tear = 0.0;
uniform float heat = 0.0;
uniform float edge = 0.0;
uniform float hurt = 0.0;  // đỏ dần khi trúng đòn hoặc thấp máu
uniform float dim = 0.0;   // tối dần từ mép khi sắp gục
uniform float shades = 0.0; // nhìn qua kính râm ở góc nhìn thứ nhất
uniform float bright = 1.0;
uniform float aspect = 1.78;

float hash1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 hash2(vec2 p) { return vec2(hash1(p), hash1(p + 17.3)); }
float vnoise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), f.x), mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { return vnoise(p) * 0.5 + vnoise(p * 2.1 + 3.0) * 0.3 + vnoise(p * 4.3 + 9.0) * 0.2; }

// Một lớp giọt nước: xy = độ lệch khúc xạ, z = mặt nạ.
vec3 drop_layer(vec2 p, float scale, float run, float amount) {
	p *= scale;
	float column = floor(p.x);
	p.y -= TIME * run * (0.5 + hash1(vec2(column, 3.0)));
	vec2 id = floor(p);
	vec2 r = hash2(id + scale);
	if (hash1(id * 1.7 + scale * 3.0) > amount) { return vec3(0.0); }
	float life = fract(r.x * 7.0 + TIME * (0.06 + 0.09 * r.y));
	vec2 f = fract(p) - 0.5 - (r - 0.5) * vec2(0.34, run > 0.0 ? 0.10 : 0.28);  // giọt nằm gọn trong ô, không bị cắt cạnh
	f.y *= run > 0.0 ? 0.72 : 0.92;
	float size = mix(0.10, 0.27, r.y) * smoothstep(0.0, 0.08, life) * smoothstep(1.0, 0.75, life);
	float d = length(f + (vnoise(p * 5.0) - 0.5) * 0.08);
	float mask = smoothstep(size, size * 0.72, d);
	return vec3(f / max(size, 0.01) * mask, mask);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 p = vec2(uv.x * aspect, uv.y);
	vec2 c = uv - 0.5;
	float rim = smoothstep(0.25, 0.78, length(c * vec2(1.15, 1.0)) * 1.15);
	vec2 off = vec2(0.0);
	float wet = 0.0;
	if (drops > 0.01) {
		vec3 a = drop_layer(p, 7.0, 0.35, drops * 0.42);
		vec3 b = drop_layer(p + 4.0, 15.0, 0.0, drops * 0.36);
		vec3 e = drop_layer(p + 9.0, 27.0, 0.0, drops * 0.30);
		vec3 all = a + b * (1.0 - a.z) + e * (1.0 - a.z) * (1.0 - b.z);
		off -= all.xy * 0.045;
		wet = clamp(all.z, 0.0, 1.0);
	}
	if (heat > 0.01) {
		off += (vec2(vnoise(p * 9.0 + vec2(0.0, TIME * 2.2)), vnoise(p * 9.0 + vec2(5.0, TIME * 1.9))) - 0.5) * 0.012 * heat;
	}
	if (blur > 0.01) {
		off += vec2(sin(uv.y * 7.0 + TIME * 0.9), sin(uv.x * 6.0 + TIME * 0.7)) * 0.0045 * blur;
	}
	float split = 0.0;
	if (tear > 0.01) {
		float beat = floor(TIME * 11.0);
		float row = floor(uv.y * 34.0);
		float cut = step(1.0 - 0.16 * tear, hash1(vec2(row, beat)));
		off.x += cut * (hash1(vec2(row + 5.0, beat)) - 0.5) * 0.10 * tear;
		split = (0.0025 + 0.010 * cut) * tear;
	}
	float lod = blur * (1.6 + 2.4 * rim) + drops * 0.5 * (1.0 - wet);
	vec2 at = clamp(uv + off, vec2(0.001), vec2(0.999));
	vec3 col = textureLod(screen, at, lod).rgb;
	if (split > 0.0) {
		col.r = textureLod(screen, clamp(at + vec2(split, 0.0), 0.0, 1.0), lod).r;
		col.b = textureLod(screen, clamp(at - vec2(split, 0.0), 0.0, 1.0), lod).b;
	}
	col += wet * (0.05 + 0.10 * smoothstep(0.2, -0.6, off.y * 30.0)) * bright;
	if (tear > 0.01) {
		float grain = hash1(floor(p * 260.0) + fract(TIME * 7.0) * 91.0);
		col += (grain - 0.5) * 0.13 * tear;
		col += vec3(0.10, 0.35, 0.75) * tear * 0.16 * (0.5 + 0.5 * sin(uv.y * 420.0 + TIME * 30.0));
	}
	if (dust > 0.01) {
		float n = fbm(p * 3.0 + vec2(-TIME * 1.4, TIME * 0.2));
		vec2 cell = floor(p * 46.0);
		vec2 spot = fract(p * 46.0) - 0.5 - (hash2(cell) - 0.5) * 0.5;
		float grit = step(0.93 - 0.05 * rim, hash1(cell + 3.0)) * smoothstep(0.17, 0.07, length(spot)) * 0.55;
		float k = clamp(dust * (0.12 + 0.75 * rim * (0.55 + 0.9 * n)) + grit * dust, 0.0, 0.92);
		col = mix(col, dust_color.rgb * bright, k);
	}
	if (frost > 0.01) {
		// Tuyết và băng lan từ mép kính vào, kèm bông tuyết dính rồi tan.
		float n = fbm(p * 7.0) * 0.6 + fbm(p * 19.0 + 4.0) * 0.4;
		float ice = smoothstep(0.55, 0.95, rim * (0.55 + 0.65 * frost) + n * 0.55 * frost);
		float flakes = 0.0;
		for (int i = 0; i < 2; i++) {
			float scale = i == 0 ? 11.0 : 21.0;
			vec2 q = p * scale + float(i) * 7.7;
			vec2 id = floor(q);
			vec2 r = hash2(id);
			float life = fract(r.y * 5.0 + TIME * (0.05 + 0.07 * r.x));
			vec2 f = fract(q) - 0.5 - (r - 0.5) * 0.5;
			float a = atan(f.y, f.x);
			float star = 0.15 + 0.08 * cos(a * 6.0 + r.x * 6.0);
			float on = step(1.0 - frost * 0.42, hash1(id * 1.3 + 9.0));
			flakes = max(flakes, on * smoothstep(star, star * 0.45, length(f)) * smoothstep(0.0, 0.06, life) * smoothstep(1.0, 0.5, life));
		}
		col = mix(col, vec3(0.90, 0.95, 1.0) * bright, clamp(ice * 0.88 + flakes * 0.72, 0.0, 0.95));
	}
	if (heat > 0.01) {
		col = mix(col, vec3(1.0, 0.30, 0.06) * bright, rim * heat * (0.35 + 0.12 * sin(TIME * 5.0)));
	}
	if (edge > 0.01) {
		// Lưới lục giác xanh ở ranh giới hệ sao.
		vec2 h = p * 14.0;
		vec2 s = vec2(1.0, 1.732);
		vec2 g1 = mod(h, s) - s * 0.5, g2 = mod(h - s * 0.5, s) - s * 0.5;
		vec2 g = dot(g1, g1) < dot(g2, g2) ? g1 : g2;
		g = abs(g);
		float line = smoothstep(0.44, 0.50, max(dot(g, s * 0.5), g.x));
		col += vec3(0.20, 0.65, 1.0) * edge * (rim * 0.45 + line * rim * (0.6 + 0.4 * sin(TIME * 4.0 - length(c) * 14.0)));
	}
	if (hurt > 0.01) {
		float veil = clamp(rim * 1.15 + 0.12, 0.0, 1.0) * hurt;
		col = mix(col, vec3(0.62, 0.03, 0.03) * (0.35 + 0.65 * dot(col, vec3(0.3, 0.6, 0.1)) + 0.25), veil * 0.85);
	}
	if (dim > 0.01) {
		float far = length(c * vec2(1.15, 1.0));
		col *= 1.0 - smoothstep(0.75 - 0.60 * dim, 0.95 - 0.40 * dim, far + 0.12 * dim) * (0.55 + 0.45 * dim);
	}
	if (shades > 0.01) {
		// Hai mắt kính bo tròn, sống mũi ở giữa phía dưới; tròng kính ám hổ phách, trên đậm dưới nhạt, dịu bớt chỗ chói.
		float drop = (1.0 - shades) * -1.1;  // kính trượt từ trên xuống
		vec2 q = vec2(abs(p.x - aspect * 0.5), uv.y - 0.47 - drop);
		vec2 box = vec2(aspect * 0.232, 0.40);
		vec2 d = abs(q - vec2(aspect * 0.250, 0.0)) - box + 0.24;
		float lens = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - 0.24;
		float wing = step(aspect * 0.250, q.x);
		lens = mix(lens, max(abs(q.y) - box.y - 0.03 * smoothstep(0.25, 0.5, q.x / aspect), -0.2), wing * 0.65);
		float inside = 1.0 - smoothstep(-0.002, 0.004, lens);
		float rimw = 1.0 - smoothstep(0.026, 0.032, lens);
		float bridge = (1.0 - smoothstep(0.030, 0.045, abs(q.y + 0.20))) * step(q.x, aspect * 0.06);
		vec3 tint = mix(vec3(0.78, 0.60, 0.42), vec3(1.08, 0.94, 0.76), smoothstep(0.0, 0.85, uv.y));
		float light = dot(col, vec3(0.3, 0.6, 0.1));
		vec3 seen = mix(vec3(light), col, 0.92) * tint / (1.0 + 0.25 * light);
		seen = mix(vec3(0.5) * tint, seen, 1.12);
		seen += vec3(1.0, 0.85, 0.65) * 0.05 * smoothstep(0.05, 0.0, abs(q.x * 0.6 + q.y + 0.16 - aspect * 0.10)) * inside;
		vec3 frame = vec3(0.045, 0.035, 0.05) + vec3(0.35, 0.24, 0.10) * smoothstep(0.012, 0.0, abs(lens - 0.012));
		vec3 bare = col;  // ngoài gọng kính vẫn thấy cảnh thật
		vec3 glass = mix(mix(bare, frame, max(rimw, bridge)), seen, inside);
		col = mix(col, glass, smoothstep(0.0, 0.25, shades));
	}
	COLOR = vec4(col, 1.0);
}
