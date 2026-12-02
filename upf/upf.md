# **Power Intent (UPF) & Power Planning (Innovus)**

## **1. Membuat File UPF**

Buat file baru dengan ekstensi `.upf`, misalnya `power_intent.upf`. File dapat dibuat menggunakan text editor atau terminal.

```
power_intent.upf
```

## **2. Membuat Power Domain**

Definisikan power domain sesuai dengan hierarki desain.

```
# Domain utama (Top)
create_power_domain PD_TOP

# Domain spesifik untuk block SOC dan DIGI
create_power_domain PD_SOC -elements { <instance_soc> }
create_power_domain PD_DIGI -elements { <instance_digi> }
```

Keterangan:

* `PD_TOP`: Power domain utama.
* `PD_SOC`: Power domain untuk block SoC.
* `PD_DIGI`: Power domain untuk block Digital.

> Sesuaikan nama elemen (`<instance_soc>`, `<instance_digi>`) dengan hierarki instance pada desain.

## **3. Membuat Supply Net**

Buat supply net yang akan digunakan oleh masing-masing power domain.

```
create_supply_net VDD_SOC -domain PD_TOP
create_supply_net VDD_ADC_D -domain PD_TOP
create_supply_net VSS -domain PD_TOP
```

Supply net yang digunakan:

* `VDD_SOC`: Supply untuk domain SoC.
* `VDD_ADC_D`: Supply untuk domain Digital.
* `VSS`: Ground bersama.

## **4. Menentukan Supply untuk Setiap Domain**

Tentukan power net dan ground net utama untuk masing-masing domain.

```
set_domain_supply_net PD_TOP -primary_power_net VDD_SOC -primary_ground_net VSS
set_domain_supply_net PD_SOC -primary_power_net VDD_SOC -primary_ground_net VSS
set_domain_supply_net PD_DIGI -primary_power_net VDD_ADC_D -primary_ground_net VSS
```
Untuk pembuatan file UPF yang lebih lanjut dapat melihat referensi pada https://chipverify.com/unified-power-format/

## **5. Memuat File UPF ke Innovus**

Setelah file UPF selesai dibuat dan disimpan, jalankan perintah berikut pada Tcl Console Innovus.

```
read_power_intent -1801 ./path/to/power_intent.upf
commit_power_intent
```

* `read_power_intent`: Membaca konfigurasi dari file UPF.
* `commit_power_intent`: Menerapkan konfigurasi power intent ke database desain.

> Pastikan path file UPF sudah sesuai dengan lokasi direktori proyek.

## **6. Power Ring**

Untuk membuat power ring yang mengelilingi power domain, gunakan perintah `add_rings`.

Contoh untuk power domain SoC:

```
add_rings -nets { VDD_SOC VSS } -type block_rings -around power_domain -layer { top M5 bottom M5 left M6 right M6 } -width 2 -spacing 1
```

*(Sesuaikan parameter layer, width, dan spacing dengan aturan PDK yang digunakan).*

---

## **7. Special Route (`route_special`)**

`route_special` bertugas menghubungkan struktur daya utama (ring & stripe) ke pin-pin daya yang ada pada macro/block, I/O pad, dan *followpin* (rel daya standard cell pada layer M1).

### **A. Rute Makro, Pad, dan Floating Stripe**

```
route_special -connect {block_pin pad_pin pad_ring floating_stripe} \
  -layer_change_range { M2 AP } \
  -target_via_layer_range { M2 AP } \
  -crossover_via_layer_range { M2 AP } \
  -block_pin_target {nearest_target} \
  -pad_pin_port_connect {all_port all_geom} \
  -pad_pin_target {stripe ring} \
  -floating_stripe_target {block_ring pad_ring ring stripe ring_pin block_pin followpin} \
  -allow_jogging 0 \
  -nets { VDD_SOC VDD_ADC_D VSS } \
  -allow_layer_change 1 \
  -block_pin use_lef
```

Keterangan parameter:

* `-connect {block_pin pad_pin pad_ring floating_stripe}`: Menghubungkan pin daya dari hard macro (`block_pin`), pin I/O pad (`pad_pin`), ring pada pad (`pad_ring`), dan stripe yang masih mengambang (`floating_stripe`).
* `-layer_change_range / -target_via_layer_range / -crossover_via_layer_range { M2 AP }`: Membatasi perubahan layer dan pembuatan via hanya di antara Metal 2 (`M2`) hingga Aluminum Pad (`AP`). Layer `M1` dikecualikan agar tidak mengganggu rel daya *standard cell*.
* `-block_pin_target {nearest_target}`: Pin daya macro dihubungkan ke target daya terdekat (ring atau stripe).
* `-pad_pin_port_connect {all_port all_geom}`: Menghubungkan semua geometri dan port fisik dari pin I/O pad.
* `-pad_pin_target {stripe ring}`: Target koneksi dari pin pad diarahkan ke *stripe* atau *ring*.
* `-floating_stripe_target {...}`: Menentukan titik tujuan penyambungan untuk stripe yang terputus/mengambang agar tidak ada *open net*.
* `-allow_jogging 0`: Melarang rute berbelok-belok (jogging) untuk menghindari penyumbatan (*congestion*) pada routing sinyal.
* `-nets { VDD_SOC VDD_ADC_D VSS }`: Menjalankan rute ini secara bersamaan untuk ketiga net daya tersebut.
* `-block_pin use_lef`: Menggunakan definisi pin macro yang tercatat di dalam file `.lef`.

### **B. Rute Core Pin / Followpin (`PD_DIGI` & `PD_SOC`)**

