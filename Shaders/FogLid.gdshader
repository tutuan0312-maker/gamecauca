shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Tấm sương phủ trên mê cung. Chỉ vẽ mặt trên nên từ dưới nhìn lên vẫn thấy trời; đục hẳn và không ăn
// ánh đèn trong mê cung, nên từ trên cao không đoán được hình các lối đi.

global uniform sampler3D cloud_noise : repeat_enable, filter_linear;
uniform float day = 0.0;     // 0 đêm, 1 ngày
uniform vec3 sun = vec3(0.0, 1.0, 0.0);

varying vec3 at;
varying float lit;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lit = 0.5 + 0.5 * dot(normalize(mat3(MODEL_MATRIX) * NORMAL), sun);
}

void fragment() {
	float n = texture(cloud_noise, at * 0.030 + vec3(TIME * 0.006)).r;
	float m = texture(cloud_noise, at * 0.085 - vec3(TIME * 0.011)).r;
	float puff = smoothstep(0.32, 0.68, n * 0.6 + m * 0.4);
	vec3 dark = mix(vec3(0.030, 0.026, 0.050), vec3(0.085, 0.075, 0.125), puff);
	vec3 light = mix(vec3(0.24, 0.22, 0.29), vec3(0.50, 0.47, 0.54), puff);
	ALBEDO = mix(dark, light * mix(0.70, 1.0, lit), day);
}
