shader_type canvas_item;

// Lightweight 16-bit Pixel-Snapped UV + RGB Motion Mask Fountain Shader for Bumi Tandur.
// Mask channels (plaza_fountain_mask.png):
//   R = Circular teal basin water -> pixel-snapped ripple + caustics + sunlight glints
//   G = Top jet & tier cascades   -> vertical flowing water bands (upward jet + downward waterfalls)
//   B = Splashing foam rings      -> lively bubbling white-foam shimmer
//   Black (0,0,0)                 -> 100% static (carved stone basin, 3-tier bowls, flower pots, moss)

uniform sampler2D mask_tex : filter_nearest;
uniform float wave_speed : hint_range(0.2, 4.0) = 1.8;
uniform float flow_speed : hint_range(0.5, 8.0) = 3.6;
uniform float caustic_strength : hint_range(0.0, 0.4) = 0.16;
uniform float splash_strength : hint_range(0.0, 0.5) = 0.24;

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 px_coord = floor(UV * tex_size);
	vec3 mask = texture(mask_tex, UV).rgb;

	float is_basin = mask.r;
	float is_flow = mask.g;
	float is_splash = mask.b;

	vec2 sample_uv = UV;

	// 1. Circular basin water: subtle pixel-snapped UV ripple (never drags stone rim pixels!)
	if (is_basin > 0.5) {
		float wx = sin(px_coord.y * 0.38 + TIME * wave_speed) * 0.75;
		float wy = cos(px_coord.x * 0.34 - TIME * (wave_speed * 0.85)) * 0.55;
		vec2 candidate_uv = UV + round(vec2(wx, wy)) / tex_size;
		if (texture(mask_tex, candidate_uv).r > 0.5) {
			sample_uv = candidate_uv;
		}
	} else if (is_flow > 0.5) {
		// 2. Top jet (UV.y < 0.34) pulses gently upward; waterfalls (UV.y >= 0.34) stream downward!
		float dir = (UV.y < 0.34) ? 1.0 : -1.0;
		float shift_y = round(sin(TIME * flow_speed * 1.8 + px_coord.x * 0.45) * 0.65) * dir;
		vec2 candidate_uv = UV + vec2(0.0, shift_y) / tex_size;
		if (texture(mask_tex, candidate_uv).g > 0.5) {
			sample_uv = candidate_uv;
		}
	}

	vec4 col = texture(TEXTURE, sample_uv);

	// 3. Basin water caustics + crisp 1-pixel sunlight sparkles
	if (is_basin > 0.5 && col.a > 0.1) {
		float c1 = sin(px_coord.x * 0.30 + px_coord.y * 0.18 + TIME * 1.6);
		float c2 = cos(px_coord.x * 0.22 - px_coord.y * 0.26 - TIME * 1.2);
		float caustic = smoothstep(0.55, 0.96, c1 * c2);
		col.rgb += vec3(0.32, 0.82, 0.88) * caustic * caustic_strength * is_basin;

		float g1 = sin(px_coord.x * 0.81 + TIME * 2.5) * cos(px_coord.y * 0.73 - TIME * 2.1);
		float glint = step(0.955, g1);
		col.rgb += vec3(0.82, 0.98, 1.0) * glint * 0.32 * is_basin;
	}

	// 4. Streaming vertical highlight bands along the top jet & waterfalls
	if (is_flow > 0.5 && col.a > 0.1) {
		float dir = (UV.y < 0.34) ? 1.0 : -1.0;
		float stream = 0.5 + 0.5 * sin(px_coord.y * 0.85 + dir * TIME * flow_speed * 2.6 + px_coord.x * 0.35);
		float streak = smoothstep(0.52, 0.95, stream);
		col.rgb += vec3(0.45, 0.85, 0.96) * streak * 0.22 * is_flow;
	}

	// 5. Bubbling white-foam splash rings where waterfalls hit the basin
	if (is_splash > 0.5 && col.a > 0.1) {
		float bubble = 0.5 + 0.5 * sin(TIME * 7.2 + px_coord.x * 0.85 - px_coord.y * 0.65);
		col.rgb += vec3(0.70, 0.95, 1.0) * bubble * splash_strength * is_splash;
	}

	COLOR = col;
}
