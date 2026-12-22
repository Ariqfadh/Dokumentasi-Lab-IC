read_spef ../innovus/top_soc_dteti_v54_pad.spef

set_power_analysis_mode -reset
set_power_analysis_mode \
    -method dynamic_vectorless \
    -corner max \
    -create_binary_db true \
    -write_static_currents false \
    -honor_negative_energy true

set_power_output_dir ./power_output_dynamic
set_default_switching_activity -input_activity 0.2 -seq_activity 0.2
propagate_activity
report_power -outfile ./power_output_dynamic/dynamic_power.rpt

set_rail_analysis_mode -reset
set_rail_analysis_mode \
    -method dynamic \
    -accuracy xd \
    -power_grid_library {./pgv_output/techonly/techonly.cl ./pgv_output/stdcells/stdcells.cl} \
    -ignore_shorts false \
    -limit_number_of_steps false \
    -avg_em_analysis true \
    -rms_em_analysis true \
    -peak_em_analysis true \
    -em_temperature 125 \
    -em_threshold 1.0

# DEFINISI POWER NET & BACA DATA ARUS DINAMIS
set_pg_nets -net VDD -voltage 1.0 -threshold 0.9
set_pg_nets -net VSS -voltage 0.0 -threshold 0.1

set_power_data -reset
set_power_data -format current [glob ./power_output_dynamic/dynamic_*.ptiavg]

# BACA POWER PADS YANG SUDAH ADA (vdd.pp & vss.pp)
set_power_pads -net VDD -format xy -file ./vdd.pp
set_power_pads -net VSS -format xy -file ./vss.pp

# JALANKAN ANALISIS DYNAMIC IR DROP & EM
analyze_rail -type net -output ./rail_results_dynamic VDD
analyze_rail -type net -output ./rail_results_dynamic VSS
