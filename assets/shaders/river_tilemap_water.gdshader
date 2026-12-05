shader_type canvas_item;

// Lightweight World-Space Pixel-Snapped Flowing River Shader for TileMapLayer (GroundLayer).
// Automatically animates ONLY turquoise-cobalt water & white shoreline foam pixels
// while keeping grass, dirt, cobblestone, stone banks, lilypads & boulders 100% static!

uniform float flow_speed : hint_range(0.2, 5.0) = 1.8;
uniform float shimmer_strength : hint_range(0.0, 0.35) = 0.15;
uniform float glint_strength : hint_range(0.0, 0.45) = 0.28;
uniform float foam_pulse : hint_range(0.0, 0.35) = 0.16;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (col.a < 0.1) {
		COLOR = col;
	} else {
		// Snap to 1px world grid for crisp 16-bit pixel-art water motion (zero tile seams!)
		vec2 wp = floor(world_pos);

		// Detect vibrant cobalt-to-turquoise river water (never matches green grass, brown dirt, or grey stone!)
		bool is_water = (col.b > col.r + 0.18 && col.g > col.r + 0.12 && col.b > 0.42 && col.r < 0.55);
		// Detect crisp white/pale-cyan shoreline foam wavelets
		bool is_foam = (col.r > 0.56 && col.g > 0.84 && col.b > 0.90 && col.b >= col.r + 0.04);

		if (is_water) {
			// Continuous downstream (left-to-right) flowing turquoise caustic wavelets
			float w1 = sin(wp.x * 0.24 - TIME * flow_speed * 2.1 + wp.y * 0.18);
			float w2 = cos(wp.x * 0.16 - TIME * flow_speed * 1.4 - wp.y * 0.28);
			float caustic = smoothstep(0.45, 0.96, 0.5 + 0.5 * (w1 * w2));
			col.rgb += vec3(0.24, 0.78, 0.82) * caustic * shimmer_strength;

			// Subtle darker current troughs drifting downstream for depth
			float trough = smoothstep(0.65, 0.98, 0.5 - 0.5 * w1);
			col.rgb -= vec3(0.05, 0.04, 0.02) * trough * shimmer_strength;

			// Crisp 1-pixel sunlit sparkles drifting gently along the river current
			float g1 = sin((wp.x - floor(TIME * 4.5)) * 0.73 + TIME * 1.6) * cos(wp.y * 0.69 - TIME * 1.3);
			float glint = step(0.962, g1);
			col.rgb += vec3(0.75, 0.97, 1.0) * glint * glint_strength;
		} else if (is_foam) {
			// Gentle rhythmic breathing shoreline foam along rocky banks & river stones
			float pulse = 0.5 + 0.5 * sin(wp.x * 0.32 - TIME * flow_speed * 2.8 + wp.y * 0.25);
			col.rgb += vec3(0.28, 0.42, 0.48) * pulse * foam_pulse;
		}

		COLOR = col;
	}
}
