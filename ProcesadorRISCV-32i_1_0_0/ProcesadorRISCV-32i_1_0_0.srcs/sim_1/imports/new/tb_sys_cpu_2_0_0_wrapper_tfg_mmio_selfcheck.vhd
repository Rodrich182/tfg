library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;

entity tb_sys_cpu_2_0_0_wrapper_tfg_mmio_selfcheck is
end tb_sys_cpu_2_0_0_wrapper_tfg_mmio_selfcheck;

architecture Behavioral of tb_sys_cpu_2_0_0_wrapper_tfg_mmio_selfcheck is
    constant CLK_PERIOD        : time := 10 ns;
    constant WAIT_STAGE_CYCLES : natural := 200000;

    signal clk_s    : std_logic := '0';
    signal ck_rst_s : std_logic := '1';
    signal btn_s    : std_logic_vector(3 downto 0) := "1010";
    signal led_s    : std_logic_vector(3 downto 0);

    procedure wait_cycles(signal clk_i : in std_logic; constant n : natural) is
    begin
        for i in 1 to n loop
            wait until rising_edge(clk_i);
        end loop;
    end procedure;

    procedure wait_for_led(
        signal clk_i        : in std_logic;
        signal led_i        : in std_logic_vector(3 downto 0);
        constant expected   : std_logic_vector(3 downto 0);
        constant max_cycles : natural;
        constant label_s    : string
    ) is
    begin
        for i in 0 to max_cycles loop
            if led_i = expected then
                return;
            end if;
            wait until rising_edge(clk_i);
        end loop;

        assert false
            report "Timeout waiting for LED pattern at " & label_s
            severity failure;
    end procedure;
begin
    DUT : entity work.cpu_2_0_0_wrapper
        port map (
            sys_clock => clk_s,
            btn       => btn_s,
            ck_rst    => ck_rst_s,
            led       => led_s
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
        report "TFG MMIO TB: active-low reset, buttons fixed to 1010" severity note;

        ck_rst_s <= '0';
        wait_cycles(clk_s, 12);
        ck_rst_s <= '1';

        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "write LEDs = 1");
        wait_for_led(clk_s, led_s, "0010", WAIT_STAGE_CYCLES, "write LEDs = 2");
        wait_for_led(clk_s, led_s, "0100", WAIT_STAGE_CYCLES, "write LEDs = 4");
        wait_for_led(clk_s, led_s, "1000", WAIT_STAGE_CYCLES, "write LEDs = 8");
        wait_for_led(clk_s, led_s, "1010", WAIT_STAGE_CYCLES, "read buttons and write LEDs = buttons");

        wait_cycles(clk_s, 20);
        assert led_s = "1010"
            report "Final LED value should mirror button input 1010"
            severity failure;

        report "TB PASSED: tb_sys_cpu_2_0_0_wrapper_tfg_mmio_selfcheck" severity note;
        finish;
    end process;

    watchdog_proc : process
    begin
        wait for 20 ms;
        assert false
            report "Global simulation timeout in tb_sys_cpu_2_0_0_wrapper_tfg_mmio_selfcheck"
            severity failure;
        wait;
    end process;
end Behavioral;
