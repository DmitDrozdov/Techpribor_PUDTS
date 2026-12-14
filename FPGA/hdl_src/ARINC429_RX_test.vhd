
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.MATH_REAL.ALL;
use work.MAIN_pkg.all;

entity ARINC429_RX_test is
    port(
			Reset         	: 	in std_logic;
			SoftReset     	: 	in std_logic;			
			Clock          	: 	in std_logic;
			Start			:	in std_logic;
			-- ARINC429 bus
			posLine	 		: 	out	std_logic;
			negLine    		: 	out std_logic				
		);
end ARINC429_RX_test;

architecture behave of ARINC429_RX_test is
	
    type ARINC429_TXState_type is (
                                ARINC429_TX_IDLE,       -- IDLE State 
                                ARINC429_TX_RdData,		-- Read Data from RAM		
                                ARINC429_TX_FHalfBit,	-- First Half bit interval
                                ARINC429_TX_SHalfBit,	-- Second Half bit interval                                
                                ARINC429_TX_WAIT      	-- Wait Pause
                            );

	type ARINC429_TXReg is record
		
		state			:	ARINC429_TXState_type;
		ShiftReg		:	std_logic_vector(31 downto 0);		
		BitCnt			:	unsigned(4 downto 0);
		ClkCnt			:	unsigned(15 downto 0);
		posLine			:	std_logic;
		negLine			:	std_logic;	
		
	end record;
    
	signal ARINCRegIn  		: ARINC429_TXReg;
	signal ARINCRegOut 		: ARINC429_TXReg;
	
	constant BitInterval_12_5kb				:	integer := 108000/CLOCK_PERIOD_ns;	--	80.000 ns -> 12.5 kHz	
	constant FirstHalfBitInterval_12_5kb	:	integer := BitInterval_12_5kb/2;
	constant SecondHalfBitInterval_12_5kb	:	integer := BitInterval_12_5kb/2;
	constant Pause_12_5kb    				:	integer := BitInterval_12_5kb*4;
	
begin

    ARINCLogic : process (ARINCRegOut,Start)
		begin				
			
			ARINCRegIn <= ARINCRegOut;
                    
            case ARINCRegOut.state is

				when ARINC429_TX_IDLE 		=> 	if Start = '1' then
													ARINCRegIn.state <= ARINC429_TX_RdData;
												else
													ARINCRegIn.state <= ARINC429_TX_IDLE;                                                                                            
												end if;
                        
				when ARINC429_TX_RdData 	=> 	ARINCRegIn.state <= ARINC429_TX_FHalfBit;                                                    
                
				when ARINC429_TX_FHalfBit 	=> if ARINCRegOut.ClkCnt = FirstHalfBitInterval_12_5kb then
													ARINCRegIn.state <= ARINC429_TX_SHalfBit;
												else
													ARINCRegIn.state <= ARINC429_TX_FHalfBit;
												end if;    

				when ARINC429_TX_SHalfBit 	=> if ARINCRegOut.ClkCnt = SecondHalfBitInterval_12_5kb then
													if ARINCRegOut.BitCnt = "11111" then
														ARINCRegIn.state <= ARINC429_TX_WAIT;
													else
														ARINCRegIn.state <= ARINC429_TX_FHalfBit;
													end if;             
												else
													ARINCRegIn.state <= ARINC429_TX_SHalfBit;
												end if;
             
				when ARINC429_TX_WAIT 		=> if ARINCRegOut.ClkCnt = Pause_12_5kb then
													ARINCRegIn.state <= ARINC429_TX_IDLE;
												else
													ARINCRegIn.state <= ARINC429_TX_WAIT;
												end if;
                                    
            end case;			
						
			if (ARINCRegOut.state = ARINC429_TX_IDLE) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			elsif (ARINCRegOut.state = ARINC429_TX_FHalfBit and ARINCRegOut.ClkCnt = FirstHalfBitInterval_12_5kb) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			elsif (ARINCRegOut.state = ARINC429_TX_SHalfBit and ARINCRegOut.ClkCnt = SecondHalfBitInterval_12_5kb) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			elsif (ARINCRegOut.state = ARINC429_TX_WAIT and ARINCRegOut.ClkCnt = Pause_12_5kb) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			else
				ARINCRegIn.ClkCnt	<=	ARINCRegOut.ClkCnt	+ 1;	
			end if;

			if (ARINCRegOut.state = ARINC429_TX_IDLE) then	
				ARINCRegIn.BitCnt	<=	(others => '0');	
			elsif (ARINCRegOut.state = ARINC429_TX_SHalfBit and ARINCRegOut.ClkCnt = SecondHalfBitInterval_12_5kb) then	
				ARINCRegIn.BitCnt	<=	ARINCRegOut.BitCnt + 1;
			else null;
			end if;
						
			if (ARINCRegOut.state = ARINC429_TX_RdData) then
				ARINCRegIn.ShiftReg	<=	x"DDA0C0C0";				
			elsif (ARINCRegOut.state = ARINC429_TX_SHalfBit and ARINCRegOut.ClkCnt = SecondHalfBitInterval_12_5kb) then
				ARINCRegIn.ShiftReg	<=	'0'&ARINCRegOut.ShiftReg(31 downto 1);
			else null;
			end if;	
			
			if (ARINCRegOut.state = ARINC429_TX_FHalfBit) then
				ARINCRegIn.posLine	<=	ARINCRegOut.ShiftReg(0);
				ARINCRegIn.negLine	<=	not ARINCRegOut.ShiftReg(0);
			else
				ARINCRegIn.posLine	<=	'0';
				ARINCRegIn.negLine	<=	'0';
			end if;		
			
    end process;
		
	ARINCSeq : process(Reset,SoftReset,Clock)
	begin
		if Reset = '1' or SoftReset = '1' then
			
            ARINCRegOut.state   		   	<= 	ARINC429_TX_RdData;
			ARINCRegOut.ShiftReg 		   	<= 	(others => '0');
			ARINCRegOut.BitCnt	 		   	<= 	(others => '0');
			ARINCRegOut.ClkCnt	 		   	<= 	(others => '0');
			ARINCRegOut.posLine		 	   	<= 	'0';
			ARINCRegOut.negLine		 	  	<= 	'0';	
			
		elsif rising_edge(Clock) then

			ARINCRegOut <= ARINCRegIn;

		end if;
	end process;
	
	posLine	 		<=	ARINCRegOut.posLine;
	negLine    		<=	ARINCRegOut.negLine;	
					                                                     
end;