extends RigidBody3D

var givenTime = 1

func _ready():
	add_to_group("kickable")
	add_to_group("valid_target")
	add_to_group("unnecessaries")
	$deathtimer.wait_time += givenTime
	$deathtimer.start()

func take_damage(amount, source):
	var _a = amount
	var _s = source
	destroy()



func _process(delta):
	var objects = $detector.get_overlapping_bodies()
	if objects.size() > 30:
		destroy()

func destroy():
	call_deferred("queue_free")

func _on_deathtimer_timeout():
	destroy()
