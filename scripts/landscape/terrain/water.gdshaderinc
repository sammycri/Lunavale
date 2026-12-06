// Water extends across one polygon, in world space. Short marks move
// through a broader moving field. A quiet pier shadow and a broad track
// of light come from the painting. Four source pixels per depth sample.
uniform sampler2D waves : filter_linear, repeat_enable;
uniform sampler2D climate : filter_linear, repeat_disable;
uniform bool has_water = false;
uniform bool marsh = false;
uniform float seconds = 0.0;
uniform float daylight = 1.0;
uniform vec3 foot=vec3(-5000.,0.,-12.);
uniform vec3 foot_prior=vec3(-5000.,0.,-12.);
uniform vec2 lamp_at=vec2(-2048.0,0.0);
uniform float lamp_glow=0.;
uniform float sundown = 0.0;
uniform float wind = 0.0;
uniform float rain = 0.0;
uniform float motion = 1.0;

float droplet_seed(vec2 cell) {
	vec3 h=fract(vec3(cell.x,cell.y,cell.x+cell.y)*vec3(0.1282,0.1324,0.095));
	h+=dot(h,h.zxy+14.14);
	return fract(h.x*h.y+h.z*h.x);
}

float rings(vec2 point, float t) {
	// One changing drop in each stretched patch. The distribution leaves
	// different intervals of quiet across the patch boundaries.
	vec2 scale=vec2(33.0,21.0);
	point.x+=floor(point.y/scale.y)*11.0;
	vec2 cell=floor(point/scale);
	float initial=droplet_seed(cell);
	float time=t*(0.52+0.36*initial)+initial;
	float cycle=floor(time);
	float seed=droplet_seed(cell+vec2(cycle*0.79,cycle));
	vec2 impact=vec2(seed,droplet_seed(cell+seed*0.23));
	impact=vec2(7.,4.)+impact*vec2(19.,12.);
	vec2 offset=point-cell*scale-impact;
	float d=length(offset*vec2(1.,1.72));
	float life=fract(time)*1.54;
	float wave=1.-smoothstep(0.42,1.56,abs(d-(life*5.6+0.55)));
	float glow=(1.-smoothstep(.28,1.0,life))*(0.36+.51*seed);
	return wave*glow;
}

float step_wave(vec2 point,vec3 landing) {
	float age=seconds-landing.z;
	if (age<0.0 || age>.68) return 0.0;
	ivec2 cell=ivec2(floor(landing.xy))+ivec2(bleed);
	int pigment=int(0.5+255.0*texelFetch(field,cell,0).r);
	if (pigment<176 || pigment>207) return 0.;
	vec2 spot=point-landing.xy;
	float dist=length(spot*vec2(1.,1.85));
	float radius=1.+33.*age;
	float f=1.-smoothstep(.42,2.25,abs(dist-radius));
	return (.85*f+.10*(1.-smoothstep(.0,3.3,abs(dist-radius-3.7))))*(1.-smoothstep(.17,.68,age));
}

vec3 water(vec3 base, vec2 point, vec4 masks) {
	float depth=masks.b*255.0;
	float sky=masks.a;
	float t=seconds*(marsh?0.73:1.06)*(1.0+0.86*wind)*motion;
	vec2 p=floor(point)+vec2(.5);
	vec4 a=texture(waves,(p+vec2(t*3.3,t*1.05))/256.);
	vec4 b=texture(waves,(p*vec2(.82,1.21)+vec2(-t*2.7,t*1.8)+vec2(43.,128.))/256.);
	vec4 q=texture(waves,(p*vec2(1.31,1.02)+vec2(-t*1.8,-t*.78))/256.);
	// Crest and trough color. Long, overlapping strokes appear at the
	// edges of a reflection as shorter strokes cross the same strip.
	float bright=smoothstep(.075,.69,a.r)*(.09+.35*sky);
	float sparkle=smoothstep(.27,.71,a.r*(.60+.79*b.g))*sky;
	float fine=smoothstep(.20,.65,q.r)*(.028+.054*b.g);
	float far=clamp(bright+sparkle*.74+fine,0.,.98);
	far*=.62+.38*motion;
	vec3 sun=mix(vec3(.92,.99,.88),vec3(1.,.94,.64),marsh?.74:.07);
	sun=mix(sun,vec3(1.,.77,.48),sundown*.76);
	vec3 spec=mix(vec3(.64,.79,.86),sun,daylight);
	base+=(q.b-.5)*vec3(.042,.058,.066);
	base=mix(base,spec,far*(1.-rain*.36)*(.57+.43*daylight));
	if (marsh && masks.g>.77) {
		// The traversable flats beneath the cypress groves have more
		// silt than the open lake. Each footfall disturbs only a pool.
		base=mix(base,vec3(.29,.42,.35),.47);
		float walking=0.;
		if (abs(point.x-foot.x)<26.) walking=step_wave(point,foot);
		if (abs(point.x-foot_prior.x)<26.) walking+=step_wave(point,foot_prior);
		base=mix(base,vec3(.80,.85,.66),walking*.72*motion);
	}
	if (depth<13.0 && masks.g<.77) {
		// Wavelets run up and back below the wet sand before breaking.
		float phase=t*2.02+p.x*.024+p.y*.039;
		float swell=sin(phase+a.a*3.5);
		float lip=1.0-smoothstep(.26,1.33,abs(depth-(3.1+1.62*swell+1.93*(q.g-.5))));
		float next=1.0-smoothstep(.19,1.01,abs(depth-(7.6+swell*1.41)));
		float froth=(lip*.88+next*.16)*smoothstep(.35,.64,b.a);
		if (marsh) froth*=.29;
		base=mix(base,mix(sun,vec3(.93,.96,.86),.38),froth*.91);
	}
	vec2 distance_from_wick=point-lamp_at;
	if (lamp_glow>0.001 && distance_from_wick.y>0. && distance_from_wick.y<175.
			&& abs(distance_from_wick.x)<85.) {
		float height=distance_from_wick.y;
		float radius=6.+.14*height;
		float sway=(b.g-.5)*(8.+height*.23);
		if (marsh) sway-=.31*height;
		float width=pow(max(0.,1.-abs(distance_from_wick.x+sway)/radius),.66);
		float band=width*(1.-smoothstep(30.,173.,height));
		float spark=smoothstep(.17,.73,q.r*.92+b.r*.75+a.r*.54);
		float streak=smoothstep(.48,.69,q.b*.54+a.g*.46);
		vec3 honey=vec3(1.0,.43,.09);
		base=mix(base,vec3(.49,.31,.18),band*.29*lamp_glow);
		base+=honey*(.19+.75*spark+.75*streak)*band*lamp_glow;
	}
	if (rain>.01) {
		float ring=rings(p,seconds*motion);
		base=mix(base,vec3(.80,.88,.88),ring*rain*(.25+.75*motion));
	}
	return base;
}
