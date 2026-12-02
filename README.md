# **Dokumentasi Lab IC**

Repositori ini berisi dokumentasi dan file pendukung dari beberapa proyek perancangan perangkat keras digital, mulai dari integrasi SRAM Macro hingga konfigurasi Power Intent menggunakan UPF.

## **Struktur Folder**

```
documentation/
├── macro_import/
│   └── sram/
│       ├── ReadWriteMech.md
│       ├── sram_import.md
│       └── sram_wrapper.sv
│
├── report-gen/
│   ├── report-gen.md
│   └── report-read.md
│
└── upf/
    ├── full.tcl
    ├── power_intent.upf
    └── upf.md
```

## **1. Import SRAM Macro**

**Folder:** `macro_import/sram/`

Folder ini berisi dokumentasi dan file pendukung untuk proses integrasi SRAM Macro ke dalam desain digital.

- `ReadWriteMech.md` – Menjelaskan mekanisme operasi baca dan tulis pada SRAM.
- `sram_import.md` – Menjelaskan proses generate, import, dan integrasi SRAM Macro ke tahap Synthesis dan Innovus.
- `sram_wrapper.sv` – Modul SystemVerilog untuk menghubungkan SRAM Macro dengan desain utama.

## **2. Report Generation dan Timing Analysis**

**Folder:** `report-gen/`

Folder ini berisi dokumentasi mengenai pembuatan dan pembacaan report hasil implementasi desain menggunakan Cadence Innovus.

- [`report-gen.md`](https://report-gen/report-gen.md?utm_source=chatgpt.com) – Menjelaskan cara menghasilkan report area dan timing menggunakan command Tcl di Innovus.
- [`report-read.md`](https://report-gen/report-read.md?utm_source=chatgpt.com) – Menjelaskan cara membaca dan menganalisis hasil Setup, Hold, Design Rule Violation (DRV), dan Clock Checks.

## **3. Power Intent (UPF)**

**Folder:** `upf/`

Folder ini berisi dokumentasi dan file pendukung untuk konfigurasi Power Intent menggunakan Unified Power Format (UPF).

- [`upf.md`](https://upf/upf.md?utm_source=chatgpt.com) – Menjelaskan konfigurasi dan penggunaan UPF dalam desain.
- `full.tcl` – Script Tcl yang digunakan dalam proses implementasi desain.
- `power_intent.upf` – File yang berisi deskripsi konfigurasi Power Intent.

## **Catatan**

Setiap folder memiliki dokumentasi dan file pendukung masing-masing. Gunakan tautan pada nama file Markdown untuk membuka dokumentasi terkait secara langsung. Struktur dokumentasi ini dapat dikembangkan sesuai dengan proyek dan materi baru yang ditambahkan ke repositori.
