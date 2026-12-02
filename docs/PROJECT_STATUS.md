# Project Status — Bumi Tandur

**Last Updated:** 2026-12-02  
**Active Milestone:** Milestone F1 — World Map & Location Structure (Completed, awaiting User Approval)

---

## 1. Completed Milestones
- **Baseline (Milestones 0 – 11):** Selesai.
- **Milestone F0 — Existing Project Audit & Expansion Planning:** Selesai.
- **Milestone F1 — World Map & Location Structure:** Selesai. `WorldRegistry`, `WorldMapUI` (tombol **V**), jalur utara `VillageWorld ↔ ScenicWorld ↔ DungeonWorld`, serta verifikasi save/load lintas area telah selesai dan lulus uji.

## 2. Implemented in Milestone F1
- `scripts/world/world_registry.gd`: daftar 5 area terhubung (`Rumah Petani`, `Lahan Pertanian`, `Desa Tandur`, `Sungai & Air Terjun`, `Gua & Dungeon`).
- `scenes/ui/world_map_ui.tscn` & `scripts/ui/world_map_ui.gd`: UI Peta Dunia yang menyorot lokasi aktif pemain.
- `scenes/world/scenic_world.tscn` & `scripts/world/scenic_world.gd`: area alam stub dengan portal selatan (`VillageWorld`) & portal timur (`DungeonWorld`).
- `scenes/world/dungeon_world.tscn` & `scripts/world/dungeon_world.gd`: area gua/dungeon stub dengan portal barat (`ScenicWorld`).
- `scripts/world/village_world.gd`, `scenes/world/village_world.tscn`, `scripts/main/main.gd`, `scenes/main/main.tscn`, `project.godot`: gerbang utara desa, input `toggle_map` (**V**), dan sinkronisasi lokasi aktif.

## 3. Next Steps
1. Menunggu persetujuan User untuk masuk ke tahap **Planning Milestone F2 — Village & Market District**.
