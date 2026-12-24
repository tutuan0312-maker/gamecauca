shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Cuộn khói, bụi, tuyết mềm: mặt phẳng luôn quay về camera. INSTANCE_CUSTOM: x = số ngẫu nhiên, y = độ đậm.
global uniform sampler3D cloud_noise : repeat_enable, filter_linear;
uniform vec4 tint : source_color = vec4(1.0);
uniform float bright = 1.0;
uniform float glow = 0.0;
varying vec2 q;
varying float seed;
varying float thick;
void vertex() {
	seed = INSTANCE_CUSTOM.x;
	thick = INSTANCE_CUSTOM.y * smoothstep(1.5, 9.0, distance(MODEL_MATRIX[3].xyz, CAMERA_POSITION_WORLD));  // sát mặt thì mỏng đi
	q = UV * 2.0 - 1.0;
	vec3 center = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 p = center + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * size;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = p;
}
void fragment() {
	float n = texture(cloud_noise, vec3(q * 0.33 + seed * 7.0, TIME * 0.06 + seed)).r;
	float body = smoothstep(1.0, 0.15, length(q) + (n - 0.5) * 1.5) * smoothstep(1.0, 0.72, length(q));
	ALBEDO = tint.rgb * (bright * mix(0.72, 1.08, smoothstep(-0.7, 0.8, -q.y + (n - 0.5) * 2.0)) + glow * n);
	ALPHA = tint.a * thick * body;
}
