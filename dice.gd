extends RigidBody3D

var faceValue = 0
var skipFirst = true
func _ready():
	add_to_group("valid_target")
	add_to_group("kickable")
	add_to_group("dice")

func checkTop():
	if skipFirst:
		skipFirst = false
		return

	var sides = $sides.get_children()
	var highest = $sides/one
	var text = null
	for i in sides:
		if i.global_position.y > highest.global_position.y:
			highest = i
	text = highest.name
	match text:
		"one":
			faceValue = 1
		"two":
			faceValue = 2
		"three":
			faceValue = 3
		"four":
			faceValue = 4
		"five":
			faceValue = 5
		"six":
			faceValue = 6
	#print("Face value: "+str(faceValue))
	rolling = false
	if faceValue == 1:
		call_deferred("queue_free")

var rolling = false
func take_damage(_amount, _source):
	linear_velocity.y += 10
	angular_velocity = Vector3(randi_range(-50,50), randi_range(-50,50), randi_range(-50,50))

func _process(_delta):
	var speed = linear_velocity.length()
	if speed < 0.01: # or 0.01 depending on sensitivity
		if rolling:
			checkTop()
	else:
		faceValue = 0
		rolling = true
