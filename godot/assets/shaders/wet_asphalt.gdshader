shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

global uniform float world_wetness;
uniform vec4 base_color : source_color = vec4(0.11, 0.12, 0.14, 1.0);
uniform vec4 stripe_color : source_color = vec4(0.92, 0.78, 0.25, 1.0);
uniform float uv_scale = 0.12;
uniform float has_center_line = 1.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float grain = fract(sin(dot(floor(world_pos.xz * 6.0), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 col = base_color.rgb * (0.9 + grain * 0.16);
	float wetness = clamp(world_wetness, 0.0, 1.0);
	float puddle = smoothstep(0.58, 0.85, sin(world_pos.x * 0.28) * cos(world_pos.z * 0.25) + 0.35);

	float line_mask = 0.0;
	if (has_center_line > 0.5) {
		float center_dist = abs(UV.x - 0.5);
		float dash = step(0.45, fract(UV.y * 8.0));
		line_mask = (1.0 - smoothstep(0.015, 0.025, center_dist)) * dash;
	}

	col = mix(col, stripe_color.rgb, line_mask);
	col = mix(col, col * 0.55, wetness * 0.75);

	ALBEDO = col;
	ROUGHNESS = mix(0.88, 0.12, wetness * (0.65 + 0.35 * puddle));
	METALLIC = mix(0.0, 0.18, wetness * puddle);
	SPECULAR = mix(0.2, 0.85, wetness);
}
