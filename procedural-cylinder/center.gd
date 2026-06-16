extends Node3D

const MOVEMENT_SPEED: float = 1.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	var left_right: float = Input.get_axis("camera_left", "camera_right")
	var down_up: float = Input.get_axis("camera_back", "camera_forward")
	
	rotate_object_local(Vector3.LEFT, delta * MOVEMENT_SPEED * down_up)
	rotate_y(delta * MOVEMENT_SPEED * left_right)
	
	pass
