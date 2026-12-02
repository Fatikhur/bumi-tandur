# Development Roadmap — Bumi Tandur

Pengembangan dilakukan secara bertahap per milestone. Setiap milestone harus melalui tahap **Planning → Implementation → Testing → Progress Report → Stop & Approval** sebelum lanjut ke milestone berikutnya.

---

## Milestone 0 — Project Audit & Foundation
**Tujuan:** Memastikan project Godot siap dikembangkan dan terkoneksi dengan Godot MCP.
- **Tugas:** Audit project, cek versi Godot, konfigurasi `project.godot`, pasang plugin MCP (`godot_ai`, `godot_omni`), tentukan struktur folder, buat dokumen awal.
- **Output:** Project audit, `GDD.md`, `ROADMAP.md`, `TASKS.md`, `PROJECT_STATUS.md`, `TECHNICAL_NOTES.md`, struktur project yang disepakati.

## Milestone 1 — Player Movement
**Tujuan:** Membuat karakter pemain dapat bergerak dengan baik.
- **Tugas:** Membuat player scene, movement 2D 4-arah, animasi dasar, collision, kamera mengikuti pemain, pengujian pergerakan.
- **Acceptance Criteria:**
  - Pemain dapat bergerak ke empat arah.
  - Pemain tidak menembus objek solid.
  - Kamera mengikuti pemain.
  - Tidak ada error saat menjalankan scene.

## Milestone 2 — World & Pixel Art Environment
**Tujuan:** Membangun lingkungan dasar.
- **Tugas:** Membuat `TileMapLayer` / sistem tile Godot 4.7, area rumah dan lahan pertanian, batas area, objek dekorasi, ukuran tile & pixel scaling.
- **Acceptance Criteria:** Dunia dapat dijelajahi, tile tidak blur, collision berfungsi, visual konsisten.

## Milestone 3 — Interaction System
**Tujuan:** Membuat sistem interaksi yang reusable untuk berbagai objek.
- **Tugas:** Membuat interaction interface/base class, tombol interaksi, sistem deteksi objek, feedback interaksi.
- **Acceptance Criteria:** Pemain dapat berinteraksi dengan objek; sistem dapat digunakan ulang tanpa sistem berbeda per objek.

## Milestone 4 — Farming System
**Tujuan:** Membuat fitur pertanian dasar.
- **Tugas:** Lahan yang dapat dicangkul, tanam benih, watering can, sistem penyiraman, pertumbuhan tanaman, sistem panen.
- **Acceptance Criteria:** Pemain dapat mencangkul, menanam, menyiram, dan memanen; tanaman memiliki tahapan pertumbuhan; data tanaman persisten antar scene; dapat diuji terpisah.

## Milestone 5 — Inventory & Item System
**Tujuan:** Membuat sistem item dan inventory.
- **Tugas:** Item data (`Resource`), inventory, item stack, UI inventory, integrasi dengan farming.
- **Acceptance Criteria:** Item dapat ditambah/dikurangi, hasil panen masuk inventory, jumlah item tampil benar.

## Milestone 6 — Time & Season System
**Tujuan:** Membuat kalender dan pergantian musim.
- **Tugas:** Sistem jam, pergantian hari, sistem musim, integrasi musim dengan tanaman, integrasi waktu dengan NPC.
- **Acceptance Criteria:** Hari dapat berganti, musim berubah, tanaman mengikuti aturan musim, pertumbuhan konsisten.

## Milestone 7 — NPC & Dialogue
**Tujuan:** Membuat NPC yang dapat diajak berinteraksi.
- **Tugas:** NPC scene, sistem dialog, data NPC, jadwal sederhana, interaksi NPC.
- **Acceptance Criteria:** NPC dapat ditemui, dialog tampil dan dapat ditutup, sistem reusable untuk banyak NPC.

## Milestone 8 — Economy & Shop
**Tujuan:** Membuat sistem jual beli.
- **Tugas:** Currency system, shop UI, sistem beli barang, sistem jual barang, integrasi dengan inventory.
- **Acceptance Criteria:** Transaksi berjalan benar, uang tidak bisa negatif, item bertambah/berkurang sesuai transaksi.

## Milestone 9 — Fishing System
**Tujuan:** Membuat fitur memancing.
- **Tugas:** Fishing spot, fishing rod, sistem mendapatkan ikan, hasil tangkapan, integrasi dengan inventory & ekonomi.
- **Acceptance Criteria:** Pemain dapat memancing, ikan masuk inventory, ikan dapat dijual.

## Milestone 10 — Save & Load
**Tujuan:** Menyimpan progres pemain.
- **Tugas:** Sistem save, sistem load, menyimpan data dunia, tanaman, inventory, dan ekonomi.
- **Acceptance Criteria:** Game dapat disimpan, dimuat kembali, dan seluruh data penting tetap konsisten.

## Milestone 11 — Polish & Optimization
**Tujuan:** Meningkatkan kualitas permainan.
- **Tugas:** Perbaikan animasi, sound effect, musik, perbaikan UI, optimasi performa, bugfix, playtesting.

---

# FANTASY EXPANSION ROADMAP (F0 – F10)

## Milestone F0 — Existing Project Audit & Expansion Planning
- **Tujuan:** Memahami kondisi project saat ini dan menyusun rencana integrasi ekspansi fantasi tanpa merusak sistem existing.

## Milestone F1 — World Map & Location Structure
- **Tujuan:** Menentukan hubungan antararea (Farm, Village, Market District, Plaza, Guild, Scenic Area, Cave Entrance) dan jalur transisi yang aman bagi `SaveManager`.

## Milestone F2 — Village & Market District
- **Tujuan:** Membangun layout desa, distrik pasar, plaza, bangunan, collision, NPC, dan toko berbasis `EconomyManager` + `ShopUI`.

## Milestone F3 — Scenic Area: River & Waterfall
- **Tujuan:** Membangun area sungai, air terjun, jembatan, jalur eksplorasi, dan spot memancing baru berbasis `FishingSpot`.

## Milestone F4 — Adventurer Guild & Quest Board
- **Tujuan:** Membangun gedung Guild, Guild NPC, Quest Board, struktur data Quest, accept quest, dan UI tracking.

## Milestone F5 — Combat Foundation
- **Tujuan:** Mengimplementasikan HP pemain, pedang, basic attack, animasi serangan, hit detection, damage, dan combat feedback.

## Milestone F6 — Monster System
- **Tujuan:** Membuat scene & data monster pertama, movement, detection, attack, HP, defeat state, dan loot drop ke `InventoryManager`.

## Milestone F7 — Cave & Dungeon
- **Tujuan:** Membuat pintu gua, scene dungeon, layout ruangan modular, encounter monster, loot, exit, dan progres dungeon.

## Milestone F8 — Quest Integration
- **Tujuan:** Menghubungkan quest dengan monster, item, dan dungeon (auto-tracking objective, validasi penyelesaian, distribusi reward satu kali).

## Milestone F9 — Fantasy Tools & Equipment
- **Tujuan:** Menambahkan fantasy pickaxe, mining, material, dan data senjata/equipment menggunakan `ItemData` & `InventoryManager` existing.

## Milestone F10 — Save/Load Integration & World Polish
- **Tujuan:** Memperbarui `SaveManager` untuk quest, dungeon, dan equipment, serta regression testing menyeluruh.
