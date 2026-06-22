library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;

entity tb_sys_cpu_2_0_0_wrapper_wave is
end tb_sys_cpu_2_0_0_wrapper_wave;

architecture Behavioral of tb_sys_cpu_2_0_0_wrapper_wave is
    constant CLK_PERIOD         : time := 10 ns;
    constant BUTTON_HIGH_CYCLES : natural := 1200000;
    constant BUTTON_GAP_CYCLES  : natural := 100000;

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
        report "System wave TB: asserting active-low top reset" severity note;
        ck_rst_s <= '0';
        wait_cycles(clk_s, 12);
        ck_rst_s <= '1';

        report "System wave TB: button walkthrough on wrapper" severity note;
        wait_cycles(clk_s, 200000);
        pulse_button(clk_s, btn_s, 2, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        pulse_button(clk_s, btn_s, 2, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        pulse_button(clk_s, btn_s, 1, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);
        pulse_button(clk_s, btn_s, 3, BUTTON_HIGH_CYCLES, BUTTON_GAP_CYCLES);

        wait for 20 ms;
        report "System wave TB finished: inspect wrapper, LED evolution and internal wrapped hierarchy" severity note;
        finish;
    end process;
end Behavioral;
