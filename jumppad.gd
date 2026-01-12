extends StaticBody3D




func _on_detector_body_entered(body):
	if "velocity" in body:
		body.velocity.y += 50
	elif "linear_velocity" in body:
		body.linear_velocity.y += 50
