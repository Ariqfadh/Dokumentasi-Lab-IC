
```
# Liberate – Cell Characterization

Dokumentasi ini membahas proses **Cell Characterization menggunakan Cadence Liberate**. Characterization merupakan proses untuk mendapatkan model timing, power, dan constraint dari suatu cell atau macro berdasarkan hasil simulasi transistor-level.

Hasil characterization berupa Liberty file (`.lib`) yang nantinya dapat digunakan oleh digital implementation tools seperti Genus dan Innovus.

Selain Liberty, macro juga membutuhkan physical abstract dalam format LEF yang dapat dibuat menggunakan Cadence Abstract Generator.

Dokumentasi ini menggunakan macro comparator `comp_new_v3` sebagai contoh.

## 1. Characterization Flow

Secara umum, proses characterization terdiri dari beberapa tahapan:
```

SPICE Netlist\
|\
v\
Model Setup\
|\
v\
Operating Condition\
|\
v\
Cell Definition\
|\
v\
Timing Templates\
|\
v\
Timing Arcs\
|\
v\
Characterization\
|\
v\
Generate .lib\
|\
v\
Generate LEF\
(Abstract Generator)\
|\
v\
Macro Integration\
(Innovus)

```

## 2. Struktur Direktori

Contoh struktur direktori yang digunakan:
```

liberate/\
├── char.tcl\
├── comp_new_v3.sp\
├── model_tt.scs\
├── liberate.log\
└── liberate.md

```

Keterangan:

| File | Fungsi |
|---|---|
| `char.tcl` | Script Tcl untuk menjalankan characterization. |
| `comp_new_v3.sp` | Extracted SPICE netlist dari macro. |
| `model_tt.scs` | Transistor model untuk TT corner. |
| `liberate.log` | Log hasil eksekusi Liberate. |
| `liberate.md` | Dokumentasi proses characterization. |

## 3. Simulation Configuration

Tahap pertama adalah mengatur simulator dan operating condition yang digunakan selama characterization.

Contoh konfigurasi:
```

set_var extsim_cmd "spectre"\
set_var extsim_cmd_option "+aps +postlayout"\
set_var extsim_deck_dir [file normalize "./decks"]\
set_var extsim_save_passed none\
set_var extsim_model_include [file normalize "./model_tt.scs"]

set_operating_condition -voltage 1.2 -temp 27

set_var max_transition 2.0e-9\
set_var sim_duration 20e-9\
set_var leakage_sim_duration 1e-9

```

Penjelasan:

| Command | Fungsi |
|---|---|
| `extsim_cmd` | Menentukan simulator eksternal yang digunakan, yaitu Spectre. |
| `extsim_cmd_option` | Menentukan opsi simulasi Spectre. |
| `extsim_deck_dir` | Menentukan direktori penyimpanan simulation deck. |
| `extsim_save_passed` | Mengatur penyimpanan hasil simulasi yang berhasil. |
| `extsim_model_include` | Menentukan lokasi transistor model. |
| `set_operating_condition` | Mengatur supply voltage dan temperature. |
| `max_transition` | Menentukan batas input transition yang digunakan. |
| `sim_duration` | Mengatur durasi simulasi characterization. |
| `leakage_sim_duration` | Mengatur durasi simulasi leakage power. |

Konfigurasi yang digunakan pada contoh ini:

| Parameter | Value |
|---|---|
| PVT Corner | TT |
| Supply Voltage | 1.2 V |
| Temperature | 27 °C |
| Simulator | Spectre |
| Simulation Mode | APS + Post-Layout |

## 4. Define Templates

Template digunakan untuk menentukan variasi input transition dan output load yang akan digunakan selama characterization.

### 4.1 Delay Template
```

define_template -type delay \
-index_1
