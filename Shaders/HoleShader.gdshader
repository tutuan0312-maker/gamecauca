shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://Shaders/WorldLight.gdshaderinc"
// Nước trong lỗ băng: sẫm ở giữa, xanh sáng ở mép, gợn sóng loang ra. UV2.x: 0 ở tâm, 1 ở mép.
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float r = UV2.x;
	float n = texture(cloud_noise, wp * 0.09 + vec3(TIME * 0.012)).r;
	float ring = sin(r * 26.0 - TIME * 1.6 + n * 9.0) * 0.5 + 0.5;
	vec3 col = mix(vec3(0.010, 0.060, 0.130), vec3(0.10, 0.42, 0.58), smoothstep(0.45, 1.05, r + (n - 0.5) * 0.5));
	col += vec3(0.05, 0.10, 0.12) * smoothstep(0.80, 1.0, ring) * 0.7;
	col = mix(col, vec3(0.75, 0.92, 1.0), smoothstep(0.60, 0.66, n) * 0.35);
	float fres = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 4.0);
	col += vec3(0.45, 0.62, 0.78) * fres * 0.5;
	ALBEDO = col * (0.10 + 0.90 * day_at(wp));
}
