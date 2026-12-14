shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D weave: filter_linear_mipmap, repeat_enable;
uniform bool textile = true;
uniform float coverage = 1.0;
varying vec3 paint;
void vertex(){
	// Blender writes linear vertex colors. Compatibility lights in display space.
	paint = pow(COLOR.rgb,vec3(0.454545));
}
void fragment(){
	// Screen-space coverage only inside the camera clearance volume.
	float weight = min(coverage, smoothstep(0.46,0.90,-VERTEX.z));
	if (weight<0.999 && weight<=fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(0.06711,0.00584))))) discard;
	float threads = textile ? (texture(weave,UV*1.7).r-.56)*0.63 : 0.0;
	float edge = pow(1.0-abs(dot(NORMAL,VIEW)),3.0);
	ALBEDO = paint*(1.0+threads);
	ROUGHNESS = 0.95;
	EMISSION = paint*(0.078+0.15*edge);
}
