shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_toon, specular_toon;

uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.28, 0.31, 0.50, 1.0);
uniform vec4 rim_color : source_color = vec4(0.98, 0.75, 0.52, 1.0);
uniform float rim_power : hint_range(1.0, 8.0) = 3.4;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.38;
uniform float detail_scale : hint_range(0.05, 3.0) = 0.42;
uniform float detail_strength : hint_range(0.0, 0.30) = 0.11;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.82;
uniform float specular_strength : hint_range(0.0, 1.0) = 0.18;
uniform bool use_vertex_color = true;
uniform vec3 emission_color : source_color = vec3(0.0);
uniform float emission_energy : hint_range(0.0, 8.0) = 0.0;
uniform float pulse_speed : hint_range(0.0, 8.0) = 0.0;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	v += value_noise(p) * 0.55;
	v += value_noise(p * 2.3 + vec2(4.1, 7.3)) * 0.30;
	v += value_noise(p * 5.1 - vec2(2.6, 1.9)) * 0.15;
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 base = tint_color.rgb;
	if (use_vertex_color) {
		base *= COLOR.rgb;
	}

	float micro = fbm(v_world_pos.xz * detail_scale + v_world_pos.y * 0.18);
	base *= (1.0 - detail_strength * 0.5) + micro * detail_strength;

	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	float pulse = 1.0;
	if (pulse_speed > 0.01) {
		pulse = 1.0 - pulse_amount * 0.5 + sin(TIME * pulse_speed) * pulse_amount * 0.5;
	}

	ALBEDO = base;
	ROUGHNESS = roughness_val;
	SPECULAR = specular_strength;
	EMISSION = emission_color * (emission_energy * pulse) + rim_color.rgb * fresnel * rim_strength * 0.32;
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float band_a = smoothstep(-0.10, 0.04, ndotl) * 0.55;
	float band_b = smoothstep(0.28, 0.42, ndotl) * 0.30;
	float band_c = smoothstep(0.70, 0.84, ndotl) * 0.15;
	float total_band = band_a + band_b + band_c;
	vec3 lit = mix(shadow_tint.rgb * ALBEDO, ALBEDO * LIGHT_COLOR, total_band);
	DIFFUSE_LIGHT += lit * ATTENUATION * (1.0 / PI);

	vec3 half_vec = normalize(LIGHT + VIEW);
	float spec = pow(max(dot(NORMAL, half_vec), 0.0), 28.0);
	float spec_band = smoothstep(0.45, 0.55, spec) * specular_strength;
	SPECULAR_LIGHT += LIGHT_COLOR * spec_band * ATTENUATION;
}
