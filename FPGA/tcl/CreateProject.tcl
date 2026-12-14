# CD Paths:
# cd D:/Work/Techpribor_PUDTS/Reposit/FPGA/tcl		HOME
# cd D:/Work/TP_PUDTS/FPGA/tcl						LS
#						   	
# Run
# source CreateProject.tcl

load_package flow

#set 	ProjPath 	D:/BUT11_FPGA/FPGA4/Project		TP
set 	ProjPath 	D:/Work/Techpribor_PUDTS/		
#set 	ProjPath 	D:/Work/TP_PUDTS/				


set 	ProjName 	PUDTS_proj
#set 	SrcPath 	D:/BUT11_FPGA/FPGA4/src
set 	SrcPath 	D:/Work/Techpribor_PUDTS/Reposit/FPGA/hdl_src

cd $ProjPath

if [file exists $ProjName] {
	file delete -force $ProjName
	}
	
file mkdir $ProjName
cd $ProjName

project_new $ProjName -overwrite

cd $SrcPath

set_global_assignment -name FAMILY Cyclone
set_global_assignment -name DEVICE EP1C6T144C8

set_global_assignment -name BDF_FILE $SrcPath/PUDTS_top.bdf
set_global_assignment -name VHDL_FILE $SrcPath/PUDTS_ARINC429_RX.vhd
set_global_assignment -name VHDL_FILE $SrcPath/ARINC429_RX_test.vhd
set_global_assignment -name VHDL_FILE $SrcPath/MAIN_pkg.vhd
set_global_assignment -name VHDL_FILE $SrcPath/PUDTS_ARINC_LOGIC.vhd
	
set_global_assignment -name TOP_LEVEL_ENTITY PUDTS_top

set_location_assignment PIN_3 -to ARINC_TEST_A
set_location_assignment PIN_4 -to ARINC_TEST_B
set_location_assignment PIN_16 -to FP_CLOCK
set_location_assignment PIN_31 -to RXA1
set_location_assignment PIN_32 -to RXB1
set_location_assignment PIN_33 -to RXA2
set_location_assignment PIN_34 -to RXB2
set_location_assignment PIN_75 -to ISPR
set_location_assignment PIN_124 -to WD_WR1
set_location_assignment PIN_130 -to SPI_MISO
set_location_assignment PIN_131 -to SPI_SCK0

set_global_assignment -name STRATIX_DEVICE_IO_STANDARD "3.3-V LVTTL"
set_global_assignment -name USE_CONFIGURATION_DEVICE ON
set_global_assignment -name USE_CHECKSUM_AS_USERCODE OFF
set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"
set_global_assignment -name RESERVE_ALL_UNUSED_PINS_NO_OUTPUT_GND "AS INPUT TRI-STATED"
set_global_assignment -name CYCLONE_OPTIMIZATION_TECHNIQUE BALANCED
set_global_assignment -name SYNTH_TIMING_DRIVEN_SYNTHESIS OFF

# execute_flow -compile
# cd $ProjPath
# cd $ProjName

# exec quartus_cpf -c -d EPCS4 -s EP1C6 $ProjName.sof $ProjName.jic