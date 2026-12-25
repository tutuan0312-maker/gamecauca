shader_type spatial;
// Dùng cho địa hình, cây, đá, nhân vật và tàu: màu lấy từ vertex color.
// Alpha của vertex color < 1 nghĩa là mặt đó tự phát sáng.
#include "res://Shaders/WorldLight.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float wind = 0.0;
global uniform float see_through;  // 1 ở góc nhìn thứ ba, 0 ở góc nhìn thứ nhất
uniform float near_fade = 0.0;   // cây cỏ gần camera hơn mức này (mét) sẽ tan dần để không che nhân vật
uniform float grow_range = 0.0;  // cỏ thấp dần rồi biến mất ở khoảng cách này
uniform float cloud_shadow = 1.0;
uniform float gloss = 0.0;
uniform float ghost = 0.0;       // tàng hình: bỏ bớt từng ấy phần điểm ảnh
uniform vec3 glow_color : source_color = vec3(0.0);
uniform float glow_energy = 0.0;
uniform float lit = 1.0;         // 0: đèn trong nhà đã tắt
uniform float lamp = 1.0;        // ban ngày các mặt tự phát sáng còn sáng bao nhiêu: đèn trong làng thì mờ đi
// Vân đá: 0 = không có, 1 = chỉ ở mặt dốc (địa hình), 2 = cả vật thể là đá.
uniform float rocky = 0.0;
uniform float rock_from = 0.86;   // mặt nghiêng hơn mức này mới thành đá
uniform float rock_size = 2.6;    // cỡ một phiến đá, mét
uniform vec4 moss : source_color = vec4(0.0);        // rêu hoặc tuyết bám mặt trên; alpha = độ dày
uniform vec4 crack_glow : source_color = vec4(0.0);  // dung nham trong khe nứt; alpha = độ sáng
uniform float wet_below = 0.0;    // đất gần tâm hơn mức này thì ướt bóng
varying vec3 wp;
varying float shine;

vec3 hash3(vec3 q) {
	q = fract(q * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.xxy + q.yxx) * q.zyx);
}

// Chia đá thành các phiến lồi: trả về (số ngẫu nhiên của phiến, khoảng cách tới khe nứt).
vec4 slabs(vec3 q) {
	vec3 base = floor(q - 0.5);
	float first = 9.0, second = 9.0;
	vec3 who = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		vec3 c = base + vec3(float(i & 1), float((i >> 1) & 1), float((i >> 2) & 1));
		vec3 r = hash3(c + 71.0);
		vec3 away = c + 0.5 + (r - 0.5) * 0.8 - q;
		float d = dot(away, away);
		if (d < first) { second = first; first = d; who = r; }
		else if (d < second) { second = d; }
	}
	return vec4(who, sqrt(second) - sqrt(first));
}

