class_name ValeVisualSpace
extends RefCounted
## Shared candidate selected by the BL-013 scale comparison; integration review
## still must pass before production expands. Source pixels are minified once
## by a common47/56 ratio; this is not a native1:1 artwork claim.
const PROFILE_ID := "lv47-pixel-camera1"
const HERO_SOURCE_HEIGHT := 56.0
const HERO_HEIGHT := 47.0
const WORLD_SCALE := HERO_HEIGHT/HERO_SOURCE_HEIGHT
const OCCLUSION_ALPHA := 0.28
