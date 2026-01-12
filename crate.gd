extends RigidBody3D

@onready var crateScene = preload("res://crate.tscn")
@onready var coinScene = preload("res://coin.tscn")
@onready var ballScene = preload("res://ball.tscn")
@onready var dieScene = preload("res://dice.tscn")

@onready var sprite = $Sprite3D
var player = null
var respawning = true

func makeCoins():
	for i in range(randi_range(10,20)):
		var coin = coinScene.instantiate()
		add_sibling.call_deferred(coin)
		coin.call_deferred("set_global_position", global_position)

func makeBall():
	var ball = ballScene.instantiate()
	add_sibling.call_deferred(ball)
	ball.call_deferred("set_global_position", global_position)

func makeDice():
	var dice = dieScene.instantiate()
	add_sibling.call_deferred(dice)
	dice.call_deferred("set_global_position", global_position)

func _ready():
	add_to_group("valid_target")
	add_to_group("kickable")
	

func _physics_process(_delta):
	pass

@onready var partScene = preload("res://cratepart.tscn")
func destroy():
	var rotations = [Vector3(0,0,0), Vector3(0,0,0), Vector3(90,0,0), Vector3(90,0,0), Vector3(0,90,0), Vector3(0,90,0)]
	var positions = [Vector3(0,0,0.5), Vector3(0,0,-0.5),Vector3(0,0.5,0),Vector3(0,-0.5,0),Vector3(0.5,0,0),Vector3(-0.5,0,0)]
	for i in range(6):
		var part = partScene.instantiate()
		part.rotation = rotations[i]
		part.givenTime += i
		add_sibling.call_deferred(part)
		part.call_deferred("set_global_position", global_position + positions[i])
	call_deferred("queue_free")

func take_damage(amount, source):
	var _ignore = amount
	_ignore = source
	makeCoins()
	if randi_range(1,10) == 1:
		makeBall()
	elif randi_range(1,10) == 1:
		makeDice()
	if respawning:
		var crate = crateScene.instantiate()
		
		var parent = get_parent()
		parent.add_child(crate)
		crate.global_position = global_position
		crate.global_position.y = 200
		crate.angular_velocity = Vector3(randi_range(-10,10), randi_range(-10,10), randi_range(-10,10))
	destroy()

func _process(_delta):
	if player == null:
		player = get_parent().find_child("player")
		return
	
	if global_position.z < -100:
		take_damage(10, self)

	# Make the sprite face the player
	var target_pos = player.global_transform.origin
	var _my_pos = sprite.global_transform.origin

	sprite.look_at(target_pos, Vector3.UP)

	# Lock Z rotation (roll)
	var rot = sprite.rotation
	rot.z = 0.0
	sprite.rotation = rot
