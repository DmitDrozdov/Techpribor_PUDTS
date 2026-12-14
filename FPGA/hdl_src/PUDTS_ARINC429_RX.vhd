
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.MATH_REAL.ALL;
use work.MAIN_pkg.all;

entity PUDTS_ARINC429_RX is
    --generic (APBAddr	: std_logic_vector(APB_AW_Sl-1 downto 0) := x"000");    
	port(
			Reset         		: 	in std_logic;
			Clock          		: 	in std_logic;
			SoftReset			:	in std_logic;
			-- APB Bus (внутренняя шина APB в данном проекте не используется)
			--APB_i			: 	in std_logic_vector(1+1+1+APB_AW+APB_DW - 1 downto 0);-- PSEL, PENABLE, PWRITE, PADDR, PWDATA
			--APB_o			: 	out std_logic_vector(APB_AW_Sl+1+APB_DW - 1 downto 0);	-- APBAddr, PREADY, PWDATA	  
			--	Control
			Enable_i			:	in std_logic;
			Test_i				:	in std_logic;
			-- Status
			Testing_o			:	out std_logic;
			OK_o				:	out std_logic;
			--EMPTY_o				:	out std_logic;
			--FULL_o				:	out std_logic;
			--LABEMPTY_o			:	out std_logic;
			--LABFULL_o			:	out std_logic;			
			-- ARINC429 bus
			posLine	 			: 	in	std_logic;
			negLine    			: 	in 	std_logic;
			ARINC_Data_o		:	out std_logic_vector(31 downto 0);
			ARINC_Data_Valid_o	:	out std_logic						
		);
end PUDTS_ARINC429_RX;

architecture behave of PUDTS_ARINC429_RX is

