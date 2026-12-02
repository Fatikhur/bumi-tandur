# Project Status — Bumi Tandur

**Last Updated:** 2026-12-02  
**Active Milestone:** Milestone F7 — Cave & Dungeon (Completed, awaiting User Approval)

---

## 1. Completed Milestones
- **Baseline (Milestones 0 – 11):** Selesai.
- **Milestone F0 — Existing Project Audit & Expansion Planning:** Selesai.
- **Milestone F1 — World Map & Location Structure:** Selesai. `WorldRegistry`, `WorldMapUI` (tombol **V**), jalur utara `VillageWorld ↔ ScenicWorld ↔ DungeonWorld`, serta verifikasi save/load lintas area telah selesai dan lulus uji.
- **Milestone F2 — Village & Market District:** Selesai. `VillageWorld` diperluas (`38x24`) dengan Village Plaza, Air Mancur, Market District (3 kios pasar), area placeholder `GuildHall`, serta NPC baru (`Mbak Rina` & `Mas Agung`) yang terhubung ke `ShopUI` & `EconomyManager` existing.
- **Milestone F3 — Scenic Area: River & Waterfall:** Selesai. `ScenicWorld` (`32x22`) dilengkapi sungai mengalir, tebing air terjun beranimasi + kabut air, jembatan kayu penyeberangan, `RiverFishingSpot` yang memakai ulang `FishingSpot` + `FishingMinigame`, dan portal ke `VillageWorld` & `DungeonWorld`.
- **Milestone F4 — Adventurer Guild & Quest Board:** Selesai. Interior Balai Guild (`GuildInterior`), NPC Guild Master (`Kapten Arya`), `QuestData`, Autoload `QuestManager`, `QuestBoardUI` (Papan Quest & shortcut `[Q]`), serta 3 quest awal + HUD Quest Tracker telah selesai dan lulus uji.
- **Milestone F5 — Combat Foundation:** Selesai. Komponen modular `HealthComponent`, `Hitbox`, `Hurtbox`, `PlayerCombat` (serangan pedang 4-arah, knockback, i-frame, floating damage), `wooden_sword`, HP bar di `FarmingHUD`, serta respawn aman ke rumah saat kalah telah selesai dan lulus uji.
- **Milestone F6 — Monster System:** Selesai. `MonsterData`, scene reusable `Monster` (AI Idle/Chase/Attack, mini HP bar, knockback), `LootDrop` ke `InventoryManager`, `slime_hijau` & `kelelawar_gua`, serta encounter awal di `DungeonWorld` telah selesai dan lulus uji.
- **Milestone F7 — Cave & Dungeon:** Selesai. `DungeonWorld` (`36x24`) memiliki 3 ruangan modular (Aula Masuk Aman, Aula Kristal, Ruang Harta), obor/kristal/stalagmit, 2 `DungeonChest`, 5 encounter monster, dan sinyal `dungeon_cleared`.

## 2. Implemented in Milestone F7
- `scenes/world/dungeon_world.tscn`, `scripts/world/dungeon_world.gd`: layout dungeon 3-ruangan modular dengan `CaveAmbient`, prasasti, 5 monster encounter, dan pelacakan `dungeon_cleared`.
- `scenes/world/dungeon_chest.tscn`, `scripts/world/dungeon_chest.gd`, `assets/environment/dungeon_props.png`: peti harta karun satu kali ke `EconomyManager` & `InventoryManager`, serta dekorasi gua.

## 3. Next Steps
1. Menunggu persetujuan User untuk masuk ke tahap **Planning Milestone F8 — Quest Integration**.
