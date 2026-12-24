shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_opaque;
// Cụm mây low-poly nằm trong tầng mây, lướt qua khi bay xuyên.
#include "res://Shaders/WorldLight.gdshaderinc"
uniform vec3 spots[8];
uniform int spot_count = 0;
uniform float below = 0.0;
uniform vec3 lit_color : source_color = vec3(1.0);
uniform vec3 shade_color : source_color = vec3(0.7, 0.78, 0.92);
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float l = 0.5 + 0.5 * dot(wn, normalize(sun_dir + normalize(wp) * 0.6));
	vec3 lit = mix(mix(shade_color, lit_color, 0.45), lit_color, l);
	lit *= mix(vec3(1.0, 0.55, 0.38), vec3(1.0), smoothstep(-0.02, 0.36, sun_height(wp)));
	ALBEDO = mix(vec3(0.035, 0.046, 0.095), lit * 1.12, day_at(wp));
	// Cụm mây trôi ngang vùng câu cá thì tan đi, để không che phao.
	float open = 1.0;
	for (int i = 0; i < spot_count; i++) {
		open = min(open, 1.0 - smoothstep(0.985, 0.991, dot(normalize(wp), spots[i])));
	}
	ALPHA = smoothstep(4.0, 26.0, distance(CAMERA_POSITION_WORLD, wp)) * 0.94 * open * (1.0 - below);
	if (ALPHA < 0.01) { discard; }
}
