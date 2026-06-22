library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;

entity tb_unit_register_bank_selfcheck is
end tb_unit_register_bank_selfcheck;

architecture Behavioral of tb_unit_register_bank_selfcheck is
    constant CLK_PERIOD : time := 10 ns;

    signal clk_s : std_logic := '0';
    signal rst_s : std_logic := '0';
    signal a1_s  : std_logic_vector(ADDR_LENGTH - 1 downto 0) := (others => '0');
    signal a2_s  : std_logic_vector(ADDR_LENGTH - 1 downto 0) := (others => '0');
    signal a3_s  : std_logic_vector(ADDR_LENGTH - 1 downto 0) := (others => '0');
    signal wd3_s : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
    signal we3_s : std_logic := '0';
    signal rd1_s : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal rd2_s : std_logic_vector(DATA_WIDTH - 1 downto 0);
begin
    DUT : entity work.Banco_Registros
        port map (
            clk => clk_s,
            rst => rst_s,
            a1  => a1_s,
            a2  => a2_s,
            a3  => a3_s,
            wd3 => wd3_s,
            we3 => we3_s,
            rd1 => rd1_s,
            rd2 => rd2_s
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
        rst_s <= '1';
        wait until rising_edge(clk_s);
        wait until rising_edge(clk_s);
        rst_s <= '0';

        a1_s <= std_logic_vector(to_unsigned(0, ADDR_LENGTH));
        a2_s <= std_logic_vector(to_unsigned(0, ADDR_LENGTH));
        wait for 1 ns;
        assert rd1_s = x"00000000" and rd2_s = x"00000000"
            report "x0 must read as zero after reset"
            severity failure;

        a3_s  <= std_logic_vector(to_unsigned(1, ADDR_LENGTH));
        wd3_s <= x"12345678";
        we3_s <= '1';
        wait until rising_edge(clk_s);
        we3_s <= '0';

        a1_s <= std_logic_vector(to_unsigned(1, ADDR_LENGTH));
        wait for 1 ns;
        assert rd1_s = x"12345678"
            report "x1 write/readback mismatch"
            severity failure;

        a3_s  <= std_logic_vector(to_unsigned(2, ADDR_LENGTH));
        wd3_s <= x"89ABCDEF";
        we3_s <= '1';
        wait until rising_edge(clk_s);
        we3_s <= '0';

        a2_s <= std_logic_vector(to_unsigned(2, ADDR_LENGTH));
        wait for 1 ns;
        assert rd2_s = x"89ABCDEF"
            report "x2 write/readback mismatch"
            severity failure;

        a3_s  <= std_logic_vector(to_unsigned(0, ADDR_LENGTH));
        wd3_s <= x"FFFFFFFF";
        we3_s <= '1';
        wait until rising_edge(clk_s);
        we3_s <= '0';
        a1_s <= std_logic_vector(to_unsigned(0, ADDR_LENGTH));
        wait for 1 ns;
        assert rd1_s = x"00000000"
            report "x0 must remain hard-wired to zero"
            severity failure;

        rst_s <= '1';
        wait until rising_edge(clk_s);
        rst_s <= '0';
        a1_s <= std_logic_vector(to_unsigned(1, ADDR_LENGTH));
        a2_s <= std_logic_vector(to_unsigned(2, ADDR_LENGTH));
        wait for 1 ns;
        assert rd1_s = x"00000000" and rd2_s = x"00000000"
            report "Register bank reset did not clear state"
            severity failure;

        report "TB PASSED: tb_unit_register_bank_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
