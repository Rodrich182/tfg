library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;
use work.ISA_Config_Pkg.ALL;
use work.tb_rv32i_vectors_pkg.ALL;

entity tb_unit_alu_selfcheck is
end tb_unit_alu_selfcheck;

architecture Behavioral of tb_unit_alu_selfcheck is
    signal in1_s  : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal in2_s  : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal op_s   : std_logic_vector(ALUCTRL_SIZE - 1 downto 0);
    signal res_s  : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal zero_s : std_logic;
    signal lt_s   : std_logic;
    signal ltu_s  : std_logic;
begin
    DUT : entity work.ALU
        port map (
            in1  => in1_s,
            in2  => in2_s,
            op   => op_s,
            res  => res_s,
            zero => zero_s,
            lt   => lt_s,
            ltu  => ltu_s
        );

    stim_proc : process
    begin
        for i in ALU_CASES_C'range loop
            in1_s <= ALU_CASES_C(i).in1;
            in2_s <= ALU_CASES_C(i).in2;
            op_s  <= ALU_CASES_C(i).op;
            wait for 1 ns;

            assert res_s = ALU_CASES_C(i).exp_res
                report "ALU result mismatch in case " & integer'image(i)
                severity failure;

            assert zero_s = ALU_CASES_C(i).exp_zero
                report "ALU zero flag mismatch in case " & integer'image(i)
                severity failure;

            assert lt_s = ALU_CASES_C(i).exp_lt
                report "ALU lt flag mismatch in case " & integer'image(i)
                severity failure;

            assert ltu_s = ALU_CASES_C(i).exp_ltu
                report "ALU ltu flag mismatch in case " & integer'image(i)
                severity failure;
        end loop;

        report "TB PASSED: tb_unit_alu_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
