# **Power Grid View (PGV) Generation (Voltus)**

## **1. Konfigurasi PDK**

Definisikan path *PDK*, file LEF, Liberty, *layermap*, dan *techfile* ekstraksi parasitik (QRC) yang akan digunakan.

```
# 1. PDK CONFIGURATION
set PDK_ROOT "/software/PDK/tsmc65_lp"
set DESIGN_DIR "$PDK_ROOT/Utilities/06_Digital_Design"

set TECH_LEF "$DESIGN_DIR/tcbn65lpbwp7t_9lmT2.lef"
set IO_LEF   "$DESIGN_DIR/tphn65lpnv2od3_sl_9lm.lef"

set std_lib "/home/abid/Cadence/tsmcn65/tcbn65lpbwp7ttc_ccs.lib"
set io_lib  "/home/abid/Cadence/tsmcn65/tphn65lpnv2od3_sltc.lib"

set LEF_MAP "./lefdef.layermap"
set QRC_TECHFILE "$DESIGN_DIR/qrcTechFile"
```

Keterangan:

* `TECH_LEF`: File LEF teknologi dan *standard cell* (9-metal T2).
* `IO_LEF`: File LEF untuk I/O pad cells.
* `std_lib` / `io_lib`: File Liberty CCS (*Typical Corner*) untuk *standard cell* dan I/O pad.
* `LEF_MAP`: File pemetaan layer LEF/DEF untuk ekstraksi.
* `QRC_TECHFILE`: File teknologi ekstraksi resistansi dan kapasitansi (QRC).

---

## **2. Konfigurasi Desain**

Tentukan direktori output PGV, database fisik dari Innovus, nama modul top-level, file SDC, dan konfigurasi MMMC.

```
# 2. DESIGN CONFIGURATION
set OUTPUT_DIR "./pgv_output"

set enc "../innovus/voltus.enc"
set top_module "top_soc_dteti_v54_pad"
set sdc "../genus/outputs/soc_dteti_v54.sdc"
set mmmc_file "../../../tcl/soc_dteti_v54/soc_dteti_v54.view"
```

Keterangan:

* `OUTPUT_DIR`: Direktori tujuan penyimpanan hasil PGV (`techonly` dan `stdcells`).
* `enc`: Database desain fisik hasil *place and route* dari Innovus.
* `top_module`: Nama modul top-level desain.
* `sdc`: File *timing constraint* (SDC).
* `mmmc_file`: File konfigurasi *Multi-Mode Multi-Corner* (MMMC).

---

## **3. Memuat Desain ke Voltus**

Jalankan perintah `read_design` untuk memuat database fisik beserta file LEF dan MMMC view.

```
read_design $enc $top_module \
    -physical_data \
    -lef_files "$TECH_LEF $IO_LEF" \
    -mmmcFile $mmmc_file

#check_design
```

Keterangan parameter:

* `-physical_data`: Memuat informasi geometri fisik dari database `.enc`.
* `-lef_files`: Daftar file LEF *standard cell* dan I/O pad yang digunakan.
* `-mmmcFile`: File konfigurasi MMMC view desain.
* `#check_design`: Perintah opsional untuk mengecek integritas desain sebelum ekstraksi.

---

## **4. Persiapan Direktori Output**

Buat direktori output terlebih dahulu sebelum menjalankan proses *generate* PGV.

```
file mkdir $OUTPUT_DIR
```

---

## **5. Generate Techonly PGV**

Mode `techonly` mengekstrak informasi resistansi dan kapasitansi layer metal serta via dari file teknologi QRC dan *layermap*.

```
puts "=== START TECHONLY MODE ==="

set_pg_library_mode \
    -celltype techonly \
    -default_area_cap 0.01 \
    -extraction_tech_file $QRC_TECHFILE \
    -lef_layermap $LEF_MAP \
    -power_pins {VDD 1.0} \
    -ground_pins VSS

puts "=== START TECHONLY GENERATION ==="
generate_pg_library \
    -output "$OUTPUT_DIR/techonly"
puts "=== TECHONLY DONE ==="
```

Keterangan parameter:

* `-celltype techonly`: Mode ekstraksi layer teknologi/metal tanpa memodelkan *cell* satu per satu.
* `-default_area_cap 0.01`: Nilai kapasitansi *default* per area untuk sel yang tidak memiliki data *decap* eksplisit.
* `-extraction_tech_file $QRC_TECHFILE`: Menentukan file teknologi QRC sebagai acuan ekstraksi parasitik.
* `-lef_layermap $LEF_MAP`: Menentukan pemetaan layer antara LEF dan *techfile*.
* `-power_pins {VDD 1.0}`: Mendefinisikan pin power `VDD` pada tegangan **1.0 V**.
* `-ground_pins VSS`: Mendefinisikan pin ground `VSS` (**0.0 V**).
* `-output "$OUTPUT_DIR/techonly"`: Lokasi penyimpanan output PGV `techonly`.

