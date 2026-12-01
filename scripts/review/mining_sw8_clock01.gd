extends RefCounted
## Presentation clock only. Native mining action keeps its own five-key event clock.
const STARTS_MS := [0,60,150,190,230,330,370,400]
const DURATION_MS := 475
const CONTACT_MS := 190
const CONTACT_SOURCE_KEY := 3
static func key_for_elapsed(seconds: float) -> int:
	if not is_finite(seconds) or seconds<0.0 or seconds>0.475:return -1
	var index:=0
	for candidate: int in range(1,8):
		if seconds+0.000000001>=float(STARTS_MS[candidate])/1000.0:index=candidate
	return index
