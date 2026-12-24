shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// Tia từ nhẫn tới tàu.
uniform float amount = 0.0;
void fragment() {
	float core = pow(abs(dot(NORMAL, VIEW)), 2.0);
	float pulse = 0.6 + 0.4 * sin(UV.y * 60.0 - TIME * 30.0);
	ALBEDO = mix(vec3(0.45, 0.20, 1.0), vec3(0.8, 0.95, 1.0), core) * core * pulse * amount * 1.8;
}