Karena desain memiliki multi-power domain, penyambungan *followpin* (rel daya pada baris *standard cell*) harus dipisah berdasarkan domain masing-masing agar suplai daya tidak tercampur (*short*).

```
# Rute Core Pin untuk PD_DIGI
route_special -connect {core_pin} \
  -layer_change_range { M1 AP } \
  -target_via_layer_range { M1 AP } \
  -crossover_via_layer_range { M1 AP } \
  -core_pin_target {first_after_row_end} \
  -allow_jogging 0 \
  -power_domains { PD_DIGI } \
  -nets { VDD_ADC_D VSS } \
  -allow_layer_change 1

# Rute Core Pin untuk PD_SOC
route_special -connect {core_pin} \
  -layer_change_range { M1 AP } \
  -target_via_layer_range { M1 AP } \
  -crossover_via_layer_range { M1 AP } \
  -core_pin_target {first_after_row_end} \
  -allow_jogging 0 \
  -power_domains { PD_SOC } \
  -nets { VDD_SOC VSS } \
  -allow_layer_change 1
```

Keterangan parameter:

* `-connect {core_pin}`: Membuat rel daya horizontal di sepanjang baris *standard cell* (*followpin*).
* `-layer_change_range { M1 AP }`: Mengizinkan koneksi turun sampai ke `M1` karena pin VDD/VSS pada *standard cell* berada di layer `M1`.
* `-core_pin_target {first_after_row_end}`: Memanjangkan rel `M1` melewati ujung baris sel hingga menyentuh *power ring* atau *stripe* vertikal pertama yang ditemuinya.
* `-power_domains { PD_DIGI } / { PD_SOC }`: Membatasi pembuatan rel daya hanya di dalam area batas fisik (*fence/region*) masing-masing domain.

---

## **8. Well Taps (`add_well_taps`)**

Sel *Well Tap* (tapcell) adalah sel fisik tanpa fungsi logika yang menghubungkan **N-well ke VDD** dan **P-substrate ke VSS** secara berkala. Tujuannya untuk mencegah efek **latch-up** (korsleting parasitik pada struktur CMOS).

```
add_well_taps -cell <NAMA_CELL> -cell_interval 30 -skip_row 5 -prefix WELLTAP -power_domain PD_DIGI
add_well_taps -cell <NAMA_CELL> -cell_interval 30 -skip_row 5 -prefix WELLTAP -power_domain PD_SOC
# add_well_taps -cell <NAMA_CELL> -checker_board -prefix WELLTAP -cell_interval 30 -skip_row 5
```

Keterangan parameter:

* `-cell <NAMA_CELL>`: Nama sel tap dari library standar sesuai PDK yang dipakai.
* `-cell_interval 30`: Jarak maksimum antar sel tap dalam satu baris adalah **30 mikron** (sesuai aturan DRC pada PDK).
* `-skip_row 5`: Melewati 5 baris *standard cell* sebelum menaruh baris tapcell berikutnya.
* `-prefix WELLTAP`: Memberikan awalan nama instance `WELLTAP` pada setiap sel yang ditambahkan.
* `-power_domain PD_DIGI / PD_SOC`: Memastikan sel tap yang ditaruh di dalam area domain tertentu terhubung secara otomatis ke net daya domain tersebut (`VDD_ADC_D` untuk `PD_DIGI`, dan `VDD_SOC` untuk `PD_SOC`).
* `# ... -checker_board`: Opsi alternatif penempatan dengan pola papan catur (selang-seling antar baris) untuk distribusi koneksi sumur (*well*) yang lebih merata.

---

## **9. Tie-Off Cells (`add_tieoffs`)**

Sel **Tie-Off** (`TIEHI` dan `TIELO`) digunakan untuk menghubungkan pin input yang bernilai konstan logika `1` (VDD) atau logika `0` (VSS) secara aman, tanpa menyambungkannya langsung ke rel daya utama (untuk melindungi *gate oxide* transistor dari lonjakan tegangan/ESD).

```
add_tieoffs -lib_cell { <TIEHI_CELL> <TIELO_CELL> } -prefix TIE -power_domain PD_SOC
add_tieoffs -lib_cell { <TIEHI_CELL> <TIELO_CELL> } -prefix TIE -power_domain PD_DIGI
```

Keterangan parameter:

* `-lib_cell { ... }`: Menentukan daftar nama sel *Tie-High* dan *Tie-Low* dari library standar PDK yang digunakan.
* `-prefix TIE`: Memberikan awalan nama instance `TIE` pada setiap sel tie-off yang disisipkan.
* `-power_domain PD_SOC / PD_DIGI`: Memastikan pin logika `1` pada masing-masing domain ditarik ke suplai daya domain yang sesuai (`VDD_SOC` untuk `PD_SOC`, dan `VDD_ADC_D` untuk `PD_DIGI`).

---

## **10. Filler Cells (`add_fillers`)**

Sel **Filler** adalah sel fisik tanpa fungsi logika yang ditambahkan pada tahap akhir (setelah *routing* selesai) untuk mengisi celah kosong di antara *standard cell*. Tujuannya adalah memastikan kontinuitas lapisan **N-well**, **P-substrate**, dan rel daya (`VDD`/`VSS`) di seluruh baris agar tidak terjadi pelanggaran aturan desain (*DRC spacing/continuity*).

```
add_fillers -power_domain PD_SOC
add_fillers -power_domain PD_DIGI
```

Keterangan parameter:

* `-power_domain PD_SOC / PD_DIGI`: Mengisi seluruh ruang kosong di dalam masing-masing batas area power domain menggunakan sel filler yang tersedia di library, sekaligus menyambungkan rel daya sel filler tersebut ke net domain masing-masing.
