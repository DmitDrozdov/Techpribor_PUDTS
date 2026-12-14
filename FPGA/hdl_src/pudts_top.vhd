-- Copyright (C) 1991-2010 Altera Corporation
-- Your use of Altera Corporation's design tools, logic functions 
-- and other software and tools, and its AMPP partner logic 
-- functions, and any output files from any of the foregoing 
-- (including device programming or simulation files), and any 
-- associated documentation or information are expressly subject 
-- to the terms and conditions of the Altera Program License 
-- Subscription Agreement, Altera MegaCore Function License 
-- Agreement, or other applicable license agreement, including, 
-- without limitation, that your use is for the sole purpose of 
-- programming logic devices manufactured by Altera and sold by 
-- Altera or its authorized distributors.  Please refer to the 
-- applicable agreement for further details.

-- PROGRAM		"Quartus II"
-- VERSION		"Version 9.1 Build 350 03/24/2010 Service Pack 2 SJ Web Edition"
-- CREATED		"Thu Dec 10 15:00:31 2026"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY pudts_top IS 
	PORT
	(
		RXA1 :  IN  STD_LOGIC;
		RXB1 :  IN  STD_LOGIC;
		RXA2 :  IN  STD_LOGIC;
		RXB2 :  IN  STD_LOGIC;
		FP_CLOCK :  IN  STD_LOGIC;
		ISPR :  IN  STD_LOGIC;
		ARINC_TEST_A :  OUT  STD_LOGIC;
		ARINC_TEST_B :  OUT  STD_LOGIC;
		SPI_MISO :  OUT  STD_LOGIC;
		SPI_SCK0 :  OUT  STD_LOGIC;
		WD_WR1 :  OUT  STD_LOGIC
	);
END pudts_top;

ARCHITECTURE bdf_type OF pudts_top IS 

COMPONENT pudts_arinc_logic
GENERIC (ARINC_ADDR1 : STD_LOGIC_VECTOR(7 DOWNTO 0);
			ARINC_ADDR2 : STD_LOGIC_VECTOR(7 DOWNTO 0);
			ARINC_ADDR3 : STD_LOGIC_VECTOR(7 DOWNTO 0)
			);
	PORT(Reset_i : IN STD_LOGIC;
		 Clock_i : IN STD_LOGIC;
		 ARINC1_TESTING_i : IN STD_LOGIC;
		 ARINC1_OK_i : IN STD_LOGIC;
		 ARINC1_DATA_VALID_i : IN STD_LOGIC;
		 ARINC2_TESTING_i : IN STD_LOGIC;
		 ARINC2_OK_i : IN STD_LOGIC;
		 ARINC2_DATA_VALID_i : IN STD_LOGIC;
		 ARINC1_DATA_i : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 ARINC2_DATA_i : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 ARINC_ERROR_o : OUT STD_LOGIC;
		 IND_SCK_o : OUT STD_LOGIC;
		 IND_DATA_o : OUT STD_LOGIC
	);
END COMPONENT;

COMPONENT pudts_arinc429_rx
	PORT(Reset : IN STD_LOGIC;
		 Clock : IN STD_LOGIC;
		 SoftReset : IN STD_LOGIC;
		 Enable_i : IN STD_LOGIC;
		 Test_i : IN STD_LOGIC;
		 posLine : IN STD_LOGIC;
		 negLine : IN STD_LOGIC;
		 Testing_o : OUT STD_LOGIC;
		 OK_o : OUT STD_LOGIC;
		 ARINC_Data_Valid_o : OUT STD_LOGIC;
		 ARINC_Data_o : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT arinc429_rx_test
	PORT(Reset : IN STD_LOGIC;
		 SoftReset : IN STD_LOGIC;
		 Clock : IN STD_LOGIC;
		 Start : IN STD_LOGIC;
		 posLine : OUT STD_LOGIC;
		 negLine : OUT STD_LOGIC
	);
END COMPONENT;

SIGNAL	Clock :  STD_LOGIC;
SIGNAL	Reset :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_2 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_3 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_5 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_6 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_7 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_16 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_17 :  STD_LOGIC;


BEGIN 
WD_WR1 <= '1';
SYNTHESIZED_WIRE_16 <= '0';
SYNTHESIZED_WIRE_17 <= '1';



b2v_arinc_logic_inst : pudts_arinc_logic
GENERIC MAP(ARINC_ADDR1 => "10110000",
			ARINC_ADDR2 => "10110001",
			ARINC_ADDR3 => "10110010"
			)
PORT MAP(Reset_i => Reset,
		 Clock_i => Clock,
		 ARINC1_TESTING_i => SYNTHESIZED_WIRE_0,
		 ARINC1_OK_i => SYNTHESIZED_WIRE_1,
		 ARINC1_DATA_VALID_i => SYNTHESIZED_WIRE_2,
		 ARINC2_TESTING_i => SYNTHESIZED_WIRE_3,
		 ARINC2_OK_i => SYNTHESIZED_WIRE_4,
		 ARINC2_DATA_VALID_i => SYNTHESIZED_WIRE_5,
		 ARINC1_DATA_i => SYNTHESIZED_WIRE_6,
		 ARINC2_DATA_i => SYNTHESIZED_WIRE_7,
		 IND_SCK_o => SPI_SCK0,
		 IND_DATA_o => SPI_MISO);




Reset <= NOT(ISPR);



b2v_rx1_inst : pudts_arinc429_rx
PORT MAP(Reset => Reset,
		 Clock => Clock,
		 SoftReset => SYNTHESIZED_WIRE_16,
		 Enable_i => SYNTHESIZED_WIRE_17,
		 Test_i => SYNTHESIZED_WIRE_16,
		 posLine => RXA1,
		 negLine => RXB1,
		 Testing_o => SYNTHESIZED_WIRE_0,
		 OK_o => SYNTHESIZED_WIRE_1,
		 ARINC_Data_Valid_o => SYNTHESIZED_WIRE_2,
		 ARINC_Data_o => SYNTHESIZED_WIRE_6);


b2v_rx2_inst : pudts_arinc429_rx
PORT MAP(Reset => Reset,
		 Clock => Clock,
		 SoftReset => SYNTHESIZED_WIRE_16,
		 Enable_i => SYNTHESIZED_WIRE_17,
		 Test_i => SYNTHESIZED_WIRE_16,
		 posLine => RXA2,
		 negLine => RXB2,
		 Testing_o => SYNTHESIZED_WIRE_3,
		 OK_o => SYNTHESIZED_WIRE_4,
		 ARINC_Data_Valid_o => SYNTHESIZED_WIRE_5,
		 ARINC_Data_o => SYNTHESIZED_WIRE_7);


b2v_rx_test_inst : arinc429_rx_test
PORT MAP(Reset => Reset,
		 SoftReset => SYNTHESIZED_WIRE_16,
		 Clock => Clock,
		 Start => SYNTHESIZED_WIRE_16,
		 posLine => ARINC_TEST_A,
		 negLine => ARINC_TEST_B);

Clock <= FP_CLOCK;

END bdf_type;