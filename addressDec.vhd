-- adress dec

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity addressDec is
	port(
		UARTsel : in std_logic; -- decides in UART is on or not
		ADDR : in std_logic_vector(1 downto 0); -- decides action to perform
		R_W : in std_logic; -- read or write for UART, 1 = reade, 0 = write => Active low
		
		-- outputs for Transmitter and receiver
		load_tdr: out std_logic;
		write_sccr : out std_logic;
		clear_rdr : out std_logic;
		
		-- input for UART
		data_in : in std_logic_vector(7 downto 0); --our 7 bit character + parity bit
		
		-- output for databus
		data_out : out std_logic_vector(7 downto 0); -- our 7 bit character + parity bit
		
		-- vals from other components:
		TDR: out std_logic_vector(7 downto 0); -- parallel => serial
		RDR : in std_logic_vector(7 downto 0); -- from reg with messages
		SCSR : in std_logic_vector(7 downto 0); -- read status sig
		SCCR_in : in std_logic_vector(7 downto 0); -- read control sig => can be used as both input and output
		SCCR_out: out std_logic_vector(7 downto 0) -- write/read control sig => can be used as both input and output
		
	);
end entity;

architecture rtl of addressDec is
	signal tdr_en : std_logic  := '0';
	signal sccr_en : std_logic := '0';

begin

	address_decoding: process(ADDR, R_W, UARTsel, data_in, RDR, SCCR_in, SCSR)
	begin
		
		data_out <= (others => '0'); -- prep the vals
		tdr_en <= '0';
		sccr_en <= '0'; -- dont write rn
		
		if UARTsel = '1' then 
			case ADDR is
			
				when "00" =>
					if R_W = '1' then
						data_out <= RDR; -- Read from Transmitter
						clear_rdr <= '1';
					else 
						TDR <= data_in; -- Write to Transmiter
						tdr_en <= '1';
					end if;
					
				when "01" =>
					if R_W = '1' then
						data_out <= SCSR; -- Read Status sigs
					else 
						data_out <= (others => '0'); -- send 0s, status sigs are outputs so you cannot write to them
					end if;
				
				when "10" =>
					if R_W = '1' then
						data_out <= SCCR_in; -- Read Control sigs
					else 
						SCCR_out <= data_in ; -- Write to control sig
						sccr_en <= '1';
					end if;
				
				when "11" =>
					if R_W = '1' then
						data_out <= SCCR_in; -- Read Control sigs
					else 
						SCCR_out <= data_in ; -- Write to control sig
						sccr_en <= '1';
					end if;
						
				when others => 
					data_out <= (others => '0');
					
				end case;
		end if;
		
		load_tdr <= tdr_en;
		write_sccr <= sccr_en;
	end process address_decoding;
end rtl;