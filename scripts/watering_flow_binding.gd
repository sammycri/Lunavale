extends RefCounted
## Production PRESENTATION binding only: no actor/target/occupant/Game/camera query.
## Keep the accepted source Q25 pose untouched; only the flow endpoint is copied.
const Grid=preload("res://scripts/world_grid.gd")
static func bind(captured: Dictionary,prepared: Dictionary,redirect_flow: bool=false) -> Dictionary:
	if not captured.get("cell") is Vector2i or not captured.get("work_point") is Vector2 or not Vector2(captured.work_point).is_finite():return {"valid":false,"reason_code":"invalid_captured_flow_values"}
	if not prepared.get("valid",false) or not prepared.get("contact_expected") is Vector2 or not Vector2(prepared.contact_expected).is_finite():return {"valid":false,"reason_code":"invalid_source_flow_pose"}
	var cell: Vector2i=captured.cell
	var area: Rect2=Grid.rect(cell)
	if not area.has_area():return {"valid":false,"reason_code":"invalid_captured_cell"}
	var original: Vector2=captured.work_point
	var low: Vector2=area.position+Vector2.ONE
	var high: Vector2=area.end-Vector2.ONE
	var world_landing: Vector2=Vector2(clampf(original.x,low.x,high.x),clampf(original.y,low.y,high.y))
	var delta: Vector2=world_landing-original
	var source_expected: Vector2=prepared.contact_expected
	# Source coordinates already share the hero's current render frame. Applying
	# the frozen WORLD delta here retains that same frame. Zero stays literal.
	# A cardinal pose can be used with a diagonal aim. Its spout stays attached
	# to the can, and the stream still reaches the actual watered cell.
	var projected: Vector2=source_expected
	if redirect_flow:
		projected = world_landing
	elif delta != Vector2.ZERO:
		projected += delta
	var flow_pose: Dictionary=prepared.duplicate(true)
	flow_pose["contact_expected"]=projected
	return {"valid":true,"reason_code":"","captured_target_cell":cell,"captured_work_point":original,"source_contact_expected":source_expected,"source_contact_cell":Grid.cell_at(source_expected),"flow_landing_world":world_landing,"flow_landing_cell":Grid.cell_at(world_landing),"flow_landing_projected":projected,"flow_visual_delta":delta,"zero_delta":delta==Vector2.ZERO,"flow_pose":flow_pose,"presentation_only":true,"occupant_or_alpha_consulted":false,"native_authority_changed":false}