--	COMPONENT altsyncram
--	GENERIC (
--		address_aclr_a		: STRING;
--		address_aclr_b		: STRING;
--		address_reg_b		: STRING;
--		indata_aclr_a		: STRING;
--		intended_device_family		: STRING;
--		lpm_type		: STRING;
--		numwords_a		: NATURAL;
--		numwords_b		: NATURAL;
--		operation_mode		: STRING;
--		outdata_aclr_b		: STRING;
--		outdata_reg_b		: STRING;
--		power_up_uninitialized		: STRING;
--		read_during_write_mode_mixed_ports		: STRING;
--		widthad_a		: NATURAL;
--		widthad_b		: NATURAL;
--		width_a		: NATURAL;
--		width_b		: NATURAL;
--		width_byteena_a		: NATURAL;
--		wrcontrol_aclr_a		: STRING
--	);
--	PORT (
--			wren_a	: IN STD_LOGIC ;
--			clock0	: IN STD_LOGIC ;
--			address_a	: IN STD_LOGIC_VECTOR (widthad_a-1 DOWNTO 0);
--			address_b	: IN STD_LOGIC_VECTOR (widthad_b-1 DOWNTO 0);
--			q_b	: OUT STD_LOGIC_VECTOR (width_b-1 DOWNTO 0);
--			data_a	: IN STD_LOGIC_VECTOR (width_a-1 DOWNTO 0)
--	);
--	END COMPONENT;
--	
--	COMPONENT dcfifo
--	GENERIC (
--      LPM_WIDTH: POSITIVE;
--      LPM_WIDTHU: POSITIVE;
--      LPM_NUMWORDS: POSITIVE;
--      LPM_SHOWAHEAD: STRING:= "OFF";
--      OVERFLOW_CHECKING: STRING:= "ON";
--      UNDERFLOW_CHECKING: STRING:= "ON";
--      DELAY_RDUSEDW: POSITIVE:= 1;
--      DELAY_WRUSEDW: POSITIVE:= 1;
--      RDSYNC_DELAYPIPE: POSITIVE:= 3;
--      WRSYNC_DELAYPIPE: POSITIVE:= 3);
--	PORT (data: IN STD_LOGIC_VECTOR(LPM_WIDTH-1 DOWNTO 0);
--		rdclk, wrclk, wrreq, rdreq, aclr: IN STD_LOGIC;
--		rdfull,wrfull, wrempty, rdempty: OUT STD_LOGIC;
--		q: OUT STD_LOGIC_VECTOR(LPM_WIDTH-1 DOWNTO 0);
--		rdusedw, wrusedw: OUT STD_LOGIC_VECTOR(LPM_WIDTHU-1 DOWNTO 0));
--	END COMPONENT;	
--	
--    -- Memory Map
--    constant ADDR_Control_Reg 			: integer range 0 to 15 := 0; -- read / write            
--    constant ADDR_Label_Reg	    		: integer range 0 to 15 := 1; -- write             
--    constant ADDR_Data_Reg	    		: integer range 0 to 15 := 2; -- read             
--    constant ADDR_Status_Reg    		: integer range 0 to 15 := 3; -- read             
--    
--	type ARINC429_RXAPBReg is record
--		ODD_nEVEN      : std_logic;
--		LB_EN          : std_logic;
--		BAUD	       : std_logic_vector(3 downto 0);		
--		DATA_RD	       : std_logic;		
--		LABEL_WRADDR   : unsigned(4 downto 0);
--		LABEL_WR	   : std_logic;		
--		LabelFull	   : std_logic;			
--		APB_PREADY	   : std_logic;
--		APB_PRDATA	   : std_logic_vector(APB_DW-1 downto 0);		
--	end record;
--    
    type ARINC429_RXState_type is (
                                ARINC429_RX_IDLE,        -- IDLE State
                                ARINC429_RX_PAUSE,       -- WAIT pause State
								ARINC429_RX_START,       -- WAIT first pulse								
                                ARINC429_RX_QuBit,	 	 -- Wait Quater bit interval
                                ARINC429_RX_Bit,	 	 -- Save bit   
                                ARINC429_RX_RenumADDR,	 -- Renumerate Addres bits                                                      
                                ARINC429_RX_SYNC,	 	 -- Wait SYNC signal (Half bit interval)
                                ARINC429_RX_QuHBit,	 	 -- Wait Quater Half bit interval                                
                                ARINC429_RX_LABF,	 	 -- Label Filtr                        
								ARINC429_RX_SAVE      	 -- Save Received data
                            );

	type ARINC429_RXReg is record		
		state			:	ARINC429_RXState_type;
		ODD_nEVEN      	: 	std_logic;
		LB_EN          	: 	std_logic;		
		QuBitCycles		: 	unsigned(15 downto 0);
		QuHalfBitCycles	: 	unsigned(15 downto 0);		
		PauseCycles		: 	unsigned(15 downto 0);		
		DATA_WR		   	: 	std_logic;		
		LABEL_RDADDR   	: 	unsigned(4 downto 0);		
		ShiftReg		:	std_logic_vector(31 downto 0);		
		BitCnt			:	unsigned(4 downto 0);
		ClkCnt			:	unsigned(15 downto 0);
		posLine			:	std_logic_vector(1 downto 0);
		negLine			:	std_logic_vector(1 downto 0);
		OK				:	std_logic;	
		FIN				:	std_logic;
		TESTING			:	std_logic;
	end record;
    
	--signal APBRegIn     	: ARINC429_RXAPBReg;
	--signal APBRegOut    	: ARINC429_RXAPBReg;
	signal ARINCRegIn  		: ARINC429_RXReg;
	signal ARINCRegOut 		: ARINC429_RXReg;
	
--	signal DATA_o    		: std_logic_vector(APB_DW - 1 downto 0);
--	signal DATA_FIFO_Res	: std_logic;
--	signal LABEL_o    		: std_logic_vector(APB_DW - 1 downto 0);	
--	signal ndata			: std_logic_vector(6 downto 0);	
--	signal nlabel			: unsigned(5 downto 0);	

	constant BitInterval_100kb				:	integer := 10000/CLOCK_PERIOD_ns;	--	10.000 ns -> 100 kHz	
	constant QuBitInterval_100kb			:	integer := BitInterval_100kb/4;
	constant QuHalfBitInterval_100kb		:	integer := (BitInterval_100kb*3)/4;	
	constant Pause_100kb    				:	integer := (BitInterval_100kb*4) - 50;
	
begin

