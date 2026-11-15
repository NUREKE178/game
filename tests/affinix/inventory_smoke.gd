extends SceneTree
## Exercises equipment and quick-slot data without saving to disk.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var state = root.get_node("AffState")
	var previous: Dictionary = state.data.duplicate(true)
	state.new_game()
	var scene = load("res://scenes/affinix/game.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.hud.hotbar_buttons.size() == 8)
	for i in range(8):
		var slot = scene.hud.hotbar_buttons[i]
		assert(slot.text == "")
		assert(slot.key_label.text == str(i + 1))
		assert(slot.quantity_label.text == str(state.amount(state.hotbar_items()[i])))
		scene.hud.use_hotbar(i)
		assert(scene.hud.selected_slot == i)
		if scene.screen_open:
			scene.hud.close_screen()
	state.add_item("axe")
	assert(state.is_equipped("axe")) # Old saves and newly crafted tools default to on.
	state.set_equipped("axe", false)
	assert(not state.is_equipped("axe"))
	state.set_equipped("axe", true)
	assert(state.is_equipped("axe"))
	state.add_item("fish", 2)
	scene.hud.open_inventory()
	assert(scene.screen_open and is_instance_valid(scene.hud.inventory_panel))
	scene.hud.inventory_panel.select_item("fish")
	await process_frame
	assert(scene.hud.inventory_panel.selected_item == "fish")
	await process_frame
	await process_frame
	var inventory_bounds: Rect2 = scene.hud.box.get_global_rect()
	assert(inventory_bounds.position.y >= 0 and inventory_bounds.end.y <= 720)
	state.set_equipped("axe", false)
	await process_frame
	await process_frame
	var gear_slot = scene.hud.inventory_panel.find_child("Gear_axe", true, false)
	assert(gear_slot != null)
	var axe_drag := {"type":"affinix_item", "item":"axe", "source_slot":-1}
	assert(gear_slot._can_drop_data(Vector2.ZERO, axe_drag))
	gear_slot._drop_data(Vector2.ZERO, axe_drag)
	assert(state.is_equipped("axe"))
	await process_frame
	await process_frame
	var slot = scene.hud.inventory_panel.find_child("Quick_0", true, false)
	assert(slot != null)
	var data := {"type":"affinix_item", "item":"fish", "source_slot":-1}
	assert(slot._can_drop_data(Vector2.ZERO, data))
	slot._drop_data(Vector2.ZERO, data)
	assert(state.hotbar_items()[0] == "fish")
	state.set_hotbar_item(1, "fish", 0)
	assert(state.hotbar_items()[1] == "fish" and state.hotbar_items()[0] == "stone")
	assert(state.data.has("hotbar") and state.data.has("equipment"))
	scene.hud.close_screen()
	assert(not scene.screen_open)
	scene.queue_free()
	await process_frame
	state.data = previous
	print("AFFINIX inventory headless checks passed")
	quit(0)
