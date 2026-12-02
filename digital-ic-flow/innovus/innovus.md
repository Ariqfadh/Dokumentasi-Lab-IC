# **Innovus – Physical Design Flow**

Dokumentasi ini membahas proses **Physical Design menggunakan Cadence Innovus**, mulai dari import hasil synthesis hingga routing dan final design optimization.

Physical design merupakan proses mengubah gate-level netlist menjadi implementasi fisik yang terdiri dari standard cells, power network, dan interconnect.

Flow yang digunakan dalam dokumentasi ini meliputi:

1. Design Import
2. Floorplanning
3. Power Planning
4. Placement
5. Clock Tree Synthesis (CTS)
6. Routing
7. Post-Route Optimization
8. Filler Insertion dan DRC Check

## **1. Struktur Direktori**

Contoh struktur direktori:

```
shiftadd_mult/
├── syn/
│   ├── outputs/
│   │   ├── shiftadd_mult_netlist.v
│   │   └── shiftadd_mult.sdc
│   └── reports/
└── innovus/
    ├── scripts/
    │   └── innovus.tcl
    ├── mmmc/
    │   └── shiftadd_mult.view
    └── reports/
```

File utama yang dibutuhkan:

| File                      | Fungsi                                                                       |
| ------------------------- | ---------------------------------------------------------------------------- |
| Gate-level netlist (`.v`) | Netlist hasil synthesis Genus.                                               |
| MMMC view (`.view`)       | Konfigurasi timing libraries, RC corners, delay corners, dan analysis views. |
| LEF (`.lef`)              | Informasi fisik standard cells dan teknologi proses.                         |
| SDC (`.sdc`)              | Timing constraints desain.                                                   |

## **2. Design Import**

Tahap pertama adalah membaca konfigurasi library, physical information, dan gate-level netlist ke dalam Innovus.

### **2.1 Power and Ground Nets**

Tentukan nama power dan ground net yang digunakan oleh desain.

```
set_db init_power_nets {VDD}
set_db init_ground_nets {VSS}
```

- `init_power_nets`: Menentukan nama power net.
- `init_ground_nets`: Menentukan nama ground net.

Nama net harus sesuai dengan koneksi pada desain dan standard-cell library.

### **2.2 Library Unit**

```
set_library_unit -time 1ns -cap 1pf
```

Command ini menentukan satuan waktu dan kapasitansi yang digunakan dalam pembacaan library.

### **2.3 Read MMMC**

```
read_mmmc shiftadd_mult.view
```

Membaca konfigurasi MMMC (*Multi-Mode Multi-Corner*) yang berisi pengaturan timing analysis, termasuk library sets, operating conditions, RC corners, dan delay corners.

### **2.4 Read Physical Library**

```
read_physical -lef {}
```

Membaca physical library dalam format LEF.

Bagian `{}` merupakan placeholder. Isi dengan path LEF yang digunakan, misalnya:

```
read_physical -lef {
    /path/to/technology.lef
    /path/to/standard_cell.lef
}
```

Umumnya dibutuhkan:

- Technology LEF: informasi layer, routing rules, dan manufacturing grid.
- Standard-cell LEF: ukuran, pin, dan physical geometry standard cells.

### **2.5 Read Netlist**

```
read_netlist ../syn/outputs/shiftadd_mult_netlist.v
```

Membaca gate-level netlist hasil synthesis Genus.

### **2.6 Initialize Design**

```
init_design
```

Menginisialisasi desain berdasarkan netlist, MMMC configuration, dan physical library yang telah dibaca.

### **2.7 Global Net Connection**

```
delete_global_net_connections

connect_global_net VDD -type pg_pin -pin VDD -all -verbose
connect_global_net VSS -type pg_pin -pin VSS -all -verbose
```

- `delete_global_net_connections`: Menghapus konfigurasi global net connection sebelumnya.
- `connect_global_net`: Menghubungkan power dan ground net ke pin PG pada standard cells.

### **2.8 Create Path Groups**

```
create_basic_path_groups -expanded
```

Membuat kelompok timing path dasar untuk membantu proses timing analysis dan optimization.

## **3. Floorplanning**

Floorplanning digunakan untuk menentukan ukuran die dan core, serta area tempat standard cells akan ditempatkan.

```
create_floorplan \
    -site core7T \
    -die_size 1500.0 1000.0 350.0 100.0 350.0 100.0

gui_redraw
gui_fit
gui_show
```

