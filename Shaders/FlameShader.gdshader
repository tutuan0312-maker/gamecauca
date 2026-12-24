shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
varying float along;
void vertex() { along = VERTEX.y + 0.5; }
void fragment() {
	float core = pow(abs(dot(NORMAL, VIEW)), 1.5);
	float fade = pow(clamp(1.0 - along, 0.0, 1.0), 1.4);
	float flick = 0.85 + 0.15 * sin(TIME * 47.0 + along * 18.0);
	ALBEDO = mix(vec3(0.15, 0.45, 1.0), vec3(0.85, 0.97, 1.0), core * fade) * fade * core * flick * 1.7;
}
