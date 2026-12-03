# Task Checklist — Bumi Tandur

## Milestone 0 — Project Audit & Foundation
- [x] Audit struktur folder dan file project yang ada
- [x] Identifikasi versi Godot (`Godot_v4.7.2-stable_win64`)
- [x] Periksa konfigurasi `project.godot`
- [x] Periksa koneksi Godot MCP (`godot-mcp` / `godot-ai`) dan pasang addon `godot_ai` + `godot_omni`
- [x] Aktifkan plugin `godot_ai` dan `godot_omni` di `project.godot`
- [x] Buat `docs/GDD.md`
- [x] Buat `docs/ROADMAP.md`
- [x] Buat `docs/TASKS.md`
- [x] Buat `docs/PROJECT_STATUS.md`
- [x] Buat `docs/TECHNICAL_NOTES.md`
- [ ] **User Action:** Reload project di Godot Editor (`Project -> Reload Current Project`) agar sesi MCP aktif

## Milestone 1 — Player Movement
- [x] Planning Milestone 1
- [x] Siapkan folder `scenes/player/`, `scripts/player/`, `assets/characters/` (placeholder)
- [x] Buat player scene (`CharacterBody2D`, `CollisionShape2D`, `AnimatedSprite2D`, `Camera2D`)
- [x] Implementasi movement 2D 4-arah dan input map (`move_up`, `move_down`, `move_left`, `move_right`)
- [x] Implementasi animasi dasar (idle & walk 4 arah)
- [x] Buat minimal test scene (`scenes/main/main.tscn`) dengan obstacle solid untuk uji collision & kamera
- [x] Verifikasi headless run tanpa error; **User Action:** Playtest manual di Godot Editor (`F5`) untuk menguji feel movement, animasi, dan collision

## Milestone 2 — World & Pixel Art Environment
- [x] Buat tileset pixel art placeholder (`assets/environment/world_tileset.png`) & `TileSet` resource (`world_tileset.tres`) dengan physics collision pada air, pagar, dan semak batas
- [x] Buat aset prop placeholder (`house_placeholder.png`, `tree_placeholder.png`)
- [x] Bangun `scenes/world/farm_world.tscn` menggunakan `TileMapLayer` (`GroundLayer`, `BoundaryLayer`) + `BuildingsAndProps` (Farmhouse, 4 Tree, `PlayerSpawn`)
- [x] Hubungkan `FarmWorld` dan `Player` di `scenes/main/main.tscn` dengan Y-sorting
- [ ] **User Action:** Fokuskan Godot Editor agar 3 PNG baru ter-import, lalu tekan `F5` untuk menguji eksplorasi dunia & collision

## Milestone 3 — Interaction System
- [x] Buat base class reusable `Interactable` (`scripts/core/interactable.gd`) pada physics layer 2 (`Interactable`)
- [x] Buat `Interactor` (`scripts/player/interactor.gd`) pada `Player` untuk mendeteksi objek terdekat dan memicu `interact()`
- [x] Tambahkan input action `interact` (`E` / `Space`) di `project.godot`
- [x] Buat UI `InteractionPrompt` (`scenes/ui/interaction_prompt.tscn`, `scripts/ui/interaction_prompt.gd`) untuk feedback `[E] <Action>`
- [x] Buat objek uji `Signpost` (`scripts/world/signpost.gd`) di `FarmWorld`
- [x] Verifikasi headless GDScript tanpa parse/script error; **User Action:** Uji interaksi di Godot Editor (`F5`) dengan mendekati papan petunjuk dan menekan `E` / `Space`

## Milestone 4 — Farming System
- [x] Buat `CropData` Resource (`scripts/farming/crop_data.gd`) & data contoh (`data/crops/turnip.tres`, `corn.tres`)
- [x] Buat sprite placeholder tanah & tanaman (`assets/farming/soil_tiles.png`, `assets/crops/crops_placeholder.png`)
- [x] Buat Autoload `FarmingManager` (`scripts/farming/farming_manager.gd`) agar data lahan & tanaman persisten antar scene
- [x] Buat `FarmPlot` (`scenes/farming/farm_plot.tscn`, `scripts/farming/farm_plot.gd`) untuk visual tanah cangkul/siram & tahapan tanaman
- [x] Buat `PlayerFarming` (`scripts/player/player_farming.gd`) dan `FarmingHUD` (`scenes/ui/farming_hud.tscn`) untuk memilih alat (`1-4`), memakai alat (`F`), panen, dan uji ganti hari (`N`)
- [x] Uji unit logika `FarmingManager` (`FARMING_LOGIC_TEST_PASSED`) & verifikasi headless tanpa script error; **User Action:** Fokuskan Godot Editor agar PNG baru ter-import, lalu uji alur cangkul → tanam → siram → ganti hari (`N`) → panen dengan `F5`

