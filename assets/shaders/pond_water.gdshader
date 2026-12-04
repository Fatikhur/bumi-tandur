shader_type canvas_item;

// Lightweight 16-bit Pixel-Snapped UV + RGB Motion Mask Water Shader for Bumi Tandur.
// Mask channels (farm_pond_mask.png):
//   R = Deep teal water    -> pixel-snapped UV ripple + scrolling caustics + sunlight glints
//   G = Shallow mint rim   -> gentle shoreline breathing shimmer
//   B = Floating flora     -> subtle 1px vertical bobbing (lilypads, lotus, petals)
//   Black (0,0,0)          -> 100% static (mossy boulders, dirt bank, bushes, wildflowers)

uniform sampler2D mask_tex : filter_nearest;
uniform float wave_speed : hint_range(0.2, 4.0) = 1.5;
uniform float wave_amp_px : hint_range(0.0, 2.0) = 0.85;
uniform float caustic_strength : hint_range(0.0, 0.4) = 0.14;
uniform float shore_pulse_strength : hint_range(0.0, 0.4) = 0.11;
uniform float bob_speed : hint_range(0.2, 4.0) = 1.7;

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 px_coord = floor(UV * tex_size);
	vec3 mask = texture(mask_tex, UV).rgb;

	float is_deep = mask.r;
	float is_shallow = mask.g;
	float is_float = mask.b;
	float is_water = clamp(is_deep + is_shallow, 0.0, 1.0);

	vec2 sample_uv = UV;

	// 1. Pixel-snapped UV ripple on water pixels only (never smears rocks/shoreline!)
	if (is_water > 0.5) {
		float wx = sin(px_coord.y * 0.34 + TIME * wave_speed) * wave_amp_px;
		float wy = cos(px_coord.x * 0.28 - TIME * (wave_speed * 0.75)) * (wave_amp_px * 0.55);
		vec2 candidate_uv = UV + round(vec2(wx, wy)) / tex_size;
		vec3 cand_mask = texture(mask_tex, candidate_uv).rgb;
		if ((cand_mask.r + cand_mask.g) > 0.5) {
			sample_uv = candidate_uv;
		}
	} else if (is_float > 0.5) {
		// 2. Subtle gentle bobbing on floating lilypads & pink petals
		float bob_y = round(sin(TIME * bob_speed + floor(px_coord.x * 0.08) * 1.7) * 0.55);
		vec2 candidate_uv = UV + vec2(0.0, bob_y) / tex_size;
		vec3 cand_mask = texture(mask_tex, candidate_uv).rgb;
		if (cand_mask.b > 0.5) {
			sample_uv = candidate_uv;
		}
	}

	vec4 col = texture(TEXTURE, sample_uv);

	// 3. Scrolling pixel-art caustic shimmer & occasional sunlight sparkle glints on deep water
	if (is_deep > 0.5 && col.a > 0.1) {
		float c1 = sin(px_coord.x * 0.26 + px_coord.y * 0.14 + TIME * 1.35);
		float c2 = cos(px_coord.x * 0.17 - px_coord.y * 0.23 - TIME * 1.05);
		float caustic = smoothstep(0.58, 0.96, c1 * c2);
		col.rgb += vec3(0.28, 0.74, 0.78) * caustic * caustic_strength * is_deep;

		// Crisp 1-pixel sunlit water glints
		float g1 = sin(px_coord.x * 0.73 + TIME * 2.2) * cos(px_coord.y * 0.67 - TIME * 1.8);
		float glint = step(0.965, g1);
		col.rgb += vec3(0.75, 0.96, 0.98) * glint * 0.28 * is_deep;
	}

	// 4. Gentle breathing shoreline shimmer along shallow turquoise-mint rim
	if (is_shallow > 0.5 && col.a > 0.1) {
		float shore = 0.5 + 0.5 * sin(px_coord.x * 0.20 + px_coord.y * 0.24 - TIME * 2.0);
		col.rgb += vec3(0.45, 0.92, 0.82) * shore * shore_pulse_strength * is_shallow;
	}

	COLOR = col;
}
