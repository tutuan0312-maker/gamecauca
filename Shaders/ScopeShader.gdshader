shader_type canvas_item;
// Viền đen như nhìn qua ống nhòm: hai vòng tròn chồng lên nhau.
uniform float amount = 0.0;
uniform float aspect = 1.78;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float size = mix(1.5, 0.46, amount);
	float a = length(p - vec2(0.30, 0.0)) - size;
	float b = length(p + vec2(0.30, 0.0)) - size;
	float k = 0.10;  // bo mềm chỗ hai vòng gặp nhau
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	float d = mix(b, a, h) - k * h * (1.0 - h);
	float dark = smoothstep(-0.012, 0.012, d);
	float soft = smoothstep(-0.16, 0.0, d) * 0.45;
	float rim = smoothstep(0.012, 0.0, abs(d + 0.004)) * 0.10;
	float cross_h = step(abs(p.y), 0.0008) * step(abs(p.x), 0.05) + step(abs(p.x), 0.0008) * step(abs(p.y), 0.05);
	COLOR = vec4(vec3(rim * 0.8) + vec3(cross_h * 0.6) * (1.0 - dark), max(max(dark, soft), cross_h * 0.35) * smoothstep(0.0, 0.25, amount));
}
