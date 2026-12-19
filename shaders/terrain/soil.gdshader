shader_type spatial;
render_mode cull_back;

// Painted in metres. The R channel of use_map is foot traffic. G is contact shade.
#include "res://shaders/materials/relief.gdshaderinc"
uniform sampler2D layer0Diffuse : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D layer0arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer0nor_gl : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer1Diffuse : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D layer1arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer1nor_gl : repeat_enable, filter_linear_mipmap;
uniform sampler2D grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D weather : filter_linear_mipmap, repeat_enable;
uniform sampler2D use_map : filter_linear, repeat_disable;
uniform vec3 turf_tint = vec3(1.0);
uniform float frost : hint_range(0.0, 1.0) = 0.0;
uniform bool fine = true;
uniform float river_x = 38.0;
uniform float crossing_z = -14.0;

varying vec3 world;
varying float incline;

void vertex() {
	world = VERTEX;
	incline = 1.0 - NORMAL.y;
}

float rut(float axis, float gap, float waviness) {
	float track = axis - gap + waviness;
	float shadow = 1.0 - smoothstep(0.02, 0.115, abs(track));
	float rim = 1.0 - smoothstep(0.018, 0.06, abs(track - 0.115));
	return shadow - rim * 0.62;
}

void fragment() {
	vec2 p = world.xz;
	vec2 wear = texture(use_map, p * 0.001 + vec2(0.5)).rg;
	float far_noise = texture(weather, p * 0.013).r - 0.5;
	float mid_noise = texture(weather, p * 0.113).r - 0.5;
	vec3 brush = texture(weather, p * 0.733).rgb - vec3(0.5);
	float fade = 1.0 - smoothstep(32.0, 115.0, -VERTEX.z);
	// See Land.path_x and Land.road. Add frayed edges without moving navigation.
	float bend = 1.7 * sin(p.y * 0.17) - 4.0 * smoothstep(8.0, 32.0, -p.y);
	float x = abs(p.x - bend);
	float z = abs(p.y - crossing_z);
	float main_road = x - 1.78;
	float bridge_road = max(z - 1.41, -5.95 - p.x);
	float jitter = mid_noise * 1.24 + brush.r * 0.86 + brush.g * 0.35;
	float signed_distance = min(main_road, bridge_road) + jitter;
	float road = 1.0 - smoothstep(-0.33, 0.38, signed_distance);
	float pressure = smoothstep(0.08, 0.91, wear.r + jitter * 0.45);
	float y = min(p.y + 24.0, -4.0 - p.y);
	float field_edge = min(min(p.x + 35.0, -13.0 - p.x), y);
	float field = smoothstep(-0.47, 0.4, field_edge + jitter * 0.55);
	float bank = 1.0 - smoothstep(7.2, 9.7, abs(p.x - river_x) + jitter);

	vec2 offset = vec2(far_noise * 0.48, mid_noise * 0.09);
	vec3 meadow = texture(grass, p * 0.194 + offset * 0.4).rgb;
	vec3 clay = texture(dirt, p * 0.201 + offset * 0.35).rgb;
	vec3 pebbles = texture(gravel, p * 0.182 + offset * 0.54).rgb;
	float marks = 0.0;
	if (fine) {
		vec2 slant = mat2(vec2(0.71, 0.70), vec2(-0.70, 0.71)) * p;
		// Coarse warm patches and a second rotated stroke layer disguise tiling.
		meadow = mix(meadow, texture(grass, slant * 0.334).rgb, 0.23);
		clay = mix(clay, texture(dirt, slant * 0.304).rgb, 0.19);
		float drift = mid_noise * 0.1 + brush.r * 0.068;
		marks = mix(rut(x, 0.79, drift), rut(z, 0.64, drift), step(bridge_road, main_road));
		marks *= road * fade * (1.0 - 0.5 * pressure);
	}
	meadow *= turf_tint;
	meadow *= vec3(1.0) + vec3(0.44, 0.23, -0.08) * far_noise + mid_noise * 0.17;
	float dry = smoothstep(0.18, 0.48, mid_noise + far_noise * 0.37 + brush.r * 0.17);
	meadow = mix(meadow, clay * vec3(0.95, 1.04, 0.87), dry * 0.46);
	float sloping = smoothstep(0.028, 0.128, incline + mid_noise * 0.037);
	meadow = mix(meadow, pebbles, sloping * 0.64);
	float furrows = 0.07 * sin(p.x * 15.5 + mid_noise * 0.83) * fade;
	meadow = mix(meadow, clay * vec3(0.89, 0.85, 0.66) * (1.0 + furrows), field);
	meadow = mix(meadow, pebbles * vec3(1.04, 1.12, 0.88), bank);
	float frost_mask = clamp(frost * (1.0 + mid_noise + brush.r * 0.5), 0.0, 1.0);
	meadow = mix(meadow, vec3(0.83, 0.86, 0.83), frost_mask * (1.0 - bank));
	float centre = min(x, z + max(-p.x - 5.0, 0.0));
	float shoots = (1.0 - smoothstep(0.05, 0.52, centre)) * smoothstep(0.08, 0.40, mid_noise + brush.r * 0.6);
	clay = mix(clay, meadow, shoots * 0.53);
	clay *= 1.0 + mid_noise * 0.14 - marks * 0.192 + far_noise * 0.14;
	vec3 soil = mix(meadow, clay, max(road, pressure));
	soil *= 1.0 - 0.42 * wear.g;
	float wet = 1.0 - smoothstep(-0.69, -0.27, world.y + brush.r * 0.23);
	soil = mix(soil, pebbles * vec3(0.64, 0.79, 0.80), wet);
	float lane = max(road,pressure);
	float water = damp*smoothstep(-.28,.17,mid_noise+.4*brush.r)*lane;
	ROUGHNESS = .94-wet*.29;
	SPECULAR = .21;
	if(relief && fade>0.){
		vec2 uv = p*.307+offset*.09;
		vec3 dirt_color=texture(layer0Diffuse,uv).rgb;
		vec3 grass_color=texture(layer1Diffuse,uv).rgb;
		vec3 arm=mix(texture(layer1arm,uv).rgb,texture(layer0arm,uv).rgb,lane);
		vec3 bump=mix(texture(layer1nor_gl,uv).rgb,texture(layer0nor_gl,uv).rgb,lane);
		float power=fade*(1.-bank)*(1.-frost_mask);
		vec3 cover=mix(grass_color*vec3(1.03,1.31,.94),dirt_color*1.85,lane);
		soil=mix(soil,cover*(1.-.42*wear.g)*(1.-.24*marks),.61*power);
		NORMAL=relief_normal(NORMAL,VERTEX,uv,bump,.72*power);
		ROUGHNESS=mix(ROUGHNESS,clamp(arm.g,.6,.96),power);
		AO=mix(1.,arm.r,power);
	}
	ALBEDO = soil*(1.-.34*water);
	ROUGHNESS = mix(ROUGHNESS,.22,water);
}
