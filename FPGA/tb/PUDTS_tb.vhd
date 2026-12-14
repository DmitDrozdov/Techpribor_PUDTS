library IEEE;
use STD.textio.all;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;
use IEEE.NUMERIC_STD.ALL;

use work.MAIN_pkg.all;
--------------------------------------------------------------------------------
entity  PUDTS_tb is
end entity ;
--------------------------------------------------------------------------------
architecture Bhv of PUDTS_tb is
	
	component pudts_top  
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
	END component;
  
	signal Clock	:	std_logic := '0';
	signal NReset	:	std_logic := '1';
	constant HalfClock_period :	integer := CLOCK_PERIOD_ns / 2;	
	constant Clock_period :	time := 1 ns * HalfClock_period;		
	
  	signal RXA1 			:   STD_LOGIC;
	signal RXB1 			:   STD_LOGIC;
	signal RXA2 			:   STD_LOGIC;
	signal RXB2 			:   STD_LOGIC;
	
	signal RXA1_int 		:   STD_LOGIC;
	signal RXB1_int 		:   STD_LOGIC;
	signal RXA2_int 		:   STD_LOGIC;
	signal RXB2_int 		:   STD_LOGIC;
	
  	signal ARINC_TEST_A		:   STD_LOGIC;
	signal ARINC_TEST_B		:   STD_LOGIC;

	signal SPI_MISO			:	std_logic;
	signal SPI_SCK0			:	std_logic;	
	
	signal WD_WR1			:	std_logic;
	
	signal CONTROL_msg					: string(1 to 200);
	signal CONTROL_msg_length			: integer;

	signal IND_LOAD_msg					: string(1 to 200);
	signal IND_LOAD_msg_length			: integer;

	signal IND_REGISTER			:	std_logic_vector(103 downto 0) := (others => '0');
	signal IND_BIT_CNT			:	integer := 0;	
	
	signal log_string		: string(1 to 100);							
	 
	impure function create_log_line(rep_line : string; time_line : string) return line is
		variable log_line : line;
		begin
			write(log_line,string'("Time:"));
			write(log_line,time_line);
			write(log_line,rep_line);			
			return log_line;
	end create_log_line;
	
begin  

	Clock			<= not Clock after Clock_period;
		
	process		
		variable temp_line		: line;					
	begin
		
		RXA1_int	<=	'0';	
		RXB1_int	<=	'0';	
		RXA2_int	<=	'0';	
		RXB2_int	<=	'0';	
		
		NReset	 <= '0';	
		wait for Clock_period*1000;
		NReset	 <= '1';
		wait for Clock_period*10;		
		wait for 4 ms;		
		
		ARINC_WR(x"B0",x"054320",80,temp_line,Clock,RXA1_int,RXB1_int);
		CONTROL_msg_length	<=	temp_line'length;
		CONTROL_msg(1 to temp_line'length)	<=	temp_line.all; 		
		
		wait;	
		
	end process;
	
	IND_LOAD_Detect : process(SPI_SCK0)
		
		variable temp_line		: line;		
		
	begin				
		
		if (SPI_SCK0'event and SPI_SCK0 = '1') then
			if (IND_BIT_CNT = 103) then
				temp_line := create_log_line(" INDICATOR LOADED. ",time'image(now)); 
				IND_LOAD_msg_length	<=	temp_line'length;
				IND_LOAD_msg(1 to temp_line'length)	<=	temp_line.all; 			
				IND_BIT_CNT		<=	0;
			else 
				IND_REGISTER	<=	IND_REGISTER(103 downto 1) & SPI_MISO;	
				IND_BIT_CNT		<=	IND_BIT_CNT + 1;
			end if;		
		else null;
		end if;					
		
	end process;
	
	FILE_WRITER_PROC: process
		variable out_line: line;
		file out_file: text;
		variable status: file_open_status;
	begin
		file_open(status, out_file, "PUDTS_tb.log", write_mode);
		loop
			wait on CONTROL_msg, IND_LOAD_msg;  -- ждём изменения любого сигнала
			if CONTROL_msg'event then
				write(out_line, CONTROL_msg(1 to CONTROL_msg_length));
				writeline(out_file, out_line);				
			end if;						
			if IND_LOAD_msg'event then
				write(out_line, IND_LOAD_msg(1 to IND_LOAD_msg_length));
				writeline(out_file, out_line);				
			end if;						
		end loop;
	end process;
  
	DUT : pudts_top 
			PORT MAP
					(
						FP_CLOCK 	=>	Clock,
						ISPR 		=>	NReset,
		
						RXA1 		=>	RXA1,	
						RXB1 		=>	RXB1,
						RXA2 		=>	RXA2,
						RXB2 		=>	RXB2,					
						
						ARINC_TEST_A	=>	ARINC_TEST_A,
						ARINC_TEST_B 	=>	ARINC_TEST_B,
		
						SPI_MISO 		=>	SPI_MISO,
						SPI_SCK0 		=>	SPI_SCK0,
		
						WD_WR1 			=>	WD_WR1					
					);	
					
		RXA1	<=	RXA1_int or ARINC_TEST_A;
		RXB1	<=	RXB1_int or ARINC_TEST_B;		
		RXA2	<=	RXA2_int or ARINC_TEST_A;
		RXB2	<=	RXB2_int or ARINC_TEST_B;

end Bhv;