extends PlayerState
class_name ShopState
const name: String = "shop"

func enter():
	if not Events.close_shop.is_connected(_on_shop_closed):
		Events.close_shop.connect(_on_shop_closed, CONNECT_ONE_SHOT)
	print("Enter Shop")
	Events.open_shop.emit()

func exit():
	pass
	
func _on_shop_closed():
	switch_state("idle")

	
