extends RigidBody3D

@onready var ingotScene = preload("res://gold_ingot.tscn")

var minSpeed = -5
var maxSpeed = 5

var currencyValue = 1

var canTurn = false

func _ready():
	add_to_group("coin")
	if randi_range(1,10) == 1:
		physics_material_override.bounce = 2.0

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
	call_deferred("checkIfCanTurn")
	

func checkIfCanTurn():
	if randi_range(1,100) == 1:
		canTurn = true

func checkProcess():
	var items = $detector.get_overlapping_bodies()
	var coins = []
	for i in items:
		if i.is_in_group("coin"):
			coins.append(i)
	if coins.size() > 20 or items.size() > 30:
		while coins.size() > 20:
			currencyValue += coins[0].currencyValue
			coins[0].queue_free()
			coins.erase(coins[0])
			#print("Ate a coin. new value = "+str(currencyValue))
	if currencyValue > 30 and canTurn:
		canTurn = false
		$CollisionShape3D.disabled = true
		var ingot = ingotScene.instantiate()
		ingot.currencyValue = currencyValue
		add_sibling.call_deferred(ingot)
		ingot.call_deferred("set_global_position", global_position)
		queue_free()

func _on_detector_body_entered(body):
	if body.is_in_group("player"):
		var audio = $AudioStreamPlayer3D.duplicate()
		var pitch = randf_range(0.9, 1.1)
		audio.pitch_scale = pitch
		audio.connect("finished", Callable(audio, "queue_free"))
		add_sibling(audio)
		audio.play()
		body.coins += currencyValue
		call_deferred("queue_free")

func destroy():
	queue_free()


func _process(_delta):
	checkProcess()

var phase = 0.0

func _on_hide_timer_timeout():
	$coinframe.visible = false
	$visible_timer.start()
	if phase >= 5.0:
		destroy()

func _on_visible_timer_timeout():
	$coinframe.visible = true
	$hide_timer.start()
	phase += 1.0
	var time = $visible_timer.time_left
	time -= 1.0
	if time <= 0.0:
		time = 1.0
	$visible_timer.wait_time = time
	
