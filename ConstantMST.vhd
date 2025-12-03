library ieee;
use ieee.std_logic_1164.all;

entity MST is
    port (
        MST: out std_logic_vector(3 downto 0)
    );
end;

architecture Structural of MST is
begin
    MST <= "0011";
end;
