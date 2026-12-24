shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Cá tự có khối sáng tối riêng để lúc nào cũng nhìn rõ. Đuôi quẫy theo trục Z.
uniform float wag = 0.12;
uniform float shadow_only = 0.0;  // 1 = chỉ hiện bóng (chưa câu được)
uniform float brightness = 1.0;

void vertex() {
	VERTEX.x += sin(TIME * 7.0 + VERTEX.z * 3.0) * wag * smoothstep(-0.2, 1.0, VERTEX.z);
}

void fragment() {
	float l = 0.68 + 0.36 * dot(NORMAL, normalize(vec3(0.35, 0.8, 0.5)));
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0) * 0.18;
	// Alpha của màu đỉnh thấp nghĩa là phần đó tự phát sáng.
	vec3 lit = mix(COLOR.rgb * 1.35, COLOR.rgb * l + rim, COLOR.a);
	ALBEDO = mix(lit * brightness, vec3(0.022, 0.035, 0.07), shadow_only);
}
