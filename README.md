# **Dokumentasi Lab IC**

Repositori ini berisi dokumentasi dan file pendukung dari berbagai proses perancangan Integrated Circuit (IC), khususnya digital IC design. Materi mencakup penggunaan Linux, RTL simulation, synthesis, physical design, integrasi SRAM Macro, timing analysis, dan konfigurasi Power Intent menggunakan UPF.

## **Struktur Folder**

```
documentation
├── digital-ic-flow
│   ├── conformal
│   │   └── conformal.md
│   ├── genus
│   │   ├── genus.md
│   │   └── script_genus.tcl
│   ├── innovus
│   │   ├── default.tcl
│   │   └── innovus.md
│   ├── tempus
│   ├── voltus
│   │   └── voltus.md
│   └── xcelium
│       ├── counter.v
│       ├── run_xrun.sh
│       ├── sim_commands.tcl
│       ├── tb_counter.v
│       └── xcelium.md
├── innovus-useful
│   └── write-save_db.md
├── linux
│   ├── file-management.md
│   ├── file-transfer.md
│   └── file-viewing.md
├── macro_import
│   └── sram
│       ├── ReadWriteMech.md
│       ├── sram_import.md
│       └── sram_wrapper.sv
├── README.md
├── report-gen
│   ├── radix_mult_trunct1_area.rpt
│   ├── radix_mult_trunct_timing.rpt
│   ├── report-gen.md
│   └── timing-report-read.md
└── upf
    ├── full.tcl
    ├── power_intent.upf
    └── upf.md
```

## **1. Digital IC Design Flow**

**Folder:** `digital-ic-flow/`

Folder ini berisi dokumentasi penggunaan Cadence tools dalam proses digital IC design, mulai dari RTL simulation hingga physical design.

### **Xcelium – RTL Simulation**

**Folder:** `digital-ic-flow/xcelium/`

Membahas simulasi RTL dan gate-level simulation menggunakan Cadence Xcelium serta visualisasi waveform menggunakan SimVision.

- [`xcelium.md`](https://digital-ic-flow/xcelium/xcelium.md?utm_source=chatgpt.com) – Panduan menjalankan simulasi RTL, menampilkan waveform, dan melakukan gate-level simulation dengan SDF.
- `counter.v` – Contoh RTL counter.
- `tb_counter.v` – Testbench untuk menguji counter.
- `run_xrun.sh` – Shell script untuk menjalankan simulasi Xcelium.
- `sim_commands.tcl` – Script Tcl untuk mengatur simulasi dan waveform.

### **Genus – RTL Synthesis**

**Folder:** `digital-ic-flow/genus/`

Membahas proses synthesis RTL menjadi gate-level netlist menggunakan Cadence Genus.

- [`genus.md`](https://digital-ic-flow/genus/genus.md?utm_source=chatgpt.com) – Panduan library setup, elaboration, timing constraints, synthesis, report generation, dan output files.
- `script_genus.tcl` – Script Tcl untuk menjalankan synthesis.

### **Innovus – Physical Design**

**Folder:** `digital-ic-flow/innovus/`

Membahas proses implementasi fisik desain menggunakan Cadence Innovus.

- [`innovus.md`](https://digital-ic-flow/innovus/innovus.md?utm_source=chatgpt.com) – Panduan design import, floorplanning, power planning, placement, CTS, routing, filler insertion, dan DRC check.
- `default.tcl` – Script Tcl pendukung konfigurasi atau implementasi desain.

### **Tempus – Static Timing Analysis**

**Folder:** `digital-ic-flow/tempus/`

Folder untuk dokumentasi Static Timing Analysis (STA) menggunakan Cadence Tempus. Materi dapat dikembangkan untuk mencakup setup analysis, hold analysis, timing constraints, dan timing report.

## **2. Innovus Useful Commands**

**Folder:** `innovus-useful/`

Berisi kumpulan dokumentasi command dan fitur praktis Cadence Innovus yang dapat digunakan di luar pembahasan flow utama.

\- [`write-save-db.md`](https://innovus-useful/write-save-db.md?utm_source=chatgpt.com) – Membahas cara menyimpan dan membuka kembali design database menggunakan Common UI (`write_db` dan `read_db`).

## **3. Linux Basics**

**Folder:** `linux/`

Berisi dokumentasi command dasar Linux yang berguna dalam aktivitas perancangan IC dan pengelolaan file di environment Linux.

- [`file-management.md`](https://linux/file-management.md?utm_source=chatgpt.com) – Membahas navigasi direktori dan pengelolaan file menggunakan command seperti `ls`, `cd`, `cp`, `mv`, dan `rm`.
- [`file-transfer.md`](https://linux/file-transfer.md?utm_source=chatgpt.com) – Membahas transfer file antar komputer menggunakan `ssh`, `scp`, `sftp`, dan `rsync`.
- [`file-viewing.md`](https://linux/file-viewing.md?utm_source=chatgpt.com) – Membahas cara membaca dan melihat isi file menggunakan `cat`, `less`, `head`, `tail`, serta text editor seperti Gedit, Nano, dan Vim.

## **4. SRAM Macro Import**

**Folder:** `macro_import/sram/`

Berisi dokumentasi dan file pendukung untuk proses integrasi SRAM Macro ke dalam desain digital.

- `ReadWriteMech.md` – Menjelaskan mekanisme operasi baca dan tulis pada SRAM.
- `sram_import.md` – Menjelaskan proses generate, import, dan integrasi SRAM Macro ke tahap synthesis dan Innovus.
- `sram_wrapper.sv` – Modul SystemVerilog untuk menghubungkan SRAM Macro dengan desain utama.

## **5. Report Generation dan Timing Analysis**

**Folder:** `report-gen/`

Berisi dokumentasi mengenai pembuatan dan pembacaan report hasil implementasi desain menggunakan Cadence Innovus.

- [`report-gen.md`](https://report-gen/report-gen.md?utm_source=chatgpt.com) – Menjelaskan cara menghasilkan report area dan timing menggunakan command Tcl di Innovus.
- [`timing-report-read.md`](https://report-gen/timing-report-read.md?utm_source=chatgpt.com) – Menjelaskan cara membaca dan menganalisis timing report, meliputi Setup, Hold, Design Rule Violation (DRV), dan Clock Checks.
- `radix_mult_trunct1_area.rpt` – Contoh area report hasil implementasi.
- `radix_mult_trunct_timing.rpt` – Contoh timing report hasil implementasi.

## **6. Power Intent (UPF)**

**Folder:** `upf/`

Berisi dokumentasi dan file pendukung untuk konfigurasi Power Intent menggunakan Unified Power Format (UPF).

- [`upf.md`](https://upf/upf.md?utm_source=chatgpt.com) – Menjelaskan konfigurasi dan penggunaan UPF dalam desain.
- `full.tcl` – Script Tcl yang digunakan dalam proses implementasi desain.
- `power_intent.upf` – File yang berisi deskripsi konfigurasi Power Intent.

## **Catatan**

Setiap folder memiliki dokumentasi dan file pendukung masing-masing. Gunakan tautan pada nama file Markdown untuk membuka dokumentasi terkait secara langsung.

Dokumentasi ini bersifat berkembang (*living documentation*) dan dapat diperbarui seiring bertambahnya materi, proyek, serta pengalaman penggunaan tools di lab.
