library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- This entity selects a debug message based on the 'state' and outputs
-- characters sequentially whenever the UART's Transmit Data Register Empty (TDRE)
-- signal is asserted.
entity Message is
    port(
        reset     : in  std_logic;
        state     : in  std_logic_vector(1 downto 0);
        clock     : in  std_logic;
        TDRE      : in  std_logic; -- Transmit Data Register Empty (active high)
        cur_char  : out std_logic_vector(7 downto 0) -- The 8-bit character ready to transmit
    );
end entity;

architecture rtl of Message is

    type msg_t is array(0 to 5) of std_logic_vector(7 downto 0);

    constant MSG_0 : msg_t := (x"4D", x"67", x"20", x"53", x"72", x"0D");
    constant MSG_1 : msg_t := (x"4D", x"79", x"20", x"53", x"72", x"0D");
    constant MSG_2 : msg_t := (x"4D", x"72", x"20", x"53", x"67", x"0D");
    constant MSG_3 : msg_t := (x"4D", x"72", x"20", x"53", x"79", x"0D");

    signal byte_index   : unsigned(2 downto 0) := (others => '0');
    signal last_state   : std_logic_vector(1 downto 0) := "00";
    signal char_to_send : std_logic_vector(7 downto 0) := (others => '0');
    signal message      : msg_t;

begin

    -- Message selection (combinational)
    with state select
        message <= MSG_0 when "00",
                   MSG_1 when "01",
                   MSG_2 when "10",
                   MSG_3 when "11",
                   MSG_0 when others;

    -- Main sequential logic
    process(clock, reset)
    begin
        if reset = '0' then
            byte_index   <= (others => '0');
            last_state   <= state;  -- fix: initialize with current state
            char_to_send <= message(0);

        elsif rising_edge(clock) then

            -- Detect state change *inside the clocked process*
            if state /= last_state then
                last_state   <= state;
                byte_index   <= (others => '0');
                char_to_send <= message(0);

            -- Normal transmission case
            elsif TDRE = '1' then
                if byte_index = 5 then
                    byte_index   <= (others => '0');
                    char_to_send <= message(0);
                else
                    byte_index   <= byte_index + 1;
                    char_to_send <= message(to_integer(byte_index) + 1);
                end if;
            end if;
        end if;
    end process;

    cur_char <= char_to_send;

end rtl;
