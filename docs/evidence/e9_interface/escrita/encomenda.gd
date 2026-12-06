extends "res://tests/test_e3_exteriors.gd"
const Session=preload("res://docs/evidence/e9_interface/escrita/sessao.gd")
func _start()->void:
	var scene:=Session.attach(self)
	if not scene:return
	var driver:=Driver.new(scene)
	if DisplayServer.get_name()!="headless":capture_dir=OS.get_environment(Session.OUTPUT)
	var ok:=await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta") and await _walk_mail(driver)
	await Session.finish(self,scene,driver,"encomenda",ok,PackedStringArray(failures))

## In the release, day four brings the Correio de Volta festival. This
## route concerns the ordinary envelope and uses the game's natural clock.
func _walk_mail(driver:Driver)->bool:
	var scene:Node=driver.main
	var game:=root.get_node("Game")
	var chapter:int=game.quest_index
	if not await driver.travel("lake") or not await driver.walk_to(PostOffice.DROP_APPROACH):return false
	await driver.tap_key(KEY_E)
	if not _check(_panel_contains(scene,"O correio na praça de Lunavale") and not _panel_contains(scene,"Gaspar") and not game.flag(PostOffice.ACCEPTED),"A caixa vazia só indica o correio"):return false
	await _capture("01-caixa")
	if not await driver.activate_button("Fechar a caixa") or not await driver.travel("town"):return false
	var town_door:=_portal_named(scene.world,"enter_"+PostOffice.AREA)
	if not await driver.cross_portal(town_door):return false
	var out:=_portal_named(scene.world,"exit_"+PostOffice.AREA)
	if not await driver.walk_to(PostOffice.LEDGER_APPROACH):return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Fechar o livro"):return false
	if not _check(not game.flag(PostOffice.ACCEPTED),"Olhar o livro não aceita a tarefa"):return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Levar a carta de Gaspar"):return false
	await _capture("02-em-maos")
	if not await driver.activate_button("Fechar o livro"):return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):return false
	if not _check(game.flag(PostOffice.ACCEPTED) and not game.flag(PostOffice.POSTED),"Recarga mantém o envelope em mãos"):return false
	if not await driver.cross_portal(out) or not await driver.travel("lake") or not await driver.walk_to(PostOffice.DROP_APPROACH):return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Depositar o envelope lacrado"):return false
	await _capture("03-deposito")
	if not await driver.activate_button("Fechar a caixa"):return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):return false
	if not _check(game.flag(PostOffice.POSTED) and not game.flag(PostOffice.ACKNOWLEDGED),"Recarga mantém a carta depositada"):return false
	if not await driver.travel("town") or not await driver.cross_portal(town_door) or not await driver.walk_to(PostOffice.LEDGER_APPROACH):return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Registrar o carimbo do lago"):return false
	await _capture("04-recibo")
	if not _check(_panel_contains(scene,"Baixa registrada") and game.flag(PostOffice.ACKNOWLEDGED) and game.quest_index==chapter,"O carimbo confirma a baixa"):return false
	if not await driver.activate_button("Fechar o livro"):return false
	await driver.tap_key(KEY_M)
	if not await _resume_from_map(driver):return false
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Meus pedidos"):return false
	await _capture("05-pedido")
	return _check(_panel_contains(scene,"Concluído · Carta para Gaspar") and game.flag(PostOffice.ACKNOWLEDGED),"Do livro ao caderno após retomar")
