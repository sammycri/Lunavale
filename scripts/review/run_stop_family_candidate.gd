extends RefCounted
## Explicit unpublished rehearsal only. No normal pointer, Main or save changes.
## Clip status="approved" here tests the STANDARD controller's default false;
## it is proposed metadata in the frozen candidate, not publication authority.
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Transitions=preload("res://scripts/actor_transitions.gd")
const MANIFEST="res://assets/art/motion_v5/run_stop_family_review01/catalog_candidate01.json"
const MANIFEST_SHA="0b7ed20523e57fa0b4f603c17d4e83eed26e0175cb5bf7958192f67cbafbbb61"

static func prepare(normal_actor: Dictionary) -> Dictionary:
	# All file/identity/coverage checks precede any catalog mutation.
	if FileAccess.get_sha256(MANIFEST)!=MANIFEST_SHA:return _invalid("candidate_manifest_changed")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not raw is Dictionary:return _invalid("candidate_manifest_invalid")
	var manifest: Dictionary=raw
	var identity: Dictionary=manifest.run_stop_family_candidate
	if identity.publication!=false or identity.entry_count!=64:return _invalid("candidate_scope_changed")
	for path: String in manifest.source_hashes:
		if FileAccess.get_sha256(path)!=manifest.source_hashes[path]:return _invalid("source_changed:"+path)
	var production: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Motion.PRODUCTION_PATH))
	if manifest.actors.hero.states.dash!=production.actors.hero.states.dash or manifest.actors.hero.states.run!=production.actors.hero.states.run:return _invalid("production_motion_changed")
	var actor: Dictionary=normal_actor.duplicate(true)
	if not actor.get("states") is Dictionary:return _invalid("missing_normal_actor")
	var baseline_states: Dictionary=normal_actor.states
	# Caller must provide an ordinary base; never silently replace another test.
	for state: String in baseline_states:
		for direction: String in baseline_states[state]:
			var transition_entry: Variant=baseline_states[state][direction].get("transition_from",{})
			if transition_entry is Dictionary and transition_entry.get("state","")=="run":return _invalid("base_already_has_run_transition")
	var identities: Dictionary={}
	var source_pins: Dictionary={}
	for entry: Dictionary in identity.source_entries:
		var key: String=str(entry.key)
		var direction: String=str(entry.direction)
		var source:=int(entry.source)
		var id: String=direction+":"+str(source)
		if direction not in Motion.DIRECTIONS or source<0 or source>7 or identities.has(id) or baseline_states.has(key):return _invalid("duplicate_or_invalid_identity")
		if FileAccess.get_sha256(str(entry.path))!=entry.sha256:return _invalid("candidate_source_changed")
		var original: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(str(entry.path)))
		var expected: Dictionary=original.clip.duplicate(true)
		expected.transition_from={"state":"run","frames":[entry.source]}
		expected.duration_seconds=original.duration_seconds
		expected.review_status="approved"
		var proposed: Dictionary=manifest.actors.hero.states[key][direction]
		if proposed!=expected:return _invalid("clip_differs_from_reviewed_source")
		actor.states[key]={direction:proposed.duplicate(true)}
		identities[id]=true;source_pins[str(entry.path)]=str(entry.sha256)
	if identities.size()!=64:return _invalid("incomplete_identity_set")
	var selections: Array[Dictionary]=[]
	for entry: Dictionary in identity.source_entries:
		# No allow_pending argument and no motion_transition_preview flag.
		var choice: Dictionary=Transitions.choose(actor,"run",str(entry.direction),int(entry.source))
		if not choice.available or choice.state!=entry.key:return _invalid("standard_controller_rejected_identity:"+str(entry.key))
		selections.append(choice)
	for state: String in baseline_states:
		if actor.states[state]!=baseline_states[state]:return _invalid("base_state_changed")
	return {"valid":true,"reason_code":"","review_only":true,"publication":false,"actor":actor,"selections":selections,"coverage":64,"candidate_sha256":MANIFEST_SHA,"source_pins":source_pins,"standard_allow_pending":false}

static func install() -> Dictionary:
	# Explicit test ownership: start from normal and restore with reload().
	# Never called by any production loader. Main stays at its default false.
	Motion.reload()
	var baseline: Dictionary=Motion.visual("hero").duplicate(true)
	var prepared: Dictionary=prepare(baseline)
	if not prepared.valid:return prepared
	Motion._merge_overlay(MANIFEST)
	if Motion.visual("hero")!=prepared.actor:
		Motion.reload()
		return _invalid("installed_catalog_differs")
	return {"valid":true,"reason_code":"","review_only":true,"publication":false,"coverage":64,"candidate_sha256":MANIFEST_SHA,"standard_allow_pending":false,"selections":prepared.selections,"normal_pointer":Motion.PRODUCTION_PATH,"restore_required":true}

static func restore() -> void:
	Motion.reload()

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason,"review_only":true,"publication":false}
