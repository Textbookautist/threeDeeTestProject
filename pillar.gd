extends StaticBody3D

@onready var main = get_tree().root.get_child(0)
@onready var enemyScene = preload("res://enemy_1.tscn")

func _ready():
	var randtime = randi_range(15,30)
	$enemytimer.wait_time = randtime
	$enemytimer.start()


func _on_enemytimer_timeout():
	if randi_range(1,2) == 1 and main.enemyCount <= 11:
		var enemy = enemyScene.instantiate()
		add_sibling.call_deferred(enemy)
		enemy.call_deferred("set_global_position", global_position + Vector3(randi_range(-5,5), 10, randi_range(-5,5)))
	if $enemytimer.wait_time > 10.0:
		var newWait = $enemytimer.wait_time
		newWait -= 1.0
		$enemytimer.wait_time = newWait
	$enemytimer.start()
