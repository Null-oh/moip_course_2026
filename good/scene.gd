extends Node3D

func _ready() -> void:
	disable_lights(self)

func disable_lights(node: Node):
	for child in node.get_children():
		if child is CharacterBody3D:
			pass
		if child is Light3D:
			child.visible = false
			disable_lights(child)
