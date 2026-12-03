# Bumi Tandur

**Bumi Tandur** adalah game simulasi pertanian dan kehidupan (*Farming & Life Simulation / Cozy RPG*) bergaya **2D Pixel Art** yang dikembangkan secara modular dan bertahap menggunakan **Godot Engine 4.7** (`4.7.2-stable`).

---

## Fitur yang Sudah Dibuat (Milestone 0 – Milestone 11)

### 1. Player Movement & Animasi (Milestone 1 & 4)
- Pergerakan 2D 4-arah yang halus (`CharacterBody2D`) dengan `Camera2D` mengikuti pemain (*position smoothing*).
- Animasi karakter 4-arah (`down`, `up`, `left`, `right`) untuk:
  - `idle` & `walk`
  - Aksi bertani: **mencangkul (`hoe`)**, **menanam (`plant`)**, **menyiram (`water`)**, dan **memanen (`harvest`)** lengkap dengan efek partikel pixel pada petak lahan.

### 2. Dunia, Interior Rumah & Desa (Milestone 2, 6 & 7)
- **`FarmWorld` (`scenes/world/farm_world.tscn`):** Area lahan pertanian `6x4`, rumah petani, kolam, pepohonan, papan penunjuk arah, dan gerbang timur menuju desa.
- **`HouseInterior` (`scenes/world/house_interior.tscn`):** Scene dalam rumah dengan transisi fade saat masuk/keluar pintu rumah, berisi:
  - **Kasur:** Tidur untuk berganti hari.
  - **Diary:** Menyimpan progres permainan (`user://save_bumi_tandur.json`).
  - **Cermin & Lemari:** Objek interaktif dengan dialog.
  - **Peti Penyimpanan (`StorageBox`):** 16 slot penyimpanan persisten untuk memindahkan barang antara Tas dan Peti.
- **`VillageWorld` (`scenes/world/village_world.tscn`):** Scene Alun-Alun Desa Tandur dengan rumah warga, toko benih, papan desa, dan gerbang barat otomatis kembali ke lahan pertanian.

### 3. Sistem Interaksi Modular (Milestone 3)
- Berbasis komponen `Interactable` + `Interactor` (dedicated physics layer `Interactable`).
- Prompt kontekstual `[E] <Aksi>` muncul saat mendekati objek yang dapat diinteraksi.
- Kotak dialog game-style (`MessageBox`) yang mendukung pesan tunggal maupun dialog multi-halaman (`[E] Lanjut` / `[E] Tutup`).

### 4. Sistem Pertanian (Milestone 4)
- Data tanaman berbasis `Resource` (`CropData` di `data/crops/`): **Lobak** (`turnip.tres`, 3 hari, Spring) dan **Jagung** (`corn.tres`, 4 hari, Summer/Autumn).
- Alur lengkap: **Cangkul → Tanam Benih → Siram → Ganti Hari → Panen**.
- Tanaman yang tidak disiram tidak tumbuh pada hari tersebut; status siram otomatis di-reset setiap hari baru.
- Data lahan & tanaman disimpan di Autoload `FarmingManager` sehingga tetap persisten saat berpindah scene.

### 5. Sistem Inventory & Peti Penyimpanan (Milestone 5)
- Data item berbasis `Resource` (`ItemData` di `data/items/`): `hoe`, `watering_can`, `turnip_seed`, `corn_seed`, `turnip`, `corn`.
- `InventoryManager` (Autoload): 16 slot tas + 16 slot peti penyimpanan + stacking otomatis hingga `max_stack`.
- **Hotbar 6-slot** di bawah layar dan **Panel Tas 8x2** (`I` / `Tab`) yang mendukung navigasi keyboard **Panah** + **E/Enter** maupun klik mouse.
- Terhubung langsung dengan pertanian: menanam mengurangi stok benih, memanen memasukkan hasil panen ke tas.

### 6. Sistem Waktu & Musim (Milestone 6)
- `TimeManager` (Autoload): jam internal game (mulai `06:00`, bertambah per 10 menit, otomatis ganti hari pukul `24:00`), kalender hari, dan tahun.
- 4 musim berbasis `SeasonData` (`data/seasons/`): **Spring**, **Summer**, **Autumn**, **Winter** (default 28 hari per musim) beserta nuansa warna (`CanvasModulate`) tiap musim.
- Validasi musim saat menanam benih dan pelayuan tanaman saat berganti ke musim yang tidak sesuai.

### 7. Sistem NPC & Dialog (Milestone 7)
- `NPCData` (`Resource` di `data/npc/`) & scene NPC reusable (`scenes/npc/npc.tscn`).
- 2 NPC awal di **Desa Tandur**: **Pak Budi** (Pedagang Benih) dan **Bu Sari** (Warga Desa).
- NPC bergerak aktif (*wandering*) di sekitar area jadwalnya, berpindah sesuai jam `TimeManager`, menghadap pemain saat diajak bicara, dan menampilkan dialog berbeda untuk pagi, siang, dan sore.