--    APBLogic : process (APBRegOut,APB_i,ARINCRegOut,ndata,DATA_o)
--	    	   
--				variable apb_psel		: std_logic;
--				variable apb_penable	: std_logic;
--				variable apb_pwrite		: std_logic;
--				variable apb_addr		: std_logic_vector(APB_AW-1 downto 0);
--				variable reg_addr		: integer range 0 to 15;	
--				variable apb_wrdata		: std_logic_vector(APB_DW-1 downto 0);
--				variable apb_addrsel	: std_logic;					    	   
--				variable apb_wr			: std_logic;	    	   
--				variable apb_rd			: std_logic;
--				
--	    	   begin
--				
--				APBRegIn <= APBRegOut;
--				
--				apb_psel	:=	APB_i(1+1+1+APB_AW+APB_DW - 1);
--				apb_penable	:=	APB_i(1+1+APB_AW+APB_DW - 1);
--				apb_pwrite	:=	APB_i(1+APB_AW+APB_DW - 1);
--				apb_addr	:=	APB_i(APB_AW+APB_DW - 1 downto APB_DW);
--				reg_addr	:=	to_integer(unsigned(apb_addr(3 downto 0)));				
--				if (apb_addr(APB_AW-1 downto 4) = APBAddr) then
--					apb_addrsel	:=	'1';
--				else
--					apb_addrsel	:=	'0';
--				end if;	
--				apb_wrdata	:=	APB_i(APB_DW - 1 downto 0);	
--	    	    apb_wr 		:= apb_psel and apb_penable and apb_pwrite and apb_addrsel; 
--				apb_rd 		:= apb_psel and (not apb_penable) and (not apb_pwrite) and apb_addrsel;				
--	        		
--				-- Write Operation
--				if (apb_wr = '1') then
--					case reg_addr is
--					 
--                        when ADDR_Control_Reg	    => 	APBRegIn.BAUD			<=	apb_wrdata(3 downto 0);
--														APBRegIn.LB_EN			<=	apb_wrdata(16);
--														APBRegIn.ODD_nEVEN		<=	apb_wrdata(17);
--															
--					    when ADDR_Label_Reg		    => 	APBRegIn.LABEL_WR		<=	'1';
--												
--						when others => null;														
--					                                                                                					
--				    end case;
--					APBRegIn.APB_PREADY    	<= 	'1';
--				-- Read Operation				
--				elsif (apb_rd = '1') then
--					case reg_addr is
--					 
--                        when ADDR_Control_Reg	    => 	APBRegIn.APB_PRDATA		<=	"00000000000000"
--																		&APBRegOut.ODD_nEVEN
--																		&APBRegOut.LB_EN
--																		&"000000000000"&
--																		APBRegOut.BAUD;
--														APBRegIn.APB_PREADY    	<= 	'1';								
--						
--						when ADDR_Data_Reg		    => 	APBRegIn.DATA_RD		<=	'1';
--														APBRegIn.APB_PREADY    	<= 	'0';
--										    
--						when ADDR_Status_Reg    	=> 	APBRegIn.APB_PRDATA		<=	"000000000"&ndata&"0000000000000000";
--														APBRegIn.APB_PREADY    	<= 	'1';
--						
--						when others => null;								
--													                 
--					end case;
--				-- no operation	
--				else
--					APBRegIn.LABEL_WR		<=	'0';
--					APBRegIn.DATA_RD		<=	'0';																
--				end if;			
--				
--				if (APBRegOut.LABEL_WR = '1') then
--					if (APBRegOut.LABEL_WRADDR /= x"1F") then
--						APBRegIn.LABEL_WRADDR	<=	APBRegOut.LABEL_WRADDR + 1;
--					end if;	
--				end if;		
--
--				if (APBRegOut.LABEL_WRADDR = x"1F" and APBRegOut.LABEL_WR = '1') then 
--					APBRegIn.LabelFull	<= '1';
--				else null;					
--				end if;							
--				
--				if (APBRegOut.DATA_RD = '0' and APBRegOut.APB_PREADY = '0') then 
--					APBRegIn.APB_PRDATA		<=	DATA_o;
--					APBRegIn.APB_PREADY    	<= 	'1';
--				end if;					
--			
--    end process;
--	
--	APBSeq : process(Reset,SoftReset,Clock)
--	begin
--		if Reset = '1' or SoftReset = '1' then
--			
--            APBRegOut.ODD_nEVEN   		   	<= 	('0');
--			APBRegOut.LB_EN    		   		<= 	('0');
--			APBRegOut.BAUD	    		   	<= 	(others => '0');			
--			APBRegOut.DATA_RD				<=	'0';
--            APBRegOut.LABEL_WRADDR 		   	<= 	(others => '0');
--            APBRegOut.LABEL_WR				<=	'0';	
--			APBRegOut.LabelFull				<=	'0';	
--			APBRegOut.APB_PREADY 		   	<= 	'0';
--			APBRegOut.APB_PRDATA 		   	<= 	(others => '0');
--
--		elsif rising_edge(Clock) then
--
--			APBRegOut <= APBRegIn;
--
--		end if;
--	end process;
--	
--	APB_o(APB_DW)									<=	APBRegOut.APB_PREADY;
--	APB_o(APB_DW-1 downto 0)						<=	APBRegOut.APB_PRDATA;
--	APB_o(APB_AW_Sl+1+APB_DW - 1 downto APB_DW+1)	<=	APBAddr;
		
	ARINCLogic : process (ARINCRegOut,Enable_i,Test_i,posLine,negLine)
			variable odd_bit	:	std_logic := '0';
			variable addr		:	std_logic_vector(7 downto 0);					
	    begin
						
			ARINCRegIn <= ARINCRegOut;
			
			addr	:=	ARINCRegOut.ShiftReg(31 downto 24);			
                    
            case ARINCRegOut.state is

				when ARINC429_RX_IDLE 		=> 	if Enable_i = '0' and Test_i = '1' then
													ARINCRegIn.state <= ARINC429_RX_START;
												elsif Enable_i = '1' then
													ARINCRegIn.state <= ARINC429_RX_PAUSE;
												else
													ARINCRegIn.state <= ARINC429_RX_IDLE;                                                                                            
												end if;
				
				when ARINC429_RX_PAUSE		=>	if ARINCRegOut.ClkCnt = ARINCRegOut.PauseCycles then
													ARINCRegIn.state <= ARINC429_RX_START;
												else
													ARINCRegIn.state <= ARINC429_RX_PAUSE;                                                                                            
												end if;
												
				when ARINC429_RX_START		=>	if Enable_i = '0' and ARINCRegOut.TESTING = '0' then
													ARINCRegIn.state <= ARINC429_RX_IDLE;
												elsif ARINCRegOut.posLine(1) = '1' or ARINCRegOut.negLine(0) = '1' then
													ARINCRegIn.state <= ARINC429_RX_QuBit;
												else
													ARINCRegIn.state <= ARINC429_RX_START;                                                                                            
												end if;												
                				                               
				when ARINC429_RX_QuBit 		=> 	if ARINCRegOut.ClkCnt = ARINCRegOut.QuBitCycles then
													ARINCRegIn.state <= ARINC429_RX_Bit;
												else
													ARINCRegIn.state <= ARINC429_RX_QuBit;
												end if;    

				when ARINC429_RX_Bit 		=> 	if ARINCRegOut.BitCnt = "11111" then
													ARINCRegIn.state <= ARINC429_RX_SAVE;													
												elsif ARINCRegOut.BitCnt = "00111" then 
													ARINCRegIn.state <= ARINC429_RX_RenumADDR;														
												else
													ARINCRegIn.state <= ARINC429_RX_SYNC;
												end if;											
												
				when ARINC429_RX_RenumADDR	=>	--if APBRegOut.LB_EN = '1' then
													ARINCRegIn.state <=	ARINC429_RX_LABF;
												--else
												--	ARINCRegIn.state <=	ARINC429_RX_SYNC;
												--end if;	
													
				when ARINC429_RX_SYNC 		=> 	if ARINCRegOut.posLine(1) = '1' and ARINCRegOut.posLine(0) = '0' then
													ARINCRegIn.state <= ARINC429_RX_QuHBit;
												elsif ARINCRegOut.negLine(1) = '1' and ARINCRegOut.negLine(0) = '0' then
													ARINCRegIn.state <= ARINC429_RX_QuHBit;
												else
													ARINCRegIn.state <= ARINC429_RX_SYNC;
												end if;            
				
				when ARINC429_RX_QuHBit		=>	if ARINCRegOut.ClkCnt = ARINCRegOut.QuHalfBitCycles then
													ARINCRegIn.state <= ARINC429_RX_Bit;
												else
													ARINCRegIn.state <= ARINC429_RX_QuHBit;
												end if;				
				
				when ARINC429_RX_LABF 		=> 	if (addr = x"B0" or addr = x"B1" or addr = x"B2" or addr = x"03") then
													ARINCRegIn.state <= ARINC429_RX_SYNC;
												else 
													ARINCRegIn.state <= ARINC429_RX_IDLE;
												end if;
												
				when ARINC429_RX_SAVE		=>	ARINCRegIn.state <= ARINC429_RX_IDLE;								
                                    
            end case;
			
			ARINCRegIn.PauseCycles		<=	to_unsigned(Pause_100kb*8,16);	
			ARINCRegIn.QuBitCycles		<=	to_unsigned(QuBitInterval_100kb*8,16);					
			ARINCRegIn.QuHalfBitCycles	<=	to_unsigned(QuHalfBitInterval_100kb*8,16);														
			
			ARINCRegIn.ODD_nEVEN	<=	'0';
			ARINCRegIn.LB_EN		<=	'1';										
			
			ARINCRegIn.posLine(1 downto 0)	<=	ARINCRegOut.posLine(0)&posLine;
			ARINCRegIn.negLine(1 downto 0)	<=	ARINCRegOut.negLine(0)&negLine;		
			
			if (ARINCRegOut.state = ARINC429_RX_IDLE) then
					ARINCRegIn.ClkCnt	<=	(others => '0');			
			elsif (ARINCRegOut.state = ARINC429_RX_PAUSE and ARINCRegOut.ClkCnt = ARINCRegOut.PauseCycles) then
				ARINCRegIn.ClkCnt	<=	(others => '0');	
			elsif (ARINCRegOut.state = ARINC429_RX_PAUSE and ARINCRegOut.posLine(1) = '1') then
				ARINCRegIn.ClkCnt	<=	(others => '0');	
			elsif (ARINCRegOut.state = ARINC429_RX_PAUSE and ARINCRegOut.negLine(1) = '1') then
				ARINCRegIn.ClkCnt	<=	(others => '0');				
			elsif (ARINCRegOut.state = ARINC429_RX_START) then
				ARINCRegIn.ClkCnt	<=	(others => '0');				
			elsif (ARINCRegOut.state = ARINC429_RX_QuBit and ARINCRegOut.ClkCnt = ARINCRegOut.QuBitCycles) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			elsif (ARINCRegOut.state = ARINC429_RX_SYNC) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			elsif (ARINCRegOut.state = ARINC429_RX_QuHBit and ARINCRegOut.ClkCnt = ARINCRegOut.QuHalfBitCycles) then
				ARINCRegIn.ClkCnt	<=	(others => '0');				
			elsif (ARINCRegOut.state = ARINC429_RX_SAVE) then
				ARINCRegIn.ClkCnt	<=	(others => '0');
			else
				ARINCRegIn.ClkCnt	<=	ARINCRegOut.ClkCnt	+ 1;	
			end if;

			if (ARINCRegOut.state = ARINC429_RX_IDLE) then	
				ARINCRegIn.BitCnt	<=	(others => '0');	
			elsif (ARINCRegOut.state = ARINC429_RX_Bit) then	
				ARINCRegIn.BitCnt	<=	ARINCRegOut.BitCnt + 1;
			else null;
			end if;
			
			if (ARINCRegOut.state = ARINC429_RX_Bit) then
				if (ARINCRegOut.posLine(1) = '1' and ARINCRegOut.negLine(1) = '0') then
					ARINCRegIn.ShiftReg	<=	'1'&ARINCRegOut.ShiftReg(31 downto 1);
				elsif (ARINCRegOut.posLine(1) = '0' and ARINCRegOut.negLine(1) = '1') then
					ARINCRegIn.ShiftReg	<=	'0'&ARINCRegOut.ShiftReg(31 downto 1);
				else null;
				end if;
			elsif (ARINCRegOut.state = ARINC429_RX_RenumADDR) then
				ARINCRegIn.ShiftReg(31)	<=	ARINCRegOut.ShiftReg(24);
				ARINCRegIn.ShiftReg(30)	<=	ARINCRegOut.ShiftReg(25);
				ARINCRegIn.ShiftReg(29)	<=	ARINCRegOut.ShiftReg(26);
				ARINCRegIn.ShiftReg(28)	<=	ARINCRegOut.ShiftReg(27);
				ARINCRegIn.ShiftReg(27)	<=	ARINCRegOut.ShiftReg(28);
				ARINCRegIn.ShiftReg(26)	<=	ARINCRegOut.ShiftReg(29);
				ARINCRegIn.ShiftReg(25)	<=	ARINCRegOut.ShiftReg(30);
				ARINCRegIn.ShiftReg(24)	<=	ARINCRegOut.ShiftReg(31);				
			else null;
			end if;				
			
