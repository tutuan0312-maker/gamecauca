shader_type canvas_item;
render_mode blend_add;
// Vệt sao lao qua khi tàu bay nhanh.
uniform float amount = 0.0;
uniform float aspect = 1.78;
float hash(float n) { return fract(sin(n * 91.345) * 47453.5453); }
void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float r = length(p);
	float a = atan(p.y, p.x) / TAU + 0.5;
	float sum = 0.0;
	for (int i = 0; i < 2; i++) {
		float lanes = 90.0 + 70.0 * float(i);
		float id = floor(a * lanes);
		float h = hash(id + float(i) * 211.0);
		float across = abs(fract(a * lanes) - 0.5) * 2.0;
		float z = fract(h * 7.0 - TIME * (0.6 + h * 0.9));
		float at = 0.10 / max(z, 0.02);
		float streak = smoothstep(at * 0.72, at, r) * smoothstep(at * 1.12, at, r);
		sum += streak * smoothstep(0.55 / (1.0 + r), 0.0, across) * step(0.62, h);
	}
	COLOR = vec4(vec3(0.65, 0.85, 1.0) * sum, amount * smoothstep(0.10, 0.45, r) * 0.75);
}
