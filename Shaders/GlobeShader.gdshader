shader_type canvas_item;
// Bản đồ lớn: quả cầu nhìn thẳng từ ngoài vào, xoay và phóng to được.
uniform sampler2D ground : repeat_enable, filter_linear;
uniform vec3 center = vec3(0.0, 0.0, 1.0);
uniform vec3 north = vec3(0.0, 1.0, 0.0);
uniform vec3 sun = vec3(0.0, 1.0, 0.0);
uniform vec3 halo : source_color = vec3(0.5, 0.75, 1.0);
uniform float zoom = 0.9;       // bán kính quả cầu so với nửa khung
uniform float space = 0.0;
void fragment() {
	vec2 q = (UV - 0.5) * 2.0 / zoom;
	float r = length(q);
	vec2 cell = floor(UV * 150.0);
	float n = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 col = vec3(0.025, 0.035, 0.085) + step(0.994, n) * 0.55 * smoothstep(0.5, 0.1, length(fract(UV * 150.0) - 0.5));
	col += halo * 0.45 * exp(-max(r - 1.0, 0.0) * 9.0 * zoom) * (1.0 - space);
	if (r < 1.0 && space < 0.5) {
		float z = sqrt(1.0 - r * r);
		vec3 d = cross(north, center) * q.x - north * q.y + center * z;
		vec2 uv = vec2(atan(d.z, d.x) / TAU + 0.5, acos(clamp(d.y, -1.0, 1.0)) / PI);
		vec3 land = textureLod(ground, uv, 0.0).rgb;
		land = pow(land, vec3(0.8));
		land *= mix(vec3(0.62, 0.68, 0.86), vec3(1.0), smoothstep(-0.12, 0.2, dot(d, sun)));
		land *= mix(0.55, 1.0, smoothstep(0.0, 0.45, z));
		land = mix(land, halo, 0.30 * pow(1.0 - z, 3.0));
		col = mix(land, col, smoothstep(1.0 - fwidth(r) * 1.5, 1.0, r));
	}
	COLOR = vec4(col, 1.0);
}
