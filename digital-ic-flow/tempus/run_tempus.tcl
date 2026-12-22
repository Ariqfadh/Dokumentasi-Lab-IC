set PDK_ROOT "/software/PDK/tsmc65_lp"
set DESIGN_DIR "$PDK_ROOT/Utilities/06_Digital_Design"

set TECH_LEF "$DESIGN_DIR/tcbn65lpbwp7t_9lmT2.lef"
set IO_LEF   "$DESIGN_DIR/tphn65lpnv2od3_sl_9lm.lef"

set top_module "top_soc_dteti_v54_pad"
set mmmc_file  "../../../tcl/soc_dteti_v54/soc_dteti_v54.view"
set spef_file  "../innovus/top_soc_dteti_v54_pad.spef"

# Bisa make Gate-Level Netlist, bisa pakai .enc
set netlist_file "../innovus/soc_dteti_v54.v"

# set enc_file   "../innovus/voltus.enc"

set REPORT_DIR "./tempus_reports"
file mkdir $REPORT_DIR

# Signoff STA dari Verilog Netlist + MMMC + SPEF (Disarankan)
read_mmmc $mmmc_file
read_netlist $netlist_file
init_design
read_spef $spef_file

# Jika memilih pakai .enc 
# read_design $enc_file $top_module -physical_data -lef_files "$TECH_LEF $IO_LEF" -mmmcFile $mmmc_file

set_db timing_analysis_type ocv
set_db timing_analysis_cppr both

# Opsional: aktifkan analisis Crosstalk / Signal Integrity (SI)
set_db si_delay_enable_report true
set_db si_glitch_enable_report true

# Update timing graph
update_timing -full

# Summary Setup & Hold
report_timing_summary > $REPORT_DIR/timing_summary.rpt

# Worst Setup
report_timing -late -max_paths 20 -path_type full_clock > $REPORT_DIR/setup_top20.rpt

# Worst Hold
report_timing -early -max_paths 20 -path_type full_clock > $REPORT_DIR/hold_top20.rpt

# DRV Check
report_constraint -all_violators > $REPORT_DIR/all_violators.rpt

report_clock_timing -type summary > $REPORT_DIR/clock_summary.rpt
report_clock_timing -type skew    > $REPORT_DIR/clock_skew.rpt
