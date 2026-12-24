shader_type canvas_item;
// Bản đồ tròn: trải mặt cầu quanh người chơi ra thành hình tròn, hướng nhìn luôn ở phía trên.
uniform sampler2D ground : repeat_enable, filter_linear;
uniform vec3 up = vec3(0.0, 1.0, 0.0);
uniform vec3 ahead = vec3(0.0, 0.0, -1.0);
uniform vec3 sun = vec3(0.0, 1.0, 0.0);
uniform float reach = 0.6;      // góc nhìn thấy từ tâm tới viền (radian)
uniform float space = 0.0;      // 1 = bản đồ hệ sao
uniform float lost = 0.0;       // 1 = mất sóng, chỉ còn hạt nhiễu
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float edge = fwidth(r) * 1.5;
	vec3 right = cross(ahead, up);
	vec2 q = p / max(r, 0.0001);
	float a = r * reach;
	vec3 d = up * cos(a) + (right * q.x - ahead * q.y) * sin(a);
	vec2 uv = vec2(atan(d.z, d.x) / TAU + 0.5, acos(clamp(d.y, -1.0, 1.0)) / PI);
	vec3 col = textureLod(ground, uv, 0.0).rgb;
	col *= mix(vec3(0.30, 0.36, 0.55), vec3(1.0), smoothstep(-0.12, 0.2, dot(d, sun)));
	col = mix(col, vec3(0.02, 0.03, 0.08), space);
	vec2 grid = floor(UV * 70.0);
	float grain = fract(sin(dot(grid, vec2(12.9898, 78.233)) + floor(TIME * 14.0) * 3.7) * 43758.5453);
	col = mix(col, vec3(0.10, 0.14, 0.20) + grain * 0.28, lost * 0.94);
	col *= 1.0 - 0.35 * smoothstep(0.7, 0.97, r);
	float rim = smoothstep(0.93 - edge, 0.93, r);
	col = mix(col, vec3(0.93, 0.96, 1.0), rim);
	COLOR = vec4(col, (1.0 - smoothstep(1.0 - edge * 1.5, 1.0 - edge * 0.5, r) ) * mix(0.93, 0.85, rim));
	if (r > 0.96) { COLOR.rgb = mix(COLOR.rgb, vec3(0.05, 0.08, 0.15), 0.9); }
}
