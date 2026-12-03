# Project Status — Bumi Tandur

**Last Updated:** 2026-12-03  
**Active Milestone:** Milestone F10 — Save/Load Integration & World Polish (Completed — Fantasy Expansion Complete!)

---

## 1. Completed Milestones
- **Baseline (Milestones 0 – 11):** Selesai.
- **Milestone F0 – F9:** Selesai (World Map ilustrasi + Minimap wajah/aset, Village Plaza & Market District, Scenic River & Waterfall, Adventurer Guild & Quest Board/Integration, Combat Foundation, Monster System, Cave & Dungeon, Fantasy Tools & Equipment).
- **Milestone F10 — Save/Load Integration & World Polish:** Selesai. `SaveManager` v3 menyimpan & memuat `quests`, `player_hp`, dan `dungeon.opened_chests` secara backward-compatible; seluruh regression test `F2–F10` lulus.

## 2. Implemented in Milestone F10
- `scripts/core/save_manager.gd`: format save v3 dengan `quests`, `player_hp`, dan `dungeon.opened_chests` (tetap kompatibel dengan save v2).
- `scripts/world/dungeon_chest.gd`, `scripts/main/main.gd`: sinkronisasi status `DungeonChest` dan HP pemain saat Save/Load.
- `tests/test_milestone_f10.gd`: verifikasi roundtrip Save/Load v3 dan regression suite `F2–F10`.

## 3. Next Steps
- Seluruh **Baseline (0–11)** dan **Fantasy Expansion (F0–F10)** telah selesai dan siap untuk playtesting penuh di Godot Editor (`F5`).
