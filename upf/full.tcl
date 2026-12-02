puts "Start Innovus Flow .."

set project_name $env(PROJECT_NAME)
set dir_build $env(DIR_BUILD)
set dir_build_project $env(DIR_BUILD_PROJECT)
set dir_tcl $env(DIR_TCL)
set dir_rtl $env(DIR_RTL)
set dir_cons $env(DIR_CONS)
set dir_netlist $env(DIR_NETLIST)

puts "project_name is: ${project_name}"
puts "dir_build is: ${dir_build}"
puts "dir_build_project is: ${dir_build_project}"
puts "dir_tcl is: ${dir_tcl}"
puts "dir_rtl is: ${dir_rtl}"
puts "dir_cons is: ${dir_cons}"
puts "dir_netlist is: ${dir_netlist}"

# Global PG nets                                    
set_db init_ground_nets {VSS VSS_IO}
set_db init_power_nets  {VDD_SOC VDD_ADC_D VDD_IO}

set_library_unit -time 1ns -cap 1pf

# MMMC
read_mmmc "${dir_tcl}/${project_name}/${project_name}.view"

# LEFs (std cells + IO pads)
read_physical -lef {/software/PDK/tsmc65_lp/Utilities/06_Digital_Design/tcbn65lpbwp7t_9lmT2.lef /software/PDK/tsmc65_lp/Utilities/06_Digital_Design/tphn65lpnv2od3_sl_9lm.lef}

# Post-synthesis netlist
read_netlist "${dir_netlist}/${project_name}_netlist.v"

read_power_intent -1801 ./path/to/power_intent.upf
commit_power_intent

# Initialize Design
init_design


##===========================GLOBAL CONNECTION=======================================
delete_global_net_connections

connect_global_net VSS -type pgpin -pin_base_name VSS -all -override
connect_global_net VSS -type pgpin -pin_base_name VSS -inst {VSS1 VSS2 VSS3 VSS4} -override
connect_global_net VDD_SOC -type pgpin -pin_base_name VDD -power_domain PD_SOC -override
connect_global_net VDD_SOC -type pgpin -pin_base_name VDD -inst {VDD1 VDD2 VDD4} -override
connect_global_net VDD_ADC_D -type pgpin -pin_base_name VDD -power_domain PD_DIGI -override
connect_global_net VDD_ADC_D -type pgpin -pin_base_name VDD -inst {VDD3} -override


##========================POWER RING==========================================
gui_select -point {293.37100 709.33900}
add_rings -nets {VDD_SOC VSS} -type block_rings -around power_domain -layer {top M7 bottom M7 left M6 right M6} -width {top 1.8 bottom 1.8 left 1.8 right 1.8} -spacing {top 1.8 bottom 1.8 left 1.8 right 1.8} -offset {top 1.8 bottom 1.8 left 1.8 right 1.8} -center 0 -threshold 0 -jog_distance 0 -snap_wire_center_to_grid none


gui_select -point {1098.89900 376.35500}
add_rings -nets {VDD_ADC_D VSS} -type block_rings -around power_domain -layer {top M7 bottom M7 left M6 right M6} -width {top 1.8 bottom 1.8 left 1.8 right 1.8} -spacing {top 1.8 bottom 1.8 left 1.8 right 1.8} -offset {top 1.8 bottom 1.8 left 1.8 right 1.8} -center 0 -threshold 0 -jog_distance 0 -snap_wire_center_to_grid none

##===========================POWER STRIPES==========================================

add_stripes -nets {VDD_ADC_D VSS} -layer M7 -direction horizontal -width 1.8 -spacing 1.8 -number_of_sets 4 -over_power_domain 1 -start_from bottom -switch_layer_over_obs false -max_same_layer_jog_length 2 -pad_core_ring_top_layer_limit AP -pad_core_ring_bottom_layer_limit M1 -block_ring_top_layer_limit AP -block_ring_bottom_layer_limit M1 -use_wire_group 0 -snap_wire_center_to_grid none


add_stripes -nets {VDD_ADC_D VSS} -layer M6 -direction vertical -width 1.8 -spacing 1.8 -number_of_sets 4 -over_power_domain 1 -start_from left -switch_layer_over_obs false -max_same_layer_jog_length 2 -pad_core_ring_top_layer_limit AP -pad_core_ring_bottom_layer_limit M1 -block_ring_top_layer_limit AP -block_ring_bottom_layer_limit M1 -use_wire_group 0 -snap_wire_center_to_grid none


