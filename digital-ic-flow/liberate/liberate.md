# **Liberate – Cell Characterization**

Dokumentasi ini membahas proses **Cell Characterization menggunakan Cadence Liberate** untuk mendapatkan model timing, power, dan constraint dari suatu cell atau macro berdasarkan hasil simulasi transistor-level.

Hasil characterization berupa Liberty file (`.lib`) yang dapat digunakan oleh digital implementation tools seperti Genus dan Innovus. Selain itu, macro juga membutuhkan physical abstract dalam format LEF yang dibuat menggunakan Cadence Abstract Generator.

Dokumentasi ini menggunakan macro comparator `comp_new_v3` sebagai contoh.

## **1. Persiapan Environment**

Pastikan environment Cadence sudah dikonfigurasi dan executable Liberate serta Spectre dapat diakses.

Periksa instalasi:

```
which liberate
which spectre
```

Periksa versi Liberate:

```
liberate -version
```

Jika executable tidak ditemukan, periksa konfigurasi environment Cadence, PATH, dan lisensi yang digunakan.

## **2. Struktur File**

Contoh struktur direktori characterization:

```
liberate/
├── char.tcl
├── comp_new_v3.sp
├── model_tt.scs
├── decks/
├── liberate.log
└── liberate.md
```

Keterangan:

| File / Directory | Fungsi |
|---|---|
| `char.tcl` | Script Tcl untuk menjalankan characterization. |
| `comp_new_v3.sp` | Extracted SPICE netlist dari macro. |
| `model_tt.scs` | Transistor model untuk TT corner. |
| `decks/` | Direktori penyimpanan simulation deck. |
| `liberate.log` | Log hasil eksekusi Liberate. |
| `liberate.md` | Dokumentasi proses characterization. |

## **3. Simulation Configuration**

Tahap pertama adalah mengatur simulator eksternal dan operating condition yang digunakan selama characterization.

```
set_var extsim_cmd "spectre"
set_var extsim_cmd_option "+aps +postlayout"
set_var extsim_deck_dir [file normalize "./decks"]
set_var extsim_save_passed none
set_var extsim_model_include [file normalize "./model_tt.scs"]

set_operating_condition -voltage 1.2 -temp 27

set_var max_transition 2.0e-9
set_var sim_duration 20e-9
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
| `max_transition` | Menentukan batas input transition. |
| `sim_duration` | Mengatur durasi simulasi characterization. |
| `leakage_sim_duration` | Mengatur durasi simulasi leakage power. |

Konfigurasi yang digunakan:

| Parameter | Value |
|---|---|
| PVT Corner | TT |
| Supply Voltage | 1.2 V |
| Temperature | 27 °C |
| Simulator | Spectre |
| Simulation Mode | APS + Post-Layout |

## **4. Define Templates**

Template digunakan untuk menentukan variasi input transition (slew) dan output load (capacitance) yang digunakan sebagai indeks lookup table (LUT) selama characterization.

### **4.1 Delay Template**

```
define_template \
    -type delay \
    -index_1 {0.02 0.05 0.15 0.40 1.0} \
    -index_2 {0.001 0.005 0.015 0.03 0.05} \
    delay_template_5x5
```

### **4.2 Power Template**

```
define_template \
    -type power \
    -index_1 {0.02 0.05 0.15 0.40 1.0} \
    -index_2 {0.001 0.005 0.015 0.03 0.05} \
    power_template_5x5
```

### **4.3 Constraint Template**

```
define_template \
    -type constraint \
    -index_1 {0.02 0.05 0.15 0.40 1.0} \
    -index_2 {0.02 0.05 0.15 0.40 1.0} \
    constraint_template_5x5
