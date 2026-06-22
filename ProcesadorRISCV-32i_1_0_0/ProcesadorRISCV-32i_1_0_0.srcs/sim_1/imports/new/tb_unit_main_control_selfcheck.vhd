library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;
use work.ISA_Config_Pkg.ALL;
use work.tb_rv32i_vectors_pkg.ALL;

entity tb_unit_main_control_selfcheck is
end tb_unit_main_control_selfcheck;

architecture Behavioral of tb_unit_main_control_selfcheck is
    signal inst_s       : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal branch_s     : std_logic;
    signal jump_s       : std_logic;
    signal jumpreg_s    : std_logic;
    signal halt_s       : std_logic;
    signal memread_s    : std_logic;
    signal resultsrc_s  : std_logic_vector(RESULTSRC_SIZE - 1 downto 0);
    signal memwrite_s   : std_logic;
    signal alusrc_s     : std_logic;
    signal srcasel_s    : std_logic_vector(SRCASEL_SIZE - 1 downto 0);
    signal regwrite_s   : std_logic;
    signal aluop_s      : std_logic_vector(ALUOP_SIZE - 1 downto 0);
    signal brneg_s      : std_logic;
    signal isrtype_s    : std_logic;
    signal immsrc_s     : std_logic_vector(ImmSrc_size - 1 downto 0);
begin
    DUT : entity work.Main_Control
        port map (
            inst       => inst_s,
            Branch     => branch_s,
            Jump       => jump_s,
            JumpReg    => jumpreg_s,
            Halt       => halt_s,
            MemRead    => memread_s,
            resultSrc  => resultsrc_s,
            MemWrite   => memwrite_s,
            ALUSrc     => alusrc_s,
            SrcASelect => srcasel_s,
            RegWrite   => regwrite_s,
            AluOp      => aluop_s,
            br_neg     => brneg_s,
            IsRType    => isrtype_s,
            ImmSrc     => immsrc_s
        );

    stim_proc : process
    begin
        for i in MAIN_CONTROL_CASES_C'range loop
            inst_s <= MAIN_CONTROL_CASES_C(i).inst;
            wait for 1 ns;

            assert branch_s = MAIN_CONTROL_CASES_C(i).exp_branch
                report "Main_Control Branch mismatch in case " & integer'image(i)
                severity failure;
            assert jump_s = MAIN_CONTROL_CASES_C(i).exp_jump
                report "Main_Control Jump mismatch in case " & integer'image(i)
                severity failure;
            assert jumpreg_s = MAIN_CONTROL_CASES_C(i).exp_jumpreg
                report "Main_Control JumpReg mismatch in case " & integer'image(i)
                severity failure;
            assert halt_s = MAIN_CONTROL_CASES_C(i).exp_halt
                report "Main_Control Halt mismatch in case " & integer'image(i)
                severity failure;
            assert memread_s = MAIN_CONTROL_CASES_C(i).exp_memread
                report "Main_Control MemRead mismatch in case " & integer'image(i)
                severity failure;
            assert resultsrc_s = MAIN_CONTROL_CASES_C(i).exp_resultsrc
                report "Main_Control resultSrc mismatch in case " & integer'image(i)
                severity failure;
            assert memwrite_s = MAIN_CONTROL_CASES_C(i).exp_memwrite
                report "Main_Control MemWrite mismatch in case " & integer'image(i)
                severity failure;
            assert alusrc_s = MAIN_CONTROL_CASES_C(i).exp_alusrc
                report "Main_Control ALUSrc mismatch in case " & integer'image(i)
                severity failure;
            assert srcasel_s = MAIN_CONTROL_CASES_C(i).exp_srcasel
                report "Main_Control SrcASelect mismatch in case " & integer'image(i)
                severity failure;
            assert regwrite_s = MAIN_CONTROL_CASES_C(i).exp_regwrite
                report "Main_Control RegWrite mismatch in case " & integer'image(i)
                severity failure;
            assert aluop_s = MAIN_CONTROL_CASES_C(i).exp_aluop
                report "Main_Control AluOp mismatch in case " & integer'image(i)
                severity failure;
            assert brneg_s = MAIN_CONTROL_CASES_C(i).exp_brneg
                report "Main_Control br_neg mismatch in case " & integer'image(i)
                severity failure;
            assert isrtype_s = MAIN_CONTROL_CASES_C(i).exp_isrtype
                report "Main_Control IsRType mismatch in case " & integer'image(i)
                severity failure;
            assert immsrc_s = MAIN_CONTROL_CASES_C(i).exp_immsrc
                report "Main_Control ImmSrc mismatch in case " & integer'image(i)
                severity failure;
        end loop;

        report "TB PASSED: tb_unit_main_control_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