void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	if (grow_range > 0.0) {
		VERTEX *= 1.0 - smoothstep(grow_range * 0.6, grow_range, distance(base, CAMERA_POSITION_WORLD));
	}
	if (wind > 0.0) {
		float gust = 0.6 + 0.4 * sin(TIME * 0.5 + dot(base, vec3(0.031, 0.027, 0.035)));
		float sway = sin(TIME * 1.6 + dot(base, vec3(0.13, 0.17, 0.11))) + 0.5 * sin(TIME * 2.9 + base.x);
		VERTEX.xz += vec2(sway, sway * 0.6) * gust * wind * VERTEX.y;
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (near_fade * see_through > 0.0) {
		float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		if (distance(CAMERA_POSITION_WORLD, wp) < near_fade * see_through * (0.35 + 0.65 * grain)) { discard; }
	}
	if (ghost > 0.0 && fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) < ghost) { discard; }
	vec3 paint = COLOR.rgb * tint.rgb;
	vec3 fire = vec3(0.0);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	if (rocky > 0.0) {
		vec3 up = normalize(wp);
		float slope = dot(wn, up);
		float stone = rocky > 1.5 ? 1.0 : smoothstep(rock_from, rock_from - 0.14, slope);
		float far = distance(CAMERA_POSITION_WORLD, wp);
		if (stone > 0.01) {
			// Nét cọ: mảng đậm nhạt kéo dài theo thớ ngang của vách.
			float h = dot(wp, up);
			vec3 along = (wp - up * h * 0.55);
			float brush = texture(cloud_noise, along * 0.021).r * 0.6 + texture(cloud_noise, along * 0.067 + 0.3).r * 0.4;
			float shade = floor(clamp((brush - 0.30) * 2.6, 0.0, 0.999) * 5.0) / 4.0;
			vec3 rock = paint * mix(vec3(0.70, 0.72, 0.80), vec3(1.20, 1.16, 1.08), shade);
			float close = smoothstep(150.0, 60.0, far);
			vec3 bent = wn;
			if (close > 0.0) {
				// Phiến to nằm ngang, trong mỗi phiến có mảnh nhỏ; cạnh thẳng nên trông như đá vỡ.
				vec3 q = (wp + up * (h - 200.0) * 0.9) / rock_size;
				vec4 s = slabs(q * 0.62);
				vec4 chip = slabs(q * 1.7 + 9.0);
				bent = normalize(wn + ((s.xyz - 0.5) * 0.80 + (chip.xyz - 0.5) * 0.42) * close);
				float worn = smoothstep(0.50, 0.60, texture(cloud_noise, wp * 0.030 + 0.6).r);
				float crack = smoothstep(0.045, 0.0, s.w) * close * worn;
				rock *= (0.90 + 0.16 * s.y + 0.08 * chip.x) * (1.0 - 0.50 * crack);
				fire = crack_glow.rgb * crack_glow.a * smoothstep(0.050, 0.0, s.w) * close * smoothstep(0.50, 0.62, texture(cloud_noise, wp * 0.013).r) * 1.5;
			}
			// Rêu, tuyết bám ở phiến hướng lên trời.
			float ledge = smoothstep(mix(0.72, 0.44, moss.a), mix(0.90, 0.64, moss.a), mix(dot(bent, up), slope, 0.65) + (brush - 0.5) * 1.3) * moss.a;
			rock = mix(rock, moss.rgb * (0.78 + 0.45 * shade), ledge);
			fire *= 1.0 - ledge;
			paint = mix(paint, rock, stone);
			wn = normalize(mix(wn, bent, stone * 0.75));
			NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
			fire *= stone;
		}
	}
	shine = gloss;
	if (wet_below > 0.0) {
		// Bùn ướt: sẫm hơn, lốm đốm chỗ đọng nước bắt sáng.
		float wet = smoothstep(wet_below + 0.5, wet_below - 0.7, length(wp));
		float spot = smoothstep(0.46, 0.60, texture(cloud_noise, wp * 0.09).r);
		paint *= mix(1.0, 0.62, wet * (0.45 + 0.55 * spot));
		paint += ambient_day.rgb * wet * spot * pow(1.0 - clamp(dot(VIEW, NORMAL), 0.0, 1.0), 3.0) * 0.55;
		shine = max(shine, wet * (0.25 + 0.9 * spot));
	}
	ALBEDO = paint;
	IRRADIANCE = vec4(ambient_at(wp, wn), 1.0);
	EMISSION = fire + COLOR.rgb * (1.0 - COLOR.a) * 3.4 * lit * mix(1.0, lamp, day_at(wp)) + glow_color * glow_energy;
}

void light() {
	float ndl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	vec3 sun = LIGHT_COLOR * ATTENUATION / PI;
	if (LIGHT_IS_DIRECTIONAL) {
		sun *= day_at(wp) * sun_tint(wp) * mix(1.0, cloud_shade(wp), cloud_shadow);
		if (wind > 0.0) {
			// Lá và cỏ mỏng nên nắng xuyên qua một phần.
			ndl = max(ndl, 0.30 * clamp(dot(VIEW, -LIGHT) * 0.5 + 0.5, 0.0, 1.0) + 0.12);
		}
	}
	DIFFUSE_LIGHT += ndl * sun;
	SPECULAR_LIGHT += pow(clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0), 60.0) * shine * sun;
}