---

## **6. Generate Standard-Cell PGV**

Mode `stdcells` menghasilkan model PGV untuk setiap *standard cell* berdasarkan informasi fisik LEF serta data daya/timing dari file Liberty (`$std_lib`).

```
puts "=== START STDCELLS MODE ==="

set_pg_library_mode \
    -celltype stdcells \
    -default_area_cap 0.01 \
    -extraction_tech_file $QRC_TECHFILE \
    -lef_layermap $LEF_MAP \
    -power_pins {VDD 1.0} \
    -ground_pins VSS \
    -liberty_files $std_lib

puts "=== START STDCELLS GENERATION ==="
generate_pg_library \
    -output "$OUTPUT_DIR/stdcells"
puts "=== STDCELLS DONE ==="
```

Keterangan parameter:

* `-celltype stdcells`: Mode pembuatan model PGV untuk *standard cell*.
* `-liberty_files $std_lib`: File Liberty CCS *standard cell* sebagai referensi karakteristik daya dan timing.
* `-output "$OUTPUT_DIR/stdcells"`: Lokasi penyimpanan output PGV `stdcells`.

> Pembuatan Macro PGV dilewati pada konfigurasi ini untuk menghindari error `VOLTUS-1007` pada cell I/O `tphn65lpnv2od3_sl`.

---

## **7. Tahap Selanjutnya (IR Drop Analysis)**

Setelah direktori `./pgv_output/techonly` dan `./pgv_output/stdcells` berhasil terbentuk, lanjutkan ke analisis Static dan Dynamic IR Drop dengan menghapus tanda komentar (`#`) pada skrip berikut.

```
#source ./static_ir.tcl
#source ./dynamic_ir.tcl
```

> Pastikan nilai tegangan power (`VDD 1.0`) dan ground (`VSS`) tetap konsisten dengan konfigurasi pada `static_ir.tcl` dan `dynamic_ir.tcl`.


# **Static IR, Dynamic IR, EM, dan ERA (Voltus)**

Dokumen ini melanjutkan tahap **Power Grid View (PGV) Generation** untuk menjalankan analisis keandalan daya pada **Cadence Voltus** (`top_soc_dteti_v54_pad`), meliputi **Static IR Drop**, **Dynamic IR Drop**, **Electromigration (EM)**, dan **Early Rail Analysis (ERA)**.

---

## **1. Static IR Drop Analysis**

Analisis **Static IR Drop** menghitung penurunan tegangan (*voltage drop*) rata-rata pada *power grid* menggunakan arus rata-rata (*static current*) dari seluruh sel. Tahap ini bertujuan memastikan desain memiliki jaringan distribusi daya yang cukup kuat untuk beban DC/rata-rata.

### **A. Hitung Static Power**

```
set_power_analysis_mode -reset
set_power_analysis_mode \
    -method static \
    -corner max \
    -create_binary_db true \
    -write_static_currents true \
    -honor_negative_energy true

set_power_output_dir ./power_output
set_default_switching_activity -input_activity 0.2 -seq_activity 0.2
propagate_activity
report_power -outfile ./power_output/static_power.rpt
```

Keterangan parameter:

* `-method static`: Menghitung konsumsi daya dan arus rata-rata.
* `-corner max`: Menggunakan sudut ekstraksi/library daya maksimum (*worst-case power*).
* `-write_static_currents true`: Menghasilkan file arus statis (`.ptiavg`) untuk dipakai pada analisis rail.
* `set_default_switching_activity`: Menetapkan aktivitas switching *default* (`0.2` untuk input dan elemen sekuensial) karena analisis dilakukan tanpa vektor simulasi.

### **B. Konfigurasi Rail & Power Pads**

```
set_rail_analysis_mode \
    -method static \
    -accuracy xd \
    -power_grid_library {./pgv_output/techonly/techonly.cl ./pgv_output/stdcells/stdcells.cl} \
    -ignore_shorts false

set_pg_nets -net VDD -voltage 1.0 -threshold 0.9
set_pg_nets -net VSS -voltage 0.0 -threshold 0.1

set_power_data -reset
set_power_data -format current [glob ./power_output/static_*.ptiavg]

create_power_pads -net VDD -auto_fetch -vsrc_file ./vdd.pp
create_power_pads -net VSS -auto_fetch -vsrc_file ./vss.pp

set_power_pads -net VDD -format xy -file ./vdd.pp
set_power_pads -net VSS -format xy -file ./vss.pp
```

