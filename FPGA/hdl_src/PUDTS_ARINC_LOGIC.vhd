--------------------------Core VHDL Block----------------------------------------------
-- Block Name: ARINC_LOGIC
-- Create Data: 2026-12-08
-- Create Time: 14:00:38
---------------------------------------------------------------------------------------
 library IEEE;
 use IEEE.STD_LOGIC_1164.ALL; 
 use IEEE.NUMERIC_STD.ALL; 
 use work.MAIN_pkg.all;
 
 entity PUDTS_ARINC_LOGIC is
 Generic 	(
				ARINC_ADDR1		:  std_logic_vector(7 downto 0) := x"B0";
				ARINC_ADDR2		:  std_logic_vector(7 downto 0) := x"B1";
				ARINC_ADDR3		:  std_logic_vector(7 downto 0) := x"B2"				
			); 
 Port (
        Reset_i    			:   in std_logic;
        Clock_i    			:   in std_logic;
        ARINC1_TESTING_i	:	in std_logic;
		ARINC1_OK_i			:	in std_logic;				
		ARINC1_DATA_i 		:	in std_logic_vector(31 downto 0);
		ARINC1_DATA_VALID_i	:	in std_logic;
		ARINC2_TESTING_i	:	in std_logic;
		ARINC2_OK_i			:	in std_logic;		
		ARINC2_DATA_i 		:	in std_logic_vector(31 downto 0);
		ARINC2_DATA_VALID_i	:	in std_logic;
		
		ARINC_ERROR_o		:	out std_logic;
		IND_SCK_o			:	out std_logic;
		IND_DATA_o			:	out std_logic		
      );
 end PUDTS_ARINC_LOGIC;

 architecture Behavioral of PUDTS_ARINC_LOGIC is 

    type INT_TO_IND_type is array (15 downto 0) of std_logic_vector(7 downto 0);
	constant INT_TO_IND		:   INT_TO_IND_type  := (	0   =>  "01000010",
														1   =>  "01101111",
														2   =>  "01011000",
														3   =>  "01001001",
														4   =>  "01100101",
														5   =>  "11000001",
														6   =>  "11000000",
														7   =>  "01001111",
														8   =>  "01000000",
														9   =>  "01000101",									
														10  =>  "11111111",									
														11  =>  "11111111",									
														12  =>  "11111111",									
														13  =>  "11111111",									
														14  =>  "11111111",									
														15  =>  "11111111"													
													);	
	constant INT_TO_IND_point	:   INT_TO_IND_type  := (	0   =>  "00000010",
															1   =>  "00101111",
															2   =>  "00011000",
															3   =>  "00001001",
															4   =>  "00100101",
															5   =>  "10000001",
															6   =>  "10000000",
															7   =>  "00001111",
															8   =>  "00000000",
															9   =>  "00000101",									
															10  =>  "11111111",									
															11  =>  "11111111",									
															12  =>  "11111111",									
															13  =>  "11111111",									
															14  =>  "11111111",									
															15  =>  "11111111"													
														);	
	
	constant SPI_TIME_OUT : integer := (CLOCK_FRQUENCY_MHZ * 1000000) / 100;
	
	type PUDTS_ARINC_LOGICFSMSt_type is 	
									(   	
										PUDTS_ARINC_LOGIC_IDLE,
										PUDTS_ARINC_LOGIC_IND_LOAD,										
										PUDTS_ARINC_LOGIC_ERROR
									);

    type PUDTS_ARINC_LOGIC_RegType is record 
        state           : 	PUDTS_ARINC_LOGICFSMSt_type;
		IND_REGISTER	:	std_logic_vector(103 downto 0);
		IND_BIT_COUNTER	:	integer;
		SPI_REGISTER	:	std_logic_vector(103 downto 0);
		SPI_CLOCK		:	std_logic;	
		ERROR			:	std_logic;	
		time_counter	:	integer;	
    end record;

    signal RegIn    	: PUDTS_ARINC_LOGIC_RegType;
    signal RegOut    	: PUDTS_ARINC_LOGIC_RegType;

 begin 
     
	comb: process(RegOut,ARINC1_DATA_VALID_i,ARINC1_DATA_i,ARINC2_DATA_VALID_i,ARINC2_DATA_i,ARINC1_TESTING_i) 

        begin 

			RegIn   <=  RegOut;
			
			case RegOut.State is
				
				when	PUDTS_ARINC_LOGIC_IDLE	=>	
									if (RegOut.time_counter = SPI_TIME_OUT-1) then
										RegIn.state	<=	PUDTS_ARINC_LOGIC_IND_LOAD;
									elsif (ARINC1_TESTING_i = '0' and ARINC1_OK_i = '0') then
										RegIn.state	<=	PUDTS_ARINC_LOGIC_ERROR;
									elsif (ARINC2_TESTING_i = '0' and ARINC2_OK_i = '0') then
										RegIn.state	<=	PUDTS_ARINC_LOGIC_ERROR;									
									else
										RegIn.state	<=	PUDTS_ARINC_LOGIC_IDLE;
									end if;									
				
				when 	PUDTS_ARINC_LOGIC_IND_LOAD		=>	if (RegOut.IND_BIT_COUNTER = 103) then
																RegIn.state	<=	PUDTS_ARINC_LOGIC_IDLE;
															else
																RegIn.state	<=	PUDTS_ARINC_LOGIC_IND_LOAD;
															end if;
															
				when 	PUDTS_ARINC_LOGIC_ERROR			=>	RegIn.state	<=	PUDTS_ARINC_LOGIC_ERROR;
				
			end case;
			
			--	FWD
			if (ARINC1_DATA_VALID_i = '1' and ARINC1_DATA_i(7 downto 0) = ARINC_ADDR1) then
				if (ARINC1_DATA_i(30 downto 28) = "001") then
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
				elsif (ARINC1_DATA_i(30 downto 28) = "010") then
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));					
				elsif (ARINC1_DATA_i(30 downto 28) = "011") then
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
				else
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));		
				end if;
				RegIn.IND_REGISTER(31 downto 24) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));
			end if;	
						
			if (ARINC2_DATA_VALID_i = '1' and ARINC2_DATA_i(7 downto 0) = ARINC_ADDR1) then
				if (ARINC2_DATA_i(30 downto 28) = "001") then
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
				elsif (ARINC2_DATA_i(30 downto 28) = "010") then
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));					
				elsif (ARINC2_DATA_i(30 downto 28) = "011") then
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
				else
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));		
				end if;
				RegIn.IND_REGISTER(31 downto 24) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));
			end if;	
			
			--	TOTAL			
			if (ARINC1_DATA_VALID_i = '1' and ARINC1_DATA_i(7 downto 0) = ARINC_ADDR3) then
				if (ARINC1_DATA_i(30 downto 28) = "001") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));
				elsif (ARINC1_DATA_i(30 downto 28) = "010") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));
				elsif (ARINC1_DATA_i(30 downto 28) = "011") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));
				elsif (ARINC1_DATA_i(30 downto 28) = "100") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));				
				else
					RegIn.IND_REGISTER(7 downto 0) 		<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(15 downto 8) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(23 downto 16) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));		
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));				
				end if;
				RegIn.IND_REGISTER(71 downto 64) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(11 downto 8))));
			end if;	
						
			if (ARINC2_DATA_VALID_i = '1' and ARINC2_DATA_i(7 downto 0) = ARINC_ADDR3) then
				if (ARINC2_DATA_i(30 downto 28) = "001") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));		
				elsif (ARINC2_DATA_i(30 downto 28) = "010") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));				
				elsif (ARINC2_DATA_i(30 downto 28) = "011") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));		
				elsif (ARINC2_DATA_i(30 downto 28) = "100") then
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));						
				else
					RegIn.IND_REGISTER(39 downto 32) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(47 downto 40) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(55 downto 48) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
					RegIn.IND_REGISTER(63 downto 56) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));		
				end if;
				RegIn.IND_REGISTER(71 downto 64) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(11 downto 8))));
			end if;					
			
			--	AFT
			if (ARINC1_DATA_VALID_i = '1' and ARINC1_DATA_i(7 downto 0) = ARINC_ADDR2) then
				if (ARINC1_DATA_i(30 downto 28) = "001") then
					RegIn.IND_REGISTER(79 downto 72) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
				elsif (ARINC1_DATA_i(30 downto 28) = "010") then
					RegIn.IND_REGISTER(79 downto 72) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80)	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));					
				elsif (ARINC1_DATA_i(30 downto 28) = "011") then
					RegIn.IND_REGISTER(79 downto 72)	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));
				else
					RegIn.IND_REGISTER(79 downto 72) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(19 downto 16))));		
				end if;
				RegIn.IND_REGISTER(103 downto 96) 		<= INT_TO_IND(to_integer(unsigned(ARINC1_DATA_i(15 downto 12))));
			end if;	
						
			if (ARINC2_DATA_VALID_i = '1' and ARINC2_DATA_i(7 downto 0) = ARINC_ADDR2) then
				if (ARINC2_DATA_i(30 downto 28) = "001") then
					RegIn.IND_REGISTER(79 downto 72)	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
				elsif (ARINC2_DATA_i(30 downto 28) = "010") then
					RegIn.IND_REGISTER(79 downto 72)	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));					
				elsif (ARINC2_DATA_i(30 downto 28) = "011") then
					RegIn.IND_REGISTER(79 downto 72)	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND_point(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));
				else
					RegIn.IND_REGISTER(79 downto 72)	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(27 downto 24))));
					RegIn.IND_REGISTER(87 downto 80) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(23 downto 20))));
					RegIn.IND_REGISTER(95 downto 88) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(19 downto 16))));		
				end if;
				RegIn.IND_REGISTER(103 downto 96) 	<= INT_TO_IND(to_integer(unsigned(ARINC2_DATA_i(15 downto 12))));
			end if;	
			
			if (RegOut.time_counter = SPI_TIME_OUT-1) then
				RegIn.time_counter	<=	0;
			else
				RegIn.time_counter	<=	RegOut.time_counter + 1;
			end if;	
			
			if (RegOut.time_counter = SPI_TIME_OUT-1) then			
				RegIn.SPI_REGISTER	<=	RegOut.IND_REGISTER;
			elsif (RegOut.state = PUDTS_ARINC_LOGIC_IND_LOAD and RegOut.SPI_CLOCK = '1') then
				RegIn.SPI_REGISTER	<=	'0' & RegOut.SPI_REGISTER(103 downto 1);
			else null;
			end if;

			if (RegOut.state = PUDTS_ARINC_LOGIC_IND_LOAD) then			
				RegIn.SPI_CLOCK		<=	not RegOut.SPI_CLOCK;
			else
				RegIn.SPI_CLOCK		<=	'0';
			end if;	

			if (RegOut.state = PUDTS_ARINC_LOGIC_IND_LOAD and RegOut.SPI_CLOCK = '1') then
				if (RegOut.IND_BIT_COUNTER = 103) then
					RegIn.IND_BIT_COUNTER	<=	0;
				else
					RegIn.IND_BIT_COUNTER	<=	RegOut.IND_BIT_COUNTER + 1;
				end if;	
			elsif (RegOut.state = PUDTS_ARINC_LOGIC_IDLE) then
				RegIn.IND_BIT_COUNTER	<=	0;
			else null;					
			end if;

			if (RegOut.state = PUDTS_ARINC_LOGIC_ERROR) then			
				RegIn.ERROR			<=	'1';
			else
				RegIn.ERROR			<=	'0';
			end if;	

		end process;

    Seq: process(Reset_i,Clock_i) 

        begin 
    
			if Reset_i = '1' then 
				
				RegOut.state           	<=	PUDTS_ARINC_LOGIC_IDLE;	
				RegOut.IND_REGISTER		<=	(others => '0');
				RegOut.IND_BIT_COUNTER	<=	0;
				RegOut.SPI_REGISTER		<=	(others => '0');
				RegOut.SPI_CLOCK		<=	'0';
				RegOut.ERROR			<=	'0';
				RegOut.time_counter		<=	0;
				
            elsif rising_edge(Clock_i) then 
                RegOut <= RegIn;
            end if;
         end process;

        IND_SCK_o		<=	RegOut.SPI_CLOCK;			
		IND_DATA_o		<=	RegOut.SPI_REGISTER(0);
		ARINC_ERROR_o	<=	RegOut.ERROR;			
		
 end Behavioral;