--			if (ARINCRegOut.state = ARINC429_RX_LABF) then
--				if (APBRegOut.LABEL_WRADDR /= ARINCRegOut.LABEL_RDADDR) then
--					ARINCRegIn.LABEL_RDADDR	<=	ARINCRegOut.LABEL_RDADDR + 1;
--				end if;
--			else
				ARINCRegIn.LABEL_RDADDR	<=	(others => '0');
--			end if;					
						
			odd_bit	:=	ARINCRegOut.ShiftReg(0);
			for i in 1 to 30 loop
				odd_bit	:=	odd_bit xor ARINCRegOut.ShiftReg(i);
			end loop;	
						
			if (ARINCRegOut.state = ARINC429_RX_SAVE) then
				if ARINCRegOut.TESTING	= '0' then
					if (ARINCRegOut.ODD_nEVEN = '1' and ARINCRegOut.ShiftReg(31) = not odd_bit) then
						ARINCRegIn.DATA_WR	<=	'1';
					elsif (ARINCRegOut.ODD_nEVEN = '0' and ARINCRegOut.ShiftReg(31) = odd_bit) then
						ARINCRegIn.DATA_WR	<=	'1';
					else
						ARINCRegIn.DATA_WR	<=	'0';
					end if;
				else
					ARINCRegIn.DATA_WR	<=	'0';					
				end if;
			else
				ARINCRegIn.DATA_WR	<=	'0';
			end if;	
			
			if (ARINCRegOut.state = ARINC429_RX_SAVE) then
				if ARINCRegOut.TESTING	= '1' then 
					if (ARINCRegOut.ShiftReg = x"DDA0C003") then
						ARINCRegIn.OK	<=	'1';
					else
						ARINCRegIn.OK	<=	'0';	
					end if;
				else
					if (ARINCRegOut.ODD_nEVEN = '1' and ARINCRegOut.ShiftReg(31) = not odd_bit) then
						ARINCRegIn.OK	<=	'1';
					elsif (ARINCRegOut.ODD_nEVEN = '0' and ARINCRegOut.ShiftReg(31) = odd_bit) then
						ARINCRegIn.OK	<=	'1';
					else
						ARINCRegIn.OK	<=	'0';
					end if;
				end if;	
			else
				if (Enable_i = '0' and Test_i = '1') then
					ARINCRegIn.OK	<=	'0';					
				end if;
			end if;
			
			if (ARINCRegOut.state = ARINC429_RX_SAVE) then			
				ARINCRegIn.FIN		<=	not ARINCRegOut.FIN;
			end if;	
				
			if (ARINCRegOut.TESTING = '0') then			
				ARINCRegIn.TESTING	<= Test_i and (not Enable_i);				
			else
				if (ARINCRegOut.state = ARINC429_RX_SAVE) then			
					ARINCRegIn.TESTING	<=	'0';
				end if;	
			end if;				
			
    end process;
				
	ARINCSeq : process(Reset,SoftReset,Clock)
	begin
		if Reset = '1' or SoftReset='1' then
			
            ARINCRegOut.state   		   	<= 	ARINC429_RX_START;
			ARINCRegOut.ODD_nEVEN	   		<= 	('0');
			ARINCRegOut.LB_EN		   		<= 	('0');			
			ARINCRegOut.QuBitCycles	   		<= 	to_unsigned(QuBitInterval_100kb*8,16);
			ARINCRegOut.QuHalfBitCycles		<= 	to_unsigned(QuHalfBitInterval_100kb*8,16);			
			ARINCRegOut.PauseCycles        	<= 	to_unsigned(Pause_100kb*8,16);
			ARINCRegOut.DATA_WR				<=	'0';
			ARINCRegOut.LABEL_RDADDR   		<=	(others => '0');			
			ARINCRegOut.ShiftReg 		   	<= 	(others => '0');
			ARINCRegOut.BitCnt	 		   	<= 	(others => '0');
			ARINCRegOut.ClkCnt	 		   	<= 	(others => '0');
			ARINCRegOut.posLine		 	   	<= 	(others => '0');
			ARINCRegOut.negLine		 	  	<= 	(others => '0');
			ARINCRegOut.OK					<=	'0';	
			ARINCRegOut.FIN					<=	'0';
			ARINCRegOut.TESTING				<=	'1';
	
		elsif rising_edge(Clock) then

			ARINCRegOut <= ARINCRegIn;

		end if;
	end process;
	
	Testing_o		<=	ARINCRegOut.TESTING;			
	OK_o			<=	ARINCRegOut.OK;
	--LABEMPTY_o	<=	ARINCRegOut.LabelEmpty;
	--LABFULL_o		<=	APBRegOut.LabelFull;
	
	ARINC_Data_o		<=	ARINCRegOut.ShiftReg;
	ARINC_Data_Valid_o	<=	ARINCRegOut.DATA_WR;	
					
