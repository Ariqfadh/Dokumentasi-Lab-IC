
```
# Conformal – Logic Equivalence Checking

Dokumentasi ini membahas proses **Logic Equivalence Checking (LEC) menggunakan Cadence Conformal**. LEC merupakan proses untuk memverifikasi apakah dua implementasi desain memiliki perilaku logika yang ekuivalen.

Pada synthesis flow, LEC digunakan untuk membandingkan RTL design sebelum synthesis (Golden Design) dengan gate-level netlist hasil synthesis (Revised Design).

Tujuannya adalah memastikan bahwa proses synthesis tidak mengubah fungsi logika dari desain RTL.

## 1. LEC Flow

Secara umum, proses Logic Equivalence Checking terdiri dari beberapa tahapan:
```

RTL Design\
(Golden)\
|\
|\
v\
Read Golden Design\
|\
|\
v\
Read Revised Design\
|\
v\
Library Setup\
|\
v\
Compare Point Setup\
|\
v\
Run Compare\
|\
v\
Analyze Results\
|\
v\
Verification Report

```

## 2. Struktur Direktori

Contoh struktur direktori yang digunakan:
```

comb_mult/\
├── rtl/\
│   └── comb_mult.sv\
├── syn/\
│   └── outputs/\
│       └── comb_mult_netlist.v\
└── conformal/\
├── run_lec.do\
├── lec.log\
└── conformal.md

````

Keterangan:

| Direktori/File | Fungsi |
|---|---|
| `rtl/` | Menyimpan RTL design sebagai Golden Design. |
| `syn/outputs/` | Menyimpan gate-level netlist hasil synthesis sebagai Revised Design. |
| `run_lec.do` | Script Tcl untuk menjalankan proses LEC. |
| `lec.log` | Log hasil eksekusi Conformal. |
| `conformal.md` | Dokumentasi proses Logic Equivalence Checking. |

## 3. Library Setup

Tahap pertama adalah membaca standard-cell library yang digunakan oleh gate-level netlist.

Contoh konfigurasi:

```tcl
set log file lec.log -replace

read library -both -liberty \
    /home/abid/Cadence/tsmcn65/tcbn65lpbwp7ttc_ccs.lib \
    /home/abid/Cadence/tsmcn65/tphn65lpnv2od3_sltc.lib
````

Penjelasan:

| Command        | Fungsi                                                                |
| -------------- | --------------------------------------------------------------------- |
| `set log file` | Menentukan nama file log dan mengganti log sebelumnya jika sudah ada. |
| `read library` | Membaca library yang digunakan selama proses LEC.                     |
| `-both`        | Menggunakan library untuk Golden dan Revised Design.                  |
| `-liberty`     | Menentukan format library yang dibaca, yaitu Liberty.                 |

Pastikan seluruh library yang dibutuhkan oleh gate-level netlist sudah dimasukkan.

**Catatan:** Gunakan library dan corner yang sesuai dengan library hasil technology mapping pada Genus. Jika netlist menggunakan cell yang tidak tersedia pada library yang dibaca, Conformal dapat mengalami unresolved cell atau kesalahan pemodelan.

## **4. Read Golden Design**

Golden Design merupakan desain referensi yang digunakan sebagai acuan perbandingan.

Dalam flow ini, Golden Design menggunakan RTL sebelum synthesis.

```
read design -systemverilog -golden -root comb_mult \
    ../rtl/comb_mult.sv
```

Penjelasan:

| Parameter        | Fungsi                                          |
| ---------------- | ----------------------------------------------- |
| `read design`    | Membaca source design.                          |
| `-systemverilog` | Mengaktifkan parsing SystemVerilog.             |
| `-golden`        | Menentukan desain sebagai referensi pembanding. |
| `-root`          | Menentukan top-level module.                    |

Pada contoh ini, top-level module yang digunakan adalah `comb_mult`.

## **5. Read Revised Design**

Revised Design merupakan implementasi desain setelah proses synthesis.

Dalam flow ini, Revised Design menggunakan gate-level netlist hasil synthesis dari Genus.

```
read design -verilog2k -revised -root comb_mult \
    ../syn/outputs/comb_mult_netlist.v
