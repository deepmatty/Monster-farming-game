extends RayCast3D
class_name InteractRay

# target interact (buttle etc.)
var target: Node = null

# ui elements
const BUTTON_BROWN = preload("uid://j5npfy8s7jju")
var interact_text := "[E] to interact"

func _ready() -> void:
	if owner == null:
		return
	if owner is CollisionObject3D:
		add_exception(owner)
	for body in owner.find_children("*", "CollisionObject3D", true, false):
		add_exception(body)

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(target):
		target = null
	var new_target := _find_target()
	if new_target == target:
		return
	target = new_target
	if target != null:
		Events.interaction_prompt_requested.emit(interact_text, BUTTON_BROWN)
	else:
		Events.interaction_prompt_hidden.emit()

func _find_target() -> Node:
	if not enabled or not is_colliding():
		return null
	var collider := get_collider() as Node
	print("ray hits: ", get_collider())
	if not is_instance_valid(collider):
		return null
	if collider.has_method("interact"):
		return collider
	var parent := collider.get_parent()
	if parent != null and parent.has_method("interact"):
		return parent
	var parparent := parent.get_parent()
	if parparent != null and parparent.has_method("interact"):
		return parparent
	return null
