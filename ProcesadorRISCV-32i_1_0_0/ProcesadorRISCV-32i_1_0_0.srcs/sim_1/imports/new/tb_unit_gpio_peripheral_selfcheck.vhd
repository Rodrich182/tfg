library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;

entity tb_unit_gpio_peripheral_selfcheck is
end tb_unit_gpio_peripheral_selfcheck;

architecture Behavioral of tb_unit_gpio_peripheral_selfcheck is
    constant CLK_PERIOD : time := 10 ns;

    signal clk_s       : std_logic := '0';
    signal rst_s       : std_logic := '0';
    signal led_we_s    : std_logic := '0';
    signal wdata_s     : std_logic_vector(31 downto 0) := (others => '0');
    signal btn_s       : std_logic_vector(3 downto 0) := "1010";
    signal led_s       : std_logic_vector(3 downto 0);
    signal btn_rdata_s : std_logic_vector(31 downto 0);
begin
    DUT : entity work.GPIO_Peripheral
        port map (
            clk_i       => clk_s,
            rst_i       => rst_s,
            led_we_i    => led_we_s,
            wdata_i     => wdata_s,
            btn_i       => btn_s,
            led_o       => led_s,
            btn_rdata_o => btn_rdata_s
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
        rst_s <= '0';
        wait for 1 ns;
        assert led_s = "0000"
            report "GPIO reset LED mismatch"
            severity failure;
        wait until rising_edge(clk_s);
        wait until rising_edge(clk_s);
        wait for 1 ns;
        assert btn_rdata_s(3 downto 0) = btn_s
            report "GPIO button readback mismatch"
            severity failure;

        wdata_s  <= x"0000000D";
        led_we_s <= '1';
        wait until rising_edge(clk_s);
        led_we_s <= '0';
        wait for 1 ns;
        assert led_s = "1101"
            report "GPIO LED output mismatch"
            severity failure;

        rst_s <= '1';
        wait until rising_edge(clk_s);
        rst_s <= '0';
        wait for 1 ns;
        assert led_s = "0000"
            report "GPIO reset after write mismatch"
            severity failure;

        report "TB PASSED: tb_unit_gpio_peripheral_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
