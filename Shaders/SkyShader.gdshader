shader_type sky;
global uniform vec3 sun_dir;
global uniform sampler3D cloud_noise : repeat_enable, filter_linear;
uniform vec3 up_dir = vec3(0.0, 1.0, 0.0);
uniform float air = 1.0;      // 1 = trong khí quyển, 0 = ngoài không gian
uniform float day = 1.0;
uniform float sunset = 0.0;
uniform float flash = 0.0;    // chớp
uniform mat3 spin;            // xoay cùng bầu trời sao
uniform vec3 low : source_color = vec3(0.77, 0.90, 0.97);
uniform vec3 high : source_color = vec3(0.40, 0.65, 0.90);
uniform vec3 night : source_color = vec3(0.02, 0.04, 0.11);
uniform vec3 dusk : source_color = vec3(1.0, 0.7, 0.5);
uniform vec3 nebula_a : source_color = vec3(0.25, 0.10, 0.40);
uniform vec3 nebula_b : source_color = vec3(0.05, 0.25, 0.35);

void sky() {
	float h = clamp(dot(EYEDIR, up_dir), -1.0, 1.0);
	float s = max(dot(EYEDIR, sun_dir), 0.0);
	vec3 day_col = mix(low, high, pow(clamp(h, 0.0, 1.0), 0.6));
	vec3 night_col = mix(night * 1.6, night * 0.5, clamp(h, 0.0, 1.0));
	vec3 col = mix(night_col, day_col, day);
	float band = exp(-abs(h) * 3.2);
	col = mix(col, dusk, sunset * band * (0.25 + 0.60 * s));
	col += mix(dusk, vec3(1.0, 0.9, 0.75), 0.5) * (pow(s, 24.0) * 0.30 + pow(s, 220.0) * 0.5) * max(day, sunset);
	col += vec3(0.65, 0.70, 0.62) * flash;

	// Tinh vân: vài lớp nhiễu chồng lên nhau, có dải tối xen giữa.
	vec3 e = spin * EYEDIR;
	float n = texture(cloud_noise, e * 0.21).r * 0.55 + texture(cloud_noise, e * 0.55 + 0.3).r * 0.30 + texture(cloud_noise, e * 1.5 + 0.7).r * 0.15;
	float pick = texture(cloud_noise, e * 0.16 + 0.5).r;
	float dust = texture(cloud_noise, e * 0.8 + 0.15).r;
	float glow = pow(smoothstep(0.42, 0.78, n), 1.6) * smoothstep(0.30, 0.62, dust);
	vec3 space = vec3(0.0025, 0.0035, 0.0100) + mix(nebula_a, nebula_b, smoothstep(0.40, 0.62, pick)) * glow * 0.55;
	COLOR = mix(space, col, air * air);
}
