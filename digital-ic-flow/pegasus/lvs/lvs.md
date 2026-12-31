# **Layout Versus Schematic (LVS) — Cadence Pegasus**

## **1. Membuka Cadence Pegasus LVS**

Proses LVS dilakukan melalui GUI Cadence Innovus dengan menggunakan integrasi Pegasus.

Ikuti langkah berikut:

1. Buka **Cadence Innovus** terlebih dahulu.
2. Pada toolbar atau menu utama Innovus, pilih **Pegasus**.
3. Setelah Pegasus terbuka, pilih menu **LVS**.
4. Pada halaman konfigurasi LVS, klik ikon folder untuk memilih *LVS Preset*.
5. Arahkan ke direktori preset yang tersedia dan pilih file:
   ```
   newest.lvs_preset2
   ```

File tersebut digunakan sebagai konfigurasi awal untuk menjalankan proses LVS.

> **Catatan:** Jika ingin langsung melakukan konfigurasi LVS, proses dapat dilanjutkan dari halaman LVS tanpa harus melakukan perubahan pada preset terlebih dahulu.

## **2. Konfigurasi Input Layout**

Terdapat dua metode untuk menentukan input layout pada Pegasus LVS:

- **Generate Pegasus Layout:** Meminta Pegasus untuk melakukan proses pembentukan atau penggabungan input layout secara langsung.
- **Use Existing Layout:** Menggunakan file layout GDSII yang sudah tersedia sebelumnya.

### **A. Generate Layout Menggunakan Pegasus**

Jika ingin meminta Pegasus menyiapkan input layout secara langsung, diperlukan penambahan dua file GDSII dari direktori PDK TSMC65.

Direktori file:

```
/software/PDK/tsmc65_lp/Utilities/06_Digital_Design/
```

Tambahkan kedua file berikut:

```
tcbn65lpbwp7t.gds
tphn65lpnv2od3.gds
```

*Nama file perlu disesuaikan dengan nama aktual yang tersedia pada direktori PDK.*

Kedua file tersebut merupakan layout untuk standard cell dan I/O pad. Pegasus akan melakukan proses penggabungan (*merge*) secara otomatis ketika keduanya dimasukkan sebagai input.

Selanjutnya, tambahkan file **Layer Map (Layermap)** yang digunakan untuk memetakan layer dan datatype dari input GDSII ke representasi layer yang digunakan oleh Pegasus.

> **Catatan:** Pemilihan layermap merupakan bagian penting dalam proses LVS. Ketidaksesuaian mapping antara layer pada GDSII dan konfigurasi Pegasus dapat menyebabkan kesalahan pada proses ekstraksi maupun perbandingan layout.

### **B. Menggunakan Existing Layout**

Jika file layout GDSII sudah tersedia dari proses sebelumnya, gunakan opsi existing layout dan masukkan file GDSII tersebut sebagai input.

Dengan metode ini, pengguna tidak perlu meminta Pegasus melakukan penggabungan file GDSII standard cell dan I/O pad secara terpisah, selama seluruh layout yang diperlukan sudah tersedia di dalam file tersebut.

Pastikan file GDSII yang digunakan merupakan hasil proses *stream-out* dari Innovus dan sudah mencakup seluruh komponen desain yang diperlukan.

## **3. Konfigurasi Input Schematic**

Pada bagian input schematic, tersedia dua pilihan sumber data:

1. **Innovus**
2. **Netlist**

### **A. Menggunakan Innovus**

Jika memilih Innovus, tersedia dua metode:

- **Create Schematic:** Membuat schematic berdasarkan database desain Innovus.
- **Existing Schematic:** Menggunakan schematic yang sudah tersedia sebelumnya.

Pada konfigurasi Innovus, terdapat tiga opsi tambahan berupa checkbox:

| Checkbox                 | Fungsi                                                                |
| ------------------------ | --------------------------------------------------------------------- |
| Include Physical         | Menyertakan informasi fisik dalam proses pembentukan schematic.       |
| Exclude Leaf             | Mengecualikan elemen leaf tertentu dari proses pembentukan schematic. |
| Include Power and Ground | Menyertakan koneksi power dan ground dalam schematic.                 |

**Konfigurasi yang digunakan:**

Recommended configuration

- Include Physical
- Exclude Leaf
- Include Power and Ground

