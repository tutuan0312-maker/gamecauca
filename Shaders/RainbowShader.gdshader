shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float power = 0.0;
void fragment() {
	float h = clamp(UV.y, 0.0, 1.0);
	vec3 c = clamp(abs(mod(h * 0.80 * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
	ALBEDO = mix(vec3(1.0), c * c * (3.0 - 2.0 * c), 0.86);
	ALPHA = power * 0.52 * smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x) * smoothstep(0.0, 0.18, h) * smoothstep(1.0, 0.82, h);
}
