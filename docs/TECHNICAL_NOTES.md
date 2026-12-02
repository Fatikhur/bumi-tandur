# Technical Notes — Bumi Tandur

## 1. Engine & Environment
- **Engine:** Godot 4.7.2-stable (Win64)
- **MCP Integration:** `godot_ai` + `godot_omni` di `res://addons/`.
  - `godot-ai` MCP server berjalan melalui `uv` cache dan mendengarkan koneksi WebSocket dari plugin editor (default port `9500`).

## 2. Agreed Project Structure

Folder dibuat secara bertahap sesuai milestone aktif (tidak membuat folder kosong sebelum dibutuhkan):

```text
res://
├── addons/         # Plugin editor & MCP (godot_ai, godot_omni)
├── assets/         # Dibuat bertahap: characters/, environment/, crops/, items/, ui/, audio/
├── scenes/         # Dibuat bertahap: main/, player/, world/, farming/, npc/, fishing/, ui/
├── scripts/        # Dibuat bertahap: core/, player/, farming/, inventory/, economy/, time/, npc/, fishing/
├── data/           # Resource (.tres): crops/, items/, npc/, seasons/
├── docs/           # GDD, Roadmap, Tasks, Project Status, Technical Notes
└── project.godot
```

## 3. Architecture & Coding Standards (Godot 4.7)
- Gunakan **typed GDScript** (`var speed: float = 100.0`, return types, parameter types) untuk kejelasan dan deteksi error dini.
- Gunakan **Resource** (`.tres` / custom `class_name` extending `Resource`) untuk data item, tanaman, musim, dan NPC agar bersifat *data-driven*.
- Gunakan **Signals** untuk komunikasi antar sistem (mis. `TimeManager` -> `FarmingSystem`, `Inventory` -> `ShopUI`) guna meminimalkan coupling.
- Gunakan **Autoload** hanya untuk sistem global yang benar-benar memerlukannya (mis. `TimeManager`, `EconomyManager`, `InventoryManager`, `SaveManager` pada milestone terkait).
- Pisahkan tanggung jawab: logic, data, UI, input, visual, dan save/load.

## 4. Pixel Art Configuration
Konfigurasi aktif di `project.godot` (diterapkan di Milestone 1):
- `display/window/size/viewport_width=640`, `viewport_height=360`
- `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"`
- `rendering/textures/canvas_textures/default_texture_filter=0` (**Nearest**) agar pixel art tajam dan tidak blur.
- `Camera2D` pada `Player` menggunakan `zoom = Vector2(2, 2)` (efektif area pandang `320x180` pixel) dengan `position_smoothing_enabled = true`.
- `assets/characters/player_placeholder.png` adalah aset placeholder sementara (64x96, 16x24 per frame) untuk Milestone 1 dan akan diganti pada tahap polish/asset final.

## 5. World & TileMap Architecture (Milestone 2)
- Ukuran tile standar: **16x16 pixel** (`world_tileset.tres`).
- Menggunakan node `TileMapLayer` (standar Godot 4.3+/4.7) alih-alih `TileMap` lama:
  - `GroundLayer` (`z_index = -10`): tanah, rumput, jalan, petak lahan, dan kolam air (dengan collision di tile air).
  - `BoundaryLayer` (`y_sort_enabled = true`): pagar dan semak pembatas area pertanian.
- `BuildingsAndProps` (`y_sort_enabled = true`) dan `Main` (`y_sort_enabled = true`) memastikan pemain dapat berjalan di depan maupun di belakang rumah dan pohon secara natural.

## 6. Interaction System Architecture (Milestone 3)
- **Physics Layer:** Layer 1 = `World`, Layer 2 = `Interactable`.
- `Interactable` (`scripts/core/interactable.gd`) adalah komponen/base class `Area2D` (`collision_layer = 2`, `monitorable = true`) yang dapat ditempel atau di-extend oleh objek apa pun (Signpost, NPC, Shipping Bin, Fishing Spot, Door).
- `Interactor` (`scripts/player/interactor.gd`) pada `Player` (`collision_mask = 2`, `monitoring = true`) memilih `Interactable` valid terdekat dan memancarkan `target_changed` ke UI (`InteractionPrompt`).
- Gunakan `preload()` untuk referensi tipe lintas skrip agar skrip tetap valid di headless CLI maupun editor sebelum `global_script_class_cache.cfg` diperbarui.

