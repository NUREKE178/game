extends VBoxContainer
const Catalog = preload("res://scripts/affinix/item_catalog.gd")
const ItemSlot = preload("res://scripts/affinix/item_slot.gd")
const Style = preload("res://scripts/affinix/styles.gd")
var hud
var selected_item := ""
var category := "All"
var update_pending := false

func _ready() -> void:
	add_theme_constant_override("separation", 7)
	AffState.changed.connect(_schedule_rebuild)
	_rebuild()

func _schedule_rebuild() -> void:
	if not update_pending:
		update_pending = true
		call_deferred("_rebuild")

func select_item(id: String) -> void:
	selected_item = id
	_schedule_rebuild()

func _small_button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	Style.button(button)
	button.custom_minimum_size.y = 32
	button.add_theme_font_size_override("font_size", 13)
	button.pressed.connect(callback)
	return button

func _rebuild() -> void:
	update_pending = false
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 5)
	add_child(tabs)
	for tab in ["All", "Resources", "Food", "Gear"]:
		var value: String = tab
		var b := _small_button(("• " if category == value else "") + value, func(): category = value; _schedule_rebuild())
		tabs.add_child(b)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	add_child(body)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 210)
	body.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(grid)
	var found := false
	for id in AffState.ITEM_NAMES:
		if AffState.amount(id) <= 0 or (category != "All" and Catalog.category(id) != category):
			continue
		found = true
		var slot := ItemSlot.new()
		slot.name = "Bag_" + str(id)
		slot.setup(hud, id, -1, "inventory")
		hud.style_item_slot(slot, selected_item == id)
		grid.add_child(slot)
	if not found:
		grid.add_child(Style.label("No items here yet.", 14))
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(215, 0)
	detail.add_theme_constant_override("separation", 5)
	body.add_child(detail)
	var image := TextureRect.new()
	image.texture = Catalog.ICONS.get(selected_item)
	image.custom_minimum_size = Vector2(64, 64)
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail.add_child(image)
	var name := Style.label(str(AffState.ITEM_NAMES.get(selected_item, "Select an item")), 18)
	name.add_theme_font_override("font", Style.BOLD)
	detail.add_child(name)
	var desc := Style.label(str(Catalog.DESCRIPTIONS.get(selected_item, "Choose an item to inspect it.")), 13)
	desc.custom_minimum_size.x = 210
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(desc)
	if selected_item != "":
		detail.add_child(Style.label("In bag  ·  %d" % AffState.amount(selected_item), 14))
		if selected_item in Catalog.FOOD and AffState.amount(selected_item) > 0:
			var id := selected_item
			detail.add_child(_small_button("Eat one", func(): AffState.eat(id)))
		elif selected_item in AffState.GEAR and AffState.amount(selected_item) > 0:
			var id := selected_item
			detail.add_child(_small_button("Unequip" if AffState.is_equipped(id) else "Equip", func(): AffState.set_equipped(id, not AffState.is_equipped(id))))
	add_child(Style.label("EQUIPMENT  ·  click to toggle, or drag matching gear here", 12))
	var gear_row := HBoxContainer.new()
	gear_row.add_theme_constant_override("separation", 5)
	add_child(gear_row)
	for id in AffState.GEAR:
		var slot := ItemSlot.new()
		slot.name = "Gear_" + str(id)
		slot.setup(hud, str(id), -1, "equipment")
		slot.disabled = AffState.amount(str(id)) <= 0
		hud.style_item_slot(slot, AffState.is_equipped(id))
		gear_row.add_child(slot)
	add_child(Style.label("QUICK SLOTS  ·  drag an item here, or select it then click a slot", 12))
	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 5)
	add_child(quick)
	var items := AffState.hotbar_items()
	for i in range(8):
		var slot := ItemSlot.new()
		slot.name = "Quick_" + str(i)
		slot.setup(hud, str(items[i]), i, "assign")
		hud.style_item_slot(slot, hud.selected_slot == i)
		quick.add_child(slot)
