 
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use STD.textio.all;
use IEEE.std_logic_textio.all;
use IEEE.NUMERIC_STD.ALL;
 
package MAIN_pkg is
 
	constant BUILD_NUMBER 			: integer := 1055;
 
	constant CLOCK_PERIOD_ns 		: integer := 42;
	
	constant CLOCK_FRQUENCY_MHZ 	: integer := 1000 / CLOCK_PERIOD_ns;
  
	procedure ARINC_WR(
						ADDR            :	in std_logic_vector(7 downto 0);
						DATA            :	in std_logic_vector(23 downto 0);			
						BIT_INTERVAL_US	:	integer;						
						variable log_line : out line;						
						signal Clock    :	in std_logic;			
						signal posline  :	out std_logic;
						signal negline  :	out std_logic						
					);	
						
end MAIN_pkg;

package body MAIN_pkg is
	
	procedure ARINC_WR(
						ADDR            :	in std_logic_vector(7 downto 0);
						DATA            :	in std_logic_vector(23 downto 0);						
						BIT_INTERVAL_US	:	integer;
						variable log_line : out line;												
						signal Clock    :	in std_logic;			
						signal posline  :	out std_logic;
						signal negline  :	out std_logic						                
					) is
		
		variable odd_bit	:	std_logic;
		variable arinc_data	:	std_logic_vector(31 downto 0);		
		variable temp_line		: line;		
		
	begin
	
		posline	<=	'0';
		negline	<=	'0';		
		
		-- wait 4 bit interval
		wait for BIT_INTERVAL_US * 4us;
		
		odd_bit	:=	ADDR(0);
		arinc_data(0)	:=	ADDR(7);		
		for i in 1 to 7 loop
			arinc_data(i)	:=	ADDR(7-i);		
			odd_bit			:=	odd_bit xor ADDR(i);
		end loop;	
			
		for i in 0 to 23 loop
			arinc_data(8+i)	:=	DATA(i);					
			odd_bit	:=	odd_bit xor DATA(i);
		end loop;	
		
		if (odd_bit = '0') then
			arinc_data(31) := '0';
		else
			arinc_data(31) := '1';
		end if;
		
		for bit_counter in 0 to 31 loop
			if arinc_data(bit_counter) = '0' then
				posline	<=	'0';
				negline	<=	'1';		
			else
				posline	<=	'1';
				negline	<=	'0';		
			end if;
			wait for BIT_INTERVAL_US/2 * 1us;
			posline	<=	'0';
			negline	<=	'0';					
			wait for BIT_INTERVAL_US/2 * 1us;			
		end loop;
		
		write(log_line,string'("Time:"));
		write(log_line,time'image(now));			
		write(log_line,string'(" ARINC TRANSMIT. ADDR: " & 
							to_hstring(ADDR) &
							" DATA: " & 
							to_hstring(DATA)));		
			
		--log_line(1 to temp_line'length) <= temp_line.all; 
		
	end;	

end MAIN_pkg;
 
