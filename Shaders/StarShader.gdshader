shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// INSTANCE_CUSTOM: x = kích thước, y = pha nhấp nháy
uniform float brightness = 1.0;
varying flat float tw;
void vertex() {
	tw = 0.75 + 0.25 * sin(TIME * (0.8 + INSTANCE_CUSTOM.y * 2.0) + INSTANCE_CUSTOM.y * 40.0);
	vec4 c = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0);
	POSITION = PROJECTION_MATRIX * (c + vec4(VERTEX.xy * INSTANCE_CUSTOM.x, 0.0, 0.0));
	POSITION.z = POSITION.w * 0.0000001;  // luôn nằm sau mọi thứ
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = COLOR.rgb * pow(clamp(1.0 - r, 0.0, 1.0), 1.6) * 2.2 * tw * brightness;
}
