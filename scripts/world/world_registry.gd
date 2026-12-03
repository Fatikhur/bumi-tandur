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
		"map_pos": Vector2(60, 26),
	},
	{
		"id": "farm",
		"name": "Lahan Pertanian",
		"subtitle": "Ladang & Kolam",
		"scene_path": "res://scenes/world/farm_world.tscn",
		"grid_pos": Vector2(0, 1),
		"map_pos": Vector2(60, 86),
	},
	{
		"id": "village",
		"name": "Alun-Alun Desa",
		"subtitle": "Plaza & Air Mancur",
		"scene_path": "res://scenes/world/village_world.tscn",
		"grid_pos": Vector2(1, 1),
		"map_pos": Vector2(180, 86),
	},
	{
		"id": "residential",
		"name": "Perumahan Desa",
		"subtitle": "Rumah Penduduk",
		"scene_path": "res://scenes/world/residential_world.tscn",
		"grid_pos": Vector2(1, 2),
		"map_pos": Vector2(180, 146),
	},
	{
		"id": "market",
		"name": "Distrik Pasar",
		"subtitle": "Benih, Umum, Pandai Besi",
		"scene_path": "res://scenes/world/market_world.tscn",
		"grid_pos": Vector2(2, 2),
		"map_pos": Vector2(298, 146),
	},
	{
		"id": "guild_district",
		"name": "Distrik Guild",
		"subtitle": "Guild & Arena Latihan",
		"scene_path": "res://scenes/world/guild_district_world.tscn",
		"grid_pos": Vector2(2, 1),
		"map_pos": Vector2(298, 86),
	},
	{
		"id": "guild",
		"name": "Balai Guild",
		"subtitle": "Papan Quest & Arya",
		"scene_path": "res://scenes/world/guild_interior.tscn",
		"grid_pos": Vector2(2, 1),
		"map_pos": Vector2(298, 86),
	},
	{
		"id": "scenic",
		"name": "Sungai & Air Terjun",
		"subtitle": "Area Alam & Pancing",
		"scene_path": "res://scenes/world/scenic_world.tscn",
		"grid_pos": Vector2(1, 0),
		"map_pos": Vector2(180, 26),
	},
	{
		"id": "cave_entrance",
		"name": "Pintu Gua Tandur",
		"subtitle": "Pelataran Gua",
		"scene_path": "res://scenes/world/cave_entrance_world.tscn",
		"grid_pos": Vector2(2, 0),
		"map_pos": Vector2(298, 26),
	},
	{
		"id": "dungeon",
		"name": "Gua & Dungeon",
		"subtitle": "Monster & Tambang",
		"scene_path": "res://scenes/world/dungeon_world.tscn",
		"grid_pos": Vector2(2, 0),
		"map_pos": Vector2(298, 26),
	},
]


static func get_location_by_scene(scene_path: String) -> Dictionary:
	for loc in LOCATIONS:
		if loc["scene_path"] == scene_path:
			return loc
	return LOCATIONS[1]


static func get_display_name(scene_path: String) -> String:
	return str(get_location_by_scene(scene_path).get("name", "Bumi Tandur"))