```

Keterangan:

- `-type`: Menentukan jenis template.
- `-index_1`: Menentukan variasi indeks pertama.
- `-index_2`: Menentukan variasi indeks kedua.
- `delay_template_5x5`: Nama template yang digunakan untuk delay characterization.

**Catatan:** Nilai indeks merupakan contoh dan perlu disesuaikan dengan karakteristik teknologi proses serta target slew dan load.

## **5. Define Cell & Read SPICE Netlist**

Tahap ini digunakan untuk mendefinisikan interface cell, meliputi pin input, output, clock, dan urutan pin sesuai deklarasi subcircuit SPICE.

Contoh deklarasi subcircuit comparator:

```
.SUBCKT comp_new_v3 GND OUTN OUTP VDD VINN VINP clk
```

Definisikan cell menggunakan:

```
define_cell \
    -input {VINP VINN} \
    -clock {clk} \
    -output {OUTP OUTN} \
    -pinlist {GND OUTN OUTP VDD VINN VINP clk} \
    -delay delay_template_5x5 \
    -power power_template_5x5 \
    -constraint constraint_template_5x5 \
    comp_new_v3
```

Definisikan supply pin:

```
set_pin_vdd -supply_name VDD comp_new_v3 1.2
set_pin_gnd -supply_name GND comp_new_v3 0.0
```

Kemudian baca transistor model dan SPICE netlist:

```
read_spice -format spectre { ./model_tt.scs }
read_spice -format spice { ./comp_new_v3.sp }
```

Penjelasan:

| Opsi / Command | Fungsi |
|---|---|
| `-input` | Mendefinisikan pin input macro. |
| `-clock` | Mendefinisikan pin clock. |
| `-output` | Mendefinisikan pin output macro. |
| `-pinlist` | Menentukan urutan seluruh pin macro. |
| `-delay` | Menghubungkan delay template ke cell. |
| `-power` | Menghubungkan power template ke cell. |
| `-constraint` | Menghubungkan constraint template ke cell. |
| `set_pin_vdd` | Mendefinisikan supply voltage. |
| `set_pin_gnd` | Mendefinisikan ground. |
| `read_spice` | Membaca transistor model dan SPICE netlist. |

**Catatan:** Urutan dan penamaan pin pada `define_cell` harus sesuai dengan deklarasi `.SUBCKT` di dalam file SPICE netlist.

## **6. Define Timing Arcs**

Timing arc digunakan untuk menentukan hubungan timing antara pin pemicu (`related_pin`) dan pin output yang diamati.

Untuk comparator `comp_new_v3`, timing arc didefinisikan sebagai berikut:

```
define_arc -type cell -pin OUTP -related_pin clk -vector {X0RX01R}
define_arc -type cell -pin OUTP -related_pin clk -vector {X0FX01F}

