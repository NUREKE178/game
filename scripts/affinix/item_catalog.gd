extends RefCounted
const ICONS := {
	"wood":preload("res://assets/affinix/moss/item_wood.png"), "stone":preload("res://assets/affinix/moss/item_stone.png"),
	"branch":preload("res://assets/affinix/moss/item_branch.png"), "leaves":preload("res://assets/affinix/moss/item_leaves.png"),
	"berry":preload("res://assets/affinix/moss/item_berry.png"), "mushroom":preload("res://assets/affinix/moss/item_mushroom.png"),
	"herb":preload("res://assets/affinix/moss/item_herb.png"), "fish":preload("res://assets/affinix/moss/item_fish.png"),
	"crystal":preload("res://assets/affinix/moss/item_crystal.png"), "mineral":preload("res://assets/affinix/moss/item_mineral.png"),
	"meal":preload("res://assets/affinix/moss/item_meal.png"), "axe":preload("res://assets/affinix/moss/item_axe.png"),
	"pickaxe":preload("res://assets/affinix/moss/item_pickaxe.png"), "rod":preload("res://assets/affinix/moss/item_rod.png"),
	"lantern":preload("res://assets/affinix/moss/item_lantern.png"), "backpack":preload("res://assets/affinix/moss/item_backpack.png")}
const FOOD := ["berry", "mushroom", "fish", "meal"]
const DESCRIPTIONS := {
	"wood":"A useful building material gathered from trees.", "stone":"A sturdy material for tools and shelter.",
	"branch":"A small fallen branch, useful for a fire.", "leaves":"Soft foliage for simple equipment and shelter.",
	"berry":"A sweet forest snack. Restores hunger.", "mushroom":"A forest mushroom. Restores hunger.",
	"herb":"A fragrant plant found in the wild.", "fish":"A fresh catch from Crystal Lake. Restores hunger.",
	"crystal":"A bright crystal from the underground.", "mineral":"A mineral gathered with an equipped pickaxe.",
	"meal":"A comforting cooked meal. Restores hunger.", "axe":"Equip to collect more wood from trees.",
	"pickaxe":"Equip to gather minerals and crystals.", "rod":"Equip to fish at Crystal Lake.",
	"lantern":"Equip to illuminate your surroundings.", "backpack":"Equip to reduce energy used when running."}
static func category(id: String) -> String:
	if id in FOOD:
		return "Food"
	if id in AffState.GEAR:
		return "Gear"
	return "Resources"
