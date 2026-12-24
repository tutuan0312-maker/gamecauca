shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_always;
uniform vec3 sun_pos;
uniform float veil = 0.0;   // bầu trời ban ngày che bớt hành tinh ở xa
uniform float cloud = 0.0;
uniform float cover = 0.6;
uniform vec3 tint : source_color = vec3(1.0);
global uniform sampler3D cloud_noise : repeat_enable, filter_linear;
varying vec3 local;
varying vec3 local_sun;
varying vec3 wn;
varying vec3 to_sun;
void vertex() {
	local = normalize(VERTEX);
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	to_sun = normalize(sun_pos - MODEL_MATRIX[3].xyz);
	local_sun = to_sun * mat3(MODEL_MATRIX);
}
float puffs(vec3 q) {
	return texture(cloud_noise, q * 0.62).r * 0.62 + texture(cloud_noise, q * 1.5 + 0.37).r * 0.38;
}
void fragment() {
	float s = dot(normalize(wn), to_sun);
	float day = smoothstep(-0.12, 0.45, s);
	vec3 col = cloud > 0.5 ? tint * 0.92 : COLOR.rgb;
	float n = 0.0;
	if (cloud > 0.5) {
		// Mây dày có mặt sáng, mặt tối: so độ dày ở đây với phía gần nắng hơn.
		n = puffs(local);
		float relief = n - puffs(normalize(local + local_sun * 0.06));
		col *= clamp(0.86 + relief * 5.0, 0.62, 1.08);
	}
	vec3 lit = col * (mix(vec3(1.0, 0.55, 0.35), vec3(1.0), smoothstep(0.0, 0.4, s)) * day * 0.95 + vec3(0.03, 0.04, 0.08));
	if (cloud < 0.5) { lit += COLOR.rgb * (1.0 - COLOR.a) * 2.2; }
	ALBEDO = lit;
	ALPHA = 1.0 - veil * 0.82;
	if (cloud > 0.5) {
		float edge = mix(0.66, 0.36, cover);
		float thick = smoothstep(edge, edge + 0.09, n);
		if (thick < 0.02) { discard; }  // chỗ không có mây thì không che thứ ở sau
		ALPHA *= thick * 0.95;
	}
}
