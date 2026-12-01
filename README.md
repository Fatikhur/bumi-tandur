# Bumi Tandur

**Bumi Tandur** adalah game simulasi pertanian dan kehidupan (*Farming & Life Simulation / Cozy RPG*) bergaya **2D Pixel Art** yang dikembangkan secara modular dan bertahap menggunakan **Godot Engine 4.7** (`4.7.2-stable`).

---

## Fitur yang Sudah Dibuat (Milestone 0 – Milestone 7)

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
| **F** | Menggunakan alat aktif / menanam / menyiram / memanen |
| **E** atau **Space** | Berinteraksi (baca papan, masuk/keluar rumah, bicara NPC, tidur, diary, peti) & lanjut dialog |
| **I** atau **Tab** | Membuka / menutup Tas (Inventory) |
| **Panah** *(saat Tas/Peti terbuka)* | Memilih slot item di Tas / Peti |
| **E / Enter** *(saat Tas/Peti terbuka)* | Memasang item ke Hotbar / memindahkan item antara Tas dan Peti |
| **Esc** | Menutup dialog, Tas, atau Peti |
| **N** | Shortcut uji coba untuk langsung ganti hari |

---

## Struktur Project

```text
res://
├── addons/         # Plugin Godot MCP (godot_ai, godot_omni)
├── assets/         # Aset visual pixel art placeholder (characters, environment, crops, farming, items)
├── data/           # Resource data-driven (.tres): crops/, items/, npc/, seasons/
├── docs/           # Dokumentasi desain & status pengembangan
├── scenes/         # Scene modular: main/, player/, world/, farming/, npc/, ui/
├── scripts/        # GDScript terstruktur: core/, main/, player/, farming/, inventory/, time/, npc/, world/, ui/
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

---

## Roadmap Selanjutnya

- **Milestone 8:** Economy & Shop (mata uang, toko Pak Budi untuk beli benih & jual hasil panen)
- **Milestone 9:** Fishing System
- **Milestone 10:** Save & Load Lengkap
- **Milestone 11:** Polish, Audio & Optimization
