shader_type spatial;
render_mode cull_disabled, depth_draw_always;
// UV.x: ngang dòng (0..1), UV.y: mét dọc dòng, UV2.x: độ dốc (1 = thác), UV2.y: độ hiện rõ.
#include "res://Shaders/WorldLight.gdshaderinc"

uniform vec3 water : source_color = vec3(0.25, 0.70, 0.78);
uniform vec3 foam : source_color = vec3(0.94, 0.99, 1.0);
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float fall = UV2.x;
	// Hai kiểu hoa văn tính riêng rồi trộn, nên không bị đứt đoạn ở chỗ đổi độ dốc.
	float bend = vnoise(vec2(UV.x * 2.0, UV.y * 0.12 - TIME * 0.4)) - 0.5;
	float calm_n = vnoise(vec2((UV.x + bend * 0.12) * 9.0, UV.y * 0.50 - TIME * 1.6)) * 0.6 + vnoise(vec2(UV.x * 19.0 + 4.0, UV.y * 0.9 - TIME * 2.6)) * 0.4;
	float x = UV.x + bend * 0.05;
	float fall_n = vnoise(vec2(x * 22.0, UV.y * 0.16 - TIME * 2.4)) * 0.5 + vnoise(vec2(x * 47.0 + 7.0, UV.y * 0.30 - TIME * 3.8)) * 0.3 + vnoise(vec2(x * 9.0 + 3.0, UV.y * 0.10 - TIME * 1.7)) * 0.2;
	float side = smoothstep(0.30, 0.48, abs(UV.x - 0.5));
	float white = mix(smoothstep(0.64, 0.76, calm_n + side * 0.22), smoothstep(0.30, 0.62, fall_n + side * 0.15), smoothstep(0.15, 0.85, fall));
	ALBEDO = mix(water, foam, white);
	ALPHA = mix(0.94, 1.0, max(white, fall)) * UV2.y;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	EMISSION = ALBEDO * ambient_at(wp, normalize(wp)) * 1.15;
}

void light() {
	float lit = 0.35 + 0.65 * clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	vec3 sun = LIGHT_COLOR * ATTENUATION / PI;
	if (LIGHT_IS_DIRECTIONAL) { sun *= day_at(wp) * sun_tint(wp) * mix(1.0, cloud_shade(wp), 0.8); }
	DIFFUSE_LIGHT += lit * sun;
}
