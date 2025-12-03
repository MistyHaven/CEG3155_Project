library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_misc.all;

entity counter_16 is
    port (
        clk, reset: in std_logic;
        en, load: in std_logic;
        input: in std_logic_vector(3 downto 0);
        done: out std_logic;
        value_out: out std_logic_vector(3 downto 0)
    );
end;

architecture Structural of counter_16 is
    component enARdFF_2 is
        port (
            i_resetBar: in std_logic;
            i_d: in std_logic;
            i_enable: in std_logic;
            i_clock: in std_logic;
            o_q, o_qBar: out std_logic
        );
    end component;
    
    signal signalNext: std_logic_vector(3 downto 0);
    signal signalD, signalQ: std_logic_vector(3 downto 0);
begin
    signalNext(3) <= signalQ(3) and (signalQ(2) or signalQ(1) or signalQ(0) or not en);
    signalNext(2) <= (signalQ(2) and (signalQ(1) or signalQ(0) or not en))
                    or (signalQ(3) and not signalQ(2) and not signalQ(1) and not signalQ(0) and en);
    signalNext(1) <= (signalQ(1) and (signalQ(0) or not en))
                    or (not signalQ(1) and not signalQ(0) and en and (signalQ(3) or signalQ(2)));
    signalNext(0) <= (signalQ(0) and not en)
                    or (not signalQ(0) and en and (signalQ(3) or signalQ(2) or signalQ(1)));
    
		  
	 generateSignalD: for i in 3 downto 0 generate
	 signalD(i) <= (signalNext(i) and not(load)) or (input(i) and load);
	 end generate;
	 
                    
    generateDFF: for i in 3 downto 0 generate
        dffInst: enARdFF_2
            port map (
                i_resetBar => reset,
                i_d => signalD(i),
                i_enable => '1',
                i_clock => clk,
                o_q => signalQ(i)
            );
    end generate;
    
    done <= not or_reduce(signalQ);
    value_out <= signalQ;
end;
