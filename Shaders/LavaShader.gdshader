shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Dung nham trong miệng núi lửa: mảng vỏ sẫm trôi trên nền rực sáng. heat: 0 nguội, 1 sắp dâng.
global uniform sampler3D cloud_noise : repeat_enable, filter_linear;
uniform float heat = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(cloud_noise, wp * 0.045 + vec3(TIME * 0.010)).r;
	float m = texture(cloud_noise, wp * 0.13 - vec3(TIME * 0.022)).r;
	float crust = smoothstep(0.44, 0.56, n * 0.65 + m * 0.35 + 0.06 - heat * 0.07);
	vec3 fire = mix(vec3(1.25, 0.30, 0.03), vec3(1.7, 0.78, 0.12), smoothstep(0.52, 0.34, n) * 0.8 + heat * 0.2);
	ALBEDO = mix(fire, vec3(0.20, 0.045, 0.03), crust * 0.9);
}
