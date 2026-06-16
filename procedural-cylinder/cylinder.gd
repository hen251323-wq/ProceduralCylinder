extends MeshInstance3D

@export var segment_amount: int = 6
@export var radius: float = 1.0
@export var height: float = 1.0

func generate_surface(
	indices: PackedInt32Array,
	normals: PackedVector3Array,
	vertices: PackedVector3Array
):
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	pass

func generate_cylinder_top(direction: Vector3) -> void:
	var indices = PackedInt32Array()
	var normals = PackedVector3Array()
	var vertices = PackedVector3Array()
	var offset_y = 0.5 * direction * height
	
	vertices.push_back(offset_y)
	normals.push_back(direction)
	
	var segment_angle = TAU / segment_amount
	
	for i in range(0, segment_amount):
		var current_angle = i * segment_angle
		var segment_vertex = radius * Vector3(cos(current_angle), 0, sin(current_angle))
		
		vertices.push_back(segment_vertex + offset_y)
		normals.push_back(direction)
		
		indices.push_back(0)
		
		if direction.y > 0:
			
			indices.push_back(i + 1)
			indices.push_back(i + 2)
		else:
			
			indices.push_back(i + 2)
			indices.push_back(i + 1)
		
		pass
	
	vertices.push_back(vertices.get(1))
	normals.push_back(direction)

	generate_surface(indices, normals, vertices)

func generate_cylinder_mantle():
	var indices = PackedInt32Array()
	var normals = PackedVector3Array()
	var vertices = PackedVector3Array()
	var offset_y = 0.5 * Vector3.UP * height
	var segment_angle = TAU / segment_amount
	
	for i in range(0, segment_amount):
		var current_angle = i * segment_angle
		var segment_direction = Vector3(cos(current_angle), 0, sin(current_angle))
		
		vertices.push_back(radius * segment_direction + offset_y)
		vertices.push_back(radius * segment_direction - offset_y)
		normals.push_back(segment_direction)
		normals.push_back(segment_direction)
		
		indices.push_back(2 * i + 0)
		indices.push_back(2 * i + 1)
		indices.push_back(2 * i + 2)
		
		indices.push_back(2 * i + 1)
		indices.push_back(2 * i + 3)
		indices.push_back(2 * i + 2)
		pass
	
	vertices.push_back(vertices.get(0))
	vertices.push_back(vertices.get(1))
	normals.push_back(normals.get(0))
	normals.push_back(normals.get(1))
	
	generate_surface(indices, normals, vertices)

func generate_cylinder():
	mesh = ArrayMesh.new()
	
	generate_cylinder_mantle()
	generate_cylinder_top(Vector3.UP)
	generate_cylinder_top(Vector3.DOWN)

func _unhandled_input(event: InputEvent) -> void:
	var should_regenerate_mesh = false
	
	if (event.is_action_pressed("cylinder_increase_segments")):
		segment_amount += 1
		should_regenerate_mesh = true
		
	if (event.is_action_pressed("cylinder_decrease_segments")):
		segment_amount = max(segment_amount - 1, 3)
		should_regenerate_mesh = true
		
	if (should_regenerate_mesh):
		generate_cylinder()
	
	pass

func _ready() -> void:
	
	generate_cylinder()
	
func _process(delta: float) -> void:
	var should_regenerate_mesh = false
	
	if (Input.is_action_pressed("cylinder_double_radius")):
		radius += delta
		should_regenerate_mesh = true
		
	if (Input.is_action_pressed("cylinder_half_radius")):
		radius -= delta
		should_regenerate_mesh = true
		
	if (Input.is_action_pressed("cylinder_increase_height")):
		height += delta
		should_regenerate_mesh = true
		
	if (Input.is_action_pressed("cylinder_decrease_height")):
		height -= delta
		should_regenerate_mesh = true
	
	if (should_regenerate_mesh):
		generate_cylinder()