define_arc -type cell -pin OUTN -related_pin clk -vector {XR0X10R}
define_arc -type cell -pin OUTN -related_pin clk -vector {XF0X10F}
```

Penjelasan:

- `-type cell`: Mendefinisikan timing arc untuk cell.
- `-pin`: Menentukan output pin yang diamati.
- `-related_pin`: Menentukan pin sumber atau pemicu timing.
- `-vector`: Menentukan kondisi transisi logika setiap pin sesuai urutan `-pinlist`.

### **6.1 Minimum Pulse Width (MPW)**

Untuk mengkarakterisasi minimum pulse width pada clock, gunakan:

```
define_arc -type mpw -pin clk -vector {XXXXXXR}
define_arc -type mpw -pin clk -vector {XXXXXXF}
```

## **7. Running Characterization**

Setelah konfigurasi simulator, template, cell, dan timing arc selesai, jalankan proses characterization.

```
char_library -thread 4 -extsim spectre -cells {comp_new_v3}
```

Penjelasan:

- `-thread 4`: Mengatur jumlah thread yang digunakan.
- `-extsim spectre`: Menentukan Spectre sebagai simulator eksternal.
- `-cells`: Menentukan cell yang akan dikarakterisasi.

Liberate akan menghasilkan stimulus SPICE, menjalankan simulasi Spectre untuk kombinasi slew dan load, kemudian mengekstraksi nilai delay, transition, dan power.

## **8. Generate Liberty File (`.lib`)**

Setelah proses characterization selesai, ekspor hasilnya ke dalam format Liberty.

```
write_library -overwrite comp_new_v3_tt_1p2v_27c.lib
```

File yang dihasilkan:

| File | Fungsi |
|---|---|
| `comp_new_v3_tt_1p2v_27c.lib` | Timing dan power model dalam format Liberty. |

### **8.1 Generate Datasheet (Opsional)**

Untuk membuat ringkasan hasil characterization dalam format HTML, gunakan:

```
write_datasheet -format html -dir ./datasheet comp_new_v3
```

## **9. Menjalankan Script Liberate**

Simpan seluruh command characterization dalam file `char.tcl`.

Jalankan Liberate melalui terminal:

```
liberate --lorder TOKENS char.tcl | tee liberate.log
```

Penjelasan:

- `liberate`: Menjalankan Cadence Liberate.
- `--lorder TOKENS`: Mengatur urutan pemrosesan token.
- `char.tcl`: Script characterization.
- `tee liberate.log`: Menampilkan output pada terminal sekaligus menyimpannya ke file log.

Untuk memantau log secara realtime:

```
tail -f liberate.log
```

Untuk mencari error dan warning:

```
grep -inE "error|warning|failed|abort" liberate.log
```

Pastikan tidak ada failed simulation atau failed arc yang belum dianalisis sebelum menggunakan file `.lib`.

## **10. Physical Abstract Generation (LEF)**

Selain Liberty, macro membutuhkan physical abstract dalam format LEF untuk proses physical implementation.

LEF dapat dibuat menggunakan Cadence Abstract Generator berdasarkan layout macro.

Informasi yang terdapat dalam LEF antara lain:

- Dimensi dan ukuran macro.
- Posisi serta ukuran pin.
- Layer routing.
- Routing blockage dan obstruction.

Alur pembuatan LEF:

```
      Macro Layout
           |
           v
 Cadence Abstract Generator
           |
           v
       Export LEF
           |
           v
        macro.lef
```

**Catatan:** LEF tidak dihasilkan oleh proses `char_library`. File `.lib` dan `.lef` merupakan dua physical design views yang berbeda.

## **11. Macro Integration**

Setelah Liberty dan LEF tersedia, keduanya dapat digunakan untuk integrasi macro pada desain digital menggunakan Cadence Innovus.

| File | Fungsi |
|---|---|
| `.lib` | Menyediakan timing dan power model. |
| `.lef` | Menyediakan informasi physical abstract. |

Kedua file tersebut digunakan selama proses Place & Route dan Static Timing Analysis (STA).

## **12. Ringkasan Output**

Setelah characterization selesai, struktur direktori akan menjadi:

```
liberate/
├── char.tcl
├── comp_new_v3.sp
├── model_tt.scs
├── decks/
├── datasheet/
├── comp_new_v3_tt_1p2v_27c.lib
├── liberate.log
└── liberate.md
```

Pastikan:

- [ ] SPICE netlist sesuai dengan macro yang dikarakterisasi.
- [ ] Transistor model sesuai dengan PVT corner.
- [ ] Supply voltage dan temperature sudah benar.
- [ ] Urutan pin pada `define_cell` sesuai dengan `.SUBCKT`.
- [ ] Timing arc sudah didefinisikan sesuai kebutuhan macro.
- [ ] Tidak ada failed simulation atau failed arc yang belum dianalisis.
- [ ] File `.lib` berhasil dibuat.
- [ ] File `.lef` tersedia untuk proses integrasi macro.

**Catatan teknis:** Selalu periksa `liberate.log` dan hasil characterization sebelum menggunakan file `.lib` pada tahap sintesis maupun implementasi fisik.