```

Penjelasan:

| Parameter     | Fungsi                                                  |
| ------------- | ------------------------------------------------------- |
| `read design` | Membaca gate-level netlist.                             |
| `-verilog2k`  | Mengaktifkan parsing Verilog-2001.                      |
| `-revised`    | Menentukan desain sebagai implementasi hasil synthesis. |
| `-root`       | Menentukan top-level module.                            |

Pastikan gate-level netlist menggunakan nama top-level module yang sesuai dengan Golden Design.

## **6. Setup LEC Mode**

Setelah kedua desain berhasil dibaca, aktifkan System Mode LEC.

```
set system mode lec
```

Mode LEC digunakan untuk melakukan perbandingan logika antara Golden dan Revised Design.

Selanjutnya, tambahkan seluruh compare points:

```
add compared points -all
```

Compare points merupakan titik-titik pada desain yang digunakan Conformal untuk memeriksa ekuivalensi logika.

## **7. Running Comparison**

Jalankan proses perbandingan menggunakan command:

```
compare
```

Conformal akan membandingkan fungsi logika antara Golden Design dan Revised Design berdasarkan compare points yang telah ditentukan.

Hasil comparison menunjukkan apakah kedua desain memiliki fungsi logika yang ekuivalen.

## **8. Analyze Results**

Setelah comparison selesai, jalankan analisis terhadap hasil perbandingan.

```
analyze abort -compare
```

Command tersebut digunakan untuk menganalisis abort points yang ditemukan selama proses comparison.

Abort points dapat muncul ketika Conformal tidak dapat menyelesaikan pembuktian ekuivalensi pada suatu compare point.

Hasil analisis dapat membantu proses debugging jika ditemukan masalah selama LEC.

## **9. Generate Reports**

Setelah proses comparison dan analysis selesai, generate verification report.

```
report verification
```

Untuk melihat compare points yang tidak ekuivalen:

```
report compare data -noneq
```

Penjelasan:

| Command                      | Fungsi                                                     |
| ---------------------------- | ---------------------------------------------------------- |
| `report verification`        | Menampilkan ringkasan hasil verification.                  |
| `report compare data -noneq` | Menampilkan informasi compare points yang tidak ekuivalen. |

Hasil verification perlu diperiksa untuk memastikan tidak ada unmatched, aborted, atau non-equivalent points yang belum terselesaikan.

## **10. Exit Conformal**

Setelah seluruh proses selesai, keluar dari Conformal menggunakan:

```
exit -force
```

Opsi `-force` digunakan untuk keluar tanpa menunggu konfirmasi tambahan.

## **11. Menjalankan Script Conformal**

Seluruh command LEC disimpan dalam file `run_lec.do`.

Terdapat dua cara untuk mendapatkan script tersebut:

### **11.1 Membuat Script Secara Manual**

Buat file `run_lec.do`, kemudian masukkan seluruh command yang diperlukan untuk menjalankan LEC.

Contoh:

```
// Setup Environment & Libraries
set log file lec.log -replace

read library -both -liberty \
    /home/abid/Cadence/tsmcn65/tcbn65lpbwp7ttc_ccs.lib \
    /home/abid/Cadence/tsmcn65/tphn65lpnv2od3_sltc.lib

// RTL
read design -systemverilog -golden -root comb_mult \
    ../rtl/comb_mult.sv

// Gate-level Netlist
read design -verilog2k -revised -root comb_mult \
    ../syn/outputs/comb_mult_netlist.v

set system mode lec
add compared points -all
compare
analyze abort -compare

