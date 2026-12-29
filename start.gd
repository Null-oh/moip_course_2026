extends Control

func _ready() -> void:
	Global.reset_scene()

func _on_bad_pressed() -> void:
	get_tree().change_scene_to_file("res://bad/scene.tscn")

func _on_good_pressed() -> void:
	get_tree().change_scene_to_file("res://good/scene.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
