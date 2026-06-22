library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;

entity tb_unit_data_memory_bd_selfcheck is
end tb_unit_data_memory_bd_selfcheck;

architecture Behavioral of tb_unit_data_memory_bd_selfcheck is
    constant CLK_PERIOD : time := 10 ns;

    signal clk_s     : std_logic := '0';
    signal we_s      : std_logic := '0';
    signal funct3_s  : std_logic_vector(2 downto 0) := (others => '0');
    signal result_s  : std_logic_vector(31 downto 0);
    signal addr_s    : std_logic_vector(31 downto 0) := (others => '0');
    signal data_in_s : std_logic_vector(31 downto 0) := (others => '0');
begin
    DUT : entity work.Data_memory_bd
        port map (
            clk     => clk_s,
            we      => we_s,
            funct3  => funct3_s,
            Result  => result_s,
            addr    => addr_s,
            data_in => data_in_s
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
        addr_s    <= x"00000000";
        data_in_s <= x"12345678";
        funct3_s  <= "010";
        we_s      <= '1';
        wait until rising_edge(clk_s);
        we_s <= '0';
        wait for 1 ns;
        assert result_s = x"12345678"
            report "SW/LW word mismatch"
            severity failure;

        addr_s    <= x"00000001";
        data_in_s <= x"000000AA";
        funct3_s  <= "000";
        we_s      <= '1';
        wait until rising_edge(clk_s);
        we_s <= '0';
        addr_s <= x"00000000";
        wait for 1 ns;
        assert result_s = x"1234AA78"
            report "SB byte-lane update mismatch"
            severity failure;

        addr_s    <= x"00000002";
        data_in_s <= x"0000BEEF";
        funct3_s  <= "001";
        we_s      <= '1';
        wait until rising_edge(clk_s);
        we_s <= '0';
        addr_s <= x"00000000";
        wait for 1 ns;
        assert result_s = x"BEEFAA78"
            report "SH halfword update mismatch"
            severity failure;

        addr_s    <= x"00000004";
        data_in_s <= x"89ABCDEF";
        funct3_s  <= "010";
        we_s      <= '1';
        wait until rising_edge(clk_s);
        we_s <= '0';
        wait for 1 ns;
        assert result_s = x"89ABCDEF"
            report "Second SW/LW word mismatch"
            severity failure;

        report "TB PASSED: tb_unit_data_memory_bd_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
