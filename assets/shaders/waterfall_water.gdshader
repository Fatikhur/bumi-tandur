shader_type canvas_item;

// Lightweight 16-bit Pixel-Snapped UV + RGB Motion Mask Waterfall Shader for Bumi Tandur.
// Mask channels (scenic_waterfall_mask.png):
//   G = Upper feeding river & cascading waterfall -> scrolling downward pixel flow + bright streaks
//   B = Churning white splash foam & ripples      -> lively bubbling foam shimmer
//   R = Splash pool water edge                    -> gentle pixel-snapped ripple + glints
//   Black (0,0,0)                                 -> 100% static (mossy cliffs, vines, bushes, rocks)

uniform sampler2D mask_tex : filter_nearest;
uniform float flow_speed : hint_range(0.5, 8.0) = 3.8;
uniform float splash_speed : hint_range(1.0, 12.0) = 6.5;
uniform float streak_strength : hint_range(0.0, 0.4) = 0.20;
uniform float foam_strength : hint_range(0.0, 0.5) = 0.24;

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 px_coord = floor(UV * tex_size);
	vec3 mask = texture(mask_tex, UV).rgb;

	float is_pool = mask.r;
	float is_flow = mask.g;
	float is_foam = mask.b;

	vec2 sample_uv = UV;

	// 1. Cascading waterfall & upper stream: pixel-snapped downward flowing UV motion
	if (is_flow > 0.5) {
		float shift_y = -round(mod(TIME * flow_speed * 2.2, 4.0) - 2.0);
		float sway_x = round(sin(px_coord.y * 0.22 - TIME * flow_speed * 1.4) * 0.55);
		vec2 candidate_uv = UV + vec2(sway_x, shift_y) / tex_size;
		if (texture(mask_tex, candidate_uv).g > 0.5) {
			sample_uv = candidate_uv;
		}
	} else if (is_pool > 0.5) {
		// 2. Splash pool water edge: gentle pixel-snapped horizontal ripple
		float wx = round(sin(px_coord.y * 0.35 + TIME * 2.0) * 0.75);
		vec2 candidate_uv = UV + vec2(wx, 0.0) / tex_size;
		if (texture(mask_tex, candidate_uv).r > 0.5) {
			sample_uv = candidate_uv;
		}
	}

	vec4 col = texture(TEXTURE, sample_uv);

	// 3. Streaming vertical white-cyan highlight bands rushing down the waterfall
	if (is_flow > 0.5 && col.a > 0.1) {
		float s1 = sin(px_coord.y * 0.55 - TIME * flow_speed * 3.2 + px_coord.x * 0.42);
		float s2 = cos(px_coord.y * 0.35 - TIME * flow_speed * 2.4 - px_coord.x * 0.65);
		float streak = smoothstep(0.48, 0.94, 0.5 + 0.5 * (s1 * 0.6 + s2 * 0.4));
		col.rgb += vec3(0.45, 0.86, 0.98) * streak * streak_strength * is_flow;
	}

	// 4. Churning white splash foam & concentric ripple rings at base
	if (is_foam > 0.5 && col.a > 0.1) {
		float bubble = 0.5 + 0.5 * sin(TIME * splash_speed + px_coord.x * 0.72 - px_coord.y * 0.58);
		col.rgb += vec3(0.68, 0.94, 1.0) * bubble * foam_strength * is_foam;
	}

	// 5. Occasional sunlit glints on splash pool water
	if (is_pool > 0.5 && col.a > 0.1) {
		float glint = step(0.955, sin(px_coord.x * 0.78 + TIME * 2.4) * cos(px_coord.y * 0.71 - TIME * 1.9));
		col.rgb += vec3(0.80, 0.96, 1.0) * glint * 0.30 * is_pool;
	}

	COLOR = col;
}