--	DATA_FIFO : dcfifo	
--        generic map (
--			lpm_numwords 			=>	128,
--			lpm_showahead 			=>	"OFF",
--			lpm_width 				=>	32,
--			lpm_widthu 				=>	7,
--			overflow_checking 		=>	"ON",
--			rdsync_delaypipe 		=>	5,
--			underflow_checking 		=>	"ON",
--			wrsync_delaypipe 		=>	5
--        )
--        port map
--        (
--			data	=>	ARINCRegOut.ShiftReg,
--			rdclk 	=>	clock,
--			rdreq 	=>	APBRegOut.DATA_RD,
--			wrclk 	=>	clock,
--			wrreq 	=>	ARINCRegOut.DATA_WR,
--			q 		=>	DATA_o,
--			rdempty =>	EMPTY_o,
--			rdusedw =>	open,
--			wrfull 	=>	FULL_o,
--			aclr 	=>	(DATA_FIFO_Res),
--			rdfull 		=> open,
--			wrempty 	=> open,
--			wrusedw 	=> ndata);
--		
--		DATA_FIFO_Res	<=	SoftReset or Reset;		
--	
--	LABEL_RAM : altsyncram
--	GENERIC MAP (
--		address_aclr_a => "NONE",
--		address_aclr_b => "NONE",
--		address_reg_b => "CLOCK0",
--		indata_aclr_a => "NONE",
--		intended_device_family => "Cyclone",
--		lpm_type => "altsyncram",
--		numwords_a => 32,
--		numwords_b => 32,
--		operation_mode => "DUAL_PORT",
--		outdata_aclr_b => "NONE",
--		outdata_reg_b => "CLOCK0",
--		power_up_uninitialized => "FALSE",
--		read_during_write_mode_mixed_ports => "DONT_CARE",
--		widthad_a => 5,
--		widthad_b => 5,
--		width_a => 32,
--		width_b => 32,
--		width_byteena_a => 1,
--		wrcontrol_aclr_a => "NONE"
--	)
--	PORT MAP (
--				wren_a 		=> APBRegOut.LABEL_WR,
--				clock0 		=> clock,
--				address_a 	=> std_logic_vector(APBRegOut.LABEL_WRADDR),
--				address_b 	=> std_logic_vector(ARINCRegOut.LABEL_RDADDR),
--				data_a 		=> APB_i(APB_DW - 1 downto 0),
--				q_b	 		=> LABEL_o
--			);
--				
--		nlabel(4 downto 0)	<=	APBRegOut.LABEL_WRADDR - ARINCRegOut.LABEL_RDADDR;
--		nlabel(5)			<=	'0';		
	
end;