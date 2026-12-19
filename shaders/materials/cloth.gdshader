shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D weave: filter_linear_mipmap, repeat_enable;
uniform bool textile = true;
uniform float coverage = 1.0;
uniform vec3 tint = vec3(1.0);
varying vec3 paint;
void vertex(){
	// Blender writes linear vertex colors. Compatibility lights in display space.
	paint = pow(COLOR.rgb,vec3(0.454545));
	if(textile){
		float dye = smoothstep(0.63,0.8,VERTEX.y)*(1.0-smoothstep(1.39,1.49,VERTEX.y));
		paint *= mix(vec3(1.0),tint,dye);
		paint *= mix(vec3(0.78,0.71,0.63),vec3(1.),smoothstep(.05,.36,VERTEX.y));
	}
}
void fragment(){
	// Screen-space coverage only inside the camera clearance volume.
	float weight = min(coverage, smoothstep(0.46,0.90,-VERTEX.z));
	if (weight<0.999 && weight<=fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(0.06711,0.00584))))) discard;
	float threads = textile ? (texture(weave,UV*1.7).r-.56)*0.63 : 0.0;
	float edge = pow(1.0-abs(dot(NORMAL,VIEW)),3.0);
	float metal = step(7.0,UV.x);
	ALBEDO = paint*(1.0+threads*(1.0-metal));
	ROUGHNESS = mix(0.94,0.32,metal);
	METALLIC = metal*0.52;
	SPECULAR = mix(0.08,0.67,metal);
	EMISSION = paint*(0.078+0.15*edge);
}
