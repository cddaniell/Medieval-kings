shader_type sky;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform float overcast = 0.;
uniform float sunlight = 1.0;
uniform float dusk = 0.0;
uniform vec3 sun_dir = vec3(0.3,0.7,-0.6);
uniform float detail = 1.;
void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y,0.,1.);
	vec3 zenith = mix(vec3(.18,.41,.64), vec3(.39,.36,.53),dusk);
	vec3 haze = mix(vec3(.98,.91,.74), vec3(1.,.57,.31),dusk);
	vec3 day = mix(haze, zenith, pow(h,0.41));
	vec3 night = mix(vec3(.17,.21,.31),vec3(.02,.043,.123),pow(h,.4));
	vec3 col = mix(night,day,sunlight);
	float radiance = max(dot(d,sun_dir),0.);
	col+=vec3(1.,.78,.4)*sunlight*(smoothstep(.99925,.9997,radiance)+pow(radiance,14.)*.32);
	vec3 moon=normalize(vec3(.34,.43,-1.));
	float lunar = max(0.,dot(d,moon));
	vec2 sheet=d.xz/(0.07+h)*.175;
	col+=vec3(.76,.84,1.)*(smoothstep(.9983,.99865,lunar)+pow(lunar,34.)*.28)*(1.-sunlight);
	vec2 stars = vec2(atan(d.x,d.z), asin(h)) * vec2(.95493,.98);
	col += textureLod(noise_map,stars,0.).b * 2.4 * (1.-sunlight)*smoothstep(.1,.32,h);
	vec2 uv=sheet*0.6+vec2(TIME*.0014,0.);
	float cloud=texture(noise_map,uv).r;
	cloud+=texture(noise_map,uv*1.83 + vec2(TIME*.0007,.04)).g*.30;
	cloud+=detail*(texture(noise_map,uv*5.2).g-.5)*.12;
	float contour = smoothstep(.67,.83,cloud);
	vec3 shadow=mix(vec3(.105,.15,.25),mix(vec3(.69,.77,.81),vec3(.59,.41,.42),dusk),sunlight);
	vec3 edge=mix(vec3(.25,.31,.41),mix(vec3(1.,.992,.92),vec3(1.,.79,.57),dusk),sunlight);
	col = mix(col,mix(edge,shadow,smoothstep(.75,1.22,cloud)),contour*smoothstep(.005,.24,h));
	// Layered silhouettes beyond the playable valley, respecting distant haze.
	float line=atan(d.x,d.z)/6.2831853;
	for(int i=0;i<3;i++){
		float k=float(i);
		vec2 a=vec2(line*4.,.2+k*.27);
		float ridge=.064-.026*k+.16*textureLod(noise_map,a,0.).r;
		ridge+=textureLod(noise_map,a*4.0,0.).g*.032;
		vec3 blue=mix(vec3(.68,.75,.77),vec3(.34,.46,.47),k*.46);
		blue=mix(blue,vec3(.81,.55,.40),dusk*.39);
		blue=mix(vec3(.13,.18,.27)-k*.027,blue,sunlight);
		col=mix(col,blue+(.033*(ridge-d.y)),1.-smoothstep(ridge-.001,ridge+.001,d.y));
	}
	vec3 raincloud=mix(vec3(.07,.09,.14),vec3(.47,.535,.59),sunlight)*(.74+.35*cloud);
	COLOR=mix(col,raincloud,overcast*.89);
}
