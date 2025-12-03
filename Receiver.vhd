library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity Receiver is
    port (
        CLK: in std_logic; -- baud tick BClk
		  RESET: in std_logic; -- global reset
		  
		  
		  RIE: in std_logic; -- Transmitter intterupt signal
		  
		  RDRF: out std_logic; -- checks if TDR is empty or not
		
		  OE : out std_logic; 
		  FE : out std_logic; 
			
		  RxD : in std_logic;

		  message: out std_logic_vector(7 downto 0) -- serial output
    );
end;

architecture rtl of Receiver is

	 --states
   type state_type is (IDLE, START, SHIFT, STOP, LOAD); --INTERRUPT
	signal cur_state, next_state: state_type := IDLE; --default


	
	signal rdr_full: std_logic := '1'; -- for now
	signal rdr_val : std_logic_vector(7 downto 0) := (others => '0'); 
	signal cur_shifts : std_logic_vector(2 downto 0) := (others => '0'); -- 8 shifts
	signal is_shifting : std_logic := '0'; -- if in SHIFT state => 1
	signal message_out : std_logic_vector(7 downto 0) := (others => '0'); 
	
	signal rsr_full : std_logic := '1';  -- isEmpty from components
	signal F_error : std_logic := '0';
	signal O_error : std_logic := '0';
	
	
	 signal rsr_q     : std_logic_vector(7 downto 0) := (others => '0'); -- shifted byte
   -- signal rsr_co    : std_logic := '1';  -- serial bit output from shiftRight (LSB shifted out)
	-- signal rsr_load  : std_logic := '0';  -- do nothing for now

	 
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
	
	RSR: shiftRight -- TSR waits for TDR to get a value so that it can be transfered to it
			port map(
				clock => CLK,
			   reset => RESET,
		      load => '0', -- no need to load new val since it will be replaced either way
			   shift => is_shifting, -- shifting
			   input_value => (others => '0'), -- value that will be loaded
				q => rsr_q, 
				d_in => RxD,
				c_o => open, -- no need for it
				isEmpty => open ---not is_shifting
			
			); 
			
	
 -- State Trainsition 
 
  state_change : process(cur_state, cur_shifts) 
	 begin 
	
		case cur_state is 
		
			when IDLE =>
					if RxD = '0' then -- start bit 
						next_state <= START;
				
					else 
						next_state <= IDLE;
					end if;
			
			when START =>
				
				next_state <= SHIFT; -- only for 1 baud tick
			
			when SHIFT =>
				if cur_shifts = "111" then
					next_state <= STOP;
				else
					next_state <= SHIFT;
				end if;
				
			when STOP =>
				next_state <= LOAD; -- only for 1 baud tick
				
			when LOAD =>
				next_state <= IDLE;  -- only for 1 baud ticks
				
			end case;
	end process state_change;
	
	 -- initiate
   timed_proc : process(CLK, RESET)
	begin
		
		if RESET = '0' then
		
		-- set to default og values
			cur_state <= IDLE;
         message_out <= (others => '0');
			cur_shifts <= (others => '0');
          rdr_full <= '0';
          F_error <= '0';
          O_error <= '0';
	
		

		elsif rising_edge(CLK) then
			
		-- State change logic
	
			cur_state <= next_state;
			
		  
		  -- default control values each cycle (will be overridden per-state)
		  
         
         is_shifting <= '0';     -- set in START/SHIFT only when needed
        
			
		  
	--	  if load_rsr = '1' then
	--			rdr_val <= tdr_input;
		--		rdr_full <= '0';
		--  end if;
		  

		  
		  case cur_state is 
			
				when IDLE =>
					--message <= (others => '0');
					cur_shifts <= (others => '0');
					
				when START =>
					cur_shifts <= (others => '0');
					is_shifting <= '1';
					--is_shifting <= '1'; -- start shifting in SHIFT state 
					--message <= (others => '0');
					--tsr_load <= '0';
               --is_shifting <= '0';      -- actual shifting starts in SHIFT
			
				
				when SHIFT =>
					
					is_shifting <= '1';
               cur_shifts <= std_logic_vector(unsigned(cur_shifts) + 1);
               --rdr_serial_out <= tsr_co;
					--smessage <= (others => '0');
						
				
				WHEN STOP =>
					if RxD /= '1' then
                        F_error <= '1';
                    end if;

				
				WHEN LOAD =>
					if rdr_full = '1' then
                        O_error <= '1';
                    end if;
					message_out <= rsr_q;
					rdr_full <= '1';
					cur_shifts <= (others => '0');
				--WHEN INTERRUPT =>
				  -- is_shifting <= '0';
              -- tsr_load <= '0';
				--	rdr_serial_out <= '1';

				--WHEN others =>
					--rdr_serial_out <= '1'; -- inactive
	
			end case;
			
		
		end if;
	end process timed_proc;
	
	 message <= message_out;
    RDRF     <= rdr_full;
    FE       <= F_error;
    OE       <= O_error;
	 
end rtl;
