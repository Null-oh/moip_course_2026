extends Area3D

@export var sleep_manager : Node

@export_category("All balls")
@export var green : int = 100
@export var red : int = 100
@export var orange : int = 100
@export var yellow : int = 100

@onready var area: CollisionShape3D = $area
var balls = []
@onready var balls_node: Node3D = $"../balls"

func _ready() -> void:
	await get_tree().process_frame
	spawn_balls()
	Global.max_balls["green"] = green
	Global.max_balls["red"] = red
	Global.max_balls["orange"] = orange
	Global.max_balls["yellow"] = yellow
	
	if !sleep_manager:
		print("[spawner] no sleep manager")

func spawn_balls():
	for i in red:
		var red_ball_instance = Global.ball_preload.instantiate()
		red_ball_instance.colour = "red"
		balls.append(red_ball_instance)
		red_ball_instance.add_to_group("balls")
		Global.add_ball_to_scene("red")
	
	for j in green:
		var green_ball_instance = Global.ball_preload.instantiate()
		green_ball_instance.colour = "green"
		balls.append(green_ball_instance)
		green_ball_instance.add_to_group("balls")
		Global.add_ball_to_scene("green")
	
	for k in yellow:
		var yellow_ball_instance = Global.ball_preload.instantiate()
		yellow_ball_instance.colour = "yellow"
		balls.append(yellow_ball_instance)
		yellow_ball_instance.add_to_group("balls")
		Global.add_ball_to_scene("yellow")
	
	for p in orange:
		var orange_ball_instance = Global.ball_preload.instantiate()
		orange_ball_instance.colour = "orange"
		balls.append(orange_ball_instance)
		orange_ball_instance.add_to_group("balls")
		Global.add_ball_to_scene("orange")
	
	for t in balls.size():
		
		if t % Global.batch == 0 and t > 0:
			await get_tree().process_frame
		
		var current_ball = balls.pick_random()
		
		balls_node.add_child(current_ball)
		current_ball.position = get_random_point()
		#sleep_manager.active_balls.append(current_ball)
		balls.erase(current_ball)

func get_random_point() -> Vector3:
	var angle = randf() * TAU
	var r = sqrt(randf()) * area.shape.radius
	var x = r * cos(angle)
	var z = r * sin(angle)
	var y = randf_range(-area.shape.height / 2.0, area.shape.height / 2.0)
	
	return area.global_transform * Vector3(x, y, z)
