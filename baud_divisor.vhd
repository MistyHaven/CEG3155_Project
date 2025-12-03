library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;

entity baud_div is
    port (
      CLK: in std_logic ; -- might use clock div for 25.175 MHz
		RESET: in std_logic;
		Divisor: in unsigned(15 downto 0); -- since we will use it in arithmetic
		baud_tick: out std_logic
    );
end;


architecture rtl of baud_div is
	--signal div_count : unsigned(5 downto 0) := (others => '0');
	signal div_count : unsigned(15 downto 0) := (others => '0');
	signal tick : std_logic := '0';
	
	begin 
	process(CLK, RESET)
	  begin
		if RESET = '0' then 
			div_count <= (others => '0');
			tick <= '0';
		elsif rising_edge(CLK) then
			--div_count <= (others => '0') when div_count = Divisor else (div_count + 1); --div_count <= div_count + 1
			--baud_tick <= '1' when div_count = Divisor else baud_tick <= '0';

			if div_count = (Divisor-1) then -- since the tick will happen on the N-th step
				div_count <= (others => '0');
				tick <= '1';
			else 
				div_count <= div_count + 1;
				tick <= '0';
			end if;
		end if;
	end process baud_divider;
	
	baud_tick <= tick;
	
end;
