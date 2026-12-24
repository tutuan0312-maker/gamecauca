shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Lốc xoáy: phễu xoay với các dải bụi; UV.x vòng quanh, UV.y từ chân lên đỉnh.
global uniform sampler3D cloud_noise : repeat_enable, filter_linear;
uniform vec4 dark : source_color = vec4(0.6, 0.42, 0.22, 1.0);
uniform vec4 light : source_color = vec4(0.95, 0.78, 0.5, 1.0);
uniform float power = 0.0;
uniform float bright = 1.0;
uniform float fire = 0.0;
uniform float turn = 2.4;
void vertex() {
	float h = UV.y;
	VERTEX.x += sin(TIME * 1.3 + h * 4.0) * 1.8 * h;
	VERTEX.z += cos(TIME * 1.0 + h * 5.0) * 1.8 * h;
}
void fragment() {
	float a = UV.x * 6.28318 + TIME * turn - UV.y * 7.0;
	vec3 p = vec3(cos(a) * 0.085, sin(a) * 0.085, UV.y * 0.42 - TIME * 0.05);
	float n = texture(cloud_noise, p).r * 0.68 + texture(cloud_noise, p * vec3(2.6, 2.6, 2.1) + 0.4).r * 0.32;
	float bands = smoothstep(0.34, 0.66, n);
	float ends = smoothstep(0.0, 0.05, UV.y) * smoothstep(1.0, 0.72, UV.y);
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 1.3);
	vec3 c = mix(dark.rgb, light.rgb, bands) * bright;
	c += fire * mix(vec3(0.9, 0.12, 0.0), vec3(1.9, 1.1, 0.25), smoothstep(0.45, 0.68, n)) * (1.25 - UV.y);
	ALBEDO = c;
	ALPHA = power * ends * clamp(0.42 + bands * 0.62 - rim * 0.30, 0.0, 1.0);
}
