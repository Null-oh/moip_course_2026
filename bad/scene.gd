extends Node3D

var all_balls : Dictionary = {
	"red": 0,
	"green": 0,
	"yellow": 0,
	"orange": 0
}

@onready var red_label: Label = $hud/MarginContainer/left_side/red/red_label
@onready var green_label: Label = $hud/MarginContainer/left_side/green/green_label
@onready var orange_label: Label = $hud/MarginContainer/left_side/orange/orange_label
@onready var yellow_label: Label = $hud/MarginContainer/left_side/yellow/yellow_label
var all_red : int
var all_green : int
var all_yellow : int
var all_orange : int

var in_pocket : Array = []
@onready var pocket: VBoxContainer = $hud/MarginContainer/right_side/pocket
@onready var player: CharacterBody3D = $player
@onready var throw_spot: Marker3D = $player/Camera3D/throw_spot
@onready var camera: Camera3D = $player/Camera3D

var ball_scene = preload("res://bad/bad_ball_base.tscn")
@onready var balls: Node3D = $balls
@onready var pause: VBoxContainer = $hud/pause
@export var throw_speed : float = 30.0

signal menu_switch(playing)

func _ready() -> void:
	player.pick.connect(on_pick)
	player.throw.connect(on_throw)
	update_pocket()
	
	pause.visible = false
	
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	
	all_red = all_balls["red"]
	all_green = all_balls["green"]
	all_yellow = all_balls["yellow"]
	all_orange = all_balls["orange"]

func _process(_delta: float) -> void:
	red_label.text = str(all_balls["red"]) + " / " + str(all_red)
	green_label.text = str(all_balls["green"]) + " / " + str(all_green)
	yellow_label.text = str(all_balls["yellow"]) + " / " + str(all_yellow)
	orange_label.text = str(all_balls["orange"]) + " / " + str(all_orange)

func on_pick(colour : String):
	if in_pocket.size() > 10:
		var extra_ball = ball_scene.instantiate()
		extra_ball.colour = colour
		balls.add_child(extra_ball)
		extra_ball.global_position = throw_spot.global_position
		extra_ball.add_to_group("balls")
	else:
		in_pocket.append(colour)
	
	update_pocket()

func on_throw():
	if in_pocket.is_empty():
		return
	
	var throwing_ball = ball_scene.instantiate()
	throwing_ball.colour = in_pocket[0]
	balls.add_child(throwing_ball)
	throwing_ball.global_position = throw_spot.global_position
	throwing_ball.add_to_group("balls")
	
	var look_direction: Vector3 = -camera.global_transform.basis.z.normalized()
	throwing_ball.linear_velocity = look_direction * throw_speed
	
	in_pocket.erase(in_pocket[0])
	
	update_pocket()

func update_pocket():
	var slots = pocket.get_children()
	for i in range(slots.size()):
		var slot = slots[i]
		if i < in_pocket.size():
			match in_pocket[i]:
				"red":
					slot.color = Color("b22222")
				"green":
					slot.color = Color("347433")
				"yellow":
					slot.color = Color("ffc107")
				"orange":
					slot.color = Color("ff6f3c")
		else:
			slot.color = Color(0.859, 0.859, 0.859, 0.373)


func _on_exit_pressed() -> void:
	get_tree().change_scene_to_file("res://start.tscn")

func _on_pause_pressed() -> void:
	print("[bad scene] pause pressed")
	pause.visible = !pause.visible
	print("pause visible: ", pause.visible)
	if pause.visible:
		menu_switch.emit(false)
	print("==========")

func _on_back_pressed() -> void:
	pause.visible = false
	menu_switch.emit(true)

func _on_reset_pressed() -> void:
	get_tree().reload_current_scene()
