shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
varying vec4 pigment;

void vertex() {
	pigment = COLOR;
}

void fragment() {
	// Preserve the apportionment in the three channels independently of
	// the color of the source sprite. The silhouette's alpha is coverage.
	vec4 stamp = texture(TEXTURE, UV);
	bool atlas = pigment.r > .45 && pigment.r < .55;
	float coverage = atlas ? stamp.r : stamp.a;
	vec3 channel = atlas ? vec3(1.0,0.0,0.0) : pigment.rgb;
	// Paint A first with openings in the canopy. All further draws
	// have zero opacity and add to R, G or B independently.
	float weight = pigment.a * coverage;
	float slit = 1.0-max(channel.r,max(channel.g,channel.b));
	COLOR = vec4(channel * weight, slit * weight);
}
