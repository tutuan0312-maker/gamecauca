shader_type spatial;
render_mode unshaded, cull_front, blend_add, depth_draw_never, fog_disabled, shadows_disabled;
// Quầng khí quyển viền quanh hành tinh khi nhìn từ vũ trụ.
#include "res://Shaders/WorldLight.gdshaderinc"
uniform float inner_radius = 270.0;
uniform float outer_radius = 330.0;
uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(0.30, 0.62, 1.0);
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec3 ray = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 closest = CAMERA_POSITION_WORLD - ray * dot(CAMERA_POSITION_WORLD, ray);
	float k = 1.0 - clamp((length(closest) - inner_radius) / (outer_radius - inner_radius), 0.0, 1.0);
	float s = dot(normalize(closest), sun_dir);
	float lit = smoothstep(-0.35, 0.45, s);
	vec3 col = mix(vec3(1.0, 0.45, 0.25), tint, smoothstep(-0.25, 0.25, s));
	ALBEDO = col * pow(k, 3.0) * lit * strength;
}
