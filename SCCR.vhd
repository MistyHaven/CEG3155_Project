-- SCCR

-- Contains UART control signals TIE, RIE and SEL[2:0]

-- The one that gets loaded with them ands sends them?

library ieee;
use ieee.std_logic_1164.all;

entity SCCR is
    port (
        CLK     : in std_logic;
        RESET   : in std_logic;
        WriteEn : in std_logic;
		DataIn : in std_logic_vector(7 downto 0);
		SCCR_out : out std_logic_vector(7 downto 0)

    );
end SCCR;

architecture rtl of SCCR is

signal reg : std_logic_vector(7 downto 0);
begin
-- on write
process(CLK, RESET)
	begin
    if RESET = '0' then
        reg <= (others => '0');
    elsif rising_edge(CLK) then
        if WriteEn = '1' then
            reg <= DataIn;
        end if;
    end if;
end process;
    SCCR_out <= reg;
end rtl;