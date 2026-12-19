shader_type spatial;
render_mode cull_back, blend_mix;

uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform bool reflection = true;
uniform bool ripples = true;
uniform float river_x = 38.0;
varying vec3 world;

void vertex() {
	world = VERTEX;
	float crest = sin(VERTEX.x * 2.7 + VERTEX.z * 1.3 + TIME * 1.87) * 0.014;
	VERTEX.y += crest + sin(VERTEX.z * 3.0 + TIME * 2.3) * 0.017;
}

void fragment() {
	vec2 p = world.xz;
	vec2 current = p * vec2(0.081, 0.106) + vec2(0.0, TIME * 0.068);
	vec3 wave = texture(weather, current).rgb - vec3(0.5);
	vec3 wave_b = texture(weather, current * vec2(1.69, 1.36) + vec2(TIME * 0.026, 0.0)).rgb - vec3(0.5);
	vec2 slope = wave.gb * 0.48 + wave_b.gb * 0.29;
	float side = sign(p.x - river_x);
	// Same ripple in the waterline and banks. See ground.gd.
	float bend = sin(p.y * 0.47) * 0.58 + cos(p.y * 0.21) * 0.53 + sin(p.y * 1.5) * 0.12;
	float breadth = 6.94 + sin(p.y * 0.82 + side * 0.94) * 0.23;
	float edge = breadth - abs(p.x - river_x - bend) + wave.r * 0.3;
	float shallows = 1.0 - smoothstep(-0.17, 2.96, edge);
	float foam = (1.0 - smoothstep(0.035, 0.33, abs(edge - 0.45 - slope.y * 0.92)));
	float fleck = 0.0;
	if (ripples) {
		vec2 detail = texture(weather, current * vec2(1.97, 4.97) + vec2(0.0, TIME * -0.152)).gb - vec2(0.5);
		slope += detail * 0.12;
		fleck = smoothstep(0.21, 0.34, slope.y + 0.12 * detail.y);
		foam *= smoothstep(-0.18, 0.16, detail.x + wave_b.g);
	}
	vec3 n = normalize(NORMAL + (VIEW_MATRIX * vec4(slope.x, 0.0, slope.y, 0.0)).xyz);
	float fresnel = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.2);
	vec3 surface = mix(vec3(0.145, 0.335, 0.35), vec3(0.305, 0.53, 0.455), shallows);
	surface += 0.05 * wave.r + 0.04 * wave_b.r;
	surface = mix(surface, vec3(0.65, 0.79, 0.82), reflection ? fresnel * 0.79 + 0.087 : 0.08);
	ALBEDO = mix(surface, vec3(0.87, 0.93, 0.86), clamp(0.66 * foam + 0.76 * fleck, 0.0, 1.0));
	ROUGHNESS = 0.31;
	SPECULAR = 0.29;
	NORMAL = n;
	ALPHA = clamp(0.81 - 0.38 * shallows + 0.38 * fresnel + 0.37 * foam, 0.3, 1.0);
}
