# Project Status — Bumi Tandur

**Last Updated:** 2026-12-01  
**Active Milestone:** Milestone 7 — NPC & Dialogue (Completed, awaiting User Approval)

---

## 1. Completed Milestones
- **Milestone 0–6:** Selesai (termasuk fitur Interior Rumah dengan Kasur, Diary Save, Cermin, Lemari, dan Peti Penyimpanan).
- **Milestone 7 — NPC & Dialogue:** Selesai. Sistem NPC data-driven (`NPCData`), scene NPC reusable, dialog multi-halaman (`MessageBox`), jadwal berbasis `TimeManager`, dan 2 NPC (`Pak Budi` & `Bu Sari`) telah diimplementasikan dan lulus uji.

## 2. Implemented in Milestone 7
- `scripts/npc/npc_data.gd` & `data/npc/`: `pak_budi.tres`, `bu_sari.tres`.
- `assets/characters/npcs_placeholder.png`: sprite placeholder 2 NPC × 4 arah.
- `scripts/ui/message_box.gd`: mendukung `show_dialogue(speaker, lines)` multi-halaman.
- `scenes/npc/npc.tscn`, `scripts/npc/npc.gd`, `scripts/npc/npc_interactable.gd`: NPC berjalan mengikuti jadwal `TimeManager`, menghadap pemain saat diajak bicara, dan memancarkan `npc_talked` (siap untuk integrasi toko di Milestone 8).

## 3. Next Steps
1. User memfokuskan Godot Editor untuk meng-import `npcs_placeholder.png` dan menguji dialog & jadwal NPC (`F5`).
2. User memberikan persetujuan untuk melanjutkan ke **Milestone 8 — Economy & Shop**.
