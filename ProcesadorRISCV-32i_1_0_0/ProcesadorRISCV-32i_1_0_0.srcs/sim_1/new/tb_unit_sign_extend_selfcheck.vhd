library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;
use work.tb_rv32i_vectors_pkg.ALL;

entity tb_unit_sign_extend_selfcheck is
end tb_unit_sign_extend_selfcheck;

architecture Behavioral of tb_unit_sign_extend_selfcheck is
    signal inst_s      : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal immsrc_s    : std_logic_vector(ImmSrc_size - 1 downto 0);
    signal immediate_s : std_logic_vector(DATA_WIDTH - 1 downto 0);
begin
    DUT : entity work.sign_extend_Order
        port map (
            inst      => inst_s,
            ImmSrc    => immsrc_s,
            immediate => immediate_s
        );

    stim_proc : process
    begin
        for i in SIGNEXT_CASES_C'range loop
            inst_s   <= SIGNEXT_CASES_C(i).inst;
            immsrc_s <= SIGNEXT_CASES_C(i).immsrc;
            wait for 1 ns;

            assert immediate_s = SIGNEXT_CASES_C(i).exp_imm
                report "sign_extend mismatch in case " & integer'image(i)
                severity failure;
        end loop;

        report "TB PASSED: tb_unit_sign_extend_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
