shader_type spatial;
render_mode unshaded, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// Hố đen của chiếc nhẫn, quay về phía camera: tâm đen, đĩa vật chất xoáy, viền sáng cong.
uniform float amount = 0.0;
void vertex() {
	mat4 face = INV_VIEW_MATRIX;
	face[3] = MODEL_MATRIX[3];
	float s = length(MODEL_MATRIX[0].xyz);
	face[0] *= s; face[1] *= s; face[2] *= s;
	MODELVIEW_MATRIX = VIEW_MATRIX * face;
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float arms = 0.5 + 0.5 * sin(a * 3.0 + 9.0 / (r + 0.12) - TIME * 7.0);
	float fine = 0.5 + 0.5 * sin(a * 7.0 + 16.0 / (r + 0.15) - TIME * 11.0);
	float disk = smoothstep(0.30, 0.40, r) * smoothstep(1.0, 0.45, r);
	float rim = exp(-pow((r - 0.35) * 22.0, 2.0));
	vec3 col = mix(vec3(0.42, 0.16, 1.0), vec3(0.35, 0.95, 1.0), arms) * disk * (0.35 + 0.9 * arms * fine) + vec3(1.0, 0.93, 0.85) * rim * 1.7;
	float hole = smoothstep(0.36, 0.30, r);
	ALBEDO = col * (1.0 - hole);
	ALPHA = clamp(hole * 0.96 + disk * (0.25 + 0.6 * arms) + rim, 0.0, 1.0) * amount;
}
