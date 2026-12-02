set_db init_power_nets {VDD}
set_db init_ground_nets {VSS}

set_library_unit -time 1ns -cap 1pf

read_mmmc shiftadd_mult.view

read_physical -lef {/software/PDK/tsmc65_lp/Utilities/06_Digital_Design/tcbn65lpbwp7t_9lmT2.lef /software/PDK/tsmc65_lp/Utilities/06_Digital_Design/tphn65lpnv2od3_sl_9lm.lef}

read_netlist ../syn/outputs/shiftadd_mult_netlist.v

init_design

delete_global_net_connections

create_basic_path_groups -expanded

connect_global_net VDD -type pg_pin -pin VDD -all -verbose
connect_global_net VSS -type pg_pin -pin VSS -all -verbose
create_floorplan -site core7T -die_size 1500.0 1000.0 350.0 100.0 350.0 100.0
gui_redraw; gui_fit; gui_show

add_io_fillers -cells {PFILLER05} -prefix IOFILLER
gui_redraw; gui_fit; gui_show

add_rings -nets {VDD VSS} -type core_rings -follow core -layer {top M7 bottom M7 left M6 right M6
} -width {top 12 bottom 12 left 12 right 12} -spacing {top 16 bottom 16 left 16 right 16} -offset {top 30 bottom 30 left 30 right 30} -center 0 -threshold 0 -jog_distance 0 -snap_wire_center_to_grid none
gui_redraw; gui_fit; gui_show

add_well_taps -cell TAPCELLBWP7T  -checker_board -prefix WELLTAP -cell_interval 30 -skip_row 5

 add_stripes -nets {VDD VSS} -layer M7 -direction vertical -width 2 -spacing 2 -number_of_sets 1 -start_from left -start_offset 15 -switch_layer_over_obs false -max_same_layer_jog_length 2 -pad_core_ring_top_layer_limit AP -pad_core_ring_bottom_layer_limit M1 -block_ring_top_layer_limit AP -block_ring_bottom_layer_limit M1 -use_wire_group 0 -snap_wire_center_to_grid none

set_db design_bottom_routing_layer 1
set_db design_top_routing_layer 7
set_db place_global_cong_effort auto
place_opt_design -report_dir reports/placement/place_opt_design
add_tieoffs -lib_cell {TIELBWP7T TIEHBWP7T} -prefix TIE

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

add_fillers
check_drc
route_eco 





