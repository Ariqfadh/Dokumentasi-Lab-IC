// Setup Environment & Libraries
set log file lec.log -replace
read library -both -liberty \
    /home/abid/Cadence/tsmcn65/tcbn65lpbwp7ttc_ccs.lib \
    /home/abid/Cadence/tsmcn65/tphn65lpnv2od3_sltc.lib

// RTL
read design -systemverilog -golden -root comb_mult \
    ../rtl/comb_mult.sv

// Gate-level Netlist
read design -verilog2k -revised -root comb_mult \
    ../syn/outputs/comb_mult_netlist.v

set system mode lec
add compared points -all
compare
analyze abort -compare

report verification
report compare data -noneq
exit -force
