extends SceneTree
## Pure contracts only. No Game, actor, personal save or pixel-generation access.
## Controller behavior and visual contact still require integration/GPU review.
const Actions = preload("res://scripts/action_definitions.gd")
var checks := 0
var failures: Array[String]=[]

func _initialize() -> void:
	_test_definitions()
	_test_timing()
	_test_snapshots_and_new_gear()
	_test_invalid_inputs()
	if failures.is_empty():
		print("PASS: %d action-contract checks; pure definitions, no artistic approval."%checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		quit(1)

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _test_definitions() -> void:
	_check(Actions.ids().size()==8,"Eight semantic timelines, including sowing at contact")
	var expected: Dictionary={"hoe":[0.42,0.21,3.0],"seed":[0.32,0.16,3.0],"pickaxe":[0.42,0.21,4.0],"sword":[0.34,0.12,5.0],"watering":[0.42,0.21,3.0],"rod":[0.48,-1.0,3.0],"net":[0.32,0.16,3.0],"dash":[0.30,-1.0,9.0]}
	for id: String in expected:
		var action: Dictionary=Actions.definition(id)
		_check(not action.is_empty() and action.id==id and action.family==id,id+": explicit identity")
		_check(is_equal_approx(action.duration,expected[id][0]) and is_equal_approx(action.contact_time,expected[id][1]),id+": accepted duration/contact")
		_check(is_equal_approx(action.energy_cost,expected[id][2]),id+": existing energy balance")
		_check(action.body_height==47.0 and action.lock_duration>=action.duration,id+": preserves current body scale and recovery lock")
		_check(action.policy.map_change=="cancel" and action.policy.title_change=="cancel" and action.policy.death=="cancel",id+": explicit cancellation")
		_check(action.policy.slot_change=="next_action" and action.policy.tier_change=="next_action",id+": active identity is stable")
		_check(Actions.definition("hero_"+id)==action,id+": compatibility alias")
		_check(Actions.duration(id)==action.duration and Actions.duration("hero_"+id)==action.duration,id+": allocation-free duration getter")
		_check(Actions.lock_duration(id)==action.lock_duration and Actions.lock_duration("hero_"+id)==action.lock_duration,id+": allocation-free lock getter")
	_check(Actions.definition("pickaxe").contact_marker=="mineral_tile" and Actions.definition("pickaxe").target_kind=="resource_cell","Mining effects address a whole cell; visual head intersection is presentation")
	_check(Actions.definition("rod").reward_gate=="fresh_press_during_bite" and Actions.definition("rod").completion=="fishing_session","Cast clock cannot grant fish")
	_check(Actions.definition("rod").policy.pause=="cancel","Existing fishing Escape policy is explicit")
	var dash: Dictionary=Actions.definition("dash")
	_check(is_equal_approx(dash.movement_duration*dash.movement_speed,100.8),"Dash displacement contract is preserved")
	_check(Actions.definition("net").lock_duration==0.36,"Net recovery keeps existing .36s action lock")
	_check(Actions.definition("net").movement_lock_duration==0.32,"Net action recovery and movement lock are distinct")
	_check(Actions.definition("dash").movement_lock_duration==0.24,"Dash movement duration remains distinct from visual recovery")
	_check(Actions.definition("net").charge=="contact_on_success" and Actions.definition("net").energy_when=="contact_on_success","Net only charges after a valid, successful capture transaction")
	for id: String in ["hoe","seed","pickaxe","watering"]:
		_check(Actions.definition(id).energy_when=="contact",id+": valid transaction charges at contact")
	for id: String in ["sword","rod","dash"]:
		_check(Actions.definition(id).energy_when=="start",id+": normal domain retains start cost; dry empty-rod timeline is a separate no-session controller path")

func _test_timing() -> void:
	for id: String in Actions.ids():
		var action: Dictionary=Actions.definition(id)
		var contact: float=Actions.contact_time(id)
		_check(is_zero_approx(Actions.body_phase(id,0)),id+": begins at first pose")
		_check(is_equal_approx(Actions.body_phase(id,100),action.body_end_phase),id+": ends at intended held/final pose")
		if contact>=0:
			_check(is_equal_approx(Actions.body_phase(id,contact),0.5),id+": semantic contact maps to authored contact phase")
			_check(not Actions.crossed_contact(id,0,contact-0.000001),id+": no early effect")
			_check(Actions.crossed_contact(id,0,contact),id+": exact boundary crosses once")
			_check(not Actions.crossed_contact(id,contact,contact+0.01),id+": boundary cannot be replayed")
		for fps: int in [30,60,144]:
			var elapsed:=0.0
			var contacts:=0
			var observed:=-1.0
			var last_phase:=0.0
			while elapsed<action.duration+0.1:
				var previous:=elapsed
				elapsed+=1.0/fps
				var phase: float=Actions.body_phase(id,elapsed)
				_check(phase>=last_phase and phase>=0 and phase<=1,id+": monotonic phase at "+str(fps))
				last_phase=phase
				if Actions.crossed_contact(id,previous,elapsed): contacts+=1; observed=elapsed
				_check(not Actions.crossed_contact(id,elapsed,elapsed),id+": pause cannot commit at "+str(fps))
			_check(contacts==(1 if contact>=0 else 0),id+": single/no timed event at "+str(fps))
			if contacts>0: _check(observed>=contact and observed-contact<=1.0/fps+0.000001,id+": contact delay bounded by update step")
		_check(Actions.crossed_contact(id,0,5)==(contact>=0),id+": large update still detects one pending contact")
	_check(is_equal_approx(Actions.body_phase("rod",0.48),0.42),"Cast finishes at compatible held pose, not a fabricated catch")

func _test_snapshots_and_new_gear() -> void:
	for id: String in Actions.ids():
		for sector: int in range(8):
			var direction:=Vector2.from_angle(sector*PI/4)
			var context: Dictionary={"id":"fixture_target","cell":Vector2i(18,20),"position":Vector2(592,656),"region":"farm","metadata":{"variant":"starter"}}
			var base: Dictionary=Actions.snapshot(id,direction,0,context)
			for tier: int in [0,1,2,3,9]:
				var variant: Dictionary=Actions.snapshot(id,direction,tier,context)
				_check(variant.equipment_tier==tier and variant.direction.is_equal_approx(direction),id+": captures tier/direction")
				for field: String in ["family","semantic_motion","body_state","duration","contact_time","body_height","body_end_phase"]:
					_check(variant[field]==base[field],id+": new equipment tier cannot alter body contract "+field)
			context.metadata.variant="a_new_weapon_in_this_family"
			context.position=Vector2.ZERO
			_check(base.target_context.metadata.variant=="starter" and base.target_context.position==Vector2(592,656),id+": caller mutations do not change captured target")
			base.policy.map_change="continue"
			_check(Actions.definition(id).policy.map_change=="cancel",id+": caller cannot mutate global policy")
	var zero: Dictionary=Actions.snapshot("net",Vector2.ZERO,0)
	_check(zero.direction==Vector2.DOWN,"Zero aim has deterministic neutral fallback")
	var first: Dictionary=Actions.definition("sword")
	first.duration=999
	_check(Actions.definition("sword").duration==0.34,"Definition returns an independent copy")

func _test_invalid_inputs() -> void:
	_check(Actions.definition("missing").is_empty(),"Unknown family is explicit, not sword fallback")
	_check(Actions.contact_time("missing")==-1 and Actions.body_phase("missing",0.1)==0,"Unknown clock is inert")
	_check(Actions.snapshot("missing",Vector2.DOWN,0).is_empty(),"Unknown action cannot start")
	_check(Actions.duration("missing")==0 and Actions.lock_duration("missing")==0,"Unknown timeline getters are inert")
	_check(Actions.snapshot("hoe",Vector2(INF,0),0).is_empty(),"Non-finite aim rejected")
	_check(Actions.snapshot("hoe",Vector2.DOWN,-1).is_empty(),"Negative tier rejected")
	var live:=RefCounted.new()
	_check(Actions.snapshot("hoe",Vector2.DOWN,0,{"nested":[live]}).is_empty(),"Snapshot rejects live object aliases")
	live=null
	for value: float in [NAN,INF,-INF]:
		_check(not Actions.crossed_contact("net",0,value),"Non-finite current clock cannot trigger capture")
		_check(not Actions.crossed_contact("net",value,1),"Non-finite previous clock cannot trigger capture")
		_check(Actions.body_phase("net",value)==0,"Non-finite phase is inert")
	_check(not Actions.crossed_contact("net",0.3,0.1),"Rewound clock cannot trigger capture")