Dengan demikian, hanya opsi **Include Power and Ground** yang perlu diaktifkan.

### **B. Menggunakan Netlist**

Jika memilih Netlist, pengguna hanya dapat menggunakan opsi **Existing Netlist**.

Masukkan file netlist yang sudah tersedia sebagai input schematic untuk proses LVS.

Metode ini digunakan apabila netlist sudah dihasilkan sebelumnya dan tidak memerlukan proses pembentukan schematic melalui database Innovus.

## **4. Menjalankan Proses LVS**

Setelah seluruh konfigurasi input layout dan schematic selesai dilakukan, periksa kembali seluruh parameter sebelum menjalankan proses LVS.

Pastikan beberapa hal berikut:

- Input layout sudah menggunakan file GDSII yang benar.
- File layermap sudah dimasukkan.
- Input schematic sudah sesuai dengan sumber yang dipilih.
- Konfigurasi Include Power and Ground sudah diaktifkan jika menggunakan opsi Innovus.
- Seluruh konfigurasi preset sudah sesuai dengan desain yang dianalisis.

Selanjutnya, jalankan proses LVS melalui GUI Pegasus.

Proses akan melewati beberapa tahapan, termasuk normalisasi schematic, ekstraksi layout, dan perbandingan antara schematic dengan hasil ekstraksi layout.

## **5. Known Issues dan Catatan Penting**

Work in Progress

Pada konfigurasi LVS yang saat ini digunakan, masih terdapat beberapa permasalahan yang belum berhasil diselesaikan.

### **A. Pin Input dan Output Mismatch**

Salah satu permasalahan utama adalah terjadinya error pada perbandingan pin input dan output antara schematic dan hasil ekstraksi layout.

Permasalahan ini masih muncul meskipun proses LVS sudah berhasil melewati beberapa tahapan sebelumnya.

### **B. Masalah pada Schematic dan Extraction**

Selain permasalahan pin mismatch, masih ditemukan indikasi ketidaksesuaian antara schematic dan hasil ekstraksi layout (*layout extraction*).

Penyebab pastinya belum diketahui dan masih memerlukan investigasi lebih lanjut.

### **C. Suspected Cause: Layer Map**

Berdasarkan investigasi sementara, salah satu dugaan penyebab utama permasalahan tersebut adalah ketidaksesuaian konfigurasi **Layer Map**.

Hal ini diduga berkaitan dengan perbedaan mapping layer antara file GDSII yang dihasilkan oleh Innovus dan file layermap yang disediakan oleh PDK TSMC65.

Beberapa aspek yang masih perlu diperiksa:

1. Kesesuaian nomor layer (*layer number*) antara GDSII dan layermap.
2. Kesesuaian datatype (*data type*) untuk setiap layer.
3. Kesesuaian mapping layer untuk standard cell dan I/O pad.
4. Kesesuaian format layermap yang digunakan oleh Pegasus dengan hasil Stream Out Innovus.

> **Penting:** Permasalahan layer mapping belum berhasil dikonfirmasi sebagai penyebab utama. Oleh karena itu, jangan menganggap perubahan layermap sebagai solusi final sebelum dilakukan verifikasi melalui hasil ekstraksi dan LVS berikutnya.

## **6. Status Investigasi**

| Permasalahan                          | Status                        |
| ------------------------------------- | ----------------------------- |
| Konfigurasi awal Pegasus LVS          | Tersedia                      |
| Input GDSII standard cell dan I/O pad | Tersedia                      |
| Konfigurasi input schematic           | Tersedia                      |
| LVS execution                         | Berhasil mencapai tahap akhir |
| Pin input/output mismatch             | Belum terselesaikan           |
| Schematic dan extraction mismatch     | Belum terselesaikan           |
| Verifikasi kompatibilitas layermap    | Masih dalam investigasi       |

**Kesimpulan:** Konfigurasi dasar Pegasus LVS sudah dapat dijalankan hingga tahap akhir proses. Namun, hasil comparison masih menunjukkan sejumlah ketidaksesuaian, terutama pada pin input/output dan hasil ekstraksi layout. Investigasi selanjutnya difokuskan pada validasi kompatibilitas Layer Map antara PDK TSMC65 dan GDSII hasil Stream Out Innovus.
