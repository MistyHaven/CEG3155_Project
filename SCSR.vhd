-- SCSR

-- Contains UART control signals TIE, RIE and SEL[2:0]

-- The one that gets loaded with them ands sends them?

library ieee;
use ieee.std_logic_1164.all;

entity SCSR is
    port (

        TDRE	: in std_logic;
		  RDRF	: in std_logic; 
		  OE	: in std_logic;
		  FE	: in std_logic;
		  
		  SCSR_out : out std_logic_vector(7 downto 0)
		  
    );
	 
end SCSR;

architecture rtl of SCSR is
begin
	SCSR_out(0) <= TDRE;
	SCSR_out(1) <= RDRF;
	SCSR_out(2) <= OE;
	SCSR_out(3) <= FE;
end;