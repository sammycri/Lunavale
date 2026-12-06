extends "percurso.gd"
## Drive the campaign through analog sticks and mapped console buttons.
const Stick=preload("controle_jogador.gd")
func _family()->String:return "InputEventJoypad"
func _route_driver(scene:Node)->RefCounted:return Stick.new(scene)
func _select_named(driver:RefCounted,id:String)->bool:
	await driver.settle()
	var button:Button=driver.main.ui.panel.find_child(id,true,false)
	if not button:return driver.fail("Botão ausente "+id)
	return await driver.confirm(button)
