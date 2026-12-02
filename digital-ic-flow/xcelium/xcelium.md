# **Xcelium – RTL and Gate-Level Simulation**

Dokumentasi ini membahas penggunaan **Cadence Xcelium (**`xrun`**)** untuk menjalankan simulasi RTL, menampilkan waveform menggunakan SimVision, serta menjalankan gate-level simulation (GLS) dengan delay hasil synthesis.

## **1. Persiapan Environment**

Pastikan environment Cadence sudah dikonfigurasi dan executable Xcelium dapat diakses.

Periksa instalasi:

```
which xrun
```

Periksa versi:

```
xrun -version
```

Jika `xrun` tidak ditemukan, periksa konfigurasi environment Cadence atau PATH.

## **2. Struktur File**

Contoh struktur direktori simulasi:

```
counter_sim/
├── counter.v
├── counter_tb.v
├── run_xrun.sh
└── sim_commands.tcl
```

| File               | Fungsi                                           |
| ------------------ | ------------------------------------------------ |
| `counter.v`        | RTL design yang akan disimulasikan.              |
| `counter_tb.v`     | Testbench untuk memberikan stimulus.             |
| `run_xrun.sh`      | Shell script untuk menjalankan Xcelium.          |
| `sim_commands.tcl` | Script Tcl untuk mengatur waveform dan simulasi. |

## **3. Menjalankan RTL Simulation**

RTL simulation digunakan untuk memeriksa perilaku fungsional desain sebelum synthesis.

### **3.1 RTL Design**

Contoh `counter.v`:

```
module counter (
    input wire clk,
    input wire rst_n,
    output reg [3:0] count
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            count <= 4'd0;
        else
            count <= count + 1'b1;
    end

endmodule
```

### **3.2 Testbench**

Contoh `counter_tb.v`:

```
module counter_tb;

    reg clk;
    reg rst_n;
    wire [3:0] count;

    counter dut (
        .clk(clk),
        .rst_n(rst_n),
        .count(count)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        rst_n = 0;

        #12;
        rst_n = 1;

        #100;
        $finish;
    end

    // Monitor output
    initial begin
        $monitor("Time=%0t | rst_n=%b | count=%d",
                 $time, rst_n, count);
    end

endmodule
```

Testbench memberikan clock, reset, dan mengamati perubahan output counter.

### **3.3 Simulation Script**

Buat file `run_xrun.sh`:

```
#!/bin/bash

RTL_DIR="."

DESIGN_FILES=(
    "$RTL_DIR/counter.v"
    "$RTL_DIR/counter_tb.v"
)

xrun "${DESIGN_FILES[@]}" \
    -64bit \
    -sv \
    -gui \
    -top counter_tb \
    -timescale 1ns/1ps \
    -access +rwc \
    -input sim_commands.tcl \
    -l xrun.log
```

Penjelasan command:

| Command                   | Fungsi                                                          |
| ------------------------- | --------------------------------------------------------------- |
| `xrun`                    | Menjalankan simulator Xcelium.                                  |
| `-64bit`                  | Menggunakan mode 64-bit.                                        |
| `-sv`                     | Mengaktifkan SystemVerilog.                                     |
| `-gui`                    | Menjalankan simulasi dengan GUI.                                |
| `-top counter_tb`         | Menentukan top-level testbench.                                 |
| `-timescale 1ns/1ps`      | Mengatur time unit dan precision.                               |
| `-access +rwc`            | Memberikan akses read, write, dan connectivity untuk debugging. |
| `-input sim_commands.tcl` | Menjalankan perintah Tcl.                                       |
| `-l xrun.log`             | Menyimpan output simulasi ke log.                               |

### **3.4 Menjalankan Simulasi**

Berikan permission executable:

```
chmod +x run_xrun.sh
```

Jalankan:

```
./run_xrun.sh
```

Untuk melihat log:

```
cat xrun.log
```

## **4. Menampilkan Waveform dengan SimVision**

