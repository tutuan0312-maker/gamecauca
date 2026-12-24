// Ánh sáng dùng chung. Hành tinh đang ở gần nằm tại gốc toạ độ (0,0,0).
// DirectionalLight chiếu xuyên hành tinh, nên phải tự tắt nắng ở mặt đêm.
global uniform vec3 sun_dir;
global uniform vec4 ambient_day : source_color;
global uniform vec4 cloud_info;      // x: ngưỡng, y: góc trôi, z: bán kính vỏ mây, w: độ đậm của bóng
global uniform sampler3D cloud_noise : repeat_enable, filter_linear;

// Càng xa hành tinh càng ra khỏi bóng của nó.
float open_space(vec3 wp) { return smoothstep(420.0, 900.0, length(wp)); }
float sun_height(vec3 wp) { return dot(normalize(wp), sun_dir); }
float day_at(vec3 wp) { return max(smoothstep(-0.10, 0.20, sun_height(wp)), open_space(wp)); }

vec3 sun_tint(vec3 wp) {
	return mix(vec3(1.0, 0.42, 0.18), vec3(1.0), max(smoothstep(-0.05, 0.38, sun_height(wp)), open_space(wp)));
}

vec3 ambient_at(vec3 wp, vec3 world_normal) {
	float up = dot(world_normal, normalize(wp));
	// Trời hắt xuống màu lạnh, mặt đất hắt lên màu ấm.
	vec3 day = ambient_day.rgb * (0.80 + 0.32 * up) + vec3(0.10, 0.075, 0.035) * (0.5 - 0.5 * up);
	vec3 night = vec3(0.030, 0.045, 0.105) * (0.72 + 0.28 * up);
	return mix(night, day, day_at(wp));
}

// Bóng mây trôi trên mặt đất: dò từ điểm này theo hướng nắng tới vỏ mây.
float cloud_shade(vec3 wp) {
	float rc = cloud_info.z;
	float r2 = dot(wp, wp);
	if (r2 > rc * rc || cloud_info.w <= 0.0) { return 1.0; }
	float b = dot(wp, sun_dir);
	vec3 d = normalize(wp + sun_dir * (-b + sqrt(b * b + rc * rc - r2)));
	float a = cloud_info.y;
	float c = cos(a), s = sin(a);
	vec3 d1 = vec3(c * d.x + s * d.z, d.y, c * d.z - s * d.x);
	float a2 = -a * 1.7;
	float c2 = cos(a2), s2 = sin(a2);
	vec3 d2 = vec3(d.x, c2 * d.y - s2 * d.z, s2 * d.y + c2 * d.z);
	float n = texture(cloud_noise, d1 * 0.62).r * 0.58 + texture(cloud_noise, d2 * 1.45 + 0.37).r * 0.30 + 0.06;
	return 1.0 - cloud_info.w * smoothstep(cloud_info.x + 0.055, cloud_info.x + 0.16, n);
}
