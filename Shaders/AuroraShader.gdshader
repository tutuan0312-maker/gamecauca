shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://Shaders/WorldLight.gdshaderinc"
varying vec3 wp;
void vertex() {
	VERTEX += normalize(cross(VERTEX, vec3(0.2, 1.0, 0.1))) * sin(UV.x * 80.0 + TIME * 0.5) * 3.5;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float rays = 0.55 + 0.45 * sin(UV.x * 520.0 + sin(UV.x * 90.0 + TIME * 0.7) * 5.0);
	float wave = 0.5 + 0.5 * sin(UV.x * 38.0 - TIME * 0.35);
	float y = clamp(UV.y, 0.0, 1.0);
	float h = smoothstep(0.0, 0.12, y) * pow(1.0 - y, 1.6);
	vec3 col = mix(vec3(0.10, 0.95, 0.55), vec3(0.55, 0.25, 0.95), y);
	ALBEDO = col * rays * wave * h * (1.3 - 1.15 * day_at(wp));
}
