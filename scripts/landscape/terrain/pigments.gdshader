shader_type canvas_item;

// The source has 192 units of painted continuation on every side. Beyond
// that, repeat the distant fringe only, keeping the playable painting unique.
uniform sampler2D field : filter_nearest, repeat_disable;
uniform sampler2D paints : source_color, filter_nearest, repeat_disable;
uniform int season = 0;
uniform int bleed = 192;
#include "res://scripts/landscape/terrain/water.gdshaderinc"
#include "res://scripts/landscape/terrain/seasons.gdshaderinc"
varying vec2 ground_point;

void vertex() {
	ground_point=VERTEX;
}

int clip_edge(int i, int count) {
	if (i < 0) {
		return bleed - 1 - ((-i - 1) % bleed);
	}
	if (i >= count) {
		return count - bleed + ((i - count) % bleed);
	}
	return i;
}

void fragment() {
	ivec2 cell=ivec2(floor(ground_point))+ivec2(bleed);
	ivec2 dimensions=textureSize(field,0);
	ivec2 sample_at=ivec2(clip_edge(cell.x,dimensions.x),clip_edge(cell.y,dimensions.y));
	int pigment=int(0.5+255.0*texelFetch(field,sample_at,0).r);
	vec4 paint=texelFetch(paints,ivec2(pigment,season),0);
	if (has_water && pigment>=176 && pigment<=207) {
		vec2 coord=(vec2(sample_at)+vec2(.5))/vec2(dimensions);
		vec4 properties=texture(climate,coord);
		paint.rgb=water(paint.rgb,ground_point,properties);
	} else if (seasonal_marks) {
		paint.rgb=yearly(paint.rgb,sample_at,dimensions,ground_point);
	}
	COLOR*=paint;
}
