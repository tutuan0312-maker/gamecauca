shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// Luồng sáng hút người lên tàu. UV.y: 0 ở cửa tàu, 1 ở mặt đất.
uniform float amount = 0.0;
uniform float upward = 1.0;   // 1: vòng sáng chạy lên, -1: chạy xuống
uniform vec3 tint : source_color = vec3(0.45, 0.95, 1.0);
void fragment() {
	float side = abs(dot(NORMAL, VIEW));
	float soft = pow(side, 1.4);
	float along = UV.y;
	float rings = pow(0.5 + 0.5 * sin((along * 9.0 + TIME * 1.6 * upward) * 6.2831), 6.0);
	float swirl = 0.5 + 0.5 * sin(UV.x * 6.2831 * 4.0 + along * 14.0 - TIME * 5.0);
	float ends = smoothstep(0.0, 0.05, along) * smoothstep(1.0, 0.82, along);
	ALBEDO = tint * soft * ends * (0.20 + 0.34 * rings + 0.10 * swirl) * amount * 1.5 + vec3(1.0) * soft * soft * 0.10 * ends * amount;
}
