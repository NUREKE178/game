extends Button
## A genuine drag source/target; item stacks stay in inventory, hotbar stores IDs.
const Catalog = preload("res://scripts/affinix/item_catalog.gd")
var hud
var item_id := ""
var slot_index := -1
var mode := "inventory"
var icon_view: TextureRect
var key_label: Label
var quantity_label: Label

func setup(owner_hud, id: String, index: int, slot_mode: String) -> void:
	hud = owner_hud
	item_id = id
	slot_index = index
	mode = slot_mode
	custom_minimum_size = Vector2(58, 58)
	focus_mode = Control.FOCUS_ALL
	icon_view = TextureRect.new()
	icon_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon_view.offset_left = 13
	icon_view.offset_top = 12
	icon_view.offset_right = -13
	icon_view.offset_bottom = -14
	add_child(icon_view)
	key_label = Label.new()
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_label.position = Vector2(5, 2)
	key_label.add_theme_font_size_override("font_size", 10)
	key_label.add_theme_color_override("font_color", Color("#c9d2bd"))
	add_child(key_label)
	quantity_label = Label.new()
	quantity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quantity_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	quantity_label.offset_left = -32
	quantity_label.offset_right = -5
	quantity_label.offset_top = -39
	quantity_label.offset_bottom = -3
	quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	quantity_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	quantity_label.add_theme_font_size_override("font_size", 12)
	quantity_label.add_theme_color_override("font_color", Color("#fff2d6"))
	add_child(quantity_label)
	pressed.connect(_on_pressed)
	refresh_display()

func refresh_display() -> void:
	if icon_view == null:
		return
	icon_view.texture = Catalog.ICONS.get(item_id)
	var amount := AffState.amount(item_id) if item_id != "" else 0
	icon_view.modulate = Color(1,1,1,1.0 if amount > 0 else 0.30)
	key_label.text = ("ON" if AffState.is_equipped(item_id) else "OFF") if mode == "equipment" and amount > 0 else str(slot_index + 1) if slot_index >= 0 else ""
	quantity_label.text = str(amount) if item_id != "" and mode != "equipment" else ""
	tooltip_text = (str(AffState.ITEM_NAMES.get(item_id, item_id)) + " · " + str(amount) + "\n" + str(Catalog.DESCRIPTIONS.get(item_id, ""))) if item_id != "" else "Empty slot"

func _on_pressed() -> void:
	match mode:
		"hotbar": hud.use_hotbar(slot_index)
		"inventory":
			if is_instance_valid(hud.inventory_panel):
				hud.inventory_panel.select_item(item_id)
		"equipment":
			if AffState.amount(item_id) > 0:
				AffState.set_equipped(item_id, not AffState.is_equipped(item_id))
		"assign":
			if is_instance_valid(hud.inventory_panel):
				var selected: String = hud.inventory_panel.selected_item
				if selected != "":
					AffState.set_hotbar_item(slot_index, selected)
				else:
					hud.notify("Select an item first, then choose a quick slot.")

func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_id == "" or AffState.amount(item_id) <= 0:
		return null
	var preview := TextureRect.new()
	preview.texture = Catalog.ICONS.get(item_id)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.custom_minimum_size = Vector2(40, 40)
	set_drag_preview(preview)
	return {"type":"affinix_item", "item":item_id, "source_slot":slot_index if mode in ["hotbar", "assign"] else -1}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not data is Dictionary or data.get("type", "") != "affinix_item":
		return false
	var id := str(data.get("item", ""))
	if not Catalog.ICONS.has(id) or AffState.amount(id) <= 0:
		return false
	return mode in ["hotbar", "assign"] or (mode == "equipment" and item_id == id)

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not _can_drop_data(_at_position, data):
		return
	if mode == "equipment":
		AffState.set_equipped(item_id, true)
	else:
		AffState.set_hotbar_item(slot_index, str(data["item"]), int(data.get("source_slot", -1)))
