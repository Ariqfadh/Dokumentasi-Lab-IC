# Timing Report Guide

Dokumen ini membahas empat bagian utama dalam membaca timing report Cadence Innovus:

1. **Setup Analysis** – Memeriksa apakah data tiba tepat waktu sebelum clock edge berikutnya.
2. **Hold Analysis** – Memeriksa apakah data tidak berubah terlalu cepat setelah clock edge.
3. **Design Rule Violation (DRV)** – Memeriksa batasan elektrikal seperti transition, capacitance, dan fanout.
4. **Clock Checks** – Memeriksa karakteristik clock seperti pulse width, skew, dan period.

## 1. Setup Analysis

Setup analysis memastikan data tiba sebelum batas waktu yang ditentukan oleh clock.

Parameter yang diperhatikan:

| Parameter | Kondisi yang diharapkan |
|---|---|
| WNS | >= 0 |
| TNS | 0 |
| FEP | 0 |

Contoh hasil normal:

\`\`\`text
# SETUP                WNS    TNS   FEP
#----------------------------------------
View : ALL           5.189  0.000     0
\`\`\`

Interpretasi:
- WNS = 5.189: Tidak terdapat setup violation.
- TNS = 0: Tidak ada akumulasi negative slack.
- FEP = 0: Tidak ada endpoint yang mengalami violation.

Contoh jika terjadi violation:

\`\`\`text
# SETUP                WNS    TNS   FEP
#----------------------------------------
View : ALL          -0.500 -2.000     4
\`\`\`

Artinya terdapat setup violation dengan slack terburuk sebesar -0.500 dan empat endpoint yang gagal.

## 2. Hold Analysis

Hold analysis memastikan data tidak berubah terlalu cepat setelah clock edge.

Parameter yang diperhatikan:

| Parameter | Kondisi yang diharapkan |
|---|---|
| WNS | >= 0 |
| TNS | 0 |
| FEP | 0 |

Contoh hasil normal:

\`\`\`text
# HOLD                 WNS    TNS   FEP
#----------------------------------------
View : ALL            0.120  0.000     0
\`\`\`

Interpretasi:
- WNS = 0.120: Tidak terdapat hold violation.
- TNS = 0: Tidak ada akumulasi negative slack.
- FEP = 0: Tidak ada endpoint yang mengalami violation.

Contoh jika terjadi violation:

\`\`\`text
# HOLD                 WNS    TNS   FEP
#----------------------------------------
View : ALL           -0.120 -0.450     3
\`\`\`

Artinya terdapat hold violation dengan slack terburuk sebesar -0.120 dan tiga endpoint yang gagal.

Perbedaan utama:
- Setup violation: Data datang terlalu lambat.
- Hold violation: Data datang terlalu cepat.

## 3. Design Rule Violation (DRV)

DRV digunakan untuk memeriksa apakah net dan cell memenuhi batasan elektrikal yang ditentukan.

| Check | Fungsi |
|---|---|
| max_transition | Memeriksa batas maksimum transition time. |
| min_transition | Memeriksa batas minimum transition time. |
| max_capacitance | Memeriksa batas maksimum beban kapasitansi. |
| min_capacitance | Memeriksa batas minimum beban kapasitansi. |
| max_fanout | Memeriksa batas maksimum jumlah fanout. |
| min_fanout | Memeriksa batas minimum jumlah fanout. |

Contoh hasil:

\`\`\`text
# DRV                         WNS   TNS   FEP
#----------------------------------------------
View : ALL
    Check : max_transition    N/A   N/A     0
    Check : max_capacitance   N/A   N/A     0
    Check : max_fanout        N/A   N/A     0
\`\`\`

Interpretasi:
- FEP = 0: Tidak ada violation pada check yang ditampilkan.
- N/A: Nilai WNS dan TNS tidak tersedia atau tidak berlaku untuk check tersebut.

Jika FEP lebih dari 0, berarti terdapat pelanggaran pada check terkait dan perlu diperiksa lebih lanjut.

## 4. Clock Checks

Clock checks digunakan untuk memeriksa karakteristik timing pada clock.

| Check | Fungsi |
|---|---|
| min_pulse_width | Memeriksa lebar minimum pulsa clock. |
| max_skew | Memeriksa perbedaan waktu kedatangan clock. |
| min_period | Memeriksa periode minimum clock. |

Contoh hasil:

\`\`\`text
# Clock checks                              WNS    TNS   FEP
#-------------------------------------------------------------
View : ALL
    Check : min_pulse_width (endpoints)   4.346  0.000     0
    Check : max_skew                        N/A    N/A     0
    Check : min_period                      N/A    N/A     0
\`\`\`

Interpretasi:
- min_pulse_width memiliki WNS = 4.346 dan FEP = 0, sehingga tidak terdapat violation pada check tersebut.
- max_skew dan min_period menunjukkan N/A, sehingga nilai slack tidak dilaporkan untuk kedua check tersebut.

## 5. Summary

| Pemeriksaan | Kondisi yang diharapkan |
|---|---|
| Setup WNS | >= 0 |
| Setup TNS | 0 |
| Setup FEP | 0 |
| Hold WNS | >= 0 |
| Hold TNS | 0 |
| Hold FEP | 0 |
| DRV FEP | 0 |
| Clock Checks FEP | 0 |

**Catatan:**
- WNS negatif menunjukkan timing violation.
- TNS harus 0 agar tidak ada akumulasi negative slack.
- FEP harus 0 agar tidak ada endpoint yang mengalami violation.
- N/A tidak otomatis berarti violation maupun kondisi aman.
- Satuan waktu mengikuti konfigurasi timing report, misalnya ns atau ps.

Pastikan setup, hold, DRV, dan clock checks telah diperiksa sebelum menyimpulkan bahwa desain memenuhi seluruh timing constraints.

Contoh timing report yang dihasilkan oleh Cadence dapat dilihat pada report-gen/