## 7. Farming System Architecture (Milestone 4)
- **Persistence:** `FarmingManager` didaftarkan sebagai Autoload di `project.godot` dan menyimpan dictionary `plots` berbasis koordinat grid `Vector2i`, sehingga status tanah dan pertumbuhan tanaman tidak hilang saat berpindah scene.
- **Data-Driven Crops:** Setiap jenis tanaman didefinisikan melalui `CropData` (`Resource` `.tres` di `data/crops/`).
- **Growth Rule:** Pada `FarmingManager.advance_day()`, hanya tanaman di petak dengan `watered == true` yang bertambah `growth_days`-nya; setelah itu `watered` di-reset ke `false`.
- **Decoupled Visuals:** `FarmPlot` hanya membaca state dari `FarmingManager` dan bereaksi terhadap signal `plot_changed` / `plots_refreshed`.

## 8. Inventory & Item Architecture (Milestone 5)
- **Data-Driven Items:** Semua item menggunakan `ItemData` (`Resource` `.tres` di `data/items/`). Benih memiliki `crop_id` untuk terhubung ke `CropData` di `FarmingManager`.
- **InventoryManager Autoload:** Menyimpan 16 slot (`slots[0..5]` berfungsi sebagai Hotbar) dengan stacking otomatis hingga `max_stack` dan validasi `remove_item()`/`remove_from_slot()` agar jumlah tidak pernah negatif.
- **UI Layering:** `InventoryUI` berada di `layer = 5`, `InteractionPrompt` digeser ke atas Hotbar (`offset_top = -80`), dan `MessageBox` di `layer = 10` sehingga tidak saling bertumpuk.

## 9. Time & Season Architecture (Milestone 6)
- **Single Source of Truth:** `TimeManager` (Autoload pertama sebelum `FarmingManager`) mengelola jam (`06:00`–`24:00`), hari, musim, dan tahun.
- **Data-Driven Seasons:** Durasi dan nuansa warna musim disimpan di `SeasonData` (`data/seasons/*.tres`), tidak di-hardcode.
- **Seasonal Crop Rules:** `FarmingManager` memvalidasi `valid_seasons` saat `plant_seed()` dan membersihkan tanaman yang tidak kompatibel saat `season_changed`.
- **Pause Sync:** `Main._update_player_lock()` menjeda `TimeManager.is_paused` ketika `MessageBox` atau Tas `InventoryUI` sedang terbuka.

## 10. NPC & Dialogue Architecture (Milestone 7)
- **Data-Driven NPCs:** `NPCData` (`Resource` di `data/npc/*.tres`) menyimpan identitas, `sprite_row`, flag `is_merchant`, dialog pagi/siang/sore, dan `schedule` (`hour` → `position`).
- **Reusable Scene:** Satu scene `scenes/npc/npc.tscn` dapat dipakai oleh banyak NPC hanya dengan mengganti `npc_data`.
- **Shop Hook:** `NPC` memancarkan `npc_talked(npc_data)` dan memiliki `is_merchant`, sehingga Milestone 8 dapat langsung membuka Toko saat berinteraksi dengan pedagang (`Pak Budi`).

## 11. Economy & Shop Architecture (Milestone 8)
- **Centralized Transactions:** `EconomyManager` (Autoload) memvalidasi setiap pembelian (`can_afford` + cek kapasitas `InventoryManager`) dan penjualan (`has_item`), sehingga uang tidak pernah negatif dan item tidak hilang.
- **Data-Driven Pricing:** `ShopUI` tidak menyimpan harga; seluruh `buy_price` dan `sell_price` dibaca langsung dari `ItemData` melalui `InventoryManager`.

