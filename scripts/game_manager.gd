extends Node

@onready var label_hp: Label = $CanvasLayer/Label_HP
@onready var label_coins: Label = $CanvasLayer/Label_Coins
@onready var label_mp: Label = $CanvasLayer/Label_MP

var score = 0

func add_point():
	score += 1
	label_coins.text = "Coins: " + str(score)

func check_player(hp_value, mp_value):
	label_hp.text = "HP: " + str(hp_value)
	label_mp.text = "MP: " + str(mp_value)
