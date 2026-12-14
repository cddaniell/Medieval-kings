shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D pigment: repeat_enable, filter_linear_mipmap_anisotropic;
uniform float darkness = 0.0;
uniform float detail = 1.0;
varying vec3 local;
varying vec3 sides;

void vertex(){
	local = VERTEX;
	sides = abs(NORMAL);
	if(COLOR.a < 0.99){
		float weight = max(0.0, (1.0-COLOR.a)*1.4);
		VERTEX.z += sin(TIME * 2.1+VERTEX.y*4.2+VERTEX.x)*weight*0.17;
		VERTEX.x += cos(TIME * 1.9+VERTEX.y*2.0)*weight*0.075;
	}
}
void fragment(){
	vec3 ink = COLOR.rgb;
	bool glass = distance(ink,vec3(0.188,0.22,0.267))<0.018;
	vec2 plane = sides.x > sides.z ? local.zy : local.xy;
	if(sides.y>max(sides.x,sides.z)) plane=local.xz;
	vec3 paint = texture(pigment,plane*0.61).rgb;
	float tone;
	if(ink.r>ink.g*1.22 && ink.b<0.43 && ink.g>0.09){
		float horizontal=texture(pigment,plane.yx*vec2(0.89,0.41)).r;
		tone = mix(paint.r,horizontal,sides.y>0.55 ? 0.92 : 0.22);
	} else if (ink.b>0.44 || ink.b>ink.g*0.92) {
		tone = paint.g;
	} else {
		tone = paint.b;
	}
	float stain=texture(pigment,plane*0.18).g;
	float patina=1.0 + ((tone-0.53)*0.61+(stain-0.52)*0.26)*detail;
	float footing = smoothstep(-0.14,0.57,local.y+0.24*(stain-0.6));
	ALBEDO = ink*patina*mix(vec3(0.64,0.64,0.53),vec3(1.),footing);
	ROUGHNESS = 0.94;
	if(glass){
		ALBEDO*=0.5;
		EMISSION=vec3(1.0,0.61,0.21)*darkness*(0.83+0.17*sin(local.x*6.1+local.y*4.1));
	}
	if (!FRONT_FACING) NORMAL=-NORMAL;
}
