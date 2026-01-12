extends CharacterBody3D

@onready var cam = $Camera3D
var coins = 0
@onready var boxScene = preload("res://crate.tscn")

@onready var klockScene = preload("res://klock_99.tscn")
@onready var karkkiScene = preload("res://karkki_47.tscn")

var klockPos = Vector3(0.45, -0.3, -0.5)
var klockRot = Vector3(0.0, -1.5, 0.0)
var zoompos = Vector3(0.0, -0.2, -0.6)


var mouse_sensitivity := 0.2
var camera_pitch := 0.0
var jump_force := 6.0
var gravity := 18

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	add_to_group("player")
	base_y = $Camera3D/Sprite3D.position.y

var jumping = false
var jumptimer = 0
func _physics_process(delta):
	var input_dir = Vector3.ZERO

	# Movement input
	if Input.is_action_pressed("w"):
		input_dir -= transform.basis.z
	if Input.is_action_pressed("s"):
		input_dir += transform.basis.z
	if Input.is_action_pressed("a"):
		input_dir -= transform.basis.x
	if Input.is_action_pressed("d"):
		input_dir += transform.basis.x

	input_dir = input_dir.normalized()

	# Horizontal movement
	var speed = 10
	if Input.is_action_pressed("shift"):
		speed = speed*2
	velocity.x = input_dir.x * speed
	velocity.z = input_dir.z * speed

	# Jumping + gravity
	if is_on_floor():
		# Reset vertical velocity when grounded
		velocity.y = 0

		# Jump
		if Input.is_action_just_pressed("space"):
			velocity.y = jump_force
	else:
		# Apply gravity when airborne
		velocity.y -= gravity * delta

	move_and_slide()



var bob_amount := 0.01        # how far up/down the bob goes
var bob_speed := 4.0         # how fast it oscillates
var bob_time := 0.0
var base_y := 0.0            # original Y position of the sprite

func _process(delta):
	$Camera3D/Label3D.text = "HP : "+str(hp)+"   Coins : "+str(coins)
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().quit()
	if velocity.length() > 0.1:
		bob_time += delta * bob_speed
		$Camera3D/Sprite3D.position.y = base_y + sin(bob_time) * bob_amount
	else:
		# reset smoothly when stopping
		$Camera3D/Sprite3D.position.y = lerp(
			$Camera3D/Sprite3D.position.y,
			base_y,
			0.1
		)
	if Input.is_action_just_pressed("m1"):
		shoot()
	if Input.is_action_just_pressed("m2"):
		if zooming == false:
			zoom(true)
	if Input.is_action_just_released("m2"):
		if zooming:
			zoom(false)
	if Input.is_action_just_pressed("interact"):
		kick()
	if Input.is_action_just_pressed("f") or Input.is_action_just_pressed("remove_me"):
		makeCrate()
	
	if Input.is_action_just_pressed("one"):
		getGun("klock")
	elif Input.is_action_just_pressed("two"):
		getGun("karkki")
	elif Input.is_action_just_pressed("c"):
		flashlightToggle()

var lightMode = true
@onready var flashlight = $Camera3D/SpotLight3D
func flashlightToggle():
	lightMode = !lightMode
	match lightMode:
		true:
			flashlight.spot_range = 40
			flashlight.spot_angle = 20
		false:
			flashlight.spot_range = 20
			flashlight.spot_angle = 40
			

var zooming = false
func zoom(state):
	var gun = $Camera3D.get_child(6)
	if state:
		gun.position = zoompos
		zooming = true
		gun.cameraToggle()
	else:
		gun.position = klockPos
		zooming = false
		gun.cameraToggle()
		
		

func getGun(weapon):
	var curGun = $Camera3D.get_child(6)
	print(str(curGun))
	var curGunName = curGun.name
	# If already holding the correct gun, do nothing
	if (curGunName == "klock99" and weapon == "klock") \
	or (curGunName == "karkki_47" and weapon == "karkki"):
		return

	# Otherwise remove the old gun
	curGun.queue_free()

	# Pick the new gun scene
	var weaponScene
	match weapon:
		"karkki":
			weaponScene = karkkiScene
		"klock":
			weaponScene = klockScene

	# Spawn and attach
	var gun = weaponScene.instantiate()
	$Camera3D.add_child(gun)

	# Set LOCAL offset relative to the camera
	gun.position = klockPos
	gun.rotation = klockRot


@onready var ray = $Camera3D/RayCast3D
func shoot():
	return
	ray.force_raycast_update()

	if ray.is_colliding():
		var hit = ray.get_collider()

		if hit.is_in_group("valid_target"):
			if hit.has_method("take_damage"):
				hit.take_damage(10, self)

func makeCrate():
	ray.force_raycast_update()
	if ray.is_colliding():
		var collisionPos = ray.get_collision_point()
		var crate = boxScene.instantiate()
		crate.respawning = false
		add_sibling.call_deferred(crate)
		crate.call_deferred("set_global_position", collisionPos)

@onready var kickRay = $Camera3D/kickray
func kick():
	kickRay.force_raycast_update()

	if kickRay.is_colliding():
		var hit = kickRay.get_collider()

		if hit.is_in_group("valid_target") and hit.is_in_group("kickable"):
			var direction = (hit.global_position- global_position).normalized()
			direction.y += 0.5
			hit.linear_velocity = direction*10
			hit.angular_velocity = Vector3(randi_range(-2, 2), randi_range(-2,2), randi_range(-2,2))
		elif hit.is_in_group("coin") or hit.is_in_group("kickable"):
			var direction = (hit.global_position- global_position).normalized()
			direction.y += 0.5
			if hit.is_in_group("kickable"):
				direction.y -= 0.5
			hit.linear_velocity = direction*20

func _input(event):
	if event is InputEventMouseMotion:
		# Horizontal rotation (yaw) on the player
		rotate_y(deg_to_rad(-event.relative.x * mouse_sensitivity))

		# Vertical rotation (pitch) on the camera
		camera_pitch += -event.relative.y * mouse_sensitivity
		camera_pitch = clamp(camera_pitch, -89, 89)

		cam.rotation_degrees.x = camera_pitch

func die():
	get_tree().change_scene_to_file("res://deathscreen.tscn")

var hp = 5
func take_damage(amount, _source):
	hp -= amount
	if hp <= 0:
		die()