Waveform digunakan untuk mengamati perubahan sinyal selama simulasi berlangsung.

### **4.1 Membuat Database Waveform**

Buat file `sim_commands.tcl`:

```
database -open waves -shm -into waves.shm
probe -create counter_tb -depth all -all -database waves

run
```

Penjelasan:

| Command           | Fungsi                                        |
| ----------------- | --------------------------------------------- |
| `database -open`  | Membuat database waveform.                    |
| `-shm`            | Menggunakan format SHM.                       |
| `-into waves.shm` | Menentukan lokasi database waveform.          |
| `probe -create`   | Memilih sinyal yang direkam.                  |
| `-depth all`      | Mengambil sinyal hingga seluruh hierarchy.    |
| `-all`            | Mengambil seluruh jenis sinyal yang tersedia. |
| `run`             | Menjalankan simulasi.                         |

### **4.2 Membuka Waveform**

Setelah simulasi selesai, database waveform akan tersimpan di `waves.shm`.

Buka menggunakan:

```
simvision waves.shm &
```

Di SimVision:

1. Buka hierarchy `counter_tb`.
2. Pilih sinyal `clk`, `rst_n`, dan `count`.
3. Tambahkan sinyal ke Waveform Window.
4. Gunakan Zoom Fit untuk melihat keseluruhan simulasi.

