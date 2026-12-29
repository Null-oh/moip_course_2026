extends Node

var batch : int = 50 :
	set(value):
		if batch != value:
			batch = value
			print("[global] batch = ", value)

var max_balls : Dictionary = {
	"red": 0,
	"green": 0,
	"yellow": 0,
	"orange": 0
}

var balls_in_scene : Dictionary = {
	"red": 0,
	"green": 0,
	"yellow": 0,
	"orange": 0
}
signal balls_in_scene_changed

func add_ball_to_scene(colour: String):
	if !balls_in_scene.has(colour):
		return
	balls_in_scene[colour] += 1
	balls_in_scene_changed.emit()

func remove_ball_from_scene(colour: String):
	if !balls_in_scene.has(colour):
		return
	if balls_in_scene[colour] > 0:
		balls_in_scene[colour] -= 1
	balls_in_scene_changed.emit()

func get_all_balls_in_scene() -> int:
	var total = 0
	for colour in balls_in_scene:
		total += balls_in_scene[colour]
	return total

func get_colour_in_scene(colour : String) -> int:
	return balls_in_scene[colour]

func reset_scene():
	for colour in max_balls:
		max_balls[colour] = 0
	
	for colour in balls_in_scene:
		balls_in_scene[colour] = 0
	
	balls_in_scene_changed.emit()

signal detail_distance_changed
var detail_distance : float = 8.1 :
	set(value):
		if detail_distance != value:
			detail_distance = value
			detail_distance_changed.emit()

var held_ball_colours : Array[String] = []
signal held_balls_changed()

func add_held_ball(colour : String):
	if held_ball_colours.size() >= 10:
		return false
	
	held_ball_colours.append(colour)
	held_balls_changed.emit()
	return true

func drop_held_ball() -> String:
	if held_ball_colours.is_empty():
		return ""
	
	var colour = held_ball_colours[0]
	held_ball_colours.erase(held_ball_colours[0])
	held_balls_changed.emit()
	return colour

var ball_preload = load("res://good/elements/ball_base.tscn")
var outline_material = load("res://assets/outline_material.tres")

var ball_materials_preloads : Dictionary = {
	"red": load("res://assets/red_ball.tres"),
	"green": load("res://assets/green_ball.tres"),
	"yellow": load("res://assets/yellow_ball.tres"),
	"orange": load("res://assets/orange_ball.tres")
}

var colours = {
	"red": Color("b22222"),
	"green": Color("347433"),
	"yellow": Color("ffc107"),
	"orange": Color("ff6f3c")
}

#func _ready() -> void:
	#balls_in_scene_changed.connect(balls_changed_debug)

func balls_changed_debug():
	print("[g] balls_in_scene = ")
	print(balls_in_scene)
	print("[g] max_balls = ")
	print(max_balls)
	print("==========")
