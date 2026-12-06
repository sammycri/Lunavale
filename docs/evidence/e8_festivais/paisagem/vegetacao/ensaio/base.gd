extends "res://scripts/landscape/vegetation/campaign.gd"

func create_world()->ValeWorld:
	ValleyFlora.prepare()
	BranchWind.prepare()
	return preload("res://docs/evidence/e8_festivais/paisagem/vegetacao/ensaio/sem_jardins.gd").new()
