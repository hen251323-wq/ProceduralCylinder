extends MeshInstance3D

@export var segment_amount: int = 6
@export var radius: float = 1.0

func generate_cylinder() -> void:
	var indices = PackedInt32Array()
	var normals = PackedVector3Array()
	var vertices = PackedVector3Array()
	
	vertices.push_back(Vector3(0, 0, 0))
	normals.push_back(Vector3.UP)
	
	var segment_angle = TAU / segment_amount
	
	for i in range(0, segment_amount):
		var current_angle = i * segment_angle
		var segment_vertex = Vector3(cos(current_angle), 0, sin(current_angle))
		
		vertices.push_back(radius * segment_vertex)
		normals.push_back(Vector3.UP)
		
		indices.push_back(0)
		indices.push_back(i + 1)
		indices.push_back(i + 2)
		pass
	
	vertices.push_back(vertices.get(1))
	normals.push_back(Vector3.UP)

	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	
	mesh = ArrayMesh.new()
	
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

func _unhandled_input(event: InputEvent) -> void:
	var should_regenerate_mesh = false
	
	if (event.is_action_pressed("cylinder_increase_segments")):
		segment_amount += 1
		should_regenerate_mesh = true
		
	if (event.is_action_pressed("cylinder_decrease_segments")):
		segment_amount = max(segment_amount - 1, 3)
		should_regenerate_mesh = true
		
	if (event.is_action_pressed("cylinder_double_radius")):
		radius *= 2.0
		should_regenerate_mesh = true
		
	if (event.is_action_pressed("cylinder_half_radius")):
		radius *= 0.5
		should_regenerate_mesh = true
		
	if (should_regenerate_mesh):
		generate_cylinder()
	
	pass

func _ready() -> void:
	
	generate_cylinder()
	pass
