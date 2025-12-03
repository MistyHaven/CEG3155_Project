--Divisor 8

library ieee;
use ieee.std_logic_1164.all;

entity Divisor8 is
    port (
        Divisor8: out std_logic_vector(15 downto 0)
    );
end;

architecture Structural of Divisor8 is
begin
    Divisor8 <= "0000000000001000";
end;
