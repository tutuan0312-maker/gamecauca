shader_type spatial;
render_mode cull_back, depth_draw_always;
#include "res://Shaders/WorldLight.gdshaderinc"
// COLOR.r: độ sâu thật dưới mặt nước (0..1 = 0..16 m), tính sẵn từ địa hình trong PlanetBase.gd.
// Màu nước dựa vào độ sâu thật nên không lộ bóng cây, đồi ở phía bên kia mặt nước cong.

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 main_shallow : source_color = vec3(0.28, 0.80, 0.76);
uniform vec3 main_deep : source_color = vec3(0.05, 0.27, 0.50);
uniform vec3 main_foam : source_color = vec3(0.92, 0.98, 1.0);
uniform vec3 sky_tint : source_color = vec3(0.7, 0.85, 0.95);
uniform float wave_height = 0.16;
uniform float glow = 0.0;    // dung nham tự phát sáng
uniform float solid = 0.0;   // mặt băng
uniform float main_murky = 0.0;   // đục, không nhìn thấy đáy
uniform float main_mirror = 0.4;  // độ soi bóng cảnh vật
uniform float sand = 0.0;    // hố cát lún: mặt là cát khác màu, có gợn cát trôi chậm
uniform vec4 oasis = vec4(0.0); // hướng tâm và bán kính của hồ nước trong giữa các hố cát, 0 = không có
uniform vec3 oasis_shallow : source_color = vec3(0.36, 0.86, 0.80);
uniform vec3 oasis_deep : source_color = vec3(0.06, 0.42, 0.55);
varying vec3 wp;

float waves(vec3 p) {
	return sin(p.x * 0.42 + TIME * 0.9) + sin(p.y * 0.37 - TIME * 0.75) + sin(p.z * 0.45 + p.x * 0.2 + TIME * 1.1);
}
float n3(vec3 p) { return texture(cloud_noise, p).r; }

// Gợn sóng nhỏ: độ dốc của nhiễu, hai lớp trôi ngược nhau.
vec3 ripple(vec3 p, float scale, vec3 flow) {
	vec3 q = p * scale + flow;
	float e = 0.012;
	float c = n3(q);
	return (vec3(n3(q + vec3(e, 0.0, 0.0)), n3(q + vec3(0.0, e, 0.0)), n3(q + vec3(0.0, 0.0, e))) - c) / e;
}

vec3 view_at(vec2 uv, mat4 inv_proj) {
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, texture(depth_tex, uv).r, 1.0);
	return v.xyz / v.w;
}

