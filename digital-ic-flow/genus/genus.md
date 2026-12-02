# **Genus – RTL Synthesis**

Dokumentasi ini membahas proses **RTL Synthesis menggunakan Cadence Genus**. Synthesis merupakan proses mengubah RTL design menjadi gate-level netlist yang terdiri dari standard-cell instances berdasarkan library dan timing constraints yang digunakan.

Hasil synthesis nantinya dapat digunakan untuk tahap berikutnya, yaitu gate-level simulation dan physical design menggunakan Innovus.

## **1. Synthesis Flow**

Secara umum, proses synthesis terdiri dari beberapa tahapan:

```
       RTL Design
           |
           v
      Library Setup
           |
           v
       Read RTL
           |
           v
       Elaborate
           |
           v
     Design Checking
           |
           v
    Read Constraints
           |
           v
    Generic Synthesis
           |
           v
      Technology
        Mapping
           |
           v
    Design Optimization
           |
           v
     Reports & Outputs
```

## **2. Struktur Direktori**

Contoh struktur direktori yang digunakan:

```
shiftadd_mult/
├── rtl/
│   └── shiftadd_mult.sv
├── constraints/
│   └── constraints.sdc
├── scripts/
│   └── synthesis.tcl
├── reports/
└── outputs/
```

Keterangan:

| Direktori/File | Fungsi                                         |
| -------------- | ---------------------------------------------- |
| `rtl/`         | Menyimpan RTL design.                          |
| `constraints/` | Menyimpan timing constraints dalam format SDC. |
| `scripts/`     | Menyimpan script synthesis Genus.              |
| `reports/`     | Menyimpan hasil report synthesis.              |
| `outputs/`     | Menyimpan netlist dan file output lainnya.     |

## **3. Library Setup**

Tahap pertama adalah menentukan lokasi standard-cell library yang akan digunakan oleh Genus.

```
set_db init_lib_search_path "/home/ariq/Cadence/tsmc65_lp/Digital/shiftadd_mult"
set_db init_hdl_search_path "../rtl/"

read_libs
set_db library {}
```

Penjelasan:

- `init_lib_search_path`: Menentukan direktori pencarian file library.
- `init_hdl_search_path`: Menentukan direktori pencarian source RTL.
- `read_libs`: Membaca timing library yang tersedia.
- `set_db library`: Menentukan library yang digunakan untuk synthesis.

**Catatan:** `set_db library {}` pada contoh merupakan placeholder. Isi dengan nama library yang benar sesuai file `.lib` dan konfigurasi corner yang digunakan. Pastikan library sudah berhasil dibaca sebelum melanjutkan synthesis.

## **4. Read RTL**

Membaca source RTL yang akan disintesis.

```
read_hdl -sv {shiftadd_mult.sv}
```

Opsi `-sv` digunakan untuk mengaktifkan parsing SystemVerilog.

## **5. Elaborate**

Melakukan elaboration terhadap RTL yang telah dibaca.

```
elaborate shiftadd_mult
```

Elaboration digunakan untuk membangun representasi desain berdasarkan module hierarchy, parameter, dan koneksi antar-instance.

Setelah elaboration, lakukan pemeriksaan desain:

```
check_design -all
check_timing_intent -verbose
```

| Command                        | Fungsi                                                                                    |
| ------------------------------ | ----------------------------------------------------------------------------------------- |
| `check_design -all`            | Memeriksa potensi masalah pada desain, seperti koneksi yang tidak valid dan struktur RTL. |
| `check_timing_intent -verbose` | Memeriksa timing intent dan memberikan informasi lebih detail terkait constraint.         |

Sebaiknya periksa warning dan error sebelum melanjutkan ke synthesis.

## **6. Constraints**

Timing constraints digunakan untuk memberikan informasi target timing kepada Genus.

```
set_db detailed_sdc_messages true
read_sdc ../constraints/constraints.sdc
```

- `detailed_sdc_messages`: Mengaktifkan pesan SDC yang lebih detail untuk membantu debugging.
- `read_sdc`: Membaca file timing constraints dalam format SDC.

Contoh isi `constraints.sdc`:

```
create_clock -name clk -period 10 [get_ports clk]

set_input_delay  1 -clock clk [all_inputs]
set_output_delay 1 -clock clk [all_outputs]
```

Contoh tersebut hanya ilustrasi. Constraint sebenarnya harus disesuaikan dengan spesifikasi desain dan interface timing. Jangan memberikan input/output delay ke clock port secara tidak sengaja.

## **7. Synthesis Settings**

Sebelum menjalankan synthesis, konfigurasi beberapa pengaturan Genus.

```
set_db auto_ungroup none
```

`auto_ungroup none` digunakan untuk mengatur agar Genus tidak melakukan automatic ungrouping terhadap hierarchy.

Kemudian tentukan synthesis effort:

