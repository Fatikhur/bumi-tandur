# Game Design Document (GDD) — Bumi Tandur

**Genre:** Farming Simulation / Life Simulation / Cozy RPG  
**Engine:** Godot Engine 4.7 (`4.7.2-stable`)  
**Visual Style:** 2D Pixel Art (Original assets, Stardew Valley / Harvest Moon / Story of Seasons inspired)  
**Target Platform:** PC / Windows  
**Development Approach:** Modular, milestone-based development

---

## 1. Game Overview

**Bumi Tandur** adalah game simulasi kehidupan di sebuah desa pertanian yang memungkinkan pemain mengelola lahan, menanam tanaman, merawat hasil pertanian, memancing, berinteraksi dengan penduduk desa, dan membangun ekonomi melalui aktivitas jual beli.

Pemain memulai permainan dengan sebuah lahan pertanian sederhana yang perlu dikembangkan secara bertahap. Seiring berjalannya waktu, pemain dapat memperoleh uang, membeli benih dan perlengkapan, memperluas lahan, meningkatkan peralatan, serta membangun hubungan dengan NPC.

Game dirancang dengan pengalaman bermain yang santai, memiliki progres yang jelas, dan memberikan kebebasan kepada pemain untuk menentukan aktivitas sehari-hari.

---

## 2. Core Gameplay Loop

1. Pemain bangun pada awal hari.
2. Memeriksa kondisi lahan dan tanaman.
3. Menyiram tanaman serta melakukan aktivitas pertanian.
4. Menanam benih baru jika diperlukan.
5. Melakukan aktivitas tambahan seperti memancing atau mengunjungi desa.
6. Berinteraksi dengan NPC dan mengunjungi toko.
7. Menjual hasil pertanian atau membeli kebutuhan.
8. Kembali ke rumah dan mengakhiri hari.
9. Hari berikutnya dimulai dengan perubahan waktu dan kondisi tanaman.

---

## 3. Fitur Utama

### 3.1 Sistem Pertanian
Pemain dapat menyiapkan lahan, mencangkul tanah, menanam benih, menyiram tanaman, memantau pertumbuhan, memanen tanaman yang matang, dan menjual hasil panen.

Setiap tanaman memiliki data:
- Nama tanaman & jenis benih
- Harga jual
- Waktu & jumlah hari pertumbuhan
- Musim yang sesuai
- Status kebutuhan air & pertumbuhan
- Hasil panen

Pertumbuhan tanaman menggunakan sistem waktu internal dalam game (bukan timer real-time).

### 3.2 Sistem Penyiraman
- Pemain menggunakan watering can pada tanah yang sudah dicangkul.
- Tanaman menyimpan status sudah/belum disiram, yang diperbarui saat hari berganti.
- Tanaman yang tidak disiram tidak mengalami pertumbuhan pada hari tersebut.
- Penyiraman memiliki feedback visual yang jelas dan dirancang modular agar dapat dikembangkan ke sistem sprinkler di masa depan.

### 3.3 Sistem Musim
Empat musim: **Spring**, **Summer**, **Autumn**, **Winter** (default 28 hari per musim, dapat dikonfigurasi).
- Kalender menyimpan hari, musim, dan tahun.
- Tanaman terikat aturan musim melalui konfigurasi data (bukan hardcoded).
- Perubahan musim memengaruhi lingkungan dan tanaman.

### 3.4 Sistem Memancing
- Menggunakan fishing rod di spot memancing perairan tertentu.
- Proses menunggu ikan, peluang mendapatkan ikan, hasil tangkapan masuk inventory, dan ikan memiliki harga jual.
- Implementasi awal sederhana dan dapat dikembangkan menjadi minigame pada milestone terpisah.

### 3.5 Sistem NPC
Setiap NPC memiliki nama, identitas karakter, dialog, jadwal aktivitas sederhana, lokasi, dan toko (jika pedagang).
- Pemain mendekati NPC dan menekan tombol interaksi untuk membuka/menutup dialog atau membuka toko.
- Dirancang agar dapat dikembangkan untuk dialog bercabang dan sistem pertemanan.