[Area-Time Tradeoff in a Hardware Multiplier — Advanced Digital Systems Design Fall 2024  documentation](https://images.openai.com/static-rsc-4/hfo901W4X14enLPVwovhUttmvSvedWcLdWntu2b1ZMZGExFVDMiUcTNjIF_BbEVLOsGOPNzx6hDL7LLllJoC4bWDoOxdr7hO81rdwRj4_foP5G-Pe3o3Rn0rNXdUHOW5g6g1RcVV4jUdTqa3jGGCsnLAv-6fd56iCWntAvMXc0M?purpose=inline)

[schaumont.dyn.wpi.edu](https://schaumont.dyn.wpi.edu/ece574f24/lab01.html?utm_source=chatgpt.com)

### **4.3 Membaca Waveform**

Pada counter 4-bit, perilaku yang diharapkan:

- `clk` berubah setiap 5 ns.
- `rst_n` awalnya LOW, kemudian HIGH pada 12 ns.
- `count` bernilai 0 selama reset aktif.
- Setelah reset dilepas, counter bertambah pada setiap positive edge clock.
- Setelah mencapai 15, counter kembali ke 0.

## **5. Gate-Level Simulation dengan Synthesis Delay**

Setelah proses synthesis menggunakan Cadence Genus, desain dapat disimulasikan kembali menggunakan gate-level netlist.

Berbeda dengan RTL simulation, gate-level simulation menggunakan hasil konversi RTL menjadi standard-cell instances.

Untuk memasukkan informasi delay, simulasi dapat menggunakan **SDF (Standard Delay Format)**.

### **5.1 Alur Gate-Level Simulation**

```
        RTL Design
            |
            v
      Genus Synthesis
            |
       +----+----+
       |         |
       v         v
  Gate-Level    SDF
   Netlist    (Delay)
       |         |
       +----+----+
            |
            v
     Standard Cell
    Simulation Model
            |
            v
       Xcelium GLS
            |
            v
        SimVision
```

### **5.2 File yang Dibutuhkan**

| File                                  | Fungsi                                           |
| ------------------------------------- | ------------------------------------------------ |
| Gate-level netlist (`.v`)             | Netlist hasil synthesis.                         |
| Testbench (`.v`)                      | Memberikan stimulus kepada desain.               |
| SDF (`.sdf`)                          | Menyimpan informasi delay untuk anotasi timing.  |
| Standard-cell simulation model (`.v`) | Mendefinisikan perilaku standard-cell instances. |

**Standard-cell simulation model** diperoleh dari package PDK atau standard-cell library yang digunakan oleh desain.

Library biasanya menyediakan characterization untuk beberapa process corner, misalnya:

- **Fast corner**: kondisi sel lebih cepat.
- **Typical corner**: kondisi nominal.
- **Slow corner**: kondisi sel lebih lambat.

Gunakan simulation model yang sesuai dengan library corner dan SDF yang digunakan. Jangan mencampurkan model dari corner berbeda tanpa alasan yang jelas.

### **5.3 Menjalankan Gate-Level Simulation**

Contoh script `run_gls.sh`:

```
#!/bin/bash

DESIGN_FILES=(
    "counter_synth.v"
    "counter_tb.v"
    "/path/to/library/standard_cell_model.v"
)

xrun "${DESIGN_FILES[@]}" \
    -64bit \
    -sv \
    -gui \
    -top counter_tb \
    -timescale 1ns/1ps \
    -access +rwc \
    -input sim_commands.tcl \
    -l gls.log
```

Ganti path simulation model dengan lokasi file yang benar pada PDK atau library lab.

### **5.4 Melakukan SDF Annotation**

SDF perlu di-annotate ke hierarchy gate-level design agar informasi delay dapat digunakan selama simulasi.

Contoh pada testbench:

```
initial begin
    $sdf_annotate("counter.sdf", dut);
end
```

Keterangan:

- `counter.sdf`: File SDF hasil synthesis.
- `dut`: Instance gate-level netlist yang menerima anotasi delay.

Pastikan hierarchy instance dan nama cell sesuai dengan isi SDF. Periksa log Xcelium untuk memastikan anotasi berhasil dan tidak ada warning mengenai instance atau timing path yang tidak ditemukan.

### **5.5 Menjalankan Simulasi GLS**

```
chmod +x run_gls.sh
./run_gls.sh
```

Waveform dapat direkam menggunakan konfigurasi SHM yang sama seperti RTL simulation, selama hierarchy dan nama top-level sudah disesuaikan.

### **5.6 Perbedaan RTL dan Gate-Level Simulation**

| RTL Simulation                                              | Gate-Level Simulation                                      |
| ----------------------------------------------------------- | ---------------------------------------------------------- |
| Menggunakan RTL source.                                     | Menggunakan gate-level netlist.                            |
| Memeriksa fungsi logika desain.                             | Memeriksa fungsi logika setelah mapping ke standard cells. |
| Tidak membutuhkan standard-cell model.                      | Membutuhkan standard-cell simulation model.                |
| Umumnya tidak menggunakan delay sel hasil characterization. | Dapat menggunakan delay melalui SDF.                       |

**Catatan:** SDF hasil synthesis biasanya belum mencakup parasitic interconnect dari hasil routing. Setelah physical design, netlist dan SDF dapat diperoleh kembali dari tahap implementasi fisik untuk melakukan post-layout simulation.

## **6. Troubleshooting**

| Masalah                     | Kemungkinan penyebab                                                                             |
| --------------------------- | ------------------------------------------------------------------------------------------------ |
| `xrun: command not found`   | Environment Cadence belum dikonfigurasi.                                                         |
| Top module tidak ditemukan  | Nama pada `-top` tidak sesuai dengan testbench.                                                  |
| Waveform kosong             | Sinyal belum di-probe atau simulasi belum dijalankan.                                            |
| `waves.shm` tidak ditemukan | Database waveform gagal dibuat atau lokasi berbeda.                                              |
| Undefined module pada GLS   | Standard-cell simulation model belum dimasukkan atau library belum terhubung.                    |
| SDF annotation warning      | Hierarchy, nama instance, atau cell tidak cocok dengan SDF.                                      |
| Delay tidak terlihat        | SDF belum berhasil di-annotate atau model sel tidak mendukung timing annotation yang diperlukan. |

**Alur keseluruhan:** RTL Simulation → Synthesis → Gate-Level Simulation → Physical Design → Post-Layout Simulation.


NOTE :
Untuk file standard cell dapat ditemukan pada /software/PDK/gsclib045_all_v4.7/gsclib045/verilog untuk gpdk045