## Milestone 5 — Inventory & Item System
- [x] Buat `ItemData` Resource (`scripts/inventory/item_data.gd`) & data item awal (`data/items/*.tres`: `hoe`, `watering_can`, `turnip_seed`, `corn_seed`, `turnip`, `corn`)
- [x] Buat sprite ikon item placeholder (`assets/items/items_placeholder.png`)
- [x] Buat Autoload `InventoryManager` (`scripts/inventory/inventory_manager.gd`) dengan sistem 16 slot, item stack, dan 6 slot Hotbar
- [x] Buat `InventoryUI` (`scenes/ui/inventory_ui.tscn`, `scripts/ui/inventory_ui.gd`) untuk Hotbar & panel Tas (`I` / `Tab`)
- [x] Hubungkan `PlayerFarming` & `FarmingHUD` ke `InventoryManager` (konsumsi benih saat tanam, hasil panen masuk ke inventory)
- [x] Uji unit `InventoryManager` (`INVENTORY_LOGIC_TEST_PASSED`) & verifikasi headless tanpa error; **User Action:** Fokuskan Godot Editor agar `items_placeholder.png` ter-import, lalu uji hotbar, tas (`I`), tanam, dan panen dengan `F5`

## Milestone 6 — Time & Season System
- [x] Buat `SeasonData` Resource (`scripts/time/season_data.gd`) & konfigurasi 4 musim (`data/seasons/spring.tres`, `summer.tres`, `autumn.tres`, `winter.tres`, default 28 hari)
- [x] Buat Autoload `TimeManager` (`scripts/time/time_manager.gd`) sebagai *single source of truth* untuk jam, hari, musim, dan tahun
- [x] Hubungkan `FarmingManager` ke `TimeManager` (validasi musim saat tanam & pelayuan tanaman saat ganti musim)
- [x] Tambahkan `SleepDoor` di pintu rumah (`scripts/world/sleep_door.gd`), `SeasonModulate` di `FarmWorld` (`scripts/world/farm_world.gd`), dan jam/kalender di `FarmingHUD`
- [x] Uji unit `TimeManager` + `FarmingManager` (`TIME_SEASON_TEST_PASSED`) & verifikasi headless tanpa error; **User Action:** Uji di Godot Editor (`F5`) untuk melihat jam berjalan, tidur di pintu rumah, dan aturan musim saat menanam Jagung di Spring

## Milestone 7 — NPC & Dialogue
- [x] Buat sprite placeholder NPC (`assets/characters/npcs_placeholder.png`) & `NPCData` Resource (`scripts/npc/npc_data.gd`)
- [x] Buat data NPC: `data/npc/pak_budi.tres` (`is_merchant = true`) & `data/npc/bu_sari.tres`
- [x] Upgrade `MessageBox` (`scripts/ui/message_box.gd`) untuk dialog berurutan (`show_dialogue`) dengan indikator `[E] Lanjut (1/2)`
- [x] Buat scene NPC reusable (`scenes/npc/npc.tscn`, `scripts/npc/npc.gd`, `scripts/npc/npc_interactable.gd`) terhubung ke `TimeManager` untuk jadwal & dialog berbasis waktu
- [x] Tempatkan `PakBudi` dan `BuSari` di `FarmWorld`
- [x] Uji unit NPC (`NPC_LOGIC_TEST_PASSED`) & verifikasi headless tanpa error; **User Action:** Fokuskan Godot Editor agar `npcs_placeholder.png` ter-import, lalu dekati Pak Budi & Bu Sari dengan `F5` dan tekan `E` untuk berbicara

## Milestone 8 — Economy & Shop
- [x] Buat Autoload `EconomyManager` (`scripts/economy/economy_manager.gd`) untuk mata uang terpusat & validasi transaksi `buy_item` / `sell_item`
- [x] Buat `ShopUI` (`scenes/ui/shop_ui.tscn`, `scripts/ui/shop_ui.gd`) dengan mode Beli & Jual, navigasi Panah + `E/Enter`, `Tab` ganti mode, serta harga diambil langsung dari `ItemData`
- [x] Hubungkan NPC pedagang **Pak Budi** (`is_merchant = true`) ke `ShopUI` & tampilkan jumlah uang (`G`) di `FarmingHUD`
- [x] Tambahkan penyimpanan `money` ke `SaveManager`
- [x] Uji unit `EconomyManager` (`ECONOMY_LOGIC_TEST_PASSED`) & verifikasi headless tanpa error skrip; **User Action:** Pergi ke Desa Tandur (`F5`), dekati Pak Budi (`[E] Buka Toko (Pak Budi)`), coba beli benih & jual hasil panen

