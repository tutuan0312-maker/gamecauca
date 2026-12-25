shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Mặt cát chỗ sâu cát sắp trồi lên: gợn sóng lan từ giữa ra, càng lúc càng phồng.
uniform float power = 0.0;  // 0 mới rung, 1 là lúc nó phóng lên
uniform float clock = 0.0;
uniform float bright = 1.0;
varying float height;
void vertex() {
	float k = UV.x;
	float wave = sin(k * 21.0 - clock * 11.0) * 0.16;
	float dome = (1.0 - k * k) * 0.95 * power * power;
	// Mép tấm cát chìm xuống dưới mặt đất nên không thấy viền.
	height = (wave * (0.35 + 0.65 * power) + 0.12 + dome) * smoothstep(1.0, 0.72, k) - 0.10 * smoothstep(0.8, 1.0, k);
	VERTEX += NORMAL * height;
}
void fragment() {
	vec3 n = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	NORMAL = n.z < 0.0 ? -n : n;
	ALBEDO = mix(vec3(0.50, 0.28, 0.09), vec3(0.80, 0.50, 0.18), smoothstep(-0.05, 0.35, height)) * mix(0.75, 1.0, bright);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
