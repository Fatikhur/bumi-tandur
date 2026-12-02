class_name WorldRegistry
extends RefCounted
## Centralized registry of all world locations and their logical connections.

const LOCATIONS: Array[Dictionary] = [
	{
		"id": "house",
		"name": "Rumah Petani",
		"subtitle": "Kasur, Diary, Peti",
		"scene_path": "res://scenes/world/house_interior.tscn",
		"grid_pos": Vector2(0, 0),
	},
	{
		"id": "farm",
		"name": "Lahan Pertanian",
		"subtitle": "Ladang & Kolam",
		"scene_path": "res://scenes/world/farm_world.tscn",
		"grid_pos": Vector2(0, 1),
	},
	{
		"id": "village",
		"name": "Desa Tandur",
		"subtitle": "Plaza, Pasar, Guild",
		"scene_path": "res://scenes/world/village_world.tscn",
		"grid_pos": Vector2(1, 1),
	},
	{
		"id": "scenic",
		"name": "Sungai & Air Terjun",
		"subtitle": "Area Alam & Pancing",
		"scene_path": "res://scenes/world/scenic_world.tscn",
		"grid_pos": Vector2(1, 0),
	},
	{
		"id": "dungeon",
		"name": "Gua & Dungeon",
		"subtitle": "Monster & Tambang",
		"scene_path": "res://scenes/world/dungeon_world.tscn",
		"grid_pos": Vector2(2, 0),
	},
]


static func get_location_by_scene(scene_path: String) -> Dictionary:
	for loc in LOCATIONS:
		if loc["scene_path"] == scene_path:
			return loc
	return LOCATIONS[1]


static func get_display_name(scene_path: String) -> String:
	return str(get_location_by_scene(scene_path).get("name", "Bumi Tandur"))
