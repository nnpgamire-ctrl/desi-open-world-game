shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

global uniform float world_wetness;
uniform sampler2D asphalt_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D asphalt_normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D asphalt_rough_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 stripe_color : source_color = vec4(0.92, 0.78, 0.25, 1.0);
uniform float uv_scale = 0.085;
uniform float has_center_line = 1.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wuv = world_pos.xz * uv_scale;
	vec3 tex_col = texture(asphalt_tex, wuv).rgb;
	vec3 tex_n = texture(asphalt_normal_tex, wuv).rgb;
	float tex_r = texture(asphalt_rough_tex, wuv).r;

	float wetness = clamp(world_wetness, 0.0, 1.0);
	float puddle = smoothstep(0.48, 0.72, sin(world_pos.x * 0.21 + 0.4) * cos(world_pos.z * 0.19) + 0.32);

	// Double yellow center line & white dashed lane dividers
	float line_mask = 0.0;
	vec3 line_col = stripe_color.rgb;
	if (has_center_line > 0.5) {
		float cd = abs(UV.x - 0.5);
		float dyellow = (1.0 - smoothstep(0.008, 0.015, abs(cd - 0.018)));
		float edge_w = 1.0 - smoothstep(0.008, 0.016, abs(cd - 0.46));
		float lane_dash = (1.0 - smoothstep(0.006, 0.013, abs(cd - 0.23))) * step(0.45, fract(UV.y * 10.0));
		if (dyellow > 0.1) {
			line_mask = dyellow;
			line_col = vec3(0.92, 0.74, 0.20);
		} else if (edge_w > 0.1 || lane_dash > 0.1) {
			line_mask = max(edge_w, lane_dash);
			line_col = vec3(0.86, 0.88, 0.90);
		}
	}

	vec3 col = mix(tex_col, line_col, line_mask * 0.88);
	// Wet puddle darkens asphalt and reflects sky sheen
	float damp = clamp(wetness * (0.55 + 0.45 * puddle) + puddle * 0.22, 0.0, 1.0);
	col = mix(col, col * 0.52 + vec3(0.05, 0.07, 0.10), damp * 0.72);

	ALBEDO = col;
	NORMAL_MAP = tex_n;
	NORMAL_MAP_DEPTH = mix(0.9, 0.25, damp * 0.7);
	ROUGHNESS = clamp(mix(tex_r, 0.07, damp), 0.06, 0.95);
	METALLIC = mix(0.02, 0.26, damp * puddle);
	SPECULAR = mix(0.28, 0.92, damp);
}
