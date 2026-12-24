shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Ngọc cá: mặt cắt sáng tối, viền óng, lõi hơi phát sáng.
uniform float shadow_only = 0.0;
uniform vec3 sheen : source_color = vec3(1.0);
void fragment() {
	vec3 light = normalize(vec3(0.4, 0.8, 0.6));
	float l = 0.55 + 0.45 * dot(NORMAL, light);
	float spark = pow(max(dot(reflect(-light, NORMAL), VIEW), 0.0), 18.0);
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);
	vec3 col = COLOR.rgb * (l + 0.22) + sheen * rim * 0.55 + vec3(spark * 0.75);
	ALBEDO = mix(col, vec3(0.030, 0.045, 0.085) + rim * 0.03, shadow_only);
}
