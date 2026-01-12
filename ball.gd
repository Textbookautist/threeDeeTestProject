extends RigidBody3D

func _ready():
	add_to_group("kickable")
	add_to_group("valid_target")
	
func take_damage(amount, source):
	var _a = amount
	var _s = source
	
	call_deferred("queue_free")
