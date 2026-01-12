extends StaticBody3D

@onready var main = get_tree().root.get_child(0)
@onready var bulletScene = preload("res://bullet.tscn")
@onready var shooty = $mainframe/barrel/MeshInstance3D2/shooty
@onready var top = $mainframe/top

var damage = 1

func cameraToggle():
	$Camera3D.current = !$Camera3D.current

# -------------------------
# RECOIL SYSTEM VARIABLES
# -------------------------
var base_rotation := Vector3(0, -90, 0)
var recoil_offset := Vector3.ZERO
var recoil_velocity := Vector3.ZERO
var recoil_strength := 40   # ← this is the main tuning knob

# -------------------------

var topMoved = 0.0
var canFire = true

func _process(delta):
	# --- RECOIL UPDATE ---
	recoil_velocity = recoil_velocity.lerp(Vector3.ZERO, delta * 6.0)
	recoil_offset += recoil_velocity * delta
	recoil_offset = recoil_offset.lerp(Vector3.ZERO, delta * 5.0)

	rotation_degrees = base_rotation + recoil_offset
	# ----------------------

	# your original gun animation
	if topMoved > 0.0:
		canFire = false
		top.position.x -= 0.05
		topMoved -= 0.05
	else:
		canFire = true

	if Input.is_action_pressed("m1") and canFire:
		shoot()



func shoot():
	# your original top animation
	top.position.x += 0.5
	topMoved += 0.5

	# spawn bullet
	var pos = shooty.global_position
	var bullet = bulletScene.instantiate()
	bullet.damage = damage
	bullet.speed = 3200
	bullet.direction = -shooty.global_transform.basis.y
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
	var kick_x = randf_range(0.5, 1.0) * recoil_strength
	var kick_y = randf_range(-0.3, 0.3) * recoil_strength

	recoil_velocity.x -= kick_x     # upward kick
	recoil_velocity.y += kick_y     # slight sideways sway
	recoil_strength = -1*recoil_strength
	# -------------------------