report verification
report compare data -noneq
exit -force
```

### **11.2 Generate Script dari Genus**

Selain membuat script secara manual, Genus juga menyediakan command `write_lec_do` untuk menghasilkan script Conformal berdasarkan hasil synthesis.

Command:

```
write_lec_do
```

Command ini dapat digunakan untuk menghasilkan script LEC yang dapat dijalankan menggunakan Cadence Conformal.

Script hasil generate dapat digunakan sebagai dasar proses verification tanpa harus menulis seluruh konfigurasi secara manual.

Periksa kembali file yang dihasilkan, terutama lokasi RTL, gate-level netlist, library, dan top-level module sebelum menjalankan Conformal.

## **12. Running Conformal**

Jalankan Conformal melalui terminal dari direktori `conformal/`:

```
lec -xl -nogui -dofile run_lec.do | tee conformal.log
```

Perintah tersebut menjalankan Conformal dalam mode non-GUI menggunakan script `run_lec.do`.

Penjelasan:

| Parameter           | Fungsi                                                     |
| ------------------- | ---------------------------------------------------------- |
| `lec`               | Menjalankan Cadence Conformal.                             |
| `-xl`               | Memilih mode XL.                                           |
| `-nogui`            | Menjalankan Conformal tanpa graphical interface.           |
| `-dofile`           | Menentukan script Tcl/DO yang akan dieksekusi.             |
| `tee conformal.log` | Menampilkan output terminal sekaligus menyimpannya ke log. |

Untuk memonitor log dari terminal lain:

```
tail -f conformal.log
```

Untuk mencari error dan warning:

```
grep -inE "ERROR|WARNING|FATAL" conformal.log
```

**Catatan:** Pastikan executable `lec` tersedia pada environment Cadence yang digunakan.

## **13. Verification Results**

Setelah proses LEC selesai, periksa hasil verification pada terminal maupun file log.

Hasil yang diharapkan adalah seluruh compare points berhasil dibuktikan ekuivalen.

Secara umum, terdapat beberapa kemungkinan hasil:

| Status         | Keterangan                                                                  |
| -------------- | --------------------------------------------------------------------------- |
| Equivalent     | Golden dan Revised Design terbukti memiliki fungsi logika yang sama.        |
| Non-Equivalent | Ditemukan perbedaan fungsi logika antara kedua desain.                      |
| Abort          | Conformal tidak dapat menyelesaikan pembuktian pada compare point tertentu. |
| Unmatched      | Compare point pada Golden dan Revised Design tidak berhasil dipasangkan.    |

Jika ditemukan Non-Equivalent, periksa kembali RTL dan gate-level netlist.

Jika ditemukan Abort atau Unmatched, periksa konfigurasi desain, hierarchy, library, dan compare points.

Jangan menganggap proses LEC berhasil hanya karena command `compare` sudah selesai dijalankan. Periksa verification report untuk memastikan hasil akhirnya benar-benar PASS.

## **14. Ringkasan Flow**

Secara keseluruhan, proses LEC menggunakan Conformal terdiri dari:

1. Menyiapkan RTL sebagai Golden Design.
2. Menyiapkan gate-level netlist sebagai Revised Design.
3. Membaca standard-cell library.
4. Membaca kedua desain ke Conformal.
5. Mengaktifkan LEC mode.
6. Menentukan compare points.
7. Menjalankan comparison.
8. Menganalisis hasil comparison.
9. Memeriksa verification report.

Hasil LEC digunakan untuk memastikan bahwa gate-level netlist hasil synthesis tetap memiliki fungsi logika yang sama dengan RTL sebelum synthesis.

## **15. Important Notes**

1. Pastikan Golden dan Revised Design menggunakan top-level module yang sesuai.
2. Pastikan seluruh standard-cell library yang dibutuhkan oleh gate-level netlist sudah dibaca.
3. Gunakan library yang sesuai dengan hasil technology mapping Genus.
4. Pastikan file RTL dan gate-level netlist merupakan versi desain yang sama.
5. Periksa seluruh warning dan error selama proses LEC.
6. Jangan mengabaikan unmatched atau aborted compare points.
7. Periksa verification report untuk memastikan seluruh compare points berhasil dibuktikan ekuivalen.
8. Jika menggunakan `write_lec_do` dari Genus, periksa kembali path dan konfigurasi script yang dihasilkan.

## **16. References**

- Cadence Conformal Equivalence Checking User Guide.
- Cadence Genus Synthesis User Guide.
- `genus/genus.md` - Dokumentasi RTL Synthesis menggunakan Genus.

```

**Catatan teknis:** Ada dua hal yang perlu diperhatikan:

1. `write_lec_do` memiliki opsi dan perilaku yang dapat berbeda berdasarkan versi Genus. Jadi command di dokumentasi ini menunjukkan penggunaan dasarnya, bukan jaminan bahwa semua versi menghasilkan nama file atau konfigurasi yang sama.
2. Status `Equivalent` harus mencakup seluruh compare points yang relevan. Jangan menyimpulkan PASS hanya dari tidak adanya pesan error.
```
