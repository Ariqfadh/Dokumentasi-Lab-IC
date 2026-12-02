# **Panduan Integrasi SRAM Macro (SRAM Compiler → Synthesis → Innovus)**

Dokumen ini menjelaskan alur lengkap mulai dari pembuatan *hard macro* SRAM menggunakan SRAM Compiler hingga proses *Synthesis* dan *Place & Route* (Floorplan) di Cadence Innovus.

---

## **1. Generate SRAM Macro Menggunakan SRAM Compiler**

1. **Baca Panduan PDF dari IMEC:**
   * Buka dokumen panduan SRAM Compiler dari IMEC untuk memastikan spesifikasi konfigurasi memori yang didukung oleh PDK (seperti jumlah *words*, *bit-width*, *mux factor*, dan *bank*).
   * Jalankan *tool* SRAM Compiler (via GUI atau *command-line/script* sesuai instruksi di PDF).
2. **Konfigurasi Parameter SRAM:**
   * Masukkan parameter kapasitas dan konfigurasi pin sesuai kebutuhan desain SoC/Digital kamu, lalu jalankan proses *generate*.
3. **Cek Folder Output:**
   * Buka direktori hasil *generate* dari SRAM Compiler dan pastikan file-file *views* penting berikut sudah tersedia:
     * **`.lib` (Liberty Timing File):** Berisi informasi *timing* dan *power* SRAM (dibutuhkan untuk *Synthesis* dan *STA*).
     * **`.lef` (Library Exchange Format):** Berisi informasi ukuran fisik, batas (*obstruction*), dan posisi pin makro SRAM (dibutuhkan untuk *Floorplan/PnR* di Innovus).
     * **`.v` (Verilog Behavioral/Wrapper Model):** Model simulasi fungsional SRAM untuk verifikasi RTL/Gate-Level.
     * **`.gds` (GDSII Layout):** File layout fisik akhir untuk tahap *sign-off* / DRC / LVS.

---

## **2. Tahap Synthesis (Logic Synthesis)**

Pada tahap ini, SRAM diperlakukan sebagai **Black Box** (makro yang sudah jadi) karena isi internalnya tidak disintesis menjadi *standard cell*.

1. **Load File `.lib` SRAM:**
   * Tambahkan file `.lib` hasil output SRAM Compiler ke dalam daftar *target/link library* bersama dengan `.lib` *standard cell* pada skrip sintesis (misalnya di Genus atau Design Compiler).

   ```
   # Contoh memuat library di skrip synthesis
   set_db library [list <std_cell_lib>.lib <sram_macro>.lib]
   ```
2. **Instansiasi Modul SRAM di RTL:**
   * Panggil *instance* modul SRAM pada kode RTL (Verilog/SystemVerilog) dan sambungkan seluruh port-nya (Clock, Address, Data In/Out, Write Enable, Chip Select, dll.) ke logika desain kamu.

   ```
   // Contoh instansiasi SRAM di dalam RTL
   <NAMA_MODUL_SRAM> u_sram_inst (
       .CLK  (clk),
       .CEN  (sram_cen),
       .WEN  (sram_wen),
       .A    (sram_addr),
       .D    (sram_din),
       .Q    (sram_dout)
   );
   ```
3. **Jalankan Synthesis Seperti Biasa:**
   * Jalankan proses sintesis hingga menghasilkan *gate-level netlist* (`.v`) dan file *constraint* (`.sdc`). Pastikan tidak ada error *unresolved reference* pada instance SRAM.

---

## **3. Tahap Physical Design / Place & Route (Cadence Innovus)**

Setelah netlist hasil sintesis siap, lanjutkan ke tahap implementasi fisik di Innovus.

1. **Import File `.lef` SRAM:**
   * Masukkan file `.lef` milik SRAM ke dalam konfigurasi `init_lef_file` (bersamaan dengan file *tech LEF* dan *standard cell LEF*) sebelum melakukan `init_design`.

   ```
   # Contoh konfigurasi LEF sebelum init_design
   set init_lef_file [list \
       <tech>.lef \
       <std_cell>.lef \
       <sram_macro>.lef \
   ]
   ```
   * Pastikan juga `.lib` SRAM sudah dimasukkan ke dalam konfigurasi *MMMC (Multi-Mode Multi-Corner)* view bersama `.lib` *standard cell*.
2. **Floorplan (Penempatan Makro SRAM):**
   * Setelah `init_design` berhasil, bentuk area *core* dan letakkan *hard macro* SRAM di dalam *floorplan* (biasanya di bagian tepi/sudut *core* agar area tengah lega untuk *standard cell* dan mencegah *routing congestion*).
   * Tambahkan **Halo / Placement Blockage** di sekeliling makro SRAM agar *standard cell* tidak menempel terlalu rapat dengan pin SRAM.
3. **Lanjutkan Alur PnR Seperti Biasa:**
   * Buat *Power Ring* di sekeliling makro SRAM (`add_rings -type block_rings`) dan sambungkan pin daya SRAM menggunakan `route_special` (`-connect {block_pin}`).
   * Lanjutkan ke tahap *Placement*, *CTS (Clock Tree Synthesis)*, dan *Routing* seperti biasa.