gui_select -point {582.28350 501.22400}
add_stripes -nets {VDD_SOC VSS} -layer M6 -direction vertical -width 1.8 -spacing 1.8 -number_of_sets 8 -over_power_domain 1 -start_from left -switch_layer_over_obs false -max_same_layer_jog_length 2 -pad_core_ring_top_layer_limit AP -pad_core_ring_bottom_layer_limit M1 -block_ring_top_layer_limit AP -block_ring_bottom_layer_limit M1 -use_wire_group 0 -snap_wire_center_to_grid none

add_stripes -nets {VDD_SOC VSS} -layer M7 -direction horizontal -width 1.8 -spacing 1.8 -number_of_sets 8 -over_power_domain 1 -start_from bottom -switch_layer_over_obs false -max_same_layer_jog_length 2 -pad_core_ring_top_layer_limit AP -pad_core_ring_bottom_layer_limit M1 -block_ring_top_layer_limit AP -block_ring_bottom_layer_limit M1 -use_wire_group 0 -snap_wire_center_to_grid none


#Special Route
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

# 2. RUTE CORE PIN DIGI 
route_special -connect {core_pin} \
  -layer_change_range { M1 AP } \
  -target_via_layer_range { M1 AP } \
  -crossover_via_layer_range { M1 AP } \
  -core_pin_target {first_after_row_end} \
  -allow_jogging 0 \
  -power_domains { PD_DIGI } \
  -nets { VDD_ADC_D VSS } \
  -allow_layer_change 1

# 3. RUTE CORE PIN SOC 
route_special -connect {core_pin} \
  -layer_change_range { M1 AP } \
  -target_via_layer_range { M1 AP } \
  -crossover_via_layer_range { M1 AP } \
  -core_pin_target {first_after_row_end} \
  -allow_jogging 0 \
  -power_domains { PD_SOC } \
  -nets { VDD_SOC VSS } \
  -allow_layer_change 1


##===========================WELL TAPS==========================================
add_well_taps -cell TAPCELLBWP7T -cell_interval 30 -skip_row 5 -prefix WELLTAP -power_domain PD_DIGI
add_well_taps -cell TAPCELLBWP7T -cell_interval 30 -skip_row 5 -prefix WELLTAP -power_domain PD_SOC
#add_well_taps -cell TAPCELLBWP7T  -checker_board -prefix WELLTAP -cell_interval 30 -skip_row 5



set_db design_bottom_routing_layer 1
set_db design_top_routing_layer 7
set_db place_global_cong_effort auto
place_opt_design -report_dir reports/placement/place_opt_design

add_tieoffs -lib_cell {TIELBWP7T TIEHBWP7T} -prefix TIE -power_domain PD_SOC
add_tieoffs -lib_cell {TIELBWP7T TIEHBWP7T} -prefix TIE -power_domain PD_DIGI
#add_tieoffs -lib_cell {TIELBWP7T TIEHBWP7T} -prefix TIE 

opt_design -pre_cts -drv

create_clock_tree_spec
ccopt_design

opt_design -post_cts
opt_design -post_cts -hold

route_design

opt_design -post_cts
opt_design -post_cts -hold

set_db add_fillers_cells {FILL64BWP7T FILL32BWP7T FILL16BWP7T FILL8BWP7T FILL4BWP7T FILL2BWP7T FILL1BWP7T}
set_db add_fillers_prefix FILL
set_db add_fillers_with_drc false

add_fillers -power_domain PD_SOC
add_fillers -power_domain PD_DIGI
#add_fillers
check_drc
route_eco 

# Create GDS File
write_stream "${project_name}.gds" -map_file /software/PDK/tsmc65_lp/Utilities/06_Digital_Design/Innovus_Map_File_Export.map -lib_name DesignLib -merge { /software/PDK/tsmc65_lp/Utilities/06_Digital_Design/tcbn65lpbwp7t.gds /software/PDK/tsmc65_lp/Utilities/06_Digital_Design/tphn65lpnv2od3_sl.gds } -unit 2000 -mode all


