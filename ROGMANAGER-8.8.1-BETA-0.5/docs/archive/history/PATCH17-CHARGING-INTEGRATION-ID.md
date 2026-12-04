# Patch17 — Integrasi fitur charging Fast Charging v1.52 ke ROG MANAGER

## Batas perubahan
- Hanya backend/payload dan metadata integrasi yang berkaitan dengan charging.
- UI native 0.3.9-dev2 tidak diubah.
- Kode ROG Switcher, Device Faker, Toast Helper, Battery Monitor UI, dan fitur non-charging tidak diubah.

## Fitur charging yang dibawa
- Current Limit / Boost path (konfigurasi batas FCC; nilai tidak dipaksa ke 500 mA).
- Charge Limit: HOLD pada level stop dan RELEASE pada level resume / ketika charger dilepas.
- Thermal Control, termasuk pengaman termal bawaan yang sudah ada pada backend.
- Kapasitas statistik manual/auto.
- Charging monitor, session summary, min/max current & power range.
- Reset, boot reapply, daemon, integrity check dan diagnostics.

## Perubahan Patch17
- Backend FCC adaptif: mendahulukan pasangan `qcom-battery/restrict_cur` + `restrict_chg` jika keduanya tersedia.
- Jika interface QCOM tidak tersedia, fallback hanya ke satu node FCC `battery/constant_charge_current_max` atau `main/constant_charge_current_max` yang berhasil ditulis dan dibaca ulang.
- Tidak menulis massal semua node; USB ICL tidak dipakai sebagai FCC.
- Tidak menjalankan `chmod` pada sysfs.
- Journal terpisah untuk nilai FCC QCOM dan enable vote. Restore dilakukan dengan menonaktifkan vote dahulu, lalu mengembalikan nilai FCC awal.
- `applied` menampilkan backend yang dipilih dan status enable QCOM.
- Audit read-only menampilkan metadata/nilai node QCOM.
- Payload version dinaikkan ke 5 agar backend baru dipasang ulang melalui installer yang membuat backup.

## Verifikasi sandbox
- `sh -n` seluruh shell payload: PASS.
- `sha256sum -c` manifest FC: PASS.
- Simulasi sysfs terisolasi: Current Limit 4200 mA -> `restrict_cur=4200000`, `restrict_chg=1`, status `APPLIED`; perintah OFF mengembalikan nilai asli `restrict_cur=1000000`, `restrict_chg=0`: PASS.

## Belum diverifikasi
- Efek pembatasan FCC aktual pada perangkat.
- Charge Limit release saat charger dicabut dan saat level resume tercapai.
- Reboot persistence di perangkat.
- Thermal Control pada kondisi suhu tinggi.
- APK build/compile: sandbox ini tidak memiliki Android SDK/Gradle executable.

Legacy Fast Charging module tidak dinonaktifkan oleh patch ini. Lakukan uji perangkat sebelum cutover.