Keterangan parameter:

* `-method static` & `-accuracy xd`: Menjalankan analisis IR Drop statis dengan tingkat akurasi tinggi (`xd`).
* `-power_grid_library`: Memuat model PGV `techonly.cl` dan `stdcells.cl` yang sudah dibuat sebelumnya.
* `set_pg_nets`: Menentukan tegangan ideal dan batas ambang pelanggaran (`0.9 V` untuk `VDD` / drop maks 10%, dan `0.1 V` untuk `VSS`).
* `create_power_pads -auto_fetch`: Mengambil koordinat pad daya secara otomatis dari desain ke file `./vdd.pp` dan `./vss.pp`, lalu dibaca kembali oleh `set_power_pads`.

### **C. Eksekusi Static IR Drop**

```
analyze_rail -type net -output ./rail_results VDD
analyze_rail -type net -output ./rail_results VSS
```

---

## **2. Dynamic IR Drop Analysis (Vectorless)**

Analisis **Dynamic IR Drop** memodelkan lonjakan arus sesaat (*transient peak current*) ketika banyak sel mengalami *switching* secara bersamaan dalam satu siklus *clock*. Pendekatan `dynamic_vectorless` digunakan ketika belum ada file VCD/FSDB dari simulasi fungsional.

### **A. Hitung Dynamic Power**

```
set_power_analysis_mode -reset
set_power_analysis_mode \
    -method dynamic_vectorless \
    -corner max \
    -create_binary_db true \
    -write_static_currents false \
    -honor_negative_energy true

set_power_output_dir ./power_output_dynamic
set_default_switching_activity -input_activity 0.2 -seq_activity 0.2
propagate_activity
report_power -outfile ./power_output_dynamic/dynamic_power.rpt
```

### **B. Konfigurasi & Eksekusi Dynamic Rail**

```
set_rail_analysis_mode -reset
set_rail_analysis_mode \
    -method dynamic \
    -accuracy xd \
    -power_grid_library {./pgv_output/techonly/techonly.cl ./pgv_output/stdcells/stdcells.cl} \
    -ignore_shorts false \
    -limit_number_of_steps false

set_pg_nets -net VDD -voltage 1.0 -threshold 0.9
set_pg_nets -net VSS -voltage 0.0 -threshold 0.1

set_power_data -reset
set_power_data -format current [glob ./power_output_dynamic/dynamic_*.ptiavg]

create_power_pads -net VDD -auto_fetch -vsrc_file ./vdd.pp
create_power_pads -net VSS -auto_fetch -vsrc_file ./vss.pp

set_power_pads -net VDD -format xy -file ./vdd.pp
set_power_pads -net VSS -format xy -file ./vss.pp

analyze_rail -type net -output ./rail_results_dynamic VDD
analyze_rail -type net -output ./rail_results_dynamic VSS
```

Keterangan tambahan:

* `-method dynamic_vectorless`: Menghitung profil arus dinamis berdasarkan propagasi aktivitas switching *default*.
* `-limit_number_of_steps false`: Memastikan seluruh langkah waktu (*time step*) pada analisis transien dievaluasi tanpa dibatasi.

---

## **3. Dynamic IR Drop & Electromigration (EM)**

Analisis **Electromigration (EM)** mengecek apakah kerapatan arus (*current density*) pada jalur metal dan via melebihi batas aman sehingga berisiko menyebabkan degradasi fisik atau putusnya jalur logam seiring waktu. Pada tahap ini, file parasitik **SPEF** turut dimuat agar ekstraksi sinyal dan daya lebih akurat.

### **A. Muat SPEF & Hitung Dynamic Power**

```
read_spef ../innovus/top_soc_dteti_v54_pad.spef

set_power_analysis_mode -reset
set_power_analysis_mode \
    -method dynamic_vectorless \
    -corner max \
    -create_binary_db true \
    -write_static_currents false \
    -honor_negative_energy true

set_power_output_dir ./power_output_dynamic
set_default_switching_activity -input_activity 0.2 -seq_activity 0.2
propagate_activity
report_power -outfile ./power_output_dynamic/dynamic_power.rpt
```

### **B. Konfigurasi Dynamic Rail + EM**

