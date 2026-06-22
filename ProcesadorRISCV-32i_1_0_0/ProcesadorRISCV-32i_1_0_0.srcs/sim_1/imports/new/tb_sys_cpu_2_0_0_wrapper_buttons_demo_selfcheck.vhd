library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;

entity tb_sys_cpu_2_0_0_wrapper_buttons_demo_selfcheck is
end tb_sys_cpu_2_0_0_wrapper_buttons_demo_selfcheck;

architecture Behavioral of tb_sys_cpu_2_0_0_wrapper_buttons_demo_selfcheck is
    constant CLK_PERIOD            : time := 10 ns;
    constant WAIT_STAGE_CYCLES     : natural := 3000000;
    constant WAIT_ANIMATION_CYCLES : natural := 8000000;
    constant BUTTON_HIGH_CYCLES    : natural := 1200000;
    constant BUTTON_GAP_CYCLES     : natural := 100000;

    signal clk_s    : std_logic := '0';
    signal ck_rst_s : std_logic := '1';
    signal btn_s    : std_logic_vector(3 downto 0) := (others => '0');
    signal led_s    : std_logic_vector(3 downto 0);

    procedure wait_cycles(signal clk_i : in std_logic; constant n : natural) is
    begin
        for i in 1 to n loop
            wait until rising_edge(clk_i);
        end loop;
    end procedure;

    procedure pulse_button(
        signal clk_i  : in std_logic;
        signal btn_io : inout std_logic_vector(3 downto 0);
        constant idx  : natural;
        constant high_cycles : natural;
        constant gap_cycles  : natural
    ) is
    begin
        btn_io(idx) <= '1';
        wait_cycles(clk_i, high_cycles);
        btn_io(idx) <= '0';
        wait_cycles(clk_i, gap_cycles);
    end procedure;

    procedure wait_for_led(
        signal clk_i       : in std_logic;
        signal led_i       : in std_logic_vector(3 downto 0);
        constant expected  : std_logic_vector(3 downto 0);
        constant max_cycles: natural;
        constant label_s   : string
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
        report "Buttons demo TB: active-low reset" severity note;
        ck_rst_s <= '0';
        btn_s    <= (others => '0');
        wait_cycles(clk_s, 12);
        ck_rst_s <= '1';
        wait_cycles(clk_s, 4);

        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "initial FIB");

        pulse_button(clk_s, btn_s, 2, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "1111", WAIT_STAGE_CYCLES, "ALL_ON");

        pulse_button(clk_s, btn_s, 2, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0000", WAIT_STAGE_CYCLES, "COUNTER init");

        pulse_button(clk_s, btn_s, 1, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "COUNTER = 1");

        pulse_button(clk_s, btn_s, 1, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0010", WAIT_STAGE_CYCLES, "COUNTER = 2");

        pulse_button(clk_s, btn_s, 3, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "1111", WAIT_STAGE_CYCLES, "back to ALL_ON");

        pulse_button(clk_s, btn_s, 3, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "back to FIB");

        pulse_button(clk_s, btn_s, 3, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "ANIMATION pattern 1");
        wait_for_led(clk_s, led_s, "0010", WAIT_ANIMATION_CYCLES, "ANIMATION pattern 2");

        pulse_button(clk_s, btn_s, 2, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "wrap to FIB");

        report "TB PASSED: tb_sys_cpu_2_0_0_wrapper_buttons_demo_selfcheck" severity note;
        finish;
    end process;

    watchdog_proc : process
    begin
        wait for 300 ms;
        assert false
            report "Global simulation timeout in tb_sys_cpu_2_0_0_wrapper_buttons_demo_selfcheck"
            severity failure;
        wait;
    end process;
end Behavioral;
