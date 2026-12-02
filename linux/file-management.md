# **Linux File Management**

Dokumen ini membahas perintah dasar Linux untuk mengelola file dan direktori melalui terminal. Command ini sering digunakan dalam workflow IC Design, seperti mengatur file RTL, library, script Tcl, dan hasil report dari EDA tools.

## **1. Melihat Isi Direktori (**`ls`**)**

Gunakan `ls` untuk menampilkan file dan direktori pada lokasi saat ini.

```
ls
```

Beberapa opsi yang sering digunakan:

| Command   | Fungsi                                                            |
| --------- | ----------------------------------------------------------------- |
| `ls`      | Menampilkan isi direktori                                         |
| `ls -l`   | Menampilkan detail file, permission, ukuran, dan waktu modifikasi |
| `ls -a`   | Menampilkan file tersembunyi                                      |
| `ls -lh`  | Menampilkan ukuran file dalam format yang mudah dibaca            |
| `ls -lah` | Menampilkan seluruh file beserta detailnya                        |

Contoh:

```
ls -lah
```

## **2. Melihat Direktori Saat Ini (**`pwd`**)**

Gunakan `pwd` (*Print Working Directory*) untuk mengetahui lokasi direktori saat ini.

```
pwd
```

Contoh output:

```
/home/user/project
```

## **3. Berpindah Direktori (**`cd`**)**

Gunakan `cd` (*Change Directory*) untuk berpindah ke direktori lain.

```
cd project
```

Beberapa penggunaan yang umum:

| Command              | Fungsi                          |
| -------------------- | ------------------------------- |
| `cd folder`          | Masuk ke direktori              |
| `cd ..`              | Naik satu tingkat direktori     |
| `cd ../..`           | Naik dua tingkat direktori      |
| `cd ~`               | Kembali ke home directory       |
| `cd /path/to/folder` | Masuk menggunakan absolute path |
| `cd -`               | Kembali ke direktori sebelumnya |

Contoh:

```
cd ~/project/rtl
```

## **4. Membuat Direktori (**`mkdir`**)**

Gunakan `mkdir` (*Make Directory*) untuk membuat direktori baru.

```
mkdir reports
```

Untuk membuat beberapa direktori sekaligus:

```
mkdir rtl scripts reports
```

Gunakan opsi `-p` untuk membuat direktori beserta parent directory jika belum tersedia.

```
mkdir -p project/rtl/src
```

## **5. Membuat File Kosong (**`touch`**)**

Gunakan `touch` untuk membuat file kosong jika file tersebut belum tersedia.

```
touch design.sv
```

Contoh membuat beberapa file sekaligus:

```
touch setup.tcl floorplan.tcl route.tcl
```

Jika file sudah tersedia, `touch` akan memperbarui timestamp modifikasinya tanpa menghapus isi file.

## **6. Menyalin File dan Direktori (**`cp`**)**

Gunakan `cp` (*Copy*) untuk menyalin file atau direktori.

**Menyalin file:**

```
cp design.sv backup_design.sv
```

**Menyalin file ke direktori lain:**

```
cp design.sv rtl/
```

**Menyalin direktori beserta seluruh isinya:**

```
cp -r project/ backup_project/
```

| Command               | Fungsi                                  |
| --------------------- | --------------------------------------- |
| `cp file tujuan`      | Menyalin file                           |
| `cp -r folder tujuan` | Menyalin direktori secara rekursif      |
| `cp -i file tujuan`   | Meminta konfirmasi sebelum menimpa file |

## **7. Memindahkan atau Mengubah Nama File (**`mv`**)**

Gunakan `mv` (*Move*) untuk memindahkan file atau mengubah nama file.

**Memindahkan file:**

```
mv design.sv rtl/
```

**Mengubah nama file:**

```
mv design_old.sv design_new.sv
```

**Memindahkan sekaligus mengubah nama file:**

```
mv design.sv rtl/top_module.sv
```

## **8. Menghapus File dan Direktori (**`rm`**)**

Gunakan `rm` (*Remove*) untuk menghapus file atau direktori.

**Menghapus file:**

```
rm design.sv
```

**Menghapus beberapa file:**

```
rm file1.sv file2.sv
```

**Menghapus direktori beserta seluruh isinya:**

```
rm -r old_project/
```

| Command         | Fungsi                               |
| --------------- | ------------------------------------ |
| `rm file`       | Menghapus file                       |
| `rm -r folder/` | Menghapus direktori beserta isinya   |
| `rm -i file`    | Meminta konfirmasi sebelum menghapus |

**Warning:** Perintah `rm` tidak memindahkan file ke Trash. File yang dihapus umumnya tidak dapat dikembalikan dengan mudah. Periksa path sebelum menjalankan `rm -r` atau menggunakan opsi `-f`.

## **9. Mencari File (**`find`**)**

Gunakan `find` untuk mencari file atau direktori berdasarkan nama maupun tipe.

**Mencari file berdasarkan nama:**

```
find . -name "design.sv"
```

**Mencari seluruh file SystemVerilog:**

```
find . -name "*.sv"
```

**Mencari direktori berdasarkan nama:**

```
find . -type d -name "reports"
```

**Mencari file dengan ekstensi&#x20;**`.lib`**:**

```
find . -type f -name "*.lib"
```

## **10. Contoh Penggunaan dalam Workflow IC Design**

Misalnya, ingin menyiapkan struktur direktori untuk proyek RTL dan menyimpan hasil implementasi Innovus.

```
mkdir -p project/{rtl,scripts,lib,reports,db}
```

Struktur direktori yang dihasilkan:

```
project/
├── rtl/
├── scripts/
├── lib/
├── reports/
└── db/
```

Kemudian, salin RTL ke direktori proyek dan buat direktori untuk menyimpan checkpoint:

```
cp top_module.sv project/rtl/
touch project/scripts/floorplan.tcl
```

Dengan command dasar tersebut, pengelolaan file proyek IC Design dapat dilakukan langsung melalui terminal tanpa perlu menggunakan file manager GUI.

**Catatan:** Command di atas merupakan command dasar Linux yang dapat digunakan pada berbagai distribusi, termasuk Ubuntu, Debian, Arch Linux dan lain lain.
