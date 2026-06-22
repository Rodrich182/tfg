library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;

entity sim_buttons_demo is
end sim_buttons_demo;

architecture Behavioral of sim_buttons_demo is
    constant CLK_PERIOD              : time := 10 ns; -- 100 MHz
    constant WAIT_STAGE_CYCLES       : natural := 3000000;
    constant WAIT_ANIMATION_CYCLES   : natural := 8000000;
    constant BUTTON_HIGH_CYCLES      : natural := 1200000;
    constant BUTTON_GAP_CYCLES       : natural := 100000;

    signal clk_s            : std_logic := '0';
    signal rst_s            : std_logic := '0';
    signal btn_s            : std_logic_vector(3 downto 0) := (others => '0');
    signal led_s            : std_logic_vector(3 downto 0);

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
        constant high_cycles : natural := 8;
        constant gap_cycles  : natural := 8
    ) is
    begin
        btn_io(idx) <= '1';
        wait_cycles(clk_i, high_cycles);
        btn_io(idx) <= '0';
        wait_cycles(clk_i, gap_cycles);
    end procedure;

    procedure wait_for_led(
        signal clk_i     : in std_logic;
        signal led_i     : in std_logic_vector(3 downto 0);
        constant expected : std_logic_vector(3 downto 0);
        constant max_cycles : natural;
        constant label_s : string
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

    function has_unknown(vec : std_logic_vector) return boolean is
    begin
        for i in vec'range loop
            if vec(i) /= '0' and vec(i) /= '1' then
                return true;
            end if;
        end loop;
        return false;
    end function;
begin
    DUT : entity work.cpu_2_0_0_wrapper
        port map (
            CLK100MHZ => clk_s,
            btn       => btn_s,
            ck_rst    => rst_s,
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

    trace_proc : process(clk_s)
        variable last_led_v : std_logic_vector(3 downto 0) := (others => 'U');
    begin
        if rising_edge(clk_s) then
            if led_s /= last_led_v and not has_unknown(led_s) then
                report "TRACE led=" & integer'image(to_integer(unsigned(led_s))) severity note;
                last_led_v := led_s;
            end if;
        end if;
    end process;

    stim_proc : process
    begin
        report "TB: reset" severity note;
        rst_s <= '1';
        btn_s <= (others => '0');
        wait_cycles(clk_s, 12);

        rst_s <= '0';
        wait_cycles(clk_s, 4);

        report "TB: initial FIB stage, expected LED=1" severity note;
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "initial FIB");

        report "TB: BTN[2] -> ALL_ON" severity note;
        pulse_button(clk_s, btn_s, 2, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "1111", WAIT_STAGE_CYCLES, "ALL_ON");

        report "TB: BTN[2] -> COUNTER" severity note;
        pulse_button(clk_s, btn_s, 2, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0000", WAIT_STAGE_CYCLES, "COUNTER init");

        report "TB: BTN[1] increments counter to 1" severity note;
        pulse_button(clk_s, btn_s, 1, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "COUNTER = 1");

        report "TB: BTN[1] increments counter to 2" severity note;
        pulse_button(clk_s, btn_s, 1, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0010", WAIT_STAGE_CYCLES, "COUNTER = 2");

        report "TB: BTN[3] -> ALL_ON" severity note;
        pulse_button(clk_s, btn_s, 3, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "1111", WAIT_STAGE_CYCLES, "back to ALL_ON");

        report "TB: BTN[3] -> FIB" severity note;
        pulse_button(clk_s, btn_s, 3, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "back to FIB");

        report "TB: BTN[3] -> ANIMATION" severity note;
        pulse_button(clk_s, btn_s, 3, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "ANIMATION pattern 1");
        wait_for_led(clk_s, led_s, "0010", WAIT_ANIMATION_CYCLES, "ANIMATION pattern 2");

        report "TB: BTN[2] from ANIMATION wraps to FIB" severity note;
        pulse_button(clk_s, btn_s, 2, high_cycles => BUTTON_HIGH_CYCLES, gap_cycles => BUTTON_GAP_CYCLES);
        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "wrap to FIB");

        assert not has_unknown(led_s)
            report "LED bus has unknown values"
            severity failure;

        report "TB PASSED: button-driven four-stage demo completed" severity note;
        finish;
    end process;

    watchdog_proc : process
    begin
        wait for 300 ms;
        assert false
            report "Global simulation timeout in sim_buttons_demo"
            severity failure;
        wait;
    end process;
end Behavioral;