## Milestone 9 — Fishing System
- [x] Tambahkan ikon & `ItemData` untuk `fishing_rod` (`Pancingan`) dan 3 jenis ikan (`fish_nila`, `fish_lele`, `fish_mas`)
- [x] Daftarkan item pancing & ikan di `InventoryManager` (pemain memulai dengan `Pancingan` di Hotbar)
- [x] Buat scene `FishingSpot` (`scenes/fishing/fishing_spot.tscn`, `scripts/fishing/fishing_spot.gd`) dengan pelampung, timer tunggu, peluang tangkapan, dan hasil ke `InventoryManager`
- [x] Tempatkan `FishingSpot` di tepi kolam `FarmWorld`
- [x] Uji unit `FishingSpot` + `InventoryManager` + `EconomyManager` (`FISHING_LOGIC_TEST_PASSED`) & verifikasi headless tanpa error skrip; **User Action:** Fokuskan Godot Editor agar `items_placeholder.png` ter-import ulang, lalu dekati kolam (`[E] Memancing`) dan jual ikan ke Pak Budi dengan `F5`

## Milestone 10 — Save & Load
- [x] Lengkapi `SaveManager` (`scripts/core/save_manager.gd`) untuk menyimpan & memuat `world_scene`, `player_position`, `money`, `time`, `inventory`, `storage_slots`, dan `farming` (`plots`) dalam format JSON (`user://save_bumi_tandur.json`)
- [x] Buat `PauseMenu` (`scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd`) diakses via `Esc` (dan otomatis ditawarkan saat startup jika file save ditemukan)
- [x] Hubungkan `Main` & `DiaryInteractable` ke `SaveManager` agar posisi pemain dan scene aktif ikut tersimpan & dimuat
- [x] Uji roundtrip Save & Load (`SAVE_LOAD_TEST_PASSED`) & verifikasi headless tanpa error skrip; **User Action:** Coba simpan lewat Diary atau `Esc -> Simpan Game`, ubah state/pindah posisi, lalu `Esc -> Muat Save` (atau restart game) dengan `F5`

## Milestone 11 — Polish & Optimization
- [x] Buat aset audio orisinal (`assets/audio/bgm_cozy.wav` + 7 SFX: `hoe`, `plant`, `water`, `harvest`, `coin`, `ui`, `catch`)
- [x] Buat Autoload `AudioManager` (`scripts/core/audio_manager.gd`) dengan BGM loop & pool 6 `AudioStreamPlayer` SFX + tombol Mute `[M]` di `PauseMenu`
- [x] Hubungkan SFX ke pertanian, memancing, toko, save, dan dialog UI
- [x] Aktifkan `2d/snap/snap_2d_transforms_to_pixel=true` & animasi walk bobbing pada NPC
- [x] Uji E2E menyeluruh (`FULL_E2E_QA_PASSED`) & verifikasi headless tanpa error skrip; **User Action:** Fokuskan Godot Editor agar aset `.wav` ter-import, lalu playtest lengkap dengan `F5`

---

# FANTASY EXPANSION CHECKLIST

## Milestone F0 — Existing Project Audit & Expansion Planning
- [x] Audit dokumentasi existing (`GDD.md`, `ROADMAP.md`, `TASKS.md`, `PROJECT_STATUS.md`, `TECHNICAL_NOTES.md`) — *Completed*
- [x] Audit `project.godot`, Autoloads, scenes, scripts, dan data `.tres` — *Completed*
- [x] Cek status koneksi Godot MCP (`session_manage`: server aktif, `sessions: []`) — *Completed*
- [x] Identifikasi sistem existing yang dapat digunakan ulang & rencana integrasi teknis — *Completed*
- [x] Perbarui `GDD.md`, `ROADMAP.md`, `TASKS.md`, `PROJECT_STATUS.md`, `TECHNICAL_NOTES.md` — *Completed*

