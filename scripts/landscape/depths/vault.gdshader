shader_type canvas_item;
render_mode unshaded;
uniform sampler2D mural : filter_nearest, repeat_disable;
uniform sampler2D paints : filter_nearest, repeat_disable;
uniform float seconds;
uniform float motion = 1.0;
uniform float restored;
uniform int place;
uniform float low;
uniform float aperture;
varying vec2 where;

void vertex() { where = VERTEX; }

float moss_dust(vec2 p, float age) {
	// Sparse pollen rises only in the leaf wells. No system of scene nodes.
	vec2 cell=floor(p/vec2(77.,67.));
	float seed=mod(dot(cell,vec2(17.,29.)),41.);
	float t=fract(age*0.081+seed*.024);
	vec2 pt=floor(vec2(33.+19.*sin(t*4.5+seed),60.-t*48.));
	vec2 delta=mod(p,vec2(77.,67.))-pt;
	return step(length(delta),1.2)*smoothstep(.06,.39,t)*(1.-smoothstep(.58,.88,t));
}
// Draw the wet facing down to the moving waterline. A closed quay's
// floor and the southern staircase do not move with the tide.
float visible_bank(vec2 p, float l, float r, float sill){
	float x=smoothstep(l-8.,l+6.,p.x)*(1.-smoothstep(r-5.,r+9.,p.x));
	float d=p.y-sill;
	return x*smoothstep(0.,87.,d)*(1.-smoothstep(88.,153.,d));
}
vec4 pigment(vec2 uv) {
	vec2 code=round(texture(mural,uv).rg*255.);
	float row=mod(code.y,2.);
	vec2 at=(vec2(code.x,row)+vec2(.5))/vec2(256.,2.);
	return vec4(texture(paints,at).rgb,(code.y-row)/255.);
}
void fragment(){
	vec2 texel = 1./vec2(1152.,832.);
	vec2 p = floor(where);
	vec2 uv = (p + 64.5)*texel;
	if(place==0 && low>.001){
		float bank=visible_bank(p,124.,163.,577.)+visible_bank(p,286.,358.,577.);
		bank+=visible_bank(p,475.,645.,448.)+visible_bank(p,766.,966.,512.);
		uv.y-=round(low*25.*bank)*texel.y;
	}
	vec4 sample0 = pigment(uv);
	float layer = floor(sample0.a*255.+.5);
	vec3 ink = sample0.rgb;
	float t=seconds;
	float fade=min(min(p.x+64.,1088.-p.x),min(p.y+64.,768.-p.y));
	float moving=motion*smoothstep(8.,60.,fade);
	if(layer==48. && moving>0.){
		if(place==0){
			vec2 band=floor(p/vec2(23.,3.));
			float wave=sin(p.y*.25 - .87*t + .7*sin(p.x*.066))+.54*sin(dot(band,vec2(.27,1.92))+1.07*t);
			vec2 current = vec2(round(wave*1.7), round(.69*sin(p.y*.18+t*.78)));
			vec4 water = pigment(uv+current*texel);
			if (abs(water.a-sample0.a)<.02){ink=mix(ink,water.rgb,moving*.79);}
			float crest=smoothstep(1.25,1.48,wave)*smoothstep(.18,.46,ink.g);
			ink+=moving*crest*vec3(.082,.128,.110);
		} else if(place==1){
			float wind=sin(p.y*.04+p.x*.016-t*.81);
			vec4 bud=pigment(uv+vec2(round(wind*.82),0.)*texel);
			if(abs(bud.a-sample0.a)<.02){ink=mix(ink,bud.rgb,.54*moving);}
			ink+=moss_dust(p,t)*vec3(.66,.60,.31)*moving;
		} else {
			float ribbon=sin((p.y+.27*p.x)*.04+.64*sin(p.x*.013+t*.2)+t*.54);
			ink+=smoothstep(.12,.40,ink.b)*vec3(.021,.026,.053)*ribbon*moving;
		}
	}
	if (place==0) {
		if(layer==48.) {ink=mix(ink,ink*vec3(.69,.85,.93),low);}
		if(layer==72.) {
			float drops=sin(floor(p.x*.5)*7.+p.y*.34 -t*6.15);
			ink+=vec3(.13,.21,.16)*drops*moving*smoothstep(.35,.74,ink.g);
		}
	}
	if (place==1){
		float sun=sin(p.x*.021-p.y*.034+.8*sin(p.y*.035)+t*.39*moving);
		ink+=moving*smoothstep(.4,1.,sun)*vec3(.047,.046,.014);
		// The portable reflector's cone stops at the bridge's near lip.
		vec2 a=p-vec2(759.,365.);
		float d=dot(a,vec2(-.982,-.192));
		float w=abs(dot(a,vec2(-.192,.982)));
		float cone=smoothstep(0.,24.,d)*(1.-smoothstep(200.,288.,d));
		float width=12.+max(0.,d)*.20;
		cone*=1.-smoothstep(width*.18,width,w);
		ink+=aperture*cone*vec3(.29,.27,.097);
	}
	if(layer>=160.){
		float lantern = (layer-160.)/80.;
		float flame = sin(t*2.71+.3*p.x)*.50 + .24*sin(t*6.82+p.y*.07);
		ink+=moving*lantern*lantern*flame*vec3(.125,.064,.019);
	}
	vec2 center=place==0 ? vec2(863.,255.) : place==1 ? vec2(512.,178.) : vec2(512.,202.);
	float warmth=restored*(1.-smoothstep(7.,116.,length((center-p)*vec2(.92,1.05))));
	ink+=warmth*(place==2? vec3(.18,.092,.19) : vec3(.14,.16,.084));
	COLOR=vec4(ink,1.);
}