## 12. Fishing System Architecture (Milestone 9)
- **Reusable Spot:** `FishingSpot` mewarisi `Interactable`, memverifikasi kepemilikan `fishing_rod` di `InventoryManager`, menjalankan jeda tunggu dengan visual `Bobber`, dan menghasilkan ikan berbobot (`roll_catch()`).
- **Economy & Inventory Link:** Semua ikan menggunakan kategori `ItemData.Category.FISH` sehingga otomatis masuk ke `InventoryManager` dan dapat langsung dijual di `ShopUI`.

## 13. Save & Load Architecture (Milestone 10)
- **Format:** JSON (`user://save_bumi_tandur.json`) versi `2` dikelola terpusat oleh `SaveManager` (Autoload).
- **State Coverage:** `world_scene`, `player_position`, `money`, `time` (`year`, `season_index`, `day`, `hour`, `minute`), `inventory` (`slots`, `storage_slots`, `selected_hotbar_index`), dan `farming` (`plots` keyed by `"x,y"`).
- **Signal Sync:** Setelah `load_game()`, `SaveManager` memancarkan signal `season_changed`, `time_changed`, `day_started`, `money_changed`, `inventory_changed`, `storage_changed`, dan `plots_refreshed` agar seluruh HUD dan visual langsung sinkron.

## 14. Audio & Rendering Polish (Milestone 11)
- **Audio Pooling:** `AudioManager` (Autoload) memutar `bgm_cozy.wav` secara loop dan menggunakan pool 6 `AudioStreamPlayer` untuk SFX (`hoe`, `plant`, `water`, `harvest`, `coin`, `ui`, `catch`) tanpa alokasi node berulang.
- **Pixel-Perfect Snapping:** `rendering/2d/snap/snap_2d_transforms_to_pixel=true` aktif di `project.godot` untuk menjaga kestabilan pixel art saat kamera bergerak.

## 15. Fantasy Expansion Integration Plan (Milestone F0)
Prinsip utama: **memperluas sistem existing tanpa membuat duplikat**:
- **World Transitions:** Gunakan `DoorPortal` (`scripts/world/door_portal.gd`) + `Main.change_world()` (`WorldContainer`) untuk menghubungkan Farm, Village, Market District, Plaza, Guild, Scenic Area, dan Cave/Dungeon.
- **Inventory & Equipment:** Gunakan `ItemData` (`scripts/inventory/item_data.gd`) dan `InventoryManager` untuk pedang, pickaxe, material monster/mining, dan item quest (tambah enum/field opsional di `ItemData` bila perlu, tanpa membuat inventory RPG terpisah).
- **Economy & Shops:** Gunakan `EconomyManager` dan `ShopUI` (`open(merchant_name)` / filter barang per toko bila diperlukan di F2) untuk Seed Shop, General Store, dan Weapon Shop.
- **Fishing:** Gunakan `FishingSpot` + `FishingMinigame` di area sungai/air terjun (Milestone F3).
- **Interaction & UI:** Gunakan `Interactable` untuk Quest Board, Guild NPC, portal dungeon, dan node tambang, serta `MessageBox` untuk dialog.
- **Save/Load:** Perluas `SaveManager` (`version` 2 → 3 pada F10) dengan backward-compatible defaults untuk `quests`, `player_hp`, dan `dungeon` state.

## 16. World Map & Location Graph (Milestone F1)
- **WorldRegistry:** `scripts/world/world_registry.gd` menjadi sumber tunggal metadata lokasi (`id`, `name`, `subtitle`, `scene_path`, `grid_pos`).
- **Jalur Dunia:** `HouseInterior ↔ FarmWorld ↔ VillageWorld ↔ ScenicWorld ↔ DungeonWorld` seluruhnya menggunakan `DoorPortal` (`auto_trigger = true` untuk gerbang jalan) dan `Main.change_world()`.
- **WorldMapUI:** Dibuka dengan tombol **V** (`toggle_map`) dan ikut mengunci pergerakan pemain + menjeda `TimeManager` melalui `Main._is_any_modal_open()`.