Penjelasan:

| Parameter      | Fungsi                                              |
| -------------- | --------------------------------------------------- |
| `-site core7T` | Menentukan placement site yang digunakan.           |
| `-die_size`    | Menentukan ukuran die dan margin core terhadap die. |

Nilai ukuran harus disesuaikan dengan kebutuhan desain dan konfigurasi teknologi. Pastikan site `core7T` tersedia pada LEF yang digunakan.

Command GUI digunakan untuk memperbarui dan menampilkan tampilan floorplan di Innovus.

## **4. IO Filler Insertion (Optional)**

Jika desain menggunakan IO pad, IO filler dapat ditambahkan untuk mengisi ruang kosong di antara IO cells.

```
add_io_fillers -cells {xx} -prefix IOFILLER

gui_redraw
gui_fit
gui_show
```

- `-cells`: Menentukan jenis IO filler cell yang digunakan.
- `-prefix`: Menentukan prefix nama instance filler.

`xx` merupakan placeholder. Ganti dengan nama IO filler cell dari library. Jika desain tidak menggunakan IO pad, tahap ini dapat dilewati.

## **5. Power Planning**

Power planning digunakan untuk membuat jaringan distribusi power dan ground pada desain.

### **5.1 Power Ring**

Buat power ring di sekeliling core.

```
add_rings \
    -nets {VDD VSS} \
    -type core_rings \
    -follow core \
    -layer {top M7 bottom M7 left M6 right M6} \
    -width {top 12 bottom 12 left 12 right 12} \
    -spacing {top 16 bottom 16 left 16 right 16} \
    -offset {top 30 bottom 30 left 30 right 30} \
    -center 0 \
    -threshold 0 \
    -jog_distance 0 \
    -snap_wire_center_to_grid none

gui_redraw
gui_fit
gui_show
```

Penjelasan parameter:

| Parameter          | Fungsi                                                  |
| ------------------ | ------------------------------------------------------- |
| `-nets`            | Menentukan power dan ground net.                        |
| `-type core_rings` | Membuat ring di sekitar core.                           |
| `-follow core`     | Mengikuti batas core.                                   |
| `-layer`           | Menentukan routing layer untuk masing-masing sisi ring. |
| `-width`           | Menentukan lebar ring.                                  |
| `-spacing`         | Menentukan jarak antara power dan ground ring.          |
| `-offset`          | Menentukan jarak ring dari batas core.                  |

### **5.2 Well Tap Insertion**

Well tap digunakan untuk menghubungkan well substrate ke power atau ground agar menjaga kestabilan tegangan substrate dan mencegah latch-up.

```
add_well_taps \
    -cell xx \
    -checker_board \
    -prefix WELLTAP \
    -cell_interval 30 \
    -skip_row 5
```

Keterangan:

- `-cell`: Nama well tap cell dari library.
- `-checker_board`: Menggunakan pola penyebaran checkerboard.
- `-prefix`: Prefix nama instance.
- `-cell_interval`: Jarak antar well tap.
- `-skip_row`: Mengatur jumlah row yang dilewati sesuai pola penyisipan.

Ganti `xx` dengan nama well tap cell yang tersedia pada standard-cell library.

### **5.3 Power Stripe**

Setelah ring dibuat, tambahkan power stripe untuk mendistribusikan power dan ground ke area core.

```
add_stripes \
    -nets {VDD VSS} \
    -layer M7 \
    -direction vertical \
    -width 2 \
    -spacing 2 \
    -number_of_sets 1 \
    -start_from left \
    -start_offset 15 \
    -switch_layer_over_obs false \
    -max_same_layer_jog_length 2 \
    -pad_core_ring_top_layer_limit AP \
    -pad_core_ring_bottom_layer_limit M1 \
    -block_ring_top_layer_limit AP \
    -block_ring_bottom_layer_limit M1 \
    -use_wire_group 0 \
    -snap_wire_center_to_grid none
```

Penjelasan beberapa parameter:

| Parameter             | Fungsi                                   |
| --------------------- | ---------------------------------------- |
| `-layer M7`           | Menentukan layer power stripe.           |
| `-direction vertical` | Membuat stripe dengan arah vertikal.     |
| `-width`              | Menentukan lebar stripe.                 |
| `-spacing`            | Menentukan jarak antar stripe.           |
| `-number_of_sets`     | Menentukan jumlah set stripe.            |
| `-start_from`         | Menentukan sisi awal pembuatan stripe.   |
| `-start_offset`       | Menentukan offset stripe dari sisi awal. |

