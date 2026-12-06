// Calendar-dependent features. Tiny flower/leaf sketches live in a
// shared atlas. The map stores only one 8-bit selector per 8x8 patch.
uniform bool seasonal_marks=false;
uniform float snowfall=0.;
uniform sampler2D traces : filter_nearest, repeat_disable;
uniform sampler2D notebook : source_color, filter_nearest, repeat_disable;

vec3 snowbank(vec3 base, float drift, float tone, ivec2 pix) {
	// Exposed, icy floor along the path, a blue lip, then the bank.
	float x=drift+(tone-.62)*.072+snowfall*.022;
	float depth=smoothstep(.414,.49,x);
	float lift=smoothstep(.40,.94,x);
	float rim=smoothstep(.374,.419,x)*(1.-smoothstep(.418,.446,x));
	// Shallow stepped washes keep a crystalline edge and leave headroom
	// for the bright spots from the overhead lighting layer.
	lift=floor(lift*12.)/12.;
	vec3 shadow=vec3(.50,.57,.68);
	vec3 pearl=vec3(.77,.79,.81);
	vec3 snow=mix(shadow,pearl,.32+.66*lift);
	snow+=vec3(.23,.22,.21)*(tone-.59);
	base=mix(base,vec3(.48,.53,.65),.36*rim);
	if (textureSize(notebook,0).y>32 && depth>.45) {
		ivec2 etched=ivec2((pix.x+19*(pix.y/96))%256,32+pix.y%96);
		vec4 speck=texelFetch(notebook,etched,0);
		snow=mix(snow,speck.rgb,speck.a);
	}
	return mix(base,snow,depth*.89);
}

vec3 soaked(vec3 base, float hollow, float tone, vec2 point) {
	// Water gathers unevenly; most patches remain damp, with a few
	// shallow puddles where a broken sky reflection becomes visible.
	float soaked_amount=smoothstep(.19,.57,hollow);
	float pool=smoothstep(.55,.66,hollow);
	base*=mix(vec3(.97,.97,.98),vec3(.79,.84,.90),soaked_amount*rain);
	if (pool>.025) {
		float wave=.5+.5*sin(point.y*.72+point.x*.077+hollow*9.0-seconds*.39*motion);
		float reflected=smoothstep(.67,.97,wave)*.21;
		vec3 sky=vec3(.57,.68,.76)+reflected;
		float glints=rings(point,seconds*motion);
		base=mix(base,sky,(.48+.28*reflected)*rain*pool);
		base+=vec3(.31,.29,.22)*pool*glints*rain*motion;
	}
	return base;
}

vec3 yearly(vec3 base, ivec2 coord, ivec2 dimensions, vec2 point) {
	if (season==3 || rain>.0001) {
		vec2 uv=(vec2(coord)+.5)/vec2(dimensions);
		vec2 soil=texture(climate,uv).rg;
		float level=dot(base,vec3(.25,.60,.15));
		if (season==3) return snowbank(base,soil.r,level,coord);
		if (rain>.0001) base=soaked(base,soil.g,level,point);
	}
	int tile=int(.5+255.*texelFetch(traces,coord/8,0).r);
	if (tile>0 && (season==2 || tile>12)) {
		ivec2 source=ivec2(tile*8,season*8)+coord%ivec2(8);
		vec4 drawing=texelFetch(notebook,source,0);
		base=mix(base,drawing.rgb,drawing.a);
	}
	return base;
}
