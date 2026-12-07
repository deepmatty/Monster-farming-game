extends RayCast3D
class_name InteractRay

# TODO: show interact
signal show_interact()
signal stop_interact()

@onready var interactText: Label = get_node_or_null("/root/Main/UI/InteractionLabel")
const ITEM_EQUIP = preload("uid://cul4rt40dfxxa")
var target: Node = null
var enab := true

func _physics_process(_delta: float) -> void:
	var new_target: Node = null
	if enabled and is_colliding():
		var collider := get_collider() as Node
		if is_instance_valid(collider):
			var parent: Node = collider.get_parent()
			if parent and parent.has_method("interact"):
				new_target = parent
	target = new_target
	if interactText:
		interactText.visible = target != null
