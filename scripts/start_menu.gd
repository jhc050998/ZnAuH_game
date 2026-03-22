extends Node2D


# 退出按钮
func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_basic_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_test_1.tscn")


func _on_reimu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")
