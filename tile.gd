extends StaticBody3D

@onready var tileScene = preload("res://tile.tscn")
@onready var pillarScene = preload("res://pillar.tscn")
@onready var padScene = preload("res://jumppad.tscn")
@onready var enemyScene = preload("res://enemy_1.tscn")

@onready var crateScene = preload("res://crate.tscn")

var noRoll = false
var floorTile = true

var color = Color("red")

var floorSize = [5,5]

func _ready():
	#print("Tile generated: " + str(self))
	add_to_group("basic")
	add_to_group("terrain")
	add_to_group("tile")
	
	if floorTile:
		_generate_Floor()
	call_deferred("generateContent")
	if noRoll:
			return
	
	

func generateContent():
	if randi_range(1,20) < 8:
		var pillar = pillarScene.instantiate()
		add_child.call_deferred(pillar)
		pillar.call_deferred("set_global_position", global_position)
	elif randi_range(1,100) == 1:
		pass
		#var pad = padScene.instantiate()
		#add_child.call_deferred(pad)
		#pad.call_deferred("set_global_position", global_position + Vector3(0,0.5,0))
	elif randi_range(1,20) < 4:
		var enemy = enemyScene.instantiate()
		add_sibling.call_deferred(enemy)
		enemy.call_deferred("set_global_position", global_position + Vector3(0, 1, 0))
	else:
		var crate = crateScene.instantiate()
		add_sibling.call_deferred(crate)
		crate.call_deferred("set_global_position", global_position + Vector3(0, 1, 0))

func _generate_Floor():
	var half_x = floorSize[0]
	var half_z = floorSize[1]

	for x in range(-half_x, half_x + 1):
		for z in range(-half_z, half_z + 1):
			if x == 0 and z == 0:
				continue
			
			var tile = tileScene.instantiate()
			tile.noRoll = true
			tile.floorTile = false
			
			add_sibling.call_deferred(tile)
			tile.call_deferred("set_global_position",
				global_position + Vector3(x * 5, 0, z * 5)
			)

@onready var wallScene = preload("res://tilewall.tscn")
func _on_startup_checker_timeout():
	
	var seenxm = false
	var seenxp = false
	var seenzm = false
	var seenzp = false
	
	var xm = $xM/detectXM.get_overlapping_bodies()
	for i in xm:
		if i == self:
			continue
		if i.is_in_group("basic") and i.is_in_group("tile") and i.is_in_group("tile"):
			seenxm = true
	
	var xp = $xP/detectXP.get_overlapping_bodies()
	for i in xp:
		if i == self:
			continue
		if i.is_in_group("basic") and i.is_in_group("tile") and i.is_in_group("tile"):
			seenxp = true
	
	var zm = $zM/detectZM.get_overlapping_bodies()
	for i in zm:
		if i == self:
			continue
		if i.is_in_group("basic") and i.is_in_group("tile") and i.is_in_group("tile"):
			seenzm = true
	
	var zp = $zP/detectZP.get_overlapping_bodies()
	for i in zp:
		if i == self:
			continue
		if i.is_in_group("basic") and i.is_in_group("tile") and i.is_in_group("tile"):
			seenzp = true
	
	if seenxm == false:
		var wall = wallScene.instantiate()
		wall.rotateMe = true
		add_child.call_deferred(wall)
		wall.call_deferred("set_global_position", $xM.global_position)
		$xM.call_deferred("queue_free")
	if seenxp == false:
		var wall = wallScene.instantiate()
		wall.rotateMe = true
		add_child.call_deferred(wall)
		wall.call_deferred("set_global_position", $xP.global_position)
		$xP.call_deferred("queue_free")
	if seenzm == false:
		var wall = wallScene.instantiate()
		add_child.call_deferred(wall)
		wall.call_deferred("set_global_position", $zM.global_position)
		$zM.call_deferred("queue_free")
	if seenzp == false:
		var wall = wallScene.instantiate()
		add_child.call_deferred(wall)
		wall.call_deferred("set_global_position", $zP.global_position)
		$zP.call_deferred("queue_free")
