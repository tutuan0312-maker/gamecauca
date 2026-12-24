shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Vòng cảnh báo trên mặt đất: viền sáng, lòng đầy dần từ tâm ra; đầy hẳn là lúc đòn đánh rơi xuống.
// UV.x: 0 ở tâm, 1 ở mép.
uniform vec4 tint : source_color = vec4(1.0, 0.16, 0.08, 1.0);
uniform float fill = 0.0;
void fragment() {
	float edge = smoothstep(0.88, 0.93, UV.x);
	float inside = smoothstep(fill + 0.02, fill - 0.02, UV.x) * 0.42 + 0.10;
	float beat = 0.8 + 0.2 * sin(TIME * mix(8.0, 26.0, fill));
	ALBEDO = tint.rgb * (1.3 + edge);
	ALPHA = max(edge * 0.95, inside) * beat * tint.a;
}
