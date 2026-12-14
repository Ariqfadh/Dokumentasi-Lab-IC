# ============================================================
# Liberate Characterization Script (Fixed)
# Cell: comp_new_v3
# PVT: TT, 1.2V, 27C
# ============================================================

set_var extsim_cmd "spectre"
set_var extsim_cmd_option "+aps +postlayout"
set_var extsim_deck_dir [file normalize "./decks"]
set_var extsim_save_passed none
set_var extsim_model_include [file normalize "./model_tt.scs"]

set_operating_condition -voltage 1.2 -temp 27

set_var max_transition 2.0e-9
set_var sim_duration 20e-9
set_var leakage_sim_duration 1e-9

# Perkecil index_2 (beban kapasitif dalam pF: 1fF - 50fF) agar komparator kuat men-drive
define_template -type delay \
    -index_1 {0.02 0.05 0.15 0.40 1.0} \
    -index_2 {0.001 0.005 0.015 0.03 0.05} \
    delay_template_5x5

define_template -type power \
    -index_1 {0.02 0.05 0.15 0.40 1.0} \
    -index_2 {0.001 0.005 0.015 0.03 0.05} \
    power_template_5x5

define_template -type constraint \
    -index_1 {0.02 0.05 0.15 0.40 1.0} \
    -index_2 {0.02 0.05 0.15 0.40 1.0} \
    constraint_template_5x5

# Urutan pinlist: GND OUTN OUTP VDD VINN VINP clk
define_cell \
    -input {VINP VINN} \
    -clock {clk} \
    -output {OUTP OUTN} \
    -pinlist {GND OUTN OUTP VDD VINN VINP clk} \
    -delay delay_template_5x5 \
    -power power_template_5x5 \
    -constraint constraint_template_5x5 \
    comp_new_v3

set_pin_vdd -supply_name VDD comp_new_v3 1.2
set_pin_gnd -supply_name GND comp_new_v3 0.0

# ============================================================
# Clock-to-output arcs
# Sesuaikan arah F jika saat clk=0 kedua output reset ke 0
# ============================================================
define_arc -type cell -pin OUTP -related_pin clk -vector {X0RX01R}
define_arc -type cell -pin OUTP -related_pin clk -vector {X0FX01F}
define_arc -type cell -pin OUTN -related_pin clk -vector {XR0X10R}
define_arc -type cell -pin OUTN -related_pin clk -vector {XF0X10F}

# ============================================================
# Minimum pulse width
# ============================================================
define_arc -type mpw -pin clk -vector {XXXXXXR}
define_arc -type mpw -pin clk -vector {XXXXXXF}

read_spice -format spectre {
    ./model_tt.scs
}

read_spice -format spice {
    ./comp_new_v3.sp
}

char_library \
    -thread 4 \
    -extsim spectre \
    -cells {comp_new_v3}

write_library -overwrite comp_new_v3_tt_1p2v_27c.lib

