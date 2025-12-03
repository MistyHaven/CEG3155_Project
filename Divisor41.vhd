--Divisor 41

library ieee;
use ieee.std_logic_1164.all;

entity Divisor41 is
    port (
        Divisor41: out std_logic_vector(15 downto 0)
    );
end;

architecture Structural of Divisor41 is
begin
    Divisor41 <= "0000000000101001";
end;