Nilai layer, lebar, spacing, dan offset harus mengikuti aturan routing teknologi yang digunakan.

## **6. Routing Layer Configuration**

Tentukan batas routing layer yang boleh digunakan oleh proses routing.

```
set_db design_bottom_routing_layer 1
set_db design_top_routing_layer 7
```

Pada contoh ini, routing dibatasi dari layer 1 sampai layer 7.

Pastikan angka layer sesuai dengan urutan routing layer pada technology LEF. Jangan mengasumsikan bahwa angka `1` selalu berarti M1 atau `7` selalu berarti M7 tanpa memeriksa konfigurasi teknologi.

## **7. Placement**

Placement merupakan proses menentukan posisi standard cells di dalam core.

Sebelum placement, atur effort untuk congestion optimization:

```
set_db place_global_cong_effort auto
```

Kemudian jalankan placement dan optimization:

```
place_opt_design \
    -report_dir reports/placement/place_opt_design
```

`place_opt_design` melakukan global placement dan optimization untuk memperbaiki kualitas implementasi desain.

Report hasil placement disimpan pada direktori yang ditentukan melalui `-report_dir`.

### **7.1 Tie Cell Insertion**

Tie cells digunakan untuk memberikan nilai logika konstan HIGH atau LOW pada pin yang membutuhkan koneksi konstan.

```
add_tieoffs -lib_cell {xx} -prefix TIE
```

Ganti `xx` dengan nama tie cell yang sesuai dari library, misalnya tie-high atau tie-low cell. Pastikan kedua jenis koneksi konstan ditangani sesuai kebutuhan desain dan konfigurasi library.

## **8. Pre-CTS Optimization**

Setelah placement, lakukan optimization sebelum Clock Tree Synthesis (CTS).

```
opt_design -pre_cts -drv
```

Tahap ini digunakan untuk memperbaiki design rule violations (DRV) sebelum clock tree dibuat.

DRV dapat mencakup pelanggaran batas transition, capacitance, dan fanout sesuai aturan library dan constraint.

## **9. Clock Tree Synthesis (CTS)**

CTS merupakan proses membangun jaringan distribusi clock ke seluruh sequential cells dalam desain.

```
create_clock_tree_spec
ccopt_design
```

Penjelasan:

- `create_clock_tree_spec`: Membuat spesifikasi clock tree berdasarkan clock dan konfigurasi desain.
- `ccopt_design`: Menjalankan Clock Concurrent Optimization untuk membangun dan mengoptimalkan clock tree.

Setelah CTS, lakukan optimization:

```
opt_design -post_cts
opt_design -post_cts -hold
```

Tahap ini bertujuan memperbaiki timing setelah clock tree terbentuk, termasuk melakukan hold optimization.

## **10. Routing**

Routing digunakan untuk menghubungkan seluruh standard cells menggunakan metal interconnect sesuai koneksi pada netlist.

```
route_design
```

Innovus akan melakukan routing berdasarkan routing layer, physical constraints, dan koneksi antar-instance.

## **11. Post-Route Optimization**

Setelah routing, lakukan pemeriksaan dan optimization terhadap desain.

Contoh command yang terdapat pada flow:

```
opt_design -post_cts
opt_design -post_cts -hold
```

**Perhatian:** Kedua command tersebut merupakan post-CTS optimization, bukan post-route optimization secara spesifik. Jangan menganggapnya otomatis melakukan post-route optimization hanya karena dijalankan setelah `route_design`.

Untuk flow post-route, gunakan tahap optimization yang memang ditujukan untuk kondisi post-route dan didukung versi Innovus serta flow lab. Periksa juga apakah perubahan hasil optimization membutuhkan incremental routing.

## **12. Filler Insertion**

Filler cells digunakan untuk mengisi ruang kosong di antara standard cells pada row placement. Filler membantu menjaga kontinuitas well dan power rail sesuai kebutuhan library.

Konfigurasi filler:

```
set_db add_fillers_cells {xxx xxx xxx}
set_db add_fillers_prefix FILL
set_db add_fillers_with_drc false
```

Kemudian jalankan:

```
add_fillers
```

Penjelasan:

