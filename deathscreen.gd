extends Node2D

func _ready():
	$again.grab_focus()

func _process(delta):
	if Input.is_action_just_pressed("a") or Input.is_action_just_pressed("ui_left"):
		if $again.has_focus():
			$quit.grab_focus()
		else:
			$again.grab_focus()
	elif Input.is_action_just_pressed("d") or Input.is_action_just_pressed("ui_right"):
		if $again.has_focus():
			$quit.grab_focus()
		else:
			$again.grab_focus()

func _on_quit_pressed():
	get_tree().quit()


func _on_again_pressed():
	get_tree().change_scene_to_file("res://main.tscn")
