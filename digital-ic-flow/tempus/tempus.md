# **Static Timing Analysis (STA) — Cadence Tempus**

## **1. Konfigurasi PDK & Desain**

Definisikan path *PDK*, file LEF, konfigurasi MMMC, file parasitik SPEF, dan netlist *post-layout* yang akan dianalisis.

```
set PDK_ROOT "/software/PDK/tsmc65_lp"
set DESIGN_DIR "$PDK_ROOT/Utilities/06_Digital_Design"

set TECH_LEF "$DESIGN_DIR/tcbn65lpbwp7t_9lmT2.lef"
set IO_LEF   "$DESIGN_DIR/tphn65lpnv2od3_sl_9lm.lef"

set top_module "top_soc_dteti_v54_pad"
set mmmc_file  "../../../tcl/soc_dteti_v54/soc_dteti_v54.view"
set spef_file  "../innovus/top_soc_dteti_v54_pad.spef"

# Bisa make Gate-Level Netlist, bisa pakai .enc
set netlist_file "../innovus/soc_dteti_v54.v"
# set enc_file   "../innovus/voltus.enc"

set REPORT_DIR "./tempus_reports"
file mkdir $REPORT_DIR
```

Keterangan:

* `TECH_LEF` & `IO_LEF`: File LEF *standard cell* dan I/O pad (digunakan jika memuat database `.enc`).
* `mmmc_file`: File konfigurasi *Multi-Mode Multi-Corner* (`.view`).
* `spef_file`: File ekstraksi parasitik RC (`.spef`) hasil *routing* di Innovus.
* `netlist_file`: Netlist Verilog *post-layout* sinyal standar (`soc_dteti_v54.v`).
* `REPORT_DIR`: Direktori penyimpanan seluruh laporan hasil STA.

---

## **2. Memuat Desain & Parasitik**

Terdapat dua opsi untuk memuat desain ke dalam Tempus Stylus (Common UI).

### **A. Opsi Netlist + MMMC + SPEF (Disarankan untuk Signoff)**

```
read_mmmc $mmmc_file
read_netlist $netlist_file
init_design
read_spef $spef_file
```

### **B. Opsi Database `.enc`**

```
# read_design $enc_file $top_module -physical_data -lef_files "$TECH_LEF $IO_LEF" -mmmcFile $mmmc_file
```

Keterangan parameter:

* `read_mmmc`: Membaca konfigurasi *library*, *timing corner*, dan *constraint* (SDC).
* `read_netlist`: Membaca netlist *post-layout* (`soc_dteti_v54.v`).
* `init_design`: Menginisialisasi struktur *timing graph* desain.
* `read_spef`: Membaca informasi resistansi dan kapasitansi parasitik hasil *place and route*.

> Gunakan netlist dari `../innovus/` (bukan dari `../genus/outputs/`) agar nama net dan instance sesuai dengan isi file `.spef`.

---

## **3. Konfigurasi Timing & Signal Integrity (SI)**

Atur mode analisis *On-Chip Variation* (OCV), *Clock Path Pessimism Removal* (CPPR), serta opsi pelaporan *Signal Integrity* menggunakan `set_db` (Common UI).

```
set_db timing_analysis_type ocv
set_db timing_analysis_cppr both

# Opsional: aktifkan analisis Crosstalk / Signal Integrity (SI)
set_db si_delay_enable_report true
set_db si_glitch_enable_report true

# Update timing graph
update_timing -full
```

Keterangan parameter:

* `timing_analysis_type ocv`: Mengaktifkan mode *On-Chip Variation* untuk memodelkan variasi proses di dalam satu die.
* `timing_analysis_cppr both`: Menghapus pesimisme berlebih pada *common clock path* untuk analisis *setup* dan *hold*.
* `si_delay_enable_report` & `si_glitch_enable_report`: Mengaktifkan laporan efek *crosstalk* dan *glitch* pada analisis timing.
* `update_timing -full`: Menghitung ulang seluruh *timing graph* secara menyeluruh.

---

## **4. Generate Timing Reports**

Simpan hasil analisis *setup*, *hold*, pelanggaran DRV, dan ringkasan *clock* ke dalam direktori `./tempus_reports`.

```
# Summary Setup & Hold
report_timing_summary > $REPORT_DIR/timing_summary.rpt

# Worst Setup
report_timing -late -max_paths 20 -path_type full_clock > $REPORT_DIR/setup_top20.rpt

# Worst Hold
report_timing -early -max_paths 2

