extends StaticBody3D

@onready var main = get_tree().root.get_child(0)
@onready var bulletScene = preload("res://bullet.tscn")
@onready var shooty = $frame/barrel/shooty
@onready var top = $frame/top

func cameraToggle():
	if get_parent().get_parent().zooming:
		$Camera3D.current = true
	else:
		$Camera3D.current = false

var damage = 3

# -------------------------
# RECOIL SYSTEM VARIABLES
# -------------------------
var base_rotation := Vector3(0, -90, 0)   # pistol baseline
var recoil_offset := Vector3.ZERO
var recoil_velocity := Vector3.ZERO
var recoil_strength := 100   # pistols kick less than rifles
# -------------------------

var topMoved = 0.0
var canFire = true

func _process(delta):
	# -------------------------
	# RECOIL UPDATE
	# -------------------------
	recoil_velocity = recoil_velocity.lerp(Vector3.ZERO, delta * 6.0)
	recoil_offset += recoil_velocity * delta
	recoil_offset = recoil_offset.lerp(Vector3.ZERO, delta * 5.0)

	rotation_degrees = base_rotation + recoil_offset
	# -------------------------

	# slide animation
	if topMoved > 0.0:
		canFire = false
		top.position.x -= 0.02
		topMoved -= 0.02
	else:
		canFire = true

	# fire
	if Input.is_action_just_pressed("m1") and canFire:
		shoot()


func shoot():
	# slide movement
	top.position.x += 0.5
	topMoved += 0.5

	# bullet spawn
	var pos = shooty.global_position
	var bullet = bulletScene.instantiate()
	bullet.damage = damage
	bullet.direction = shooty.global_transform.basis.y
	bullet.direction += Vector3(
		randf_range(-0.01, 0.01),
		randf_range(-0.01, 0.01),
		randf_range(-0.01, 0.01)
	)

	main.add_child.call_deferred(bullet)
	bullet.call_deferred("set_global_position", pos)

	# audio clone
	var clone = $AudioStreamPlayer3D.duplicate()
	clone.pitch_scale = randf_range(0.9, 1.1)
	clone.connect("finished", Callable(clone, "queue_free"))
	get_parent().add_sibling(clone)
	clone.play()

	# -------------------------
	# APPLY RECOIL
	# -------------------------
	var kick_x = randf_range(1.0, 2.0) * recoil_strength
	var kick_y = randf_range(-0.4, 0.4) * recoil_strength

	recoil_velocity.x -= kick_x
	recoil_velocity.y += kick_y
	recoil_strength = -1*recoil_strength
	# -------------------------
