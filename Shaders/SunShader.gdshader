shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform float energy = 3.2;
varying vec3 p;
void vertex() { p = normalize(VERTEX); }
float cells(vec3 q) {
	return sin(q.x * 5.0 + sin(q.y * 7.0 + TIME * 0.35)) * sin(q.y * 6.0 + sin(q.z * 5.0 - TIME * 0.28)) * sin(q.z * 5.5 + sin(q.x * 6.0 + TIME * 0.22));
}
void fragment() {
	float n = cells(p) * 0.6 + cells(p * 2.3 + 1.7) * 0.4;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 c = mix(vec3(1.0, 0.50, 0.12), vec3(1.0, 0.86, 0.46), smoothstep(-0.35, 0.4, n));
	ALBEDO = mix(c, vec3(1.0, 0.42, 0.10), pow(rim, 2.0)) * energy;
}
