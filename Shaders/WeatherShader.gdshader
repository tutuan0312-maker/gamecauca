shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Mưa, tuyết, cát, tàn lửa: hạt lặp vòng trong một khối hộp quanh camera nên lúc nào cũng dày đều.
uniform vec3 travel;        // quãng đường hạt đã bay, cộng dồn theo thời gian
uniform vec3 way = vec3(0.0, -1.0, 0.0);
uniform float reach = 15.0;
uniform float long = 0.5;   // chiều dài vệt
uniform float wide = 0.012;
uniform float flake = 0.0;  // 1 = bông tròn luôn quay mặt về camera
uniform vec4 tint : source_color = vec4(1.0);
uniform float bright = 1.0;
varying float fade;
void vertex() {
	vec4 r = INSTANCE_CUSTOM;
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 at = r.xyz * reach * 2.0 + travel * (0.75 + 0.5 * r.w);
	at += flake * vec3(sin(TIME * 1.3 + r.x * 40.0), sin(TIME * 1.1 + r.y * 40.0), sin(TIME * 1.7 + r.z * 40.0)) * 0.35;
	vec3 rel = mod(at - cam, reach * 2.0) - reach;
	float far = length(rel);
	fade = smoothstep(reach, reach * 0.6, far) * smoothstep(0.35, 1.3, far);
	vec3 along = mix(normalize(way), normalize(INV_VIEW_MATRIX[1].xyz), flake);
	vec3 side = mix(normalize(cross(along, rel / max(far, 0.001))), INV_VIEW_MATRIX[0].xyz, flake);
	float size = 0.6 + 0.8 * r.w;
	VERTEX = cam + rel + along * VERTEX.y * mix(long, wide, flake) * size + side * VERTEX.x * wide * size;
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float shape = mix(1.0 - abs(c.x), smoothstep(1.0, 0.35, length(c)), flake) * mix(1.0 - c.y * c.y, 1.0, flake);
	ALBEDO = tint.rgb * bright;
	ALPHA = tint.a * fade * shape;
}
