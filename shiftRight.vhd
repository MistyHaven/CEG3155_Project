library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity shiftRight is
    port (
        clock : in std_logic;
        reset : in std_logic;
        load : in std_logic;
        shift : in std_logic;
        input_value : in std_logic_vector(7 downto 0);
        q : out std_logic_vector(7 downto 0);
		  d_in : in std_logic;
        c_o : out std_logic;
        isEmpty : out std_logic
    );
end entity;

architecture rtl of shiftRight is
    signal reg_value : std_logic_vector(7 downto 0);
    signal shifted_bit : std_logic;
begin
    process(clock, reset)
    begin
        if reset = '0' then
            reg_value <= input_value;
        elsif rising_edge(clock) then
            if load = '1' then
                reg_value <= input_value;
            elsif shift = '1' then
                shifted_bit <= reg_value(0);
                reg_value <= d_in & reg_value(7 downto 1);
            end if;
        end if;
    end process;
	 
    q <= reg_value;
    c_o <= shifted_bit;
    isEmpty <= not(reg_value(0) or reg_value(1) or reg_value(2) or reg_value(3) or reg_value(4) or reg_value(5) or reg_value(6) or reg_value(7));
end architecture;