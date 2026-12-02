# **Linux Text Editor & File Viewing**

Dokumen ini membahas perintah dasar untuk membaca, membuat, dan mengedit file melalui Linux. Command ini sering digunakan dalam workflow IC Design, seperti mengedit file RTL (`.v`, `.sv`), script Tcl (`.tcl`), konfigurasi, serta membaca hasil report dari EDA tools.

## **1. Menampilkan Isi File (**`cat`**)**

Gunakan `cat` (*Concatenate*) untuk menampilkan isi file secara langsung di terminal.

```
cat design.sv
```

Beberapa penggunaan lainnya:

| Command           | Fungsi                                           |
| ----------------- | ------------------------------------------------ |
| `cat file`        | Menampilkan isi file                             |
| `cat file1 file2` | Menampilkan isi beberapa file secara berurutan   |
| `cat > file.txt`  | Membuat atau menimpa file melalui input terminal |
| `cat >> file.txt` | Menambahkan teks ke akhir file                   |

Contoh menggabungkan isi dua file:

```
cat header.txt design.sv
```

**Note:** `cat` cocok untuk file pendek. Untuk file panjang, gunakan `less` agar lebih mudah membaca isinya.

## **2. Membaca File (**`less`**)**

Gunakan `less` untuk membaca file secara interaktif tanpa menampilkan seluruh isi file sekaligus di terminal.

```
less timing_report.rpt
```

Navigasi yang sering digunakan:

| Tombol     | Fungsi                     |
| ---------- | -------------------------- |
| `Space`    | Halaman berikutnya         |
| `b`        | Halaman sebelumnya         |
| `Enter`    | Scroll satu baris ke bawah |
| `/keyword` | Mencari teks               |
| `n`        | Hasil pencarian berikutnya |
| `N`        | Hasil pencarian sebelumnya |
| `g`        | Menuju awal file           |
| `G`        | Menuju akhir file          |
| `q`        | Keluar                     |

Contoh mencari informasi WNS dalam timing report:

```
/WNS
```

## **3. Melihat Bagian Awal File (**`head`**)**

Gunakan `head` untuk menampilkan beberapa baris pertama dari sebuah file.

```
head timing_report.rpt
```

Secara default, `head` menampilkan 10 baris pertama.

Untuk menentukan jumlah baris:

```
head -n 20 timing_report.rpt
```

## **4. Melihat Bagian Akhir File (**`tail`**)**

Gunakan `tail` untuk menampilkan beberapa baris terakhir dari sebuah file.

```
tail timing_report.rpt
```

Untuk menentukan jumlah baris:

```
tail -n 20 timing_report.rpt
```

Gunakan opsi `-f` untuk memantau perubahan file secara langsung.

```
tail -f innovus.log
```

Command ini berguna ketika sedang menjalankan proses Synthesis atau Place & Route dan ingin memantau log yang terus diperbarui.

Tekan `Ctrl + C` untuk menghentikan pemantauan.

## **5. Mengedit File Menggunakan Gedit (**`gedit`**)**

`gedit` merupakan text editor berbasis GUI yang relatif mudah digunakan karena memiliki tampilan seperti text editor pada umumnya.

Buka file melalui terminal:

```
gedit design.sv
```

Untuk membuka beberapa file sekaligus:

```
gedit design.sv floorplan.tcl
```

Beberapa shortcut yang sering digunakan:

| Shortcut           | Fungsi               |
| ------------------ | -------------------- |
| `Ctrl + N`         | Membuat dokumen baru |
| `Ctrl + O`         | Membuka file         |
| `Ctrl + S`         | Menyimpan file       |
| `Ctrl + Shift + S` | Save As              |
| `Ctrl + F`         | Mencari teks         |
| `Ctrl + H`         | Find and Replace     |
| `Ctrl + Z`         | Undo                 |
| `Ctrl + Shift + Z` | Redo                 |

Contoh penggunaan dalam workflow IC Design:

```
gedit scripts/floorplan.tcl
gedit rtl/top_module.sv
gedit reports/timing_setup_summary.rpt
```

**Note:** Gedit membutuhkan lingkungan desktop grafis (GUI). Jika bekerja melalui SSH ke server tanpa X11 forwarding atau remote desktop, aplikasi GUI mungkin tidak dapat dibuka.

## **6. Mengedit File Menggunakan Nano (**`nano`**)**

`nano` merupakan text editor berbasis terminal dengan penggunaan yang relatif sederhana. Pengguna dapat langsung mengetik dan mengedit teks tanpa perlu memahami mode editor.

Buka file:

```
nano floorplan.tcl
```

Jika file belum tersedia, Nano akan membuat file baru ketika disimpan.

Shortcut yang sering digunakan:

| Shortcut   | Fungsi                         |
| ---------- | ------------------------------ |
| `Ctrl + O` | Menyimpan file                 |
| `Ctrl + X` | Keluar dari Nano               |
| `Ctrl + W` | Mencari teks                   |
| `Ctrl + K` | Memotong satu baris            |
| `Ctrl + U` | Menempelkan teks yang dipotong |
| `Ctrl + G` | Membuka bantuan                |

Contoh penggunaan:

```
nano scripts/floorplan.tcl
```

## **7. Mengedit File Menggunakan Vim (**`vim`**)**

`vim` merupakan text editor berbasis terminal yang menggunakan sistem mode untuk melakukan pengeditan. Vim memiliki banyak fitur navigasi dan editing yang membuatnya efisien setelah terbiasa digunakan.

Buka file:

```
vim design.sv
```

Terdapat tiga mode dasar yang perlu diketahui:

| Mode         | Fungsi                                     |
| ------------ | ------------------------------------------ |
| Normal Mode  | Navigasi dan menjalankan perintah          |
| Insert Mode  | Menulis dan mengedit teks                  |
| Command Mode | Menjalankan perintah seperti save dan quit |

**Shortcut dasar Vim:**

| Shortcut   | Fungsi                           |
| ---------- | -------------------------------- |
| `i`        | Masuk Insert Mode                |
| `Esc`      | Kembali ke Normal Mode           |
| `:w`       | Menyimpan file                   |
| `:q`       | Keluar dari Vim                  |
| `:wq`      | Menyimpan dan keluar             |
| `:q!`      | Keluar tanpa menyimpan perubahan |
| `dd`       | Menghapus satu baris             |
| `yy`       | Menyalin satu baris              |
| `p`        | Menempelkan teks                 |
| `/keyword` | Mencari teks                     |
| `gg`       | Menuju awal file                 |
| `G`        | Menuju akhir file                |

Contoh penggunaan:

```
vim scripts/floorplan.tcl
```

Alur paling dasar:

1. Tekan `i` untuk mulai mengedit.
2. Lakukan perubahan pada teks.
3. Tekan `Esc` untuk kembali ke Normal Mode.
4. Ketik `:wq`, lalu tekan `Enter` untuk menyimpan dan keluar.

## **8. Contoh Penggunaan dalam Workflow IC Design**

Misalnya, setelah menjalankan proses Place & Route di Innovus, kamu ingin memeriksa timing report dan log.

```
# Melihat ringkasan timing report
cat reports/timing_setup_summary.rpt

# Membaca report secara interaktif
less reports/timing_setup.rpt

# Melihat 20 baris pertama
head -n 20 reports/timing_setup.rpt

# Melihat 20 baris terakhir
tail -n 20 reports/timing_setup.rpt

# Memantau log Innovus secara langsung
tail -f innovus.log
```

Untuk mengedit script Tcl atau RTL, kamu dapat menggunakan salah satu text editor berikut:

```
# GUI editor
gedit scripts/floorplan.tcl

# Terminal editor sederhana
nano scripts/floorplan.tcl

# Terminal editor dengan fitur navigasi lebih lengkap
vim scripts/floorplan.tcl
```

## **9. Rekomendasi Urutan Belajar**

Untuk pengguna yang baru mengenal Linux, pelajari text editor secara bertahap:

1. **Gedit** – Mulai dengan mengedit file melalui tampilan GUI.
2. **Nano** – Biasakan mengedit file langsung dari terminal.
3. **Vim** – Pelajari navigasi dan editing menggunakan mode editor.

Tidak perlu langsung menguasai Vim. Untuk tahap awal, kemampuan membaca report, mengedit RTL, dan mengubah script Tcl sudah cukup untuk mendukung pekerjaan dasar di Lab IC.

**Catatan:** `cat`, `less`, `head`, dan `tail` digunakan untuk membaca file, sedangkan `gedit`, `nano`, dan `vim` digunakan untuk mengedit file. Biasakan menggunakan `less` untuk membaca report berukuran besar agar output terminal tidak dipenuhi seluruh isi file.