void vertex() {
	VERTEX += NORMAL * waves(VERTEX) * wave_height * 0.33 * (0.25 + 0.75 * smoothstep(0.0, 0.12, COLOR.r));
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 up = normalize(wp);
	bool clear_pool = oasis.w > 0.0 && distance(up, oasis.xyz) * length(wp) < oasis.w;
	vec3 shallow = clear_pool ? oasis_shallow : main_shallow;
	vec3 deep = clear_pool ? oasis_deep : main_deep;
	vec3 foam = clear_pool ? vec3(0.92, 1.0, 0.98) : main_foam;
	float murky = clear_pool ? 0.0 : main_murky;
	float mirror = clear_pool ? 0.5 : main_mirror;
	vec3 fn = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	if (dot(fn, VIEW) < 0.0) { fn = -fn; }
	float dist = length(VERTEX);
	float far = smoothstep(120.0, 400.0, dist);
	float near = 1.0 - smoothstep(25.0, 110.0, dist);
	// Nửa mặt phẳng low-poly, nửa mượt, thêm gợn nhỏ khi ở gần.
	vec3 smooth_n = NORMAL;
	vec3 slope = vec3(0.0);
	if (near > 0.0 && solid < 0.5) {
		slope = ripple(wp, 0.055, vec3(TIME * 0.011, 0.0, TIME * 0.008)) + 0.6 * ripple(wp, 0.13, vec3(-TIME * 0.016, TIME * 0.012, 0.0));
		slope -= up * dot(slope, up);
		slope = (VIEW_MATRIX * vec4(slope, 0.0)).xyz * near;
	}
	float rough = mix(0.050, 0.022, murky);
	NORMAL = normalize(mix(mix(fn, smooth_n, 0.45), smooth_n, far) - slope * rough);

	float under = COLOR.r * 16.0;
	vec3 behind = view_at(SCREEN_UV, INV_PROJECTION_MATRIX);
	float path = distance(behind, VERTEX);
	float shore = path * max(dot(smooth_n, VIEW), 0.18);

	float tone = n3(wp * 0.017 + vec3(TIME * 0.002)) - 0.5;
	float edge = 0.40 + 0.20 * sin(TIME * 1.3 + dot(wp, vec3(0.7, 0.5, 0.6))) + tone * 0.5;
	float f = (1.0 - smoothstep(edge * 0.6, edge, shore)) * (1.0 - far);
	// Vệt bọt thứ hai trôi vào bờ.
	float band = abs(under - 0.9 - 0.35 * sin(TIME * 0.55 + tone * 9.0));
	f = max(f, (1.0 - smoothstep(0.05, 0.16, band + abs(tone) * 0.35)) * 0.55 * near * (1.0 - max(murky, solid)));
	float k = clamp(smoothstep(0.1, 7.0, under) + tone * 0.35, 0.0, 1.0);
	vec3 base = mix(shallow, deep, k);
	ALBEDO = mix(base, foam, f);
	// Chỉ nhìn thấy đáy ở mép nước nông ngay trước mặt; còn lại đục hẳn.
	float hide = max(smoothstep(0.2, 1.8, under), smoothstep(0.5, 3.2, path));
	ALPHA = max(mix(0.50, 1.0, hide), max(f, max(murky, solid)));

	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 heat = vec3(0.0);
	float shine = 1.0;
	if (solid > 0.5) {
		// Băng: từng mảng xanh trong, vân trắng và tuyết phủ loang lổ.
		float a = n3(wp * 0.030);
		float b = n3(wp * 0.075 + 0.3);
		float c = n3(wp * 0.19 + 0.6);
		float crack = 1.0 - smoothstep(0.0, 0.016, abs(a - 0.5) * (0.6 + b));
		float fine = 1.0 - smoothstep(0.0, 0.020, abs(b - 0.48));
		float snow = smoothstep(0.55, 0.66, n3(wp * 0.016 + 0.8) * 0.65 + c * 0.35);
		vec3 ice = mix(deep * 0.85, shallow, smoothstep(0.38, 0.62, a * 0.5 + b * 0.5));
		ice = mix(ice, foam, crack * 0.75 + fine * 0.28 * near);
		ALBEDO = mix(ice, foam, max(snow, f));
		shine = 1.0 - snow;
		k = 0.4;
	} else if (glow > 0.3) {
		// Dung nham: dòng chảy cam vàng, vảy nguội sẫm nứt ra.
		vec3 flow = vec3(TIME * 0.006, -TIME * 0.004, TIME * 0.005);
		float big = n3(wp * 0.012 + flow * 0.5);
		vec3 bent = wp * 0.034 + flow + (big - 0.5) * 0.9;
		float a = n3(bent);
		float b = n3(wp * 0.095 - flow * 2.0 + a * 0.5);
		float hot = smoothstep(0.42, 0.74, a * 0.62 + b * 0.38);
		float lines = 1.0 - smoothstep(0.0, 0.035, abs(a - 0.5));
		float crust = smoothstep(0.52, 0.62, n3(wp * 0.026 - flow * 0.6 + 0.4) * 0.7 + b * 0.3) * (1.0 - f);
		vec3 magma = mix(deep, shallow, hot);
		magma = mix(magma, foam, max(lines * 0.75, max(smoothstep(0.75, 1.0, hot) * 0.6, f)));
		vec3 skin = deep * 0.10 + vec3(0.02, 0.012, 0.014);
		float seam = 1.0 - smoothstep(0.0, 0.028, abs(b - 0.5));
		ALBEDO = mix(magma, skin, crust * (1.0 - seam));
		heat = magma * glow * mix(0.80, 1.35, max(lines, f)) * (1.0 - crust * (1.0 - seam) * 0.96);
		shine = 0.0;
	} else if (sand > 0.5 && murky > 0.5) {
		// Cát lún: gợn cát uốn theo gió, hạt lấp lánh, tâm hố sẫm hơn mép.
		float a = n3(wp * 0.021 + vec3(TIME * 0.0012));
		float lines = sin(dot(wp, vec3(1.7, 0.9, 1.3)) + a * 26.0 - TIME * 0.35) * 0.5 + 0.5;
		float grain = n3(wp * 1.9);
		ALBEDO = mix(shallow, deep, clamp(smoothstep(0.2, 2.6, under) * 0.75 + (0.5 - a) * 0.6, 0.0, 1.0));
		ALBEDO *= mix(0.86, 1.10, lines * near + 0.5 * (1.0 - near)) * mix(1.0, 0.82 + 0.36 * grain, near);
		ALBEDO = mix(ALBEDO, foam, smoothstep(0.66, 0.74, grain) * 0.5 * near);
		shine = 0.0;
	} else if (murky > 0.5) {
		// Bùn, hố cát, nước đen: váng loang trên mặt.
		float a = n3(wp * 0.024 + vec3(TIME * 0.0018));
		float b = n3(wp * 0.085 - vec3(TIME * 0.0030) + a * 0.35);
		float scum = smoothstep(0.52, 0.60, a * 0.6 + b * 0.4);
		ALBEDO = mix(mix(deep, shallow, 0.25 + b * 0.5), mix(shallow, foam, 0.18), scum * 0.7);
		ALBEDO = mix(ALBEDO, foam, f * 0.5);
		shine = 1.0 - scum * 0.85;
		heat = foam * (1.0 - smoothstep(0.0, 0.03, abs(a - 0.5))) * glow * 3.0;
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;

	// Soi bóng: dò tia phản xạ trên ảnh màn hình, trượt thì lấy màu trời.
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fres = 0.04 + 0.96 * pow(1.0 - facing, 4.0);
	vec3 refl = sky_tint * (0.12 + 0.88 * day_at(wp));
	float strength = mirror * shine * mix(fres, 1.0, 0.28 * mirror) * (1.0 - f);
	if (mirror > 0.05 && dist < 160.0 && strength > 0.02) {
		vec3 ray = reflect(-VIEW, normalize(mix(smooth_n, NORMAL, 0.5)));
		float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		float t = 0.4 + grain * 0.5;
		float jump = 0.5;
		for (int i = 0; i < 22; i++) {
			vec3 p = VERTEX + ray * t;
			vec4 clip = PROJECTION_MATRIX * vec4(p, 1.0);
			vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
			if (clip.w <= 0.0 || uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) { break; }
			float gap = view_at(uv, INV_PROJECTION_MATRIX).z - p.z;
			if (gap > 0.0 && gap < jump * 2.2 + 0.4) {
				vec2 rim = smoothstep(vec2(0.0), vec2(0.12), uv) * smoothstep(vec2(0.0), vec2(0.12), 1.0 - uv);
				refl = mix(refl, textureLod(screen_tex, uv, 1.5).rgb, rim.x * rim.y);
				break;
			}
			jump *= 1.24;
			t += jump;
		}
	}
	strength = clamp(strength, 0.0, 0.85);
	vec3 lit = ALBEDO * ambient_at(wp, wn);
	ALBEDO *= 1.0 - strength;
	EMISSION = heat + mix(lit, refl, strength);
}

void light() {
	vec3 sun = LIGHT_COLOR * ATTENUATION / PI;
	if (LIGHT_IS_DIRECTIONAL) { sun *= day_at(wp) * sun_tint(wp) * mix(1.0, cloud_shade(wp), 0.8); }
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * sun;
	SPECULAR_LIGHT += pow(clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0), 160.0) * (2.0 - 1.4 * main_murky) * (1.0 - step(0.3, glow)) * sun;
}
