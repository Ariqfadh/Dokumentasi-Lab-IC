# 1. PDK CONFIGURATION
set PDK_ROOT "/software/PDK/tsmc65_lp"
set DESIGN_DIR "$PDK_ROOT/Utilities/06_Digital_Design"

set TECH_LEF "$DESIGN_DIR/tcbn65lpbwp7t_9lmT2.lef"
set IO_LEF   "$DESIGN_DIR/tphn65lpnv2od3_sl_9lm.lef"

set std_lib "/home/abid/Cadence/tsmcn65/tcbn65lpbwp7ttc_ccs.lib"
set io_lib  "/home/abid/Cadence/tsmcn65/tphn65lpnv2od3_sltc.lib"

set LEF_MAP "./lefdef.layermap"
set QRC_TECHFILE "$DESIGN_DIR/qrcTechFile"

# 2. DESIGN CONFIGURATION
set OUTPUT_DIR "./pgv_output"

set enc "../innovus/voltus.enc"
set top_module "top_soc_dteti_v54_pad"
set sdc "../genus/outputs/soc_dteti_v54.sdc"
set mmmc_file "../../../tcl/soc_dteti_v54/soc_dteti_v54.view"

# 3. LOAD DESIGN
read_design $enc $top_module \
    -physical_data \
    -lef_files "$TECH_LEF $IO_LEF" \
    -mmmcFile $mmmc_file

#check_design

# ==================================================
# 4. GENERATE PGV
# ==================================================

file mkdir $OUTPUT_DIR

# --- 4.1 TECHONLY PGV ---
puts "=== START TECHONLY MODE ==="

set_pg_library_mode \
    -celltype techonly \
    -default_area_cap 0.01 \
    -extraction_tech_file $QRC_TECHFILE \
    -lef_layermap $LEF_MAP \
    -power_pins {VDD 1.0} \
    -ground_pins VSS

puts "=== START TECHONLY GENERATION ==="
generate_pg_library \
    -output "$OUTPUT_DIR/techonly"
puts "=== TECHONLY DONE ==="

# --- 4.2 STANDARD-CELL PGV ---
puts "=== START STDCELLS MODE ==="

set_pg_library_mode \
    -celltype stdcells \
    -default_area_cap 0.01 \
    -extraction_tech_file $QRC_TECHFILE \
    -lef_layermap $LEF_MAP \
    -power_pins {VDD 1.0} \
    -ground_pins VSS \
    -liberty_files $std_lib

puts "=== START STDCELLS GENERATION ==="
generate_pg_library \
    -output "$OUTPUT_DIR/stdcells"
puts "=== STDCELLS DONE ==="

#source ./static_ir.tcl
#source ./dynamic_ir.tcl

