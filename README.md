# Dokumentasi Lab IC

Repositori ini berisi dokumentasi dan file pendukung dari berbagai proses perancangan Integrated Circuit (IC), khususnya digital IC design. Materi mencakup penggunaan Linux, RTL simulation, synthesis, logic equivalence checking, cell characterization, physical design, integrasi SRAM Macro, static timing analysis, power integrity analysis, dan konfigurasi Power Intent menggunakan UPF.

## Struktur Folder

```
documentation
├── digital-ic-flow
│   ├── conformal
│   │   ├── conformal.md
│   │   ├── output.rpt
│   │   └── run_lec.do
│   ├── genus
│   │   ├── genus.md
│   │   └── script_genus.tcl
│   ├── innovus
│   │   ├── default.tcl
│   │   └── innovus.md
│   ├── liberate
│   │   ├── char.tcl
│   │   └── liberate.md
│   ├── tempus
│   │   ├── run_tempus.tcl
│   │   └── tempus.md
│   ├── voltus
│   │   ├── dynamic_ir.tcl
│   │   ├── em_analysis.tcl
│   │   ├── era.tcl
│   │   ├── generate_pg.tcl
│   │   ├── lefdef.layermap
│   │   ├── static_ir.tcl
│   │   └── voltus.md
│   └── xcelium
│       ├── counter.v
│       ├── run_xrun.sh
│       ├── sim_commands.tcl
│       ├── tb_counter.v
│       └── xcelium.md
├── innovus-useful
│   └── write-save_db.md
├── linux
│   ├── file-management.md
│   ├── file-transfer.md
│   └── file-viewing.md
├── macro_import
│   └── sram
│       ├── ReadWriteMech.md
│       ├── sram_import.md
│       └── sram_wrapper.sv
├── README.md
├── report-gen
│   ├── radix_mult_trunct1_area.rpt
│   ├── radix_mult_trunct_timing.rpt
│   ├── report-gen.md
│   └── timing-report-read.md
└── upf
    ├── full.tcl
    ├── power_intent.upf
    └── upf.md
```

## **1. Digital IC Design Flow**

**Folder:** `digital-ic-flow/`

Folder ini berisi dokumentasi penggunaan Cadence tools dalam proses digital IC design, mulai dari RTL simulation, synthesis, verification, cell characterization, physical design, hingga signoff.

### **Xcelium – RTL Simulation**

**Folder:** `digital-ic-flow/xcelium/`

Membahas simulasi RTL dan gate-level simulation menggunakan Cadence Xcelium serta visualisasi waveform menggunakan SimVision.

- [`xcelium.md`](digital-ic-flow/xcelium/xcelium.md) – Panduan menjalankan simulasi RTL, menampilkan waveform, dan melakukan gate-level simulation dengan SDF.
- `counter.v` – Contoh RTL counter.
- `tb_counter.v` – Testbench untuk menguji counter.
- `run_xrun.sh` – Shell script untuk menjalankan simulasi Xcelium.
- `sim_commands.tcl` – Script Tcl untuk mengatur simulasi dan waveform.

### **Genus – RTL Synthesis**

**Folder:** `digital-ic-flow/genus/`

Membahas proses synthesis RTL menjadi gate-level netlist menggunakan Cadence Genus.

- [`genus.md`](digital-ic-flow/genus/genus.md) – Panduan library setup, elaboration, timing constraints, synthesis, report generation, dan output files.
- `script_genus.tcl` – Script Tcl untuk menjalankan synthesis.

### **Conformal – Logic Equivalence Checking**

**Folder:** `digital-ic-flow/conformal/`

Membahas proses Logic Equivalence Checking (LEC) menggunakan Cadence Conformal untuk memverifikasi kesetaraan fungsi logika antara RTL design dan gate-level netlist hasil synthesis.

- [`conformal.md`](digital-ic-flow/conformal/conformal.md) – Panduan library setup, pembacaan Golden dan Revised Design, comparison, analysis, serta verification report.
- `run_lec.do` – Script DO/Tcl untuk menjalankan proses LEC. Script dapat dibuat secara manual atau dihasilkan dari Genus menggunakan `write_lec_do`.
- `output.rpt` – Contoh laporan hasil verifikasi LEC.

### **Liberate – Cell Characterization**

**Folder:** `digital-ic-flow/liberate/`

Membahas proses cell characterization menggunakan Cadence Liberate untuk menghasilkan timing dan power model dalam format Liberty.

- [`liberate.md`](digital-ic-flow/liberate/liberate.md) – Pand


Kalau ada yang kurang dimengerti bisa dicheck contohnya di /home/ariq/Cadence/tsmc65_lp/Digital/dteti-cadence-explore-new
