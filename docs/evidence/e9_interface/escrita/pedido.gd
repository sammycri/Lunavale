extends "res://tests/test_e3_community_garden.gd"
const Session=preload("res://docs/evidence/e9_interface/escrita/sessao.gd")
func _start()->void:
	var scene:=Session.attach(self)
	if not scene:return
	var driver:=InputDriver.new(scene)
	var ok:=await _beginning(driver) and await _accept_garden_offer(driver) and await _field(driver,DONATION_CELLS) and await _donate_and_check_garden(driver)
	await Session.finish(self,scene,driver,"canteiro",ok)
