extends Node3D


@export var spark_line: PackedScene = null
@onready var sparks_2: GPUParticles3D = $Sparks2
@onready var sparks_3: GPUParticles3D = $Sparks3


func launch(from: Vector3, to: Vector3, duration := 0.25) -> void:
	shoot_spark(from, to)
	sparks_2.emitting = true
	sparks_3.emitting = true
	sparks_2.restart()
	sparks_3.restart()

func shoot_spark(from: Vector3, to: Vector3):
	var beam = Node3D.new()
	get_tree().current_scene.add_child(beam)
	beam.global_position = (from + to) / 2.0
	beam.look_at(to)

	var mat = StandardMaterial3D.new()
	mat.albedo_texture = spark_line
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED	
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var quad = QuadMesh.new()
	quad.size = Vector2(from.distance_to(to), 0.3) 
	quad.material = mat

	for roll in [0.0, PI / 2]:
		var mesh = MeshInstance3D.new()
		mesh.mesh = quad
		mesh.basis = Basis(Vector3.BACK, roll) * Basis(Vector3.UP, PI / 2)
		beam.add_child(mesh)

	get_tree().create_timer(0.1).timeout.connect(beam.queue_free)