---

## Tombol Kontrol

| Tombol | Fungsi |
| :--- | :--- |
| **W / A / S / D** atau **Panah** | Menggerakkan karakter |
| **1 – 6** | Memilih slot Hotbar |
| **F** | Menggunakan alat aktif / menanam / menyiram / memanen / menyerang (jika pedang dipilih) |
| **Space** | Menyerang dengan pedang (`Pedang Kayu`) |
| **E** | Berinteraksi (baca papan, masuk/keluar rumah & guild, bicara NPC, buka peti, memancing) & lanjut dialog |
| **V** | Membuka / menutup Peta Dunia (`WorldMapUI`) |
| **Q** | Membuka / menutup Catatan Quest Aktif (`QuestBoardUI`) |
| **I** atau **Tab** | Membuka / menutup Tas (Inventory) |
| **Panah** *(saat Tas/Peti terbuka)* | Memilih slot item di Tas / Peti |
| **E / Enter** *(saat Tas/Peti terbuka)* | Memasang item ke Hotbar / memindahkan item antara Tas dan Peti |
| **Esc** | Membuka Menu Game (Simpan / Muat Save / Audio / Keluar) atau menutup dialog/tas/toko |
| **M** | Mute / Unmute musik & efek suara |
| **N** | Shortcut uji coba untuk langsung ganti hari |

---

## Struktur Project

```text
res://
├── addons/         # Plugin Godot MCP (godot_ai, godot_omni)
├── assets/         # Aset visual pixel art (characters, environment, crops, farming, items, ui, audio)
├── tiles/ & tilemap/ # Paket aset Pixel RPG Starter Pack (ikon alat, senjata, kristal, ramuan, dll.)
├── data/           # Resource data-driven (.tres): crops/, items/, monsters/, npc/, quests/, seasons/
├── docs/           # Dokumentasi desain & status pengembangan
├── scenes/         # Scene modular: main/, player/, world/, farming/, fishing/, monster/, npc/, ui/
├── scripts/        # GDScript terstruktur: combat/, core/, economy/, farming/, fishing/, inventory/, main/, monster/, npc/, player/, quest/, time/, ui/, world/
├── tests/          # Script verifikasi headless per milestone
└── project.godot
```

---

## Dokumentasi Lengkap

- [Game Design Document (GDD)](docs/GDD.md)
- [Development Roadmap (Milestone 0–11)](docs/ROADMAP.md)
- [Task Checklist](docs/TASKS.md)
- [Project Status](docs/PROJECT_STATUS.md)
- [Technical Notes & Architecture](docs/TECHNICAL_NOTES.md)

---

## Cara Menjalankan

1. Buka **Godot Engine 4.7.2** (atau versi 4.7.x kompatibel).
2. Import/buka file `project.godot` di folder project ini.
3. Tekan **F5** untuk menjalankan game (`scenes/main/main.tscn`).

### 8. Sistem Ekonomi & Toko (Milestone 8)
- `EconomyManager` (Autoload) mengelola saldo uang (`G`) dan memvalidasi pembelian/penjualan.
- `ShopUI` pada **Pak Budi** di Desa Tandur mendukung mode **Beli** dan **Jual** dengan harga berbasis `ItemData`.

### 9. Sistem Memancing (Milestone 9)
- `FishingSpot` di tepi kolam `FarmWorld` menggunakan **Pancingan** (`fishing_rod`) untuk menangkap **Ikan Nila**, **Ikan Lele**, dan **Ikan Mas** yang bisa dijual di toko.

### 10. Sistem Save & Load (Milestone 10)
- `SaveManager` menyimpan dan memuat posisi pemain, scene aktif, uang, waktu/musim, tas, peti penyimpanan, serta kondisi lahan/tanaman ke `user://save_bumi_tandur.json` melalui **Diary** atau **Menu Game (`Esc`)**.

### 11. Polish, Audio & Optimasi (Milestone 11)
- `AudioManager` (Autoload) dengan musik latar `bgm_cozy.wav` dan 7 efek suara (cangkul, tanam, siram, panen, koin, tangkap ikan, UI) + tombol Mute (`M`).
- Pixel-snap transform 2D dan animasi jalan NPC.

---

## Fitur Fantasy Expansion (Milestone F1 – F10)

