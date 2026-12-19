// Cotangent frame for metre-projected UVs, including mirrored slopes.
vec3 relief_normal(vec3 n,vec3 pos,vec2 uv,vec3 sample_rgb,float strength){
	vec3 dx=dFdx(pos),dy=dFdy(pos);
	vec2 a=dFdx(uv),b=dFdy(uv);
	vec3 u=cross(dy,n),v=cross(n,dx);
	vec3 t=u*a.x+v*b.x;
	vec3 bit=u*a.y+v*b.y;
	float gain=inversesqrt(max(max(dot(t,t),dot(bit,bit)),1e-12));
	vec2 slope=sample_rgb.xy*2.0-1.0;
	return normalize(n+(t*slope.x+bit*slope.y)*gain*strength);
}
uniform bool relief = true;
uniform float damp = 0.0;
