library ieee;
use  ieee.std_logic_1164.all;
use  ieee.numeric_std.all;

entity baudGen is
    port (
        CLK: in std_logic ; -- might use clock div for 25.175 MHz
		  RESET: in std_logic;
		  selClk : in std_logic_vector(2 downto 0);
		  BClkx8 : out std_logic -- bClk * 8
		 -- baud_tick : out std_logic
			-- BClk will not be an output here
    );
end entity;


-- Step 1: Take CLK = 25.175 Hz and divide by 41
-- Step 2: Send the resulting clock to an 8-bit counter, where each FF in the later corresponds to a division of 2

architecture rtl of baudGen is
	
	component MUX8 is
        port (
             I7, I6, I5, I4, I3, I2, I1, I0: in std_logic;
				 O: out std_logic;
				 C: in std_logic_vector(2 downto 0)
        );
    end component;
	 
	signal cur_clk : std_logic := '0';
	signal count : unsigned(7 downto 0) := (others => '0');
	signal prev_clk :  std_logic;  -- our past baud tick


begin
		process(CLK, RESET)
		begin 
			if (RESET = '0') then 
				count <= (others => '0');
			elsif (rising_edge(CLK)) then
				count <= count + 1;
			end if;
		end process;
		
		baud_sel: MUX8
			port map(
				I7 => count(7),
				I6 => count(6),
				I5 => count(5),
				I4 => count(4),
				I3 => count(3),
				I2 => count(2),
				I1 => count(1),
				I0 => count(0),
				O => cur_clk,
				C => selClk		
			);
		
		process(CLK, RESET)
		begin 
			if (RESET = '0') then
				prev_clk <= '0';
				BClkx8 <= '0';
			elsif (rising_edge(CLK)) then

				if (prev_clk = '0' and cur_clk = '1') then
					BClkx8 <= '1'; -- one cycle 0 -> 1 
				else
					BClkx8 <= '0';
				end if;
				
				prev_clk <= cur_clk;
				
			end if;
		end process;	
end architecture;