# **Save & Load Design Database (**`write_db`**&#x20;/&#x20;**`read_db`**)**

Dokumen ini menjelaskan cara menyimpan (*save*) dan memuat ulang (*load*) design database menggunakan **Common UI (CUI)** pada Cadence Innovus. Dengan menyimpan database pada setiap tahapan implementasi, proses *Floorplan*, *Placement*, *Clock Tree Synthesis (CTS)*, dan *Routing* dapat dilanjutkan tanpa harus mengulang seluruh proses dari awal.

## **1. Menyimpan Design Database**

Gunakan `write_db` untuk menyimpan kondisi desain pada tahapan tertentu.

```
write_db db/post_route.db
```

Simpan database pada beberapa checkpoint utama, misalnya:

```
write_db db/01_floorplan.db
write_db db/02_place.db
write_db db/03_cts.db
write_db db/04_route.db
```

Pastikan direktori `db` sudah tersedia sebelum menjalankan command.

```
file mkdir db
```

## **2. Memuat Ulang Design Database**

Gunakan `read_db` untuk memuat database yang sebelumnya telah disimpan.

```
read_db db/post_route.db
```

Database yang dimuat dapat digunakan untuk melanjutkan proses implementasi, melakukan *Timing Analysis*, membuat report, atau melakukan debugging.

## **3. Alur Kerja yang Disarankan**

Simpan database setelah setiap tahapan utama agar proses iterasi lebih mudah dilakukan.

Contoh struktur direktori:

```
db/
├── 01_floorplan.db
├── 02_place.db
├── 03_cts.db
└── 04_route.db
```

Beberapa hal yang perlu diperhatikan:

- **Simpan checkpoint secara berkala:** Simpan database setelah tahapan implementasi penting selesai.
- **Gunakan nama yang jelas:** Penamaan berdasarkan tahapan mempermudah identifikasi progres desain.
- **Jangan menimpa checkpoint sebelumnya:** Simpan setiap tahapan dengan nama berbeda agar database sebelumnya tetap tersedia.
- **Gunakan database untuk debugging:** Muat kembali checkpoint yang diperlukan tanpa harus menjalankan seluruh proses dari awal.

## **4. Command Summary**

| Command      | Fungsi                                     |
| ------------ | ------------------------------------------ |
| `write_db`   | Menyimpan design database                  |
| `read_db`    | Memuat design database                     |
| `file mkdir` | Membuat direktori untuk menyimpan database |

**Note:** Pastikan format dan lokasi database yang digunakan pada `read_db` sesuai dengan hasil penyimpanan dari `write_db`.
