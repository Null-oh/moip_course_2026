extends Node

func _on_sleep_area_body_entered(body: Node3D) -> void:
	print("[player] smth entered sleep area: ", body.name)
	if body.is_in_group("balls"):
		if body.has_method("wake_up"):
			body.wake_up()

func _on_sleep_area_body_exited(body: Node3D) -> void:
	print("[player] smth exited sleep area: ", body.name)
	if body.is_in_group("balls"):
		if body.has_method("sleep"):
			body.sleep()
