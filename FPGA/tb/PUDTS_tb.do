transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -2008 -work work {../hdl_src/MAIN_pkg.vhd}

vcom -93 -work work {../hdl_src/ARINC429_RX_test.vhd}
vcom -93 -work work {../hdl_src/PUDTS_ARINC429_RX.vhd}
vcom -93 -work work {../hdl_src/PUDTS_ARINC_LOGIC.vhd}
vcom -93 -work work {../hdl_src/pudts_top.vhd}

vcom -2008 -work work {PUDTS_tb.vhd}

vsim -t 1ps -L rtl_work -L work -voptargs="+acc"  PUDTS_tb

add wave -position insertpoint sim:/PUDTS_tb/*
#add wave -position insertpoint sim:/pudts_tb/DUT/b2v_rx1_inst/*
#add wave -position insertpoint sim:/pudts_tb/DUT/b2v_rx2_inst/*
add wave -position insertpoint sim:/pudts_tb/DUT/b2v_arinc_logic_inst/*

run 100ms




