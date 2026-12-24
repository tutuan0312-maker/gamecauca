shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, shadows_disabled, depth_draw_never, cull_disabled;
uniform vec3 sun_pos;
uniform float veil = 0.0;
uniform float cloud = 0.0;
uniform float cover = 0.0;
uniform vec3 tint : source_color = vec3(0.4, 0.6, 1.0);
varying vec3 side;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	side = normalize((VIEW_MATRIX * vec4(normalize(sun_pos - MODEL_MATRIX[3].xyz), 0.0)).xyz);
}
void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, -2.0);
	float r = length(p);
	float ring = pow(clamp((1.0 - r) / 0.42, 0.0, 1.0), 2.5);
	float lit = 0.25 + 0.75 * smoothstep(-0.5, 0.7, dot(normalize(p + 0.0001), side.xy) + side.z * 0.4);
	ALBEDO = tint * ring * lit * 0.55 * (1.0 - veil);
}
