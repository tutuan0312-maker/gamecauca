shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Một tầng của lớp vỏ mây. CloudShell.gd xếp nhiều tầng để mây có độ dày.
#include "res://Shaders/WorldLight.gdshaderinc"

uniform vec3 lit_color : source_color = vec3(1.0);
uniform vec3 shade_color : source_color = vec3(0.56, 0.67, 0.86);
uniform float threshold = 0.45;   // tính sẵn từ độ che phủ mong muốn
uniform float layer = 0.0;        // 0 = tầng thấp nhất, 1 = cao nhất
uniform float opacity = 0.8;
uniform float below = 0.0;        // 1 khi camera ở dưới mây
uniform float near_fade = 34.0;   // mây gần camera hơn mức này thì tan ra
uniform vec3 spots[8];            // hướng các đảo câu cá, quanh đó mây luôn dày
uniform int spot_count = 0;
uniform float drift = 0.0;        // góc trôi, do script cập nhật
varying vec3 wp;
varying vec3 dir;

vec3 rot_y(vec3 p, float a) { float c = cos(a), s = sin(a); return vec3(c * p.x + s * p.z, p.y, c * p.z - s * p.x); }
vec3 rot_x(vec3 p, float a) { float c = cos(a), s = sin(a); return vec3(p.x, c * p.y - s * p.z, s * p.y + c * p.z); }

// Phải khớp với CloudShell.gd:_field()
float field(vec3 d) {
	return texture(cloud_noise, rot_y(d, drift) * 0.62).r * 0.58
		+ texture(cloud_noise, rot_x(d, -drift * 1.7) * 1.45 + 0.37).r * 0.30
		+ texture(cloud_noise, rot_y(d, drift * 2.6) * 3.6 + 0.71).r * 0.12;
}

void vertex() {
	dir = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 d = normalize(dir);
	float n = field(d);
	float t = threshold + layer * 0.13;
	float thick = 0.0;
	for (int i = 0; i < spot_count; i++) {
		thick = max(thick, smoothstep(0.984, 0.994, dot(d, spots[i])));
	}
	float a = smoothstep(t, t + 0.055, n + thick * 0.40);

	// Bóng mềm: phía nào về hướng mặt trời dày hơn thì tối hơn.
	float toward = field(normalize(d + sun_dir * 0.05));
	float shade = clamp((n - toward) * 3.2 + 0.72 + layer * 0.30, 0.45, 1.08);

	float day = day_at(wp);
	vec3 lit = mix(shade_color, lit_color, clamp(shade, 0.0, 1.0));
	lit *= mix(vec3(1.0, 0.55, 0.38), vec3(1.0), smoothstep(-0.02, 0.36, sun_height(wp)));
	vec3 col = mix(vec3(0.030, 0.040, 0.085), lit * 1.12, day);

	vec3 to_cam = CAMERA_POSITION_WORLD - wp;
	float dist = length(to_cam);
	float facing = abs(dot(to_cam / dist, normalize(wp)));
	col = mix(col, vec3(0.42, 0.68, 1.0) * day, pow(1.0 - facing, 3.0) * 0.45 * (1.0 - below));

	a *= smoothstep(near_fade * 0.1, near_fade, dist);           // tan ra khi camera bay sát
	a *= mix(1.0, 0.62, below);                 // nhìn từ mặt đất thì mây nhẹ hơn
	ALBEDO = col;
	ALPHA = a * opacity;
}
