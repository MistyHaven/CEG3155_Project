library ieee;
library altera;
use ieee.std_logic_1164.all;
use ieee.std_logic_misc.all;
use altera.altera_primitives_components.all;

entity Counter8 is
    port (
        CLK, RESETN: in std_logic;
        EN, LOAD: in std_logic;
        INPUT: in std_logic_vector(7 downto 0); -- 8 bit value
        EXPIRE: out std_logic;
        OUTPUT: out std_logic_vector(2 downto 0) --  8 bit val, where each bit will be put into MUX
    );
end;

architecture Structural of Counter8 is
    component enARdFF_2 is
        port (
            i_resetBar: in std_logic;
            i_d: in std_logic;
            i_enable: in std_logic;
            i_clock: in std_logic;
            o_q, o_qBar: out std_logic
        );
    end component;
    
    --signal signalNext: std_logic_vector(2 downto 0);
    --signal signalD, signalQ: std_logic_vector(2 downto 0);
	 signal signalNext: std_logic_vector(7 downto 0);
    signal signalD, signalQ: std_logic_vector(2 downto 0);
	 
begin


    --signalNext(2) <= (not signalQ(2) and (signalQ(1) and signalQ(0) and  EN)) or (signalQ(2) and(not signalQ(1) or not signalQ(0) or not EN));
    --signalNext(1) <= (not signalQ(1) and signalQ(0) and EN) or (signalQ(1) and (not signalQ(0) or not EN));
    --signalNext(0) <= (not signalQ(0) and EN) or (signalQ(0) and not EN);
    
		  
	 generateSignalD: for i in 7 downto 0 generate
		signalD(i) <= (signalNext(i) and not(LOAD)) or (INPUT(i) and LOAD);
	 end generate;
	 
                    
    generateDFF: for i in 2 downto 0 generate
        dffInst: enARdFF_2
            port map (
                i_resetBar => RESETN,
                i_d => signalD(i),
                i_enable => '1', -- will always be on
                i_clock => CLK,
                o_q => signalQ(i)
            );
    end generate;
    
    EXPIRE <= not or_reduce(signalQ);
    OUTPUT <= signalQ;
end;
