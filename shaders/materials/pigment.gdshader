shader_type spatial;
render_mode cull_disabled;
#include "res://shaders/materials/relief.gdshaderinc"
uniform sampler2D layer0Diffuse : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D layer0arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer0nor_gl : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer1Diffuse : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D layer1arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer1nor_gl : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer2Diffuse : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D layer2arm : repeat_enable, filter_linear_mipmap;
uniform sampler2D layer2nor_gl : repeat_enable, filter_linear_mipmap;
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
	SPECULAR = 0.19;
	float near_mix = 1.0-smoothstep(27.0,76.0,-VERTEX.z);
	bool masonry = ink.r<0.81 && abs(ink.r-ink.g)<0.094 && abs(ink.g-ink.b)<0.12;
	bool timber = ink.r>ink.g*1.19 && ink.r<0.74 && ink.g>0.1 && ink.b<0.36;
	bool straw = sides.y>0.33 && ink.r>0.64 && ink.g>0.45 && ink.b<0.4 && ink.r>ink.g*1.18;
	vec2 uv = plane*(straw ? vec2(.45,-.52) : vec2(.32,-.32));
	if(straw) uv = vec2(local.z*.42,-local.y*.51);
	if(relief && near_mix>0.0 && (masonry || timber || straw) && !glass){
		vec3 dye; vec3 arm; vec3 bump;
		if(masonry){
			dye=texture(layer1Diffuse,uv).rgb;
			arm=texture(layer1arm,uv).rgb;
			bump=texture(layer1nor_gl,uv).rgb;
		}else if(straw){
			dye=texture(layer2Diffuse,uv).rgb;
			arm=texture(layer2arm,uv).rgb;
			bump=texture(layer2nor_gl,uv).rgb;
		}else{
			dye=texture(layer0Diffuse,uv).rgb;
			arm=texture(layer0arm,uv).rgb;
			bump=texture(layer0nor_gl,uv).rgb;
		}
		ALBEDO=mix(ALBEDO,ink*clamp(dye*2.07,vec3(.22),vec3(1.42))*mix(.64,1.,footing),.81*near_mix);
		AO=mix(1.,arm.r,near_mix);
		ROUGHNESS=mix(.94,clamp(arm.g,.56,.99),near_mix);
		NORMAL=relief_normal(NORMAL,VERTEX,uv,bump,near_mix*.81);
	}
	float wetness=damp*(.25+.75*sides.y);
	ROUGHNESS-=.25*wetness;
	ALBEDO*=1.-.24*wetness;
}
