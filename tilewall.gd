extends StaticBody3D

var rotateMe = false

func _ready():
	if rotateMe:
		rotation_degrees = Vector3(0,90,0)