| Command                | Fungsi                                                       |
| ---------------------- | ------------------------------------------------------------ |
| `add_fillers_cells`    | Menentukan daftar filler cells yang dapat digunakan.         |
| `add_fillers_prefix`   | Menentukan prefix nama instance filler.                      |
| `add_fillers_with_drc` | Mengatur opsi DRC saat filler insertion.                     |
| `add_fillers`          | Menambahkan filler cells ke area kosong pada placement rows. |

Ganti `xxx` dengan nama filler cells dari library. Biasanya tersedia beberapa ukuran filler untuk mengisi sisa ruang pada row.

## **13. DRC Check dan Routing ECO**

Setelah routing dan filler insertion, lakukan pemeriksaan Design Rule Check (DRC).

```
check_drc
```

DRC digunakan untuk mendeteksi pelanggaran aturan fisik routing, seperti spacing, width, dan enclosure.

Jika ditemukan masalah routing yang memerlukan perbaikan, jalankan:

```
route_eco
```

`route_eco` digunakan untuk melakukan incremental routing terhadap perubahan atau perbaikan koneksi yang diperlukan.

Setelah ECO routing, jalankan kembali pemeriksaan DRC untuk memastikan kondisi desain.

## **14. Menyimpan Design Database**

Setelah proses physical design selesai, simpan database agar pekerjaan dapat dilanjutkan tanpa mengulang seluruh flow.

Gunakan Common UI:

```
write_db db/shiftadd_mult_post_route.db
```

Untuk membuka kembali database:

```
read_db db/shiftadd_mult_post_route.db
```

Pastikan direktori `db/` sudah tersedia sebelum menjalankan command.

## **15. Ringkasan Physical Design Flow**

Berikut urutan tahapan utama yang digunakan:

| No. | Tahapan               | Command utama                                               |
| --- | --------------------- | ----------------------------------------------------------- |
| 1   | Design Import         | `read_mmmc`, `read_physical`, `read_netlist`, `init_design` |
| 2   | Global Net Connection | `connect_global_net`                                        |
| 3   | Floorplanning         | `create_floorplan`                                          |
| 4   | Power Planning        | `add_rings`, `add_well_taps`, `add_stripes`                 |
| 5   | Placement             | `place_opt_design`                                          |
| 6   | Pre-CTS Optimization  | `opt_design -pre_cts -drv`                                  |
| 7   | Clock Tree Synthesis  | `create_clock_tree_spec`, `ccopt_design`                    |
| 8   | Post-CTS Optimization | `opt_design -post_cts`                                      |
| 9   | Routing               | `route_design`                                              |
| 10  | Filler Insertion      | `add_fillers`                                               |
| 11  | DRC Check             | `check_drc`                                                 |
| 12  | Routing ECO           | `route_eco`                                                 |
| 13  | Save Database         | `write_db`                                                  |

## **16. Hal yang Perlu Diperhatikan**

Sebelum menjalankan flow, pastikan beberapa hal berikut:

- **Library:** LEF dan timing library harus berasal dari library yang sesuai.
- **MMMC:** Pastikan `shiftadd_mult.view` sudah mendefinisikan library, timing corner, RC corner, dan constraint yang dibutuhkan.
- **Power Net:** Nama `VDD` dan `VSS` harus sesuai dengan netlist dan pin standard cells.
- **Floorplan:** Ukuran die, core, dan placement site harus sesuai dengan kebutuhan desain.
- **Power Planning:** Layer dan dimensi power ring serta stripe harus memenuhi aturan teknologi.
- **Cell Selection:** Well tap, tie cell, IO filler, dan standard filler harus tersedia pada library.
- **Timing:** Periksa setup dan hold timing setelah placement, CTS, dan routing.
- **DRC:** Pastikan pelanggaran routing sudah diperiksa dan ditangani sebelum menganggap desain selesai.

**Catatan untuk flow ini:** Beberapa nilai seperti `{}`, `xx`, dan `xxx` masih merupakan placeholder yang harus diganti dengan konfigurasi library sebenarnya. Selain itu, urutan dan opsi command dapat berbeda menurut versi Innovus dan flow lab. Bagian post-route optimization juga perlu disesuaikan; `opt_design -post_cts` bukan pengganti otomatis untuk post-route optimization.

Hasil akhir physical design dapat digunakan untuk evaluasi timing dan area, serta menghasilkan database, netlist, dan informasi parasitic untuk tahapan analisis berikutnya.
