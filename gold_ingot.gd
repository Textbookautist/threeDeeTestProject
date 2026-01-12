extends RigidBody3D

var minSpeed = -5
var maxSpeed = 5

var currencyValue = 0

func _ready():
	print("I spawned with a value of "+str(currencyValue))
	add_to_group("goldIngot")
	if randi_range(1,10) == 1:
		physics_material_override.bounce = 0

	linear_velocity = Vector3(
		randi_range(minSpeed, maxSpeed),
		randi_range(minSpeed, maxSpeed),
		randi_range(minSpeed, maxSpeed)
	)

	angular_velocity = Vector3(
		randi_range(0,30),
		randi_range(0,30),
		randi_range(0,30)
	)
	
func playAudio():
	var audio = $AudioStreamPlayer3D.duplicate()
	var pitch = randf_range(0.9, 1.1)
	audio.pitch_scale = pitch
	audio.connect("finished", Callable(audio, "queue_free"))
	add_sibling(audio)
	audio.play()

func _on_detector_body_entered(body):
	if body.is_in_group("player"):
			
		body.coins += currencyValue
		call_deferred("queue_free")
