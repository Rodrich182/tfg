library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;

entity tb_unit_mmio_address_decoder_selfcheck is
end tb_unit_mmio_address_decoder_selfcheck;

architecture Behavioral of tb_unit_mmio_address_decoder_selfcheck is
    signal addr_s      : std_logic_vector(31 downto 0) := (others => '0');
    signal memwrite_s  : std_logic := '0';
    signal ram_rdata_s : std_logic_vector(31 downto 0) := x"AAAAAAAA";
    signal btn_rdata_s : std_logic_vector(31 downto 0) := x"CCCCCCCC";
    signal ram_we_s    : std_logic;
    signal led_we_s    : std_logic;
    signal ram_sel_s   : std_logic;
    signal led_sel_s   : std_logic;
    signal btn_sel_s   : std_logic;
    signal rdata_s     : std_logic_vector(31 downto 0);
begin
    DUT : entity work.MMIO_Address_Decoder
        port map (
            addr_i      => addr_s,
            memwrite_i  => memwrite_s,
            ram_rdata_i => ram_rdata_s,
            btn_rdata_i => btn_rdata_s,
            ram_we_o    => ram_we_s,
            led_we_o    => led_we_s,
            ram_sel_o   => ram_sel_s,
            led_sel_o   => led_sel_s,
            btn_sel_o   => btn_sel_s,
            rdata_o     => rdata_s
        );

    stim_proc : process
    begin
        addr_s     <= x"00000020";
        memwrite_s <= '1';
        wait for 1 ns;
        assert ram_sel_s = '1' and ram_we_s = '1'
            report "RAM selection/write enable mismatch"
            severity failure;
        assert led_sel_s = '0' and btn_sel_s = '0' and led_we_s = '0'
            report "Unexpected MMIO selection on RAM access"
            severity failure;
        assert rdata_s = ram_rdata_s
            report "RAM read mux mismatch"
            severity failure;

        addr_s     <= x"00001000";
        memwrite_s <= '1';
        wait for 1 ns;
        assert led_sel_s = '1' and led_we_s = '1'
            report "LED selection/write enable mismatch"
            severity failure;
        assert ram_sel_s = '0' and btn_sel_s = '0' and ram_we_s = '0'
            report "Unexpected decoder state on LED access"
            severity failure;
        assert rdata_s = x"00000000"
            report "LED address read must return zero"
            severity failure;

        addr_s     <= x"00001004";
        memwrite_s <= '0';
        wait for 1 ns;
        assert btn_sel_s = '1'
            report "Button selection mismatch"
            severity failure;
        assert ram_sel_s = '0' and led_sel_s = '0' and ram_we_s = '0' and led_we_s = '0'
            report "Unexpected decoder state on button access"
            severity failure;
        assert rdata_s = btn_rdata_s
            report "Button read mux mismatch"
            severity failure;

        addr_s <= x"00002000";
        wait for 1 ns;
        assert ram_sel_s = '0' and led_sel_s = '0' and btn_sel_s = '0'
            report "Out-of-range address must not select any target"
            severity failure;
        assert rdata_s = x"00000000"
            report "Out-of-range address must return zero"
            severity failure;

        report "TB PASSED: tb_unit_mmio_address_decoder_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
