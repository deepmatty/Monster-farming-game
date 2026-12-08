extends PlayerState
class_name ShopState
const name: String = "shop"

func enter():
	character.velocity = Vector3.ZERO
	print("Enter Shop")
	Events.open_shop.emit()

func exit():
	Events.close_shop.emit()
	
func process(delta: float):
	if Input.is_action_just_pressed("open_store"):
		switch_state("idle")
	
func input(events: InputEvent):
	pass