## Milestone F1 — World Map & Location Structure
- [x] Buat `WorldRegistry` (`scripts/world/world_registry.gd`) untuk daftar lokasi & hubungan antararea — *Completed*
- [x] Buat `WorldMapUI` (`scenes/ui/world_map_ui.tscn`, `scripts/ui/world_map_ui.gd`) dengan tombol **V** (`toggle_map`) — *Completed*
- [x] Buat scene stub terhubung portal untuk `ScenicWorld` (`scenes/world/scenic_world.tscn`) & `DungeonWorld` (`scenes/world/dungeon_world.tscn`) — *Completed*
- [x] Hubungkan gerbang utara `VillageWorld` ke `ScenicWorld` & sinkronkan `Main` — *Completed*
- [x] Uji navigasi & save/load semua area (`MILESTONE_F1_TEST_PASSED`, `FULL_E2E_QA_PASSED`) — *Completed*

## Milestone F2 — Village & Market District
- [x] Perluas layout `VillageWorld` menjadi `38x24` tile (Village Plaza, Market District, area Guild, jalur ke Farm & Scenic) — *Completed*
- [x] Tambahkan landmark Village Plaza (`PlazaFountain`, bangku, lampu jalan, papan petunjuk, dan placeholder `GuildHall` + `GuildBoard`) — *Completed*
- [x] Bangun Market District (`SeedStall`, `GeneralStall`, `BlacksmithStall`) beserta aset `assets/environment/village_props.png` — *Completed*
- [x] Tambahkan NPC baru (`Mbak Rina` & `Mas Agung`) di `data/npc/` + perpanjang `npcs_placeholder.png` & sesuaikan jadwal `Pak Budi` / `Bu Sari` — *Completed*
- [x] Hubungkan filter kategori toko opsional (`shop_categories`) pada `NPCData`, `NPC`, dan `ShopUI` ke `EconomyManager` existing — *Completed*
- [x] Uji headless `VillageWorld`, NPC, Minimap, ShopUI, dan portal (`MILESTONE_F2_TEST_PASSED`) — *Completed*

## Milestone F3 — Scenic Area: River & Waterfall
- [x] Perluas & bangun tata letak `ScenicWorld` (`32x22` tile) dengan sungai mengalir, kolam air terjun, jembatan kayu, dan jalur ke `VillageWorld` & `DungeonWorld` — *Completed*
- [x] Tambahkan `WaterfallCliff` beranimasi + partikel kabut air, batu alam, pepohonan, bangku pandang, serta `ScenicSign` & `CaveSign` — *Completed*
- [x] Generalisasi `water_rect` di `FishingSpot` & pasang `RiverFishingSpot` di tepi kolam air terjun — *Completed*
- [x] Sinkronkan `SeasonModulate` & uji headless (`MILESTONE_F3_TEST_PASSED`) — *Completed*

## Milestone F4 — Adventurer Guild & Quest Board
- [x] Buat struktur data `QuestData` (`scripts/quest/quest_data.gd`) dan Autoload `QuestManager` (`scripts/quest/quest_manager.gd`) dengan state `AVAILABLE -> ACCEPTED -> COMPLETED -> CLAIMED` — *Completed*
- [x] Buat 3 quest awal di `data/quests/` (`quest_turnip_harvest.tres`, `quest_river_fish.tres`, `quest_scenic_explore.tres`) — *Completed*
- [x] Bangun interior Balai Guild (`scenes/world/guild_interior.tscn`, `scripts/world/guild_interior.gd`) & hubungkan `GuildPortal` di `VillageWorld` — *Completed*
- [x] Tambahkan NPC Guild Master (`Kapten Arya` di `data/npc/kapten_arya.tres`, sprite row 4 di `npcs_placeholder.png`) — *Completed*
- [x] Buat `QuestBoardUI` (`scenes/ui/quest_board_ui.tscn`, `scripts/ui/quest_board_ui.gd`) + `QuestBoardInteractable` + shortcut `[Q]` (`toggle_quest`) di `Main` — *Completed*
- [x] Uji headless Guild, Quest Board, auto-complete, & reward (`MILESTONE_F4_TEST_PASSED`) — *Completed*

## Milestone F5 — Combat Foundation
- [x] Tambahkan `Category.WEAPON`, `attack_damage` pada `ItemData`, `data/items/wooden_sword.tres`, ikon pedang di `items_placeholder.png`, dan daftarkan di `InventoryManager` — *Completed*
- [x] Buat komponen modular `HealthComponent`, `Hitbox`, dan `Hurtbox` (`scripts/combat/`) — *Completed*
- [x] Implementasikan `PlayerCombat` (`scripts/player/player_combat.gd`) di `Player` (`[Space]` / `[F]`, tebasan 4-arah, damage, knockback, i-frame, defeat) — *Completed*
- [x] Tambahkan bar HP pemain pada `FarmingHUD` dan respawn aman di `Main._on_player_defeated()` — *Completed*
- [x] Uji headless Combat Foundation (`MILESTONE_F5_TEST_PASSED`) — *Completed*

