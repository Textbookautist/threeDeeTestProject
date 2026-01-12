extends RigidBody3D

@onready var impactScene = preload("res://impact_node.tscn")

var direction:Vector3 = Vector3(1,0,0)
var speed = 2800
var damage = 3

func _ready():
	add_to_group("bullet")

func _physics_process(delta):
	linear_velocity = direction*speed*delta
	
func destroy():
	call_deferred("queue_free")

func _on_hitdetection_body_entered(body):
	if body == self:
		return
	if body.is_in_group("valid_target"):
		body.take_damage(damage, owner)
	
	var pos = global_position
	var impact = impactScene.instantiate()
	body.add_child(impact)
	impact.call_deferred("set_global_position", pos)
	
	destroy()


func _on_timer_timeout():
	destroy()
