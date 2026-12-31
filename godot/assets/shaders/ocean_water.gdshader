shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_color : source_color = vec4(0.03, 0.18, 0.36, 0.92);
uniform vec4 shallow_color : source_color = vec4(0.08, 0.45, 0.62, 0.86);
uniform float wave_speed = 1.25;
uniform float wave_height = 0.35;

varying float wave_v;

void vertex() {
	float w1 = sin(VERTEX.x * 0.18 + TIME * wave_speed) * 0.6;
	float w2 = cos(VERTEX.z * 0.15 + TIME * (wave_speed * 0.85)) * 0.4;
	wave_v = w1 + w2;
	VERTEX.y += wave_v * wave_height;
}

void fragment() {
	float foam = smoothstep(0.45, 0.95, wave_v);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, clamp(wave_v * 0.5 + 0.5, 0.0, 1.0));
	col = mix(col, vec3(0.86, 0.95, 1.0), foam * 0.25);
	ALBEDO = col;
	ALPHA = 0.90;
	ROUGHNESS = 0.14;
	METALLIC = 0.22;
	SPECULAR = 0.85;
}
