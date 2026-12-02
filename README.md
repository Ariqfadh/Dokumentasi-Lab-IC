# Dokumentasi Lab IC

Repositori ini berisi dokumentasi dan file pendukung dari beberapa proyek perancangan perangkat keras digital.

## Struktur Folder

```text
documentation/
├── macro_import/
│   └── sram/
│       ├── ReadWriteMech.md
│       ├── sram_import.md
│       └── sram_wrapper.sv
│
└── upf/
    ├── full.tcl
    ├── power_intent.upf
    └── upf.md
```

## 1. Import SRAM Macro

**Folder:** `macro_import/sram/`

Folder ini berisi dokumentasi dan file yang berkaitan dengan proses integrasi SRAM Macro ke dalam desain.

- `ReadWriteMech.md` – Menjelaskan mekanisme operasi baca dan tulis pada SRAM.
- `sram_import.md` – Menjelaskan langkah-langkah import dan penggunaan SRAM Macro.
- `sram_wrapper.sv` – Modul SystemVerilog untuk menghubungkan SRAM Macro dengan desain utama.

## 2. Power Intent (UPF)

**Folder:** `upf/`

Folder ini berisi dokumentasi dan file yang berkaitan dengan konfigurasi Power Intent menggunakan Unified Power Format (UPF).

- `upf.md` – Dokumentasi mengenai konfigurasi dan penggunaan UPF.
- `full.tcl` – Script Tcl yang digunakan dalam proses implementasi.
- `power_intent.upf` – File yang berisi konfigurasi power intent pada desain.

## Catatan

Setiap folder memiliki dokumentasi dan file pendukung masing-masing. Untuk penjelasan lebih lengkap mengenai setiap proyek, silakan merujuk ke file Markdown yang tersedia di dalam folder terkait.
