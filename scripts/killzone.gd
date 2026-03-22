extends Area2D

@onready var gameover_timer: Timer = $gameover_timer

func _on_body_entered(body: Node2D) -> void:
	if "Player_Reimu" in body.name:
		print("You dog!")
		gameover_timer.start()
	
	if "slime" in body.name:
		print("A slime killed!")
		body.death()


func _on_timer_timeout() -> void:
	get_tree().reload_current_scene()
