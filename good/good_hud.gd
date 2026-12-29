extends CanvasLayer

@onready var pause: VBoxContainer = $pause
signal menu_switch(playing)
@onready var _range: HSlider = $pause/range
@onready var pocket: VBoxContainer = $MarginContainer/right_side/pocket

@onready var red_label: Label = $MarginContainer/left_side/red/red_label
@onready var green_label: Label = $MarginContainer/left_side/green/green_label
@onready var orange_label: Label = $MarginContainer/left_side/orange/orange_label
@onready var yellow_label: Label = $MarginContainer/left_side/yellow/yellow_label

func _ready() -> void:
	pause.visible = false
	Global.held_balls_changed.connect(update_pocket)
	Global.balls_in_scene_changed.connect(update_labels)
	
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	
	update_labels()

func _on_pause_pressed() -> void:
	print("[hud] pause pressed")
	pause.visible = !pause.visible
	print("pause visible: ", pause.visible)
	if pause.visible:
		menu_switch.emit(false)
	print("==========")

func _on_back_pressed() -> void:
	pause.visible = false
	menu_switch.emit(true)

func _on_reset_pressed() -> void:
	Global.reset_scene()
	get_tree().reload_current_scene()

func _on_exit_pressed() -> void:
	get_tree().change_scene_to_file("res://start.tscn")

func _on_range_drag_ended(_value_changed: bool) -> void:
	Global.detail_distance = _range.value

func update_pocket():
	var slots = pocket.get_children()
	for i in range(slots.size()):
		var slot = slots[i]
		if i < Global.held_ball_colours.size():
			match Global.held_ball_colours[i]:
				"red":
					slot.color = Color("b22222")
				"green":
					slot.color = Color("347433")
				"yellow":
					slot.color = Color("ffc107")
				"orange":
					slot.color = Color("ff6f3c")
		else:
			slot.color = Color("dbdbdb5f")

func update_labels():
	red_label.text = str(Global.get_colour_in_scene("red")) + " / " + str(Global.max_balls["red"])
	green_label.text = str(Global.get_colour_in_scene("green")) + " / " + str(Global.max_balls["green"])
	yellow_label.text = str(Global.get_colour_in_scene("yellow")) + " / " + str(Global.max_balls["yellow"])
	orange_label.text = str(Global.get_colour_in_scene("orange")) + " / " + str(Global.max_balls["orange"])