### 3.6 Sistem Ekonomi dan Toko
- Mata uang utama pemain (uang) dikelola melalui sistem ekonomi terpusat.
- Toko mendukung pembelian benih/peralatan dan penjualan hasil panen/ikan.
- Validasi ketat: tidak bisa membeli jika uang kurang, tidak bisa menjual jika barang tidak dimiliki, uang tidak boleh negatif.
- Harga barang disimpan dalam data, bukan ditulis langsung di UI.

### 3.7 Sistem Inventory
- Menyimpan item kategori: Seeds, Crops, Fish, Tools, Materials.
- Mendukung tambah/kurang item, hitung jumlah, tampil di UI, gunakan item, dan integrasi dengan toko.
- Modular untuk dikembangkan menjadi slot, item stack, dan hotbar.

### 3.8 Sistem Waktu
- Jam dalam game, hari, musim, tahun, pergantian hari, dan perubahan waktu berdasarkan aktivitas.
- Menjadi sumber kebenaran utama (*single source of truth*) bagi tanaman, NPC, dan musim.

### 3.9 Sistem Save & Load
Menyimpan dan memuat progres permainan secara aman: posisi pemain, uang, inventory, kondisi lahan, tanaman yang sedang tumbuh, hari dan musim, serta progres game.

---

## 4. Visual & Audio Direction

- **2D Pixel Art** yang konsisten, tajam (non-blur / nearest-neighbor filtering), dengan palet warna harmonis.
- Seluruh karakter, aset, map, dan musik bersifat **orisinal** (tidak menyalin aset berhak cipta dari game referensi).
- Pada tahap awal pengembangan fitur, placeholder sederhana diperbolehkan selama dicatat dengan jelas.

---

# PART II — FANTASY EXPANSION GDD

## 5. Expansion Overview
**Bumi Tandur** berkembang menjadi **Fantasy Farming RPG** yang memadukan kehidupan bertani santai dengan petualangan fantasi: menjelajahi desa yang lebih luas, distrik pasar, alun-alun, Adventurer Guild, area sungai & air terjun, serta gua/dungeon berisi monster, material, dan quest.

## 6. World Design (Expansion Areas)
1. **Player Farm (`farm_world.tscn` + `house_interior.tscn`):** Tetap mempertahankan seluruh sistem pertanian, kolam, rumah, peti, dan diary.
2. **Village & Village Plaza (`village_world.tscn`):** Pusat kehidupan warga dengan landmark/air mancur, rumah penduduk, dan jalur penghubung ke distrik lain.
3. **Market District:** Pusat ekonomi (General Store, Seed Shop, Weapon Shop / Blacksmith) menggunakan `EconomyManager` & `ShopUI` yang sudah ada.
4. **Adventurer Guild:** Bangunan Guild di desa dengan Guild NPC & Quest Board yang terhubung ke sistem quest.
5. **Scenic Area:** Sungai, air terjun, jembatan, hutan, dan spot memancing baru yang terhubung ke `FishingSpot` existing.
6. **Cave & Dungeon:** Pintu masuk gua, ruangan dungeon modular, monster, loot/material, dan objektif quest.

## 7. Fantasy Gameplay Systems
- **Combat System:** Pedang (`Sword`), serangan dasar, animasi serangan, hit detection, kalkulasi damage, HP pemain & monster, knockback, dan status kalah (*defeat*).
- **Monster System:** Data monster berbasis `Resource` (`Name`, `Health`, `Damage`, `MoveSpeed`, `AttackRange`, `DetectionRange`, `LootTable`), dimulai dari Slime / Forest / Cave creature orisinal.
- **Dungeon System:** Scene & room layout modular (non-procedural di tahap awal) dengan spawn monster, loot, dan pintu keluar.
- **Quest System:** Quest dari Adventurer Guild (`Defeat monsters`, `Collect items`, `Explore`, `Deliver`, `Gather materials`) dengan status `Available → Accepted → In Progress → Completed → Claimed`, terintegrasi dengan `InventoryManager`, combat, dan `EconomyManager`.
- **Fantasy Equipment & Materials:** Pedang, fantasy pickaxe, mining, serta crafting materials menggunakan `ItemData` & `InventoryManager` existing (tanpa inventory RPG terpisah).
