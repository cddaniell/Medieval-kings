shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D foliage : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 crown_tint = vec3(1.0);
uniform vec3 meadow_tint = vec3(1.0);
uniform vec3 fir_tint = vec3(1.0);
uniform float gust_strength : hint_range(0.0,1.0) = 1.0;
uniform float frost : hint_range(0.0,1.0) = 0.0;
varying vec3 painter_normal;
varying float edge;
varying vec3 pigment;
varying vec2 card_coord;

void vertex() {
	// UV2.x is the flexibility of the branch, UV2.y its vegetation class.
	vec3 world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float travel = dot(world.xz,vec2(-0.44,0.19));
	float breeze = sin(travel + TIME * 1.73) + 0.45 * sin(TIME * 2.6 - travel * 0.53);
	float ripple = 0.2 * sin(dot(world,vec3(1.1,2.5,0.1)) + TIME * 4.4);
	vec3 sway = vec3(breeze+ripple, ripple * 0.4, breeze * -0.25);
	VERTEX += (sway * mat3(MODEL_MATRIX)) * UV2.x * gust_strength;
	float type = UV2.y;
	card_coord = vec2(0.5);
	if (type>0.5) {
		float tile = UV.y < 0.5 ? 2.0 : 4.0;
		card_coord = fract(UV*tile);
	}
	edge = 0.38;
	pigment = COLOR.rgb*mix(vec3(.83,.92,.88),vec3(1.04,.99,.86),.5+.5*sin(dot(MODEL_MATRIX[3].xz,vec2(3.17,7.38))));
	if (type > 0.5 && type < 1.5) {
		pigment *= crown_tint;
		edge += frost * 0.38;
	} else if (type > 1.5 && type < 2.5) {
		pigment *= fir_tint;
	} else if (type > 2.5) {
		if (type < 3.5) {
			pigment *= meadow_tint;
		}
		// Delicate straw and blade tips need a lower cut as mips shrink.
		edge = 0.23;
	}
	painter_normal = normalize(mat3(MODELVIEW_MATRIX) * NORMAL);
}

void fragment() {
	vec4 fabric = texture(foliage, UV);
	vec2 border = min(card_coord,vec2(1.0)-card_coord);
	ALPHA = fabric.a * smoothstep(0.013,0.079,min(border.x,border.y));
	ALPHA_SCISSOR_THRESHOLD = edge;
	ALBEDO = fabric.rgb * pigment;
	// Leaf normals follow the crown, including the shaded side of each frond.
	NORMAL = normalize(painter_normal);
	ROUGHNESS = 1.0;
}
