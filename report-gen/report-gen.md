# **Report Generation Guide**

Dokumen ini menjelaskan cara membuat report **Area** dan **Timing** menggunakan Cadence Innovus.

## **1. Generate Report Directory**

Buat folder `reports` untuk menyimpan seluruh hasil report.

```
file mkdir reports
```

## **2. Generate Area Report**

Gunakan `report_area` untuk melihat penggunaan area pada desain.

```
report_area -out_file /path/to/reports/
```

Report ini berisi informasi penggunaan area desain, termasuk total area standard cell dan informasi penggunaan area lainnya.

## **3. Generate Timing Summary**

Gunakan `report_analysis_summary` untuk melihat ringkasan hasil analisis timing.

**Setup Analysis:**

```
redirect -file reports/timing_setup_summary.rpt {
    report_analysis_summary -late
}
```

**Hold Analysis:**

```
redirect -file reports/timing_hold_summary.rpt {
    report_analysis_summary -early
}
```

## **4. Generate Detailed Timing Report**

Gunakan `report_timing` untuk melihat detail timing path pada desain.

**Setup Timing:**

```
redirect -file reports/timing_setup.rpt {
    report_timing -late -path_type full_clock -net -nworst 1 -max_paths 20
}
```

**Hold Timing:**

```
redirect -file reports/timing_hold.rpt {
    report_timing -early -path_type full_clock -net -nworst 1 -max_paths 20
}
```

## **5. Report Output**

Setelah seluruh command dijalankan, folder `reports` akan berisi file berikut:

```
reports/
├── area.rpt
├── timing_setup_summary.rpt
├── timing_hold_summary.rpt
├── timing_setup.rpt
└── timing_hold.rpt
```

## **6. Command Summary**

| Command / Option          | Fungsi                                        |
| ------------------------- | --------------------------------------------- |
| `report_area`             | Membuat report penggunaan area desain         |
| `report_analysis_summary` | Menampilkan ringkasan hasil analisis timing   |
| `report_timing`           | Menampilkan detail timing path                |
| `redirect -file`          | Menyimpan output command ke file              |
| `-late`                   | Digunakan untuk analisis setup                |
| `-early`                  | Digunakan untuk analisis hold                 |
| `-path_type full_clock`   | Menampilkan informasi clock path              |
| `-net`                    | Menampilkan informasi net pada timing path    |
| `-nworst 1`               | Mengambil satu worst path per endpoint        |
| `-max_paths 20`           | Membatasi jumlah timing path yang ditampilkan |

**Note:** File report dengan nama yang sama akan ditimpa ketika command dijalankan kembali. Beberapa opsi command dapat berbeda bergantung pada versi Innovus yang digunakan.
