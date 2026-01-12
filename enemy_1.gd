extends CharacterBody3D

@onready var main = get_tree().root.get_child(0)

func _ready():
	add_to_group("normal")
	add_to_group("enemy")
	add_to_group("valid_target")
	main.enemyCount += 1

func die():
	call_deferred("queue_free")

var hp = 10
func take_damage(amount, _source):
	hp -= amount
	if hp <= 0:
		main.enemyCount -= 1
		die()


var player = null

func checkPlayer():
	var things = $detector.get_overlapping_bodies()
	for i in things:
		if i.is_in_group("player"):
			player = i
			$detector.queue_free()

var cooldown = 0
func _process(_delta):
	if player == null:
		if cooldown >= 100:
			checkPlayer()
			cooldown = 0
		else:
			cooldown += 1

func _physics_process(delta):
	if player != null:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * 200 * delta
	
	if is_on_floor() == false:
		velocity.y += get_gravity().y
	
	move_and_slide()


func _on_audio_stream_player_3d_finished():
	$AudioStreamPlayer3D.play()

func _on_damager_body_entered(body):
	if body.is_in_group("player"):
		player.take_damage(1, self)
