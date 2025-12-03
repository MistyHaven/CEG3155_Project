library ieee;
use ieee.std_logic_1164.all;

entity bin_to_bcd_dec4 is
    port (
        bin: in std_logic_vector(3 downto 0);
        bcd_b, bcd_a: out std_logic_vector(3 downto 0)
    );
end entity;

architecture Structural of bin_to_bcd_dec4 is
begin
    bcd_b(3 downto 1) <= "000";
    bcd_b(0) <= (bin(3) and bin(1)) or (bin(3) and bin(2));
    
    bcd_a(3) <= bin(3) and not bin(2) and not bin(1);
    bcd_a(2) <= bin(2) and (not bin(3) or bin(1));
    bcd_a(1) <= (not bin(3) and bin(1)) or (bin(3) and bin(2) and not bin(1));
    bcd_a(0) <= bin(0);
end;
