shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
void fragment() {
	vec2 p = UV*2.0-1.0;
	float shade = max(0.0, 1.0-dot(p,p));
	ALBEDO = vec3(0.111,0.064,0.047);
	ALPHA = shade*shade*0.47;
}
