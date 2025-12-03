library ieee;
use ieee.std_logic_1164.all;

entity InterruptGen is
    port (
        RDRF : in std_logic;
        OE   : in std_logic;
        TDRE : in std_logic;

        RIE  : in std_logic;    
        TIE  : in std_logic;    

        IRQ  : out std_logic
    );
end InterruptGen;


architecture rtl of InterruptGen is 
begin
IRQ <= (RIE and (RDRF or OE)) or (TIE and TDRE);  -- or (TIE and TDRE)
		 
end;