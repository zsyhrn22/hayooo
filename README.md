# Hayooo (Flutter · Android)

**Hayooo** adalah game *social deduction* offline untuk 3+ pemain dengan 1 HP, berbasis kata mirip (`Mortal`, `Vampire`, `Phantom`, `Jester`, `Reaper`). Folder ini berisi dokumentasi prapengembangan lengkap sebelum eksekusi `flutter create` dan penulisan kode.

> **Status saat ini:** Dokumentasi arsitektur, desain handoff, keamanan, pengujian, rencana, dan tiket siap digunakan. Toolchain (`flutter`, `dart`, `java`, `ANDROID_HOME`) belum terpasang di mesin ini, jadi inisialisasi proyek dilakukan lewat [SETUP_GUIDE.md](./docs/SETUP_GUIDE.md) dan tiket `T-001`.

## Peta Dokumen

| Dokumen | Isi Utama |
| --- | --- |
| [docs/SETUP_GUIDE.md](./docs/SETUP_GUIDE.md) | Instalasi Flutter/JDK/Android SDK di Linux, `flutter create`, git init, struktur aset, dan template CI |
| [docs/TECH_STACK.md](./docs/TECH_STACK.md) | Pilihan stack, versi paket terverifikasi (Desember 2026), library yang sengaja dihindari, dan ADR |
| [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md) | Arsitektur deep module, state machine ronde, skema Drift, routing `go_router`, seam & adapter |
| [docs/DESIGN_HANDOFF.md](./docs/DESIGN_HANDOFF.md) | Token visual, variable font `Bricolage Grotesque` + `DM Sans`, mapping 47 layar, aset, dan gesture `secret-sleeve.svg` |
| [docs/SECURITY_PRIVACY.md](./docs/SECURITY_PRIVACY.md) | Threat model STRIDE, `FLAG_SECURE` & tirai privasi `P06`, limitasi Play Billing offline v1, R8/signing, Data Safety |
| [docs/TESTING_STRATEGY.md](./docs/TESTING_STRATEGY.md) | Piramida tes, matriks aturan & simulasi skor, QA bank 300 kata, tes privasi/TalkBack, sandbox Play Billing |
| [docs/PLAN.md](./docs/PLAN.md) | Milestone `M0–M6`, grafik dependensi, jalur kritis, risiko, dan Definition of Done |
| [docs/TICKETS.md](./docs/TICKETS.md) | Daftar tiket eksekusi `T-001` s.d. `T-034` beserta scope, acceptance criteria, dan verifikasi |

## Sumber Desain & Aturan (Read-Only Reference)

Seluruh sumber kebenaran desain dan gameplay berada di [Workspace/Designs/Hayooo](file:///home/zsyhrn22/Workspace/Designs/Hayooo):

- [GAME_RULES.md](file:///home/zsyhrn22/Workspace/Designs/Hayooo/GAME_RULES.md) · aturan inti, 5 peran, komposisi valid, dan sistem skor
- [FEATURES.md](file:///home/zsyhrn22/Workspace/Designs/Hayooo/FEATURES.md) · 23 fitur MVP v1 dan backlog v2
- [WORD_LIST.md](file:///home/zsyhrn22/Workspace/Designs/Hayooo/WORD_LIST.md) · 10 kategori, 300 pasangan kata (6 Gratis / 4 Premium)
- [DESIGN.md](file:///home/zsyhrn22/Workspace/Designs/Hayooo/DESIGN.md) · token warna, tipografi, layout, dan aturan interaksi
- [hayooo.figcraft](file:///home/zsyhrn22/Workspace/Designs/Hayooo/hayooo.figcraft) · file desain produksi v4.1 (4 halaman, 47 layar)
- [assets/manifest.json](file:///home/zsyhrn22/Workspace/Designs/Hayooo/assets/manifest.json) · inventaris 154 berkas aset siap salin

## Prinsip Inti v1

1. **Offline-first, 1 HP, tanpa akun**: tidak ada login, backend, iklan, atau analitik di v1.
2. **Privasi kata sebagai fitur utama**: kartu seragam untuk semua peran, `FLAG_SECURE` pada layar rahasia dan background, tombol Kembali tidak pernah membuka kartu pemain sebelumnya.
3. **Domain murni & mudah diuji**: seluruh logika peran, acak kata, pembicara pertama, efek Reaper/Jester, dan skor hidup di Dart murni tanpa dependensi Flutter.
4. **Cakupan ketat**: semua fitur MVP v1 selesai terlebih dulu sebelum menyentuh backlog v2.
