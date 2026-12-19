shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_toon;

uniform vec4 leaf_color : source_color = vec4(0.95, 0.52, 0.66, 1.0);
uniform vec4 tip_color : source_color = vec4(1.0, 0.80, 0.88, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.40, 0.28, 0.46, 1.0);
uniform float wind_speed : hint_range(0.1, 4.0) = 1.65;
uniform float wind_strength : hint_range(0.0, 0.6) = 0.15;
uniform float sss_strength : hint_range(0.0, 1.0) = 0.25;

varying float v_height;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(TIME * wind_speed + wp.x * 0.55 + wp.z * 0.48);
	float secondary = cos(TIME * wind_speed * 2.2 + wp.x * 1.4 - wp.y * 1.1) * 0.35;
	float weight = clamp(VERTEX.y + 0.5, 0.0, 1.5);

	VERTEX.x += (gust + secondary) * wind_strength * weight;
	VERTEX.z += (cos(TIME * wind_speed * 0.9 + wp.z * 0.7) * 0.6 + secondary) * wind_strength * weight;
	v_height = clamp(VERTEX.y + 0.5, 0.0, 1.0);
}

void fragment() {
	vec3 col = mix(leaf_color.rgb, tip_color.rgb, v_height);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = col;
	ROUGHNESS = 0.72;
	EMISSION = tip_color.rgb * (0.10 * v_height + rim * sss_strength * 0.35);
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float wrap = smoothstep(-0.35, 0.45, ndotl);
	vec3 lit = mix(shadow_tint.rgb * ALBEDO, ALBEDO * LIGHT_COLOR, wrap);
	DIFFUSE_LIGHT += lit * ATTENUATION * (1.0 / PI);
}
