shader_type canvas_item;
// Hố đen nuốt màn hình: đĩa đen có viền sáng lớn dần tới khi kín hết. Cảnh phía sau giữ nguyên, không bị kéo theo.
uniform float amount = 0.0;
uniform vec2 heart = vec2(0.5);
void fragment() {
	float wide = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = (SCREEN_UV - heart) * vec2(wide, 1.0);
	float r = length(p);
	float a = atan(p.y, p.x);
	float hole = amount * amount * 1.45;
	// Lúc đầu đĩa còn nằm trong lòng hố đen thật nên chưa vẽ viền.
	float ring = exp(-pow((r - hole) * mix(26.0, 9.0, amount), 2.0)) * smoothstep(0.34, 0.50, amount);
	float arms = 0.55 + 0.45 * sin(a * 3.0 + 6.0 / (r + 0.1) - TIME * 8.0);
	vec3 col = (mix(vec3(0.45, 0.20, 1.0), vec3(0.45, 0.95, 1.0), arms) * arms + vec3(0.5, 0.45, 0.4)) * ring * 1.5;
	float open = smoothstep(hole * 0.90 - 0.012, hole + 0.012, r);
	COLOR = vec4(col * open, max(1.0 - open, clamp(ring * 1.3, 0.0, 1.0)));
}
