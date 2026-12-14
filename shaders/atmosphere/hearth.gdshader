shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D plume: repeat_enable,filter_linear_mipmap;
uniform bool fire = false;
varying float seed;
void vertex(){
	seed=MODEL_MATRIX[3].x;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(0.,1.,0.,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
	float up = 1.-UV.y;
	float t = TIME*(fire? 0.87 : 0.19)+seed;
	float f = texture(plume,vec2(UV.x*.49,UV.y*.33+t)).r;
	float x = abs(UV.x-0.5+0.04*sin(up*13.+t*6.)+0.18*(f-.54)-(fire?0.:up*.22));
	float width = fire ? (0.34-up*.31) : (0.057+up*.24);
	float shape=1.-smoothstep(.001,width,x);
	float a = (1.-smoothstep(0.16,1.,up))*shape;
	if(fire){
		ALBEDO = mix(vec3(1.,.23,.03),vec3(1.,.91,.38),a);
		ALPHA = smoothstep(0.21,0.54,a*(0.68+f));
	}else{
		ALBEDO = mix(vec3(.54,.53,.52),vec3(.93,.89,.81),f);
		ALPHA = a*(0.16+0.39*f)*smoothstep(0.,.094,up);
	}
}
