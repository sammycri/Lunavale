shader_type canvas_item;
// The relief is clipped against the same authored climate channels as
// the painted terrain. No CPU image copies and no full viewport pass.
uniform sampler2D weather_field : filter_linear, repeat_disable;
uniform sampler2D surface : filter_nearest, repeat_disable;
uniform bool wet=false;
uniform bool water=false;
uniform float bleed=192.;
varying vec2 point;
void vertex(){point=VERTEX;}
void fragment(){
	ivec2 cell=ivec2(floor(point)+vec2(bleed));
	vec2 uv=(vec2(cell)+.5)/vec2(textureSize(surface,0));
	vec2 soil=texture(weather_field,uv).rg;
	float wetness=.38*smoothstep(.39,.54,soil.g)+.62*smoothstep(.49,.62,soil.g);
	float mask=wet?wetness:smoothstep(.43,.52,soil.r);
	if (water) {
		int p=int(.5+255.*texelFetch(surface,cell,0).r);
		if(p>=176 && p<=207)mask=0.;
	}
	COLOR.a*=mask;
}
