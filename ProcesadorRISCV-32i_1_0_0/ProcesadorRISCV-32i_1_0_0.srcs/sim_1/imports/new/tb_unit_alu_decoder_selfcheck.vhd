library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;
use work.ISA_Config_Pkg.ALL;
use work.tb_rv32i_vectors_pkg.ALL;

entity tb_unit_alu_decoder_selfcheck is
end tb_unit_alu_decoder_selfcheck;

architecture Behavioral of tb_unit_alu_decoder_selfcheck is
    signal alu_op_s   : std_logic_vector(ALUOP_SIZE - 1 downto 0);
    signal is_rtype_s : std_logic;
    signal funct3_s   : std_logic_vector(FUNCT3_SIZE - 1 downto 0);
    signal funct7_s   : std_logic_vector(FUNCT7_SIZE - 1 downto 0);
    signal alu_sel_s  : std_logic_vector(ALUCTRL_SIZE - 1 downto 0);
begin
    DUT : entity work.ALU_decod
        port map (
            ALU_OP  => alu_op_s,
            IsRType => is_rtype_s,
            funct3  => funct3_s,
            funct7  => funct7_s,
            ALU_Sel => alu_sel_s
        );

    stim_proc : process
    begin
        for i in ALU_DECODER_CASES_C'range loop
            alu_op_s   <= ALU_DECODER_CASES_C(i).alu_op;
            is_rtype_s <= ALU_DECODER_CASES_C(i).is_rtype;
            funct3_s   <= ALU_DECODER_CASES_C(i).funct3;
            funct7_s   <= ALU_DECODER_CASES_C(i).funct7;
            wait for 1 ns;

            assert alu_sel_s = ALU_DECODER_CASES_C(i).exp_sel
                report "ALU decoder mismatch in case " & integer'image(i)
                severity failure;
        end loop;

        report "TB PASSED: tb_unit_alu_decoder_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
