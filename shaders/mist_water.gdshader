shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 shallow_color : source_color = vec4(0.20, 0.62, 0.72, 0.80);
uniform vec4 deep_color : source_color = vec4(0.06, 0.16, 0.32, 0.94);
uniform vec4 foam_color : source_color = vec4(0.88, 0.95, 1.0, 0.92);
uniform vec4 sky_reflect_color : source_color = vec4(0.84, 0.56, 0.50, 1.0);
uniform float wave_speed : hint_range(0.1, 3.0) = 0.90;
uniform float wave_height : hint_range(0.0, 0.35) = 0.09;
uniform float caustic_scale : hint_range(0.5, 5.0) = 2.1;

varying vec3 v_world_pos;
varying float v_crest;

float wave_height_fn(vec2 p, float t) {
	float w1 = sin(p.x * 0.72 + t * 1.5) * cos(p.y * 0.62 - t * 1.1);
	float w2 = sin((p.x + p.y) * 1.25 - t * 2.0) * 0.45;
	float w3 = cos((p.x - p.y) * 1.85 + t * 1.7) * 0.22;
	return (w1 + w2 + w3) * wave_height;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wave_speed;
	float h = wave_height_fn(wp.xz, t);
	float hx = wave_height_fn(wp.xz + vec2(0.25, 0.0), t);
	float hz = wave_height_fn(wp.xz + vec2(0.0, 0.25), t);

	VERTEX.y += h;
	NORMAL = normalize(vec3(h - hx, 0.25, h - hz));
	v_world_pos = wp + vec3(0.0, h, 0.0);
	v_crest = clamp((h / max(0.001, wave_height)) * 0.5 + 0.5, 0.0, 1.0);
}

void fragment() {
	float t = TIME * wave_speed;
	vec2 uv_a = v_world_pos.xz * caustic_scale + vec2(t * 0.35, -t * 0.28);
	vec2 uv_b = v_world_pos.xz * (caustic_scale * 1.35) + vec2(-t * 0.24, t * 0.31);

	float c1 = sin(uv_a.x) * cos(uv_a.y);
	float c2 = sin(uv_b.x + uv_b.y) * cos(uv_b.x - uv_b.y);
	float shimmer = smoothstep(0.52, 0.90, (c1 + c2) * 0.5 + v_crest * 0.25);

	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2);
	vec3 base_water = mix(deep_color.rgb, shallow_color.rgb, fresnel * 0.65 + v_crest * 0.35);
	base_water = mix(base_water, sky_reflect_color.rgb, fresnel * 0.42);
	base_water = mix(base_water, foam_color.rgb, shimmer * 0.40);

	ALBEDO = base_water;
	ROUGHNESS = 0.10;
	SPECULAR = 0.85;
	ALPHA = mix(deep_color.a, shallow_color.a, 0.50 + shimmer * 0.30);
	EMISSION = foam_color.rgb * shimmer * 0.20 + sky_reflect_color.rgb * fresnel * 0.16;
}
