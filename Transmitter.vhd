library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity Transmitter is
    port (
        CLK: in std_logic; -- baud tick BClk
		  RESET: in std_logic; -- global reset
		  
		  
		  TIE: in std_logic; -- Transmitter intterupt signal
		  TDRE: out std_logic; -- checks if TDR is empty or not
		 
		  load_tdr : in std_logic; --write to transmitter or not
		  tdr_input : in std_logic_vector(7 downto 0); -- AKA TDR (7 bit ASCII Character + parity bit)

		  TxD: out std_logic -- serial output
    );
end;

architecture rtl of Transmitter is

	 --state
   type state_type is (IDLE, LOAD, TRANSFER, START, SHIFT, STOP); --INTERRUPT
	signal cur_state, next_state: state_type := IDLE; --default
	-- state before interrupt (default)
	--signal pre_interrupt_state: state_type := IDLE; 

	
	signal tdr_val : std_logic_vector(7 downto 0) := (others => '0'); -- nothing for now
	signal tdr_empty: std_logic := '1';
	
	--signal tsr_val : std_logic_vector(7 downto 0); -- value stored in tsr
	signal cur_shifts : std_logic_vector(2 downto 0) := (others => '0'); -- 8 shifts
	signal is_shifting : std_logic := '0'; -- if in SHIFT state => 1
	signal rdr_serial_out : std_logic := '1'; -- high when no input
	
	-- output signals
	--signal tsr_load  : std_logic := '0';  -- pulse to load from TDR into TSR
--	signal tdre_check : std_logic := '1'; -- start empty
	
	
	 signal tsr_q     : std_logic_vector(7 downto 0) := (others => '0'); -- shifted byte
    signal tsr_co    : std_logic := '1';  -- serial bit output from shiftRight (LSB shifted out)
    signal tsr_empty : std_logic := '1';  -- isEmpty from component
	 signal tsr_load  : std_logic := '0';  -- do nothing for now

	
	--signal isDone : std_logic; No need
	
	 
component shiftRight is
	port(
		  -- inputs
		  clock : in std_logic;
        reset : in  std_logic;
        load : in  std_logic; -- decides if initial value needs to be used
        shift : in  std_logic; -- where '1' = allow shift, '0' = no shift
        input_value : in  std_logic_vector(7 downto 0); 
		  
		  -- outputs
		  q : out std_logic_vector(7 downto 0);-- shifted output ;
		  d_in : in std_logic;
		  c_o : out std_logic; -- the bit that got shifted
		  isEmpty : out std_logic
	);
end component;
	
	 
begin

	--parity <= user_input(0) xor user_input(1) xor user_input(2) xor user_input(3) xor user_input(4) xor user_input(5) xor user_input(6); 
	
	--isDone <= not is_shifting;
	
	TSR: shiftRight -- TSR waits for TDR to get a value so that it can be transfered to it
			port map(
				clock => CLK,
			   reset => RESET,
		      load => tsr_load, -- load new value into shift reg if TDR is full
			   shift => is_shifting, -- shifting
			   input_value => tdr_val, -- value that will be loaded
				q =>  tsr_q,  
				d_in => '1',
				c_o => tsr_co,
				isEmpty => tsr_empty ---not is_shifting
			
			); 
			
	
 -- State Trainsition 
 
  state_change : process(cur_state, load_tdr, TIE, tdr_empty, cur_shifts) 
	 begin 
	
		case cur_state is 
		
			when IDLE =>
					if load_tdr = '1' then
						next_state <= LOAD;
					else 
						next_state <= IDLE;
					end if;
			
			when LOAD =>

				next_state <= TRANSFER; -- after baud cycle
			
			when TRANSFER =>
			
				next_state <= START;
			
			when START =>
				
				next_state <= SHIFT; -- only for 1 baud tick
				
			when SHIFT =>
				if cur_shifts = "111" then
					next_state <= STOP;
					-- No need, you will do this later: cur_shifts <= (others => '0');
				else
					next_state <= SHIFT;
				end if;
				
			when STOP =>
				next_state <= IDLE; -- only for 1 baud tick
				
			--when INTERRUPT =>
				--if TIE = '0' then
					--next_state <= pre_interrupt_state;
				--else 
					--next_state <= INTERRUPT;
				--end if;
				
			end case;
	end process state_change;
	
	 -- initiate
   timed_proc : process(CLK, RESET)
	begin
		
		if RESET = '0' then
		
		-- set to default og values
		
			-- states
			cur_state <= IDLE;
			tdr_val <= (others => '0');
			tdr_empty <= '1'; -- no vals
			cur_shifts <= (others => '0');
			is_shifting <= '0';
			-- output signals
			rdr_serial_out <= '1'; -- high when not used
         tsr_load <= '0';


		elsif rising_edge(CLK) then
			
		-- State change logic
	
			cur_state <= next_state;
			
		  
		  -- default control values each cycle (will be overridden per-state)
		  
         tsr_load <= '0';        -- pulse only in TRANSFER state
         is_shifting <= '0';     -- set in START/SHIFT only when needed
         rdr_serial_out <= '1';  -- idle default high
			
		  
		  if load_tdr = '1' then
				tdr_val <= tdr_input;
				tdr_empty <= '0';
		  end if;

		  
		  case cur_state is 
			
				when IDLE =>
					rdr_serial_out <= '1';
					cur_shifts <= (others => '0');
				
					--is_shifting <= '0';
					--tsr_load <= '0';
				when LOAD =>
					tdr_val <= tdr_input;-- user_input;
					
					--tdr_empty <= '0';
					--rdr_serial_out <= '1';
								
				when TRANSFER =>
					
					tdr_empty <= '1';
					--is_shifting <= '0';
					--cur_shifts <= (others => '0'); -- instaniate, make sure
					-- is_shifting still 0, will be one in START
					tsr_load <= '1';   -- component will latch input_value into tsr_q 
               rdr_serial_out <= '1';
					tdr_empty <= '1';
				
				when START =>
					--is_shifting <= '1'; -- start shifting in SHIFT state 
					rdr_serial_out <= '0'; --- start bit
					--tsr_load <= '0';
               --is_shifting <= '0';      -- actual shifting starts in SHIFT
			
				
				when SHIFT =>
					
				   -- take lsb and send it serially
          
    
					-- do right shift 
               -- done by shift register
					-- Also, the rdr_serial_out is also being done by the shift register 
					-- increment counter
					
					is_shifting <= '1';
               cur_shifts <= std_logic_vector(unsigned(cur_shifts) + 1);
               rdr_serial_out <= tsr_co;
						
				
				WHEN STOP =>
					--is_shifting <= '0'; -- start shifting in SHIFT state 
					--cur_shifts <= (others => '0');
					rdr_serial_out <= '1'; --- start bit
				
				--WHEN INTERRUPT =>
				  -- is_shifting <= '0';
              -- tsr_load <= '0';
				--	rdr_serial_out <= '1';

				--WHEN others =>
					--rdr_serial_out <= '1'; -- inactive
	
			end case;
			
		
		end if;
	end process timed_proc;
	
	TxD <= rdr_serial_out;
	TDRE <= tdr_empty;
	 
end rtl;
