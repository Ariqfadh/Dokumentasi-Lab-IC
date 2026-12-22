# 1. POWER ANALYSIS 
set_power_analysis_mode -reset
set_power_analysis_mode \
    -method static \
    -corner max \
    -create_binary_db true \
    -write_static_currents true \
    -honor_negative_energy true

set_power_output_dir ./power_output
set_default_switching_activity -input_activity 0.2 -seq_activity 0.2
propagate_activity
report_power -outfile ./power_output/era_power.rpt

# SET RAIL ANALYSIS MODE
set_rail_analysis_mode -reset
set_rail_analysis_mode \
    -method era_static \
    -accuracy hd \
    -power_grid_library {./pgv_output/techonly/techonly.cl} \
    -ignore_shorts false \
    -enable_em_analysis true \
    -em_temperature 125 \
    -report_em_violations true

# DEFINISI POWER NET & BACA DATA ARUS STATIC
set_pg_nets -net VDD -voltage 1.0 -threshold 0.9
set_pg_nets -net VSS -voltage 0.0 -threshold 0.1

set_power_data -reset
set_power_data -format current [glob ./power_output/static_*.ptiavg]

# BACA POWER PADS YANG SUDAH ADA (vdd.pp & vss.pp)
set_power_pads -net VDD -format xy -file ./vdd.pp
set_power_pads -net VSS -format xy -file ./vss.pp

# JALANKAN ANALISIS ERA
analyze_rail -type net -output ./rail_results_era VDD
analyze_rail -type net -output ./rail_results_era VSS