```
set_db syn_generic_effort low
set_db syn_map_effort low
set_db syn_opt_effort low
```

| Setting              | Fungsi                                                |
| -------------------- | ----------------------------------------------------- |
| `syn_generic_effort` | Mengatur effort pada generic synthesis.               |
| `syn_map_effort`     | Mengatur effort technology mapping ke standard cells. |
| `syn_opt_effort`     | Mengatur effort optimisasi setelah mapping.           |

Pilihan `low` menggunakan effort optimisasi rendah. Pengaturan effort dapat disesuaikan dengan kebutuhan runtime dan target desain.

## **8. Running Synthesis**

Setelah seluruh konfigurasi selesai, jalankan tiga tahapan synthesis berikut:

```
syn_generic
syn_map
syn_opt
```

Penjelasan:

1. `syn_generic`: Mengubah RTL menjadi generic gate-level representation.
2. `syn_map`: Melakukan technology mapping ke standard cells berdasarkan library.
3. `syn_opt`: Melakukan optimisasi terhadap hasil mapping untuk memenuhi target desain.

Hasil akhirnya berupa gate-level netlist yang menggunakan cell dari standard-cell library.

## **9. Generate Reports**

Setelah synthesis selesai, generate report untuk mengevaluasi hasil desain.

```
report_timing > reports/report_timing.rpt
report_power  > reports/report_power.rpt
report_area   > reports/report_area.rpt
report_qor    > reports/report_qor.rpt
```

| Report              | Informasi                                         |
| ------------------- | ------------------------------------------------- |
| `report_timing.rpt` | Informasi timing path dan performa timing desain. |
| `report_power.rpt`  | Estimasi konsumsi daya desain.                    |
| `report_area.rpt`   | Total area standard cells yang digunakan.         |
| `report_qor.rpt`    | Ringkasan Quality of Results (QoR).               |

Report tersebut digunakan untuk mengevaluasi apakah hasil synthesis sudah memenuhi target desain.

## **10. Generate Output Files**

Setelah synthesis dan reporting selesai, simpan hasil desain menggunakan command berikut:

```
write_hdl > outputs/shiftadd_mult_netlist.v

write_sdc > outputs/shiftadd_mult.sdc

write_cdl > outputs/shiftadd_mult.cdl

write_sdf -timescale ns \
          -nonegchecks \
          -recrem split \
          -edges check_edge \
          -setuphold split \
          > outputs/delays.sdf
```

Penjelasan output:

| File                      | Fungsi                                        |
| ------------------------- | --------------------------------------------- |
| `shiftadd_mult_netlist.v` | Gate-level netlist hasil synthesis.           |
| `shiftadd_mult.sdc`       | Timing constraints yang diekspor dari desain. |
| `shiftadd_mult.cdl`       | Netlist dalam format CDL.                     |
| `delays.sdf`              | Informasi delay untuk gate-level simulation.  |

**Catatan penting:**

- Gate-level netlist digunakan sebagai input untuk Innovus.
- SDF dapat digunakan oleh Xcelium untuk gate-level simulation dengan delay annotation.
- SDF hasil synthesis belum tentu mencakup parasitic interconnect hasil routing.
- Pastikan timing library, operating condition, dan corner yang digunakan sesuai dengan kebutuhan desain.

## **11. Menjalankan Script Genus**

Simpan seluruh command synthesis dalam file `synthesis.tcl`.

Kemudian jalankan Genus melalui terminal menggunakan:

```
genus -files synthesis.tcl
```

Jika executable Genus tidak ditemukan, pastikan environment Cadence sudah dikonfigurasi.

## **12. Ringkasan Output**

Setelah synthesis selesai, struktur direktori akan menjadi:

```
shiftadd_mult/
├── rtl/
│   └── shiftadd_mult.sv
├── constraints/
│   └── constraints.sdc
├── scripts/
│   └── synthesis.tcl
├── reports/
│   ├── report_timing.rpt
│   ├── report_power.rpt
│   ├── report_area.rpt
│   └── report_qor.rpt
└── outputs/
    ├── shiftadd_mult_netlist.v
    ├── shiftadd_mult.sdc
    ├── shiftadd_mult.cdl
    └── delays.sdf
```

Hasil synthesis ini menjadi input untuk dua proses lanjutan:

1. **Gate-Level Simulation:** menggunakan gate-level netlist, standard-cell simulation model, dan SDF untuk memeriksa perilaku desain dengan delay.
2. **Physical Design:** menggunakan gate-level netlist, timing constraints, dan library untuk melanjutkan implementasi desain di Cadence Innovus.

**Catatan teknis:** Ada beberapa hal yang perlu dipastikan sebelum script ini dijadikan template final untuk lab. Khususnya isi `set_db library {}`, pemilihan timing corner, dan format SDF yang dihasilkan. Selain itu, pastikan direktori `reports/` dan `outputs/` sudah dibuat sebelum script dijalankan.
