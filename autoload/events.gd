extends Node

signal health_changed(current: float, maximum: float)
signal currency_changed(amount: int)
signal time_changed(day: int, hour: float)
signal monsters_remaining_changed(count: int)
signal interaction_prompt_requested(text: String, icon: Texture2D)
signal interaction_prompt_hidden()
signal weapon_slot_changed(slot: StringName, weapon: Resource)
signal equip_new_weapon(index: int)
signal bought_new_weapon(new_weapon: BaseWeapon, index: int)
signal player_died()