### F1. Peta Dunia Ilustrasi & Minimap Bundar
- `WorldRegistry` & `WorldMapUI` (**V**) bergaya peta ilustrasi perkamen yang menampilkan seluruh 6 lokasi (`Rumah Petani`, `Lahan Pertanian`, `Desa Tandur`, `Balai Guild`, `Sungai & Air Terjun`, `Gua & Dungeon`) lengkap dengan pin wajah pemain yang menandai lokasi aktif.
- `MinimapUI` bundar di kanan atas yang menampilkan bangunan, pepohonan, air mancur, jembatan, kristal gua, serta ikon wajah karakter & NPC secara real-time, ditambah banner nama area saat berpindah tempat.

### F2. Desa Tandur: Village Plaza & Market District
- Perluasan `VillageWorld` (`38x24`) dengan **Village Plaza** (`PlazaFountain`, bangku, lampu jalan), **Market District** (`SeedStall`, `GeneralStall`, `BlacksmithStall`), dan area **Balai Guild**.
- NPC baru: **Mbak Rina** (`Toko Umum`) dan **Mas Agung** (`Pandai Besi`), serta filter kategori toko opsional pada `ShopUI`.

### F3. Area Alam: Sungai & Air Terjun (`ScenicWorld`)
- Aliran sungai penuh dengan jembatan kayu (`WoodenBridge`), `WaterfallCliff` beranimasi 2-frame + partikel kabut, dan `FishingSpot` di seluruh tepian kolam & sungai (mewajibkan memilih `Pancingan` di Hotbar).

### F4. Adventurer Guild & Quest Board
- Interior `GuildInterior` lengkap dengan NPC Guild Master **Kapten Arya** dan `QuestBoard`.
- `QuestManager` (Autoload), `QuestBoardUI` (**Q**), serta HUD **Misi Aktif** di sisi kiri layar dengan auto-tracking item & eksplorasi serta konsumsi item quest saat klaim hadiah.

### F5. Combat Foundation
- `Pedang Kayu` (`wooden_sword`) di Hotbar awal, komponen modular `HealthComponent`, `Hitbox`, `Hurtbox`, dan `PlayerCombat` (tebasan 4-arah, knockback, i-frame, floating damage).
- Bar **HP** pemain pada `FarmingHUD` dan respawn aman ke dalam rumah (`InsideSpawn`) saat HP habis.

### F6. Monster System
- `MonsterData` & scene reusable `Monster` (AI Idle/Chase/Attack, mini HP bar) untuk **Slime Gua** dan **Kelelawar Gua**, lengkap dengan `LootDrop` material (`slime_gel`, `bat_wing`) ke `InventoryManager`.

### F7. Cave & Dungeon (`DungeonWorld`)
- Area gua `36x24` dengan 3 ruangan modular (Ruang Masuk Aman, Aula Kristal, Ruang Harta), obor, kristal tambang, stalagmit, 5 encounter monster, dan `DungeonChest` untuk harta karun 1x sehari.

### F8. Quest Integration
- Integrasi penuh quest berburu monster (`quest_slime_hunt`, `quest_bat_hunt`) & kumpul material (`quest_slime_gel`) dengan `Monster` & `InventoryManager`, notifikasi banner `Quest Selesai`, serta pengingat klaim dari **Kapten Arya**.

### F9. Fantasy Tools & Equipment
- Dukungan `icon_texture` pada `ItemData` menggunakan aset *Pixel RPG Starter Pack* (`tiles/`) dan ikon `64x64` serasi untuk alat bertani, pancingan, penyiram, dan benih.
- Peralatan & item baru: **Beliung Kristal** (`fantasy_pickaxe`), **Pedang Besi** (`iron_sword`, `35` dmg), **Kristal Gua** (`cave_crystal`), **Debu Sihir** (`magic_dust`), dan **Ramuan Merah** (`health_potion`, `+50 HP` dengan `[F]`).
- Toko Pandai Besi **Mas Agung** aktif menjual alat & senjata, dan seluruh 6 kristal di `DungeonWorld` (`MiningNode`) dapat ditambang dengan `Beliung Kristal`.

### F10. Save/Load Integration & World Polish
- `SaveManager` v3 menyimpan & memuat `quests`, `player_hp`, `opened_chests`, `defeated_monsters`, dan `mined_nodes` secara *backward-compatible* dengan save v2.
- Monster & kristal tambang di dungeon reset saat keluar dari `DungeonWorld`, sedangkan `DungeonChest` reset setiap ganti hari baru (`TimeManager.day_started`).
- Seluruh test headless **Milestone F2 – F10** (`tests/test_milestone_f2.gd` s/d `f10.gd`) lulus tanpa error.

---

## Roadmap

- **Baseline (Milestone 0 – Milestone 11):** Selesai.
- **Fantasy Expansion (Milestone F0 – Milestone F10):** Selesai (termasuk *Fantasy Tools & Equipment*, *World Map* ilustrasi, *Minimap* wajah & aset, serta *Save/Load* v3 terintegrasi).