## Milestone F6 — Monster System
- [x] Buat `MonsterData` (`scripts/monster/monster_data.gd`), sprite `monsters_placeholder.png`, serta `slime_hijau.tres` & `kelelawar_gua.tres` di `data/monsters/` — *Completed*
- [x] Buat item material loot (`slime_gel.tres`, `bat_wing.tres`) + ikon di `items_placeholder.png` dan daftarkan di `InventoryManager` — *Completed*
- [x] Buat `LootDrop` (`scenes/monster/loot_drop.tscn`, `scripts/monster/loot_drop.gd`) untuk pickup item ke `InventoryManager` — *Completed*
- [x] Buat scene & controller `Monster` reusable (`scenes/monster/monster.tscn`, `scripts/monster/monster.gd`) dengan AI Idle/Chase/Attack, `HealthComponent`, `Hurtbox`, `Hitbox`, mini HP bar, & loot drop — *Completed*
- [x] Tempatkan monster awal di `DungeonWorld` & uji headless (`MILESTONE_F6_TEST_PASSED`) — *Completed*

## Milestone F7 — Cave & Dungeon
- [x] Perluas `DungeonWorld` (`36x24`) menjadi 3 ruangan modular (Aula Masuk Aman, Aula Kristal, Ruang Harta) dengan dinding gua & koridor — *Completed*
- [x] Buat aset prop gua (`assets/environment/dungeon_props.png`: obor, kristal, stalagmit, peti harta) dan pencahayaan `CaveAmbient` — *Completed*
- [x] Buat `DungeonChest` (`scenes/world/dungeon_chest.tscn`, `scripts/world/dungeon_chest.gd`) berbasis `Interactable` untuk hadiah satu kali — *Completed*
- [x] Tempatkan 5 monster encounter (`Slime Gua` & `Kelelawar Gua`) dan sinyal `dungeon_cleared` — *Completed*
- [x] Uji headless Cave & Dungeon (`MILESTONE_F7_TEST_PASSED`) — *Completed*

## Milestone F8 — Quest Integration
- [x] Tambahkan quest fantasi baru (`quest_slime_hunt.tres`, `quest_slime_gel.tres`, `quest_bat_hunt.tres`) untuk integrasi monster & dungeon — *Completed*
- [x] Perbarui `QuestManager` (`DEFAULT_QUEST_PATHS` & `has_claimable_quests()`), notifikasi banner `Quest Selesai` di `FarmingHUD`, dan respons `Kapten Arya` di `NPC` — *Completed*
- [x] Uji headless integrasi Quest + Monster + Loot + Reward (`MILESTONE_F8_TEST_PASSED`) — *Completed*

## Milestone F9 — Fantasy Tools & Equipment
- [x] Tambahkan `Category.CONSUMABLE`, `heal_amount`, dan `icon_texture` pada `ItemData` serta dukungan render di `InventoryUI` & `ShopUI` — *Completed*
- [x] Buat item fantasi memakai aset `tiles/` (`fantasy_pickaxe`, `iron_sword`, `cave_crystal`, `magic_dust`, `health_potion`, serta ikon `wooden_sword`) dan daftarkan di `InventoryManager` — *Completed*
- [x] Aktifkan toko Pandai Besi `Mas Agung` (`is_merchant = true`, `shop_categories = [0, 5]`) & dukungan `CONSUMABLE` di `PlayerCombat` — *Completed*
- [x] Buat `MiningNode` (`scenes/world/mining_node.tscn`, `scripts/world/mining_node.gd`) & pasang 3 node tambang di `DungeonWorld` — *Completed*
- [x] Uji headless Fantasy Tools, Shop, Mining, & Potion (`MILESTONE_F9_TEST_PASSED`) — *Completed*

## Milestone F10 — Save/Load Integration & World Polish
- [x] Perbarui `SaveManager` (`version` 2 → 3) untuk menyimpan & memuat `quests`, `player_hp`, dan `dungeon.opened_chests` secara backward-compatible — *Completed*
- [x] Hubungkan `DungeonChest` & `Main` (`_on_pause_save` / `_on_pause_load`) untuk sinkronisasi HP & peti dungeon — *Completed*
- [x] Jalankan regression test menyeluruh `F2–F10` (`MILESTONE_F2_TEST_PASSED` s/d `MILESTONE_F10_TEST_PASSED`) — *Completed*
