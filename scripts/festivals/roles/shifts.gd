extends RefCounted
## Rehearsal. Values are absolute campaign minutes and offsets from the booth feet.
const ACTORS = {
	"linen":{
		"flora":{"at":"game_pos","label":"Prensando uma folha no linho","slots":[[506,651,Vector2(-83,14)],[651,741,Vector2(-76,28)],[741,900,Vector2(-67,14)]]},
		"ines":{"at":"stall_pos","label":"Separando pregadores de madeira","slots":[[500,707,Vector2(55,14)],[707,839,Vector2(50,36)],[839,900,Vector2(55,14)]]},
		"caio":{"at":"game_pos","label":"Levando uma flor para a prensa","slots":[[503,598,Vector2(86,12)],[598,712,Vector2(88,23)]]},
		"lia":{"at":"game_pos","label":"Anotando o que encontrou nas folhas","slots":[[587,725,Vector2(133,12)],[725,824,Vector2(102,24)]]},
		"sol":{"at":"game_pos","label":"Desenhando o mapa da estampa","slots":[[641,773,Vector2(202,10)],[773,900,Vector2(153,28)]]},
	},
	"boats":{
		"nara":{"at":"game_pos","label":"Testando uma vela de pano","slots":[[721,885,Vector2(74,16)],[885,980,Vector2(76,8)],[980,1080,Vector2(74,16)]]},
		"iara":{"at":"stall_pos","label":"Cortando as duas pontas das flâmulas","slots":[[740,890,Vector2(-56,16)],[890,973,Vector2(-55,-12)],[973,1080,Vector2(-56,16)]]},
		"gaspar":{"at":"game_pos","label":"Conferindo a distância até a boia","slots":[[733,827,Vector2(-76,14)],[827,925,Vector2(-78,35)]]},
		"sora":{"at":"game_pos","label":"Esperando a próxima rajada","slots":[[887,984,Vector2(-83,-26)],[984,1080,Vector2(-73,12)]]},
	},
	"stones":{
		"mara":{"at":"game_pos","label":"Conferindo uma lasca de pedra","slots":[[852,998,Vector2(-72,13)],[998,1081,Vector2(-68,31)],[1081,1200,Vector2(-72,13)]]},
		"rui":{"at":"stall_pos","label":"Separando os sinos da oficina","slots":[[862,995,Vector2(52,18)],[995,1066,Vector2(58,-11)],[1066,1200,Vector2(52,18)]]},
		"bento":{"at":"game_pos","label":"Ajustando o apoio das pedras","slots":[[845,935,Vector2(70,18)],[935,1008,Vector2(66,27)]]},
		"otavio":{"at":"game_pos","label":"Ouvindo a lasca rachada","slots":[[1011,1086,Vector2(74,14)],[1086,1200,Vector2(70,21)]]},
		"clovis":{"at":"stall_pos","label":"Ouvindo as pausas da cantoria","slots":[[918,1095,Vector2(47,76)],[1095,1200,Vector2(58,72)]]},
	},
	"broth":{
		"dora":{"at":"game_pos","label":"Provando o primeiro caldo","slots":[[846,1044,Vector2(-68,11)],[1044,1151,Vector2(-68,32)],[1151,1260,Vector2(-68,11)]]},
		"ema":{"at":"stall_pos","label":"Trançando descansos para as tigelas","slots":[[908,1098,Vector2(-57,14)],[1098,1199,Vector2(-55,-10)],[1199,1260,Vector2(-57,14)]]},
		"joana":{"at":"game_pos","label":"Recolhendo as tigelas para os vizinhos","slots":[[916,1260,Vector2(-5,76)]]},
		"davi":{"at":"stall_pos","label":"Apoiando o banco da roda","slots":[[920,1023,Vector2(48,25)],[1023,1260,Vector2(54,19)]]},
		"rony":{"at":"game_pos","label":"Procurando uma tigela vazia","slots":[[1000,1185,Vector2(130,22)],[1185,1260,Vector2(126,44)]]},
	}
}

static func goal(def:Dictionary,id:String,minutes:float)->Dictionary:
	var shifts:Dictionary=ACTORS.get(def.get("id",""),{})
	if not shifts.has(id):
		return {}
	var role:Dictionary=shifts[id]
	for index:int in range(role.slots.size()):
		var slot:Array=role.slots[index]
		if minutes>=slot[0] and minutes<slot[1]:
			var target:Vector2=def[role.at]+slot[2]
			return {"area":def.region,"target":target,"label":role.label,
				"key":"festival:%s:%s:%d"%[def.id,id,index], "face":Vector2(-signf(slot[2].x),1).normalized()}
	return {}
