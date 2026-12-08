extends SubViewportContainer
class_name WeaponPreview

const VIEWPORT_SIZE := 64
const PREVIEW_SIZE := 38
const FIST_PREVIEW := preload("res://assets/weapons/fistweapon_A.gltf")

var _viewport: SubViewport
var _preview_root: Node3D
var _camera: Camera3D
var _model: Node3D
var _weapon: BaseWeapon

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(PREVIEW_SIZE, PREVIEW_SIZE)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stretch = true

	_viewport = SubViewport.new()
	_viewport.size = Vector2i(VIEWPORT_SIZE, VIEWPORT_SIZE)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)

	_preview_root = Node3D.new()
	_viewport.add_child(_preview_root)

	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = 1.25
	_camera.position = Vector3(0.0, 0.0, 3.0)
	_camera.current = true
	_preview_root.add_child(_camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-32.0, -35.0, 0.0)
	key_light.light_energy = 1.4
	_preview_root.add_child(key_light)

	var fill_light := DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(28.0, 145.0, 18.0)
	fill_light.light_energy = 0.8
	_preview_root.add_child(fill_light)

	if _weapon != null:
		_build_model()

func set_weapon(weapon: BaseWeapon) -> void:
	_weapon = weapon
	if is_inside_tree():
		_build_model()

func _build_model() -> void:
	if not is_inside_tree() or _preview_root == null:
		return
	if _model != null and is_instance_valid(_model):
		_model.queue_free()
	_model = null

	var scene: PackedScene = null
	if _weapon != null:
		var scene_value = _weapon.get("scene")
		if scene_value is PackedScene:
			scene = scene_value
		if scene == null and str(_weapon.get("name")) == "fist":
			scene = FIST_PREVIEW
	if scene == null:
		visible = false
		return

	var pivot := Node3D.new()
	_preview_root.add_child(pivot)
	pivot.rotation_degrees = Vector3(-12.0, -30.0, 0.0)

	var holder := Node3D.new()
	pivot.add_child(holder)
	holder.add_child(scene.instantiate())

	var bounds := _combined_aabb(holder)
	var bounds_size := bounds.size
	var max_dim := maxf(bounds_size.x, maxf(bounds_size.y, bounds_size.z))
	if max_dim <= 0.0001:
		max_dim = 1.0
	var fit := 0.9 / max_dim

	holder.scale = Vector3.ONE * fit
	holder.position = -bounds.get_center() * fit
	_model = pivot
	visible = true

func _combined_aabb(node: Node) -> AABB:
	var result := AABB()
	var has_bounds := false
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is VisualInstance3D:
			var visual := current as VisualInstance3D
			var box := visual.get_aabb()
			var xform := visual.global_transform
			for i in range(8):
				var point := xform * box.get_endpoint(i)
				if not has_bounds:
					result = AABB(point, Vector3.ZERO)
					has_bounds = true
				else:
					result = result.expand(point)
		for child in current.get_children():
			stack.append(child)
	return result