```
set_rail_analysis_mode -reset
set_rail_analysis_mode \
    -method dynamic \
    -accuracy xd \
    -power_grid_library {./pgv_output/techonly/techonly.cl ./pgv_output/stdcells/stdcells.cl} \
    -ignore_shorts false \
    -limit_number_of_steps false \
    -avg_em_analysis true \
    -rms_em_analysis true \
    -peak_em_analysis true \
    -em_temperature 125 \
    -em_threshold 1.0

set_pg_nets -net VDD -voltage 1.0 -threshold 0.9
set_pg_nets -net VSS -voltage 0.0 -threshold 0.1

set_power_data -reset
set_power_data -format current [glob ./power_output_dynamic/dynamic_*.ptiavg]

set_power_pads -net VDD -format xy -file ./vdd.pp
set_power_pads -net VSS -format xy -file ./vss.pp

analyze_rail -type net -output ./rail_results_dynamic VDD
analyze_rail -type net -output ./rail_results_dynamic VSS
```

Keterangan parameter EM:

* `-avg_em_analysis true`: Mengecek batas EM berdasarkan arus rata-rata (*average current*).
* `-rms_em_analysis true`: Mengecek efek pemanasan mandiri (*self-heating*) berdasarkan arus RMS.
* `-peak_em_analysis true`: Mengecek lonjakan arus puncak (*peak current*) terhadap batas metal/via.
* `-em_temperature 125`: Suhu operasi *worst-case* yang digunakan untuk evaluasi batas EM (**125 °C**).
* `-em_threshold 1.0`: Batas rasio *I/Imax* (nilai `> 1.0` dilaporkan sebagai pelanggaran EM).

> Karena `./vdd.pp` dan `./vss.pp` sudah terbentuk pada tahap sebelumnya, cukup panggil `set_power_pads` tanpa perlu menjalankan ulang `create_power_pads`.

---

## **4. Early Rail Analysis (ERA)**

**Early Rail Analysis (ERA)** adalah analisis cepat untuk memverifikasi kelayakan *power grid* dan mendeteksi *hotspot* IR drop maupun EM secara dini. Karena menggunakan mode `era_static` dengan akurasi `hd` dan hanya memuat PGV `techonly.cl`, waktu eksekusinya jauh lebih singkat dibanding *signoff* penuh.

### **A. Hitung Static Power untuk ERA**

```
set_power_analysis_mode -reset
set_power_analysis_mode \
    -method static \
    -corner max \
    -create_binary_db true \
    -write_static_currents true \
    -honor_negative_energy true

set_power_output_dir ./power_output
set_default_switching_activity -input_activity 0.2 -seq_activity 0.2
propagate_activity
report_power -outfile ./power_output/era_power.rpt
```

### **B. Konfigurasi & Eksekusi ERA**

```
set_rail_analysis_mode -reset
set_rail_analysis_mode \
    -method era_static \
    -accuracy hd \
    -power_grid_library {./pgv_output/techonly/techonly.cl} \
    -ignore_shorts false \
    -enable_em_analysis true \
    -em_temperature 125 \
    -report_em_violations true

set_pg_nets -net VDD -voltage 1.0 -threshold 0.9
set_pg_nets -net VSS -voltage 0.0 -threshold 0.1

set_power_data -reset
set_power_data -format current [glob ./power_output/static_*.ptiavg]

set_power_pads -net VDD -format xy -file ./vdd.pp
set_power_pads -net VSS -format xy -file ./vss.pp

analyze_rail -type net -output ./rail_results_era VDD
analyze_rail -type net -output ./rail_results_era VSS
```

Keterangan parameter:

* `-method era_static`: Mode analisis cepat berbasis *Early Rail Analysis*.
* `-accuracy hd`: Tingkat akurasi *high-speed / draft* untuk iterasi cepat.
* `-power_grid_library {./pgv_output/techonly/techonly.cl}`: Hanya membutuhkan `techonly.cl` sehingga tidak bergantung penuh pada PGV *standard cell*.
* `-enable_em_analysis true` & `-report_em_violations true`: Mengaktifkan pemeriksaan dan pelaporan pelanggaran EM dasar pada suhu **125 °C**.

---

## **5. Perbandingan Singkat**

| Metode | Fokus Analisis | Akurasi & PGV | Output Folder |
| :--- | :--- | :--- | :--- |
| **Static IR** | Drop tegangan arus rata-rata (DC) | `xd` (`techonly` + `stdcells`) | `./rail_results` |
| **Dynamic IR** | Drop tegangan akibat lonjakan *switching* | `xd` (`techonly` + `stdcells`) | `./rail_results_dynamic` |
| **Dynamic + EM** | Lonjakan tegangan & keandalan kerapatan arus (Avg/RMS/Peak) | `xd` (`techonly` + `stdcells`) + SPEF | `./rail_results_dynamic` |
| **ERA (Static)** | Pengecekan dini *power grid* & EM secara cepat | `hd` (`techonly` saja) | `./rail_results_era` |

