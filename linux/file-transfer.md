# **Linux File Transfer & Remote Access**

Dokumen ini membahas perintah dasar Linux untuk mengakses remote server dan melakukan transfer file melalui jaringan. Command ini sering digunakan dalam workflow IC Design untuk mengirim RTL, library, script Tcl, dan mengambil hasil report dari server EDA.

## **1. Mengakses Remote Server (**`ssh`**)**

Gunakan `ssh` (*Secure Shell*) untuk mengakses komputer atau server lain melalui jaringan secara aman.

Sintaks dasar:

```
ssh username@hostname
```

Contoh:

```
ssh user@192.168.1.100
```

Jika server menggunakan port SSH selain port default (`22`), gunakan opsi `-p`.

```
ssh -p 2222 user@192.168.1.100
```

Setelah berhasil terhubung, terminal akan menjalankan shell pada remote server.

Untuk keluar dari remote server:

```
exit
```

## **2. Mengirim File ke Remote Server (**`scp`**)**

Gunakan `scp` (*Secure Copy*) untuk menyalin file dari komputer lokal ke remote server melalui SSH.

Sintaks dasar:

```
scp file username@hostname:/path/to/destination/
```

Contoh mengirim file RTL:

```
scp top_module.sv user@192.168.1.100:~/project/rtl/
```

**Mengirim beberapa file sekaligus:**

```
scp top_module.sv testbench.sv user@192.168.1.100:~/project/rtl/
```

**Mengirim seluruh direktori:**

Gunakan opsi `-r` untuk menyalin direktori beserta seluruh isinya.

```
scp -r rtl/ user@192.168.1.100:~/project/
```

**Menggunakan port SSH khusus:**

```
scp -P 2222 top_module.sv user@192.168.1.100:~/project/rtl/
```

## **3. Mengambil File dari Remote Server (**`scp`**)**

Selain mengirim file, `scp` juga dapat digunakan untuk mengambil file dari remote server ke komputer lokal.

Sintaks dasar:

```
scp username@hostname:/path/to/file destination/
```

Contoh mengambil timing report dari server EDA:

```
scp user@192.168.1.100:~/project/reports/timing_setup.rpt ./
```

Tanda `./` menunjukkan direktori lokal saat ini.

**Mengambil seluruh direktori report:**

```
scp -r user@192.168.1.100:~/project/reports/ ./
```

## **4. Transfer File Interaktif (**`sftp`**)**

Gunakan `sftp` (*SSH File Transfer Protocol*) untuk melakukan transfer file melalui sesi interaktif.

Hubungkan ke server:

```
sftp user@192.168.1.100
```

Beberapa command yang sering digunakan:

| Command         | Fungsi                             |
| --------------- | ---------------------------------- |
| `ls`            | Melihat isi direktori remote       |
| `lls`           | Melihat isi direktori lokal        |
| `pwd`           | Melihat lokasi direktori remote    |
| `lpwd`          | Melihat lokasi direktori lokal     |
| `cd`            | Berpindah direktori remote         |
| `lcd`           | Berpindah direktori lokal          |
| `get file`      | Mengambil file dari server         |
| `put file`      | Mengirim file ke server            |
| `get -r folder` | Mengambil direktori beserta isinya |
| `put -r folder` | Mengirim direktori beserta isinya  |
| `exit`          | Keluar dari sesi SFTP              |

Contoh mengambil report:

```
get timing_setup.rpt
```

Contoh mengirim script Tcl:

```
put floorplan.tcl
```

## **5. Sinkronisasi File (**`rsync`**)**

Gunakan `rsync` untuk menyalin dan menyinkronkan file atau direktori. Berbeda dengan `scp`, `rsync` dapat menghindari transfer ulang data yang tidak berubah sehingga lebih efisien untuk transfer berulang.

Sintaks dasar:

```
rsync -av source/ destination/
```

Beberapa opsi yang sering digunakan:

| Opsi | Fungsi                                                                           |
| ---- | -------------------------------------------------------------------------------- |
| `-a` | Archive mode, mempertahankan atribut file dan menyalin direktori secara rekursif |
| `-v` | Menampilkan detail proses transfer                                               |
| `-z` | Mengompresi data selama transfer                                                 |
| `-P` | Menampilkan progress dan mempertahankan file parsial                             |

**Mengirim direktori ke remote server:**

```
rsync -av rtl/ user@192.168.1.100:~/project/rtl/
```

**Mengambil direktori dari remote server:**

```
rsync -av user@192.168.1.100:~/project/reports/ ./reports/
```

**Menampilkan progress transfer:**

```
rsync -avP project/ user@192.168.1.100:~/project/
```

**Note:** Perhatikan penggunaan `/` pada akhir path. `rsync -av folder/ tujuan/` menyalin isi folder, sedangkan `rsync -av folder tujuan/` menyalin folder beserta namanya.

## **6. Contoh Penggunaan dalam Workflow IC Design**

Misalnya, kamu memiliki project RTL di komputer lokal dan ingin menjalankan proses Synthesis serta Place & Route pada remote server.

**1. Mengirim project ke server:**

```
scp -r project/ user@192.168.1.100:~/
```

**2. Mengakses remote server:**

```
ssh user@192.168.1.100
```

**3. Menjalankan proses EDA pada server:**

```
cd ~/project
```

Setelah proses selesai, misalnya report tersimpan di direktori `reports/`.

**4. Mengambil hasil report ke komputer lokal:**

```
scp -r user@192.168.1.100:~/project/reports/ ./
```

Struktur direktori lokal setelah transfer:

```
project/
├── rtl/
├── scripts/
└── reports/
    ├── area.rpt
    ├── timing_setup.rpt
    └── timing_hold.rpt
```

## **7. Command Summary**

| Command | Fungsi                                    |
| ------- | ----------------------------------------- |
| `ssh`   | Mengakses remote server                   |
| `scp`   | Mengirim dan mengambil file melalui SSH   |
| `sftp`  | Melakukan transfer file secara interaktif |
| `rsync` | Menyinkronkan file dan direktori          |

**Catatan:** Pastikan remote server dapat diakses melalui jaringan dan kamu memiliki username serta autentikasi yang sesuai. Untuk transfer file berukuran besar atau sinkronisasi project yang dilakukan berulang kali, `rsync` biasanya lebih efisien dibandingkan `scp`.
