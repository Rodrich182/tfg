library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;

entity tb_unit_pc_resume_selfcheck is
end tb_unit_pc_resume_selfcheck;

architecture Behavioral of tb_unit_pc_resume_selfcheck is
    constant CLK_PERIOD : time := 10 ns;

    signal clk_s     : std_logic := '0';
    signal reset_s   : std_logic := '0';
    signal pcen_s    : std_logic := '0';
    signal pcsrc_s   : std_logic := '0';
    signal addrin_s  : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
    signal addrout_s : std_logic_vector(DATA_WIDTH - 1 downto 0);
begin
    DUT : entity work.PC_resume
        port map (
            clk     => clk_s,
            reset   => reset_s,
            PCEn    => pcen_s,
            PCSrc   => pcsrc_s,
            Addrin  => addrin_s,
            Addrout => addrout_s
        );

    clk_proc : process
    begin
        while true loop
            clk_s <= '0';
            wait for CLK_PERIOD / 2;
            clk_s <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    stim_proc : process
    begin
        reset_s <= '1';
        wait until rising_edge(clk_s);
        reset_s <= '0';
        wait for 1 ns;
        assert addrout_s = x"00000000"
            report "PC reset value mismatch"
            severity failure;

        pcen_s <= '0';
        wait until rising_edge(clk_s);
        wait for 1 ns;
        assert addrout_s = x"00000000"
            report "PC must hold when PCEn=0"
            severity failure;

        pcen_s  <= '1';
        pcsrc_s <= '0';
        wait until rising_edge(clk_s);
        wait for 1 ns;
        assert addrout_s = x"00000004"
            report "PC increment 1 mismatch"
            severity failure;

        wait until rising_edge(clk_s);
        wait for 1 ns;
        assert addrout_s = x"00000008"
            report "PC increment 2 mismatch"
            severity failure;

        pcsrc_s  <= '1';
        addrin_s <= x"00000040";
        wait until rising_edge(clk_s);
        wait for 1 ns;
        assert addrout_s = x"00000040"
            report "PC load mismatch"
            severity failure;

        pcen_s <= '0';
        wait until rising_edge(clk_s);
        wait for 1 ns;
        assert addrout_s = x"00000040"
            report "PC must hold loaded address"
            severity failure;

        report "TB PASSED: tb_unit_pc_resume_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
