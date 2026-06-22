library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.tb_rv32i_vectors_pkg.ALL;
library std;
use std.env.all;

entity tb_sys_cpu_2_0_0_wrapper_instr_selfcheck is
end tb_sys_cpu_2_0_0_wrapper_instr_selfcheck;

architecture Behavioral of tb_sys_cpu_2_0_0_wrapper_instr_selfcheck is
    constant CLK_PERIOD        : time := 10 ns;
    constant WAIT_STAGE_CYCLES : natural := 2000000;

    signal clk_s       : std_logic := '0';
    signal ck_rst_s    : std_logic := '1';
    signal btn_s       : std_logic_vector(3 downto 0) := (others => '0');
    signal led_s       : std_logic_vector(3 downto 0);
    signal checked_s   : std_logic_vector(CPU_TRACE_CASE_COUNT_C - 1 downto 0) :=
        (others => '0');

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
            report "Timeout waiting for LED checkpoint at " & label_s
            severity failure;
    end procedure;

    function trace_index(pc : std_logic_vector(31 downto 0)) return integer is
    begin
        for i in CPU_TRACE_CASES_C'range loop
            if CPU_TRACE_CASES_C(i).pc = pc then
                return i;
            end if;
        end loop;
        return -1;
    end function;

    function all_trace_cases_checked(value : std_logic_vector) return boolean is
    begin
        for i in value'range loop
            if value(i) /= '1' then
                return false;
            end if;
        end loop;
        return true;
    end function;
begin
    DUT : entity work.cpu_2_0_0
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

    trace_monitor_proc : process
        alias cpu_clk_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.clk_0_0_1 : std_logic >>;
        alias pc_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_pc_o_0 : std_logic_vector(31 downto 0) >>;
        alias inst_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0.dist_mem_gen_0_spo : std_logic_vector(31 downto 0) >>;
        alias rs1_addr_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.rs1_addr_i_0_1 : std_logic_vector(4 downto 0) >>;
        alias rs2_addr_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.rs2_addr_i_0_1 : std_logic_vector(4 downto 0) >>;
        alias rd_addr_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_rd_addr_o_0 : std_logic_vector(4 downto 0) >>;
        alias imm_ext_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_imm_ext_o_0 : std_logic_vector(31 downto 0) >>;
        alias alu_control_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_ALUControl_0 : std_logic_vector(3 downto 0) >>;
        alias alu_src_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.ALUSrc_0_1 : std_logic >>;
        alias src_a_select_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_SrcASelect_0 : std_logic_vector(1 downto 0) >>;
        alias result_src_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_resultSrc_0 : std_logic_vector(1 downto 0) >>;
        alias reg_write_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_RegWrite_0 : std_logic >>;
        alias mem_write_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_MemWrite_0 : std_logic >>;
        alias mem_funct3_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UC_2_0_0_0_mem_funct3_o_0 : std_logic_vector(2 downto 0) >>;
        alias alu_result_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0_alu_res_o_0 : std_logic_vector(31 downto 0) >>;
        alias store_data_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.NLW_UPG_2_0_0_0_store_data_dbg_o_0_UNCONNECTED : std_logic_vector(31 downto 0) >>;
        alias zero_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0_zero_o_0 : std_logic >>;
        alias lt_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0_lt_o_0 : std_logic >>;
        alias ltu_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0_ltu_o_0 : std_logic >>;
        alias rd1_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0.UPG_Memory_Interface_0.U0.rd1_s : std_logic_vector(31 downto 0) >>;
        alias rd2_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0.UPG_Memory_Interface_0.U0.rd2_s : std_logic_vector(31 downto 0) >>;
        alias alu_in1_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0.UPG_Memory_Interface_0.U0.alu_in1_s : std_logic_vector(31 downto 0) >>;
        alias alu_in2_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0.UPG_Memory_Interface_0.U0.alu_in2_s : std_logic_vector(31 downto 0) >>;
        alias writeback_dbg is
            << signal .tb_sys_cpu_2_0_0_wrapper_instr_selfcheck.DUT.UPG_2_0_0_0.UPG_Memory_Interface_0.U0.wb_data_s : std_logic_vector(31 downto 0) >>;
        variable index_v : integer;
    begin
        wait until falling_edge(cpu_clk_dbg);

        if ck_rst_s = '1' then
            index_v := trace_index(pc_dbg);

            if index_v >= 0 and checked_s(index_v) = '0' then
                assert inst_dbg = CPU_TRACE_CASES_C(index_v).inst
                    report CPU_TRACE_CASES_C(index_v).name & " instruction mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert rs1_addr_dbg = CPU_TRACE_CASES_C(index_v).rs1_addr
                    report CPU_TRACE_CASES_C(index_v).name & " rs1 address mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert rs2_addr_dbg = CPU_TRACE_CASES_C(index_v).rs2_addr
                    report CPU_TRACE_CASES_C(index_v).name & " rs2 address mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert rd_addr_dbg = CPU_TRACE_CASES_C(index_v).rd_addr
                    report CPU_TRACE_CASES_C(index_v).name & " rd address mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert imm_ext_dbg = CPU_TRACE_CASES_C(index_v).imm_ext
                    report CPU_TRACE_CASES_C(index_v).name & " immediate mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert alu_control_dbg = CPU_TRACE_CASES_C(index_v).alu_control
                    report CPU_TRACE_CASES_C(index_v).name & " ALU control mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert alu_src_dbg = CPU_TRACE_CASES_C(index_v).alu_src
                    report CPU_TRACE_CASES_C(index_v).name & " ALU source mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert src_a_select_dbg = CPU_TRACE_CASES_C(index_v).src_a_select
                    report CPU_TRACE_CASES_C(index_v).name & " source A select mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert result_src_dbg = CPU_TRACE_CASES_C(index_v).result_src
                    report CPU_TRACE_CASES_C(index_v).name & " result source mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert reg_write_dbg = CPU_TRACE_CASES_C(index_v).reg_write
                    report CPU_TRACE_CASES_C(index_v).name & " RegWrite mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert mem_write_dbg = CPU_TRACE_CASES_C(index_v).mem_write
                    report CPU_TRACE_CASES_C(index_v).name & " MemWrite mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert mem_funct3_dbg = CPU_TRACE_CASES_C(index_v).mem_funct3
                    report CPU_TRACE_CASES_C(index_v).name & " memory funct3 mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert rd1_dbg = CPU_TRACE_CASES_C(index_v).rd1
                    report CPU_TRACE_CASES_C(index_v).name & " rs1 data mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert rd2_dbg = CPU_TRACE_CASES_C(index_v).rd2
                    report CPU_TRACE_CASES_C(index_v).name & " rs2 data mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert alu_in1_dbg = CPU_TRACE_CASES_C(index_v).alu_in1
                    report CPU_TRACE_CASES_C(index_v).name & " ALU input 1 mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert alu_in2_dbg = CPU_TRACE_CASES_C(index_v).alu_in2
                    report CPU_TRACE_CASES_C(index_v).name & " ALU input 2 mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert alu_result_dbg = CPU_TRACE_CASES_C(index_v).alu_result
                    report CPU_TRACE_CASES_C(index_v).name & " ALU result mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert writeback_dbg = CPU_TRACE_CASES_C(index_v).writeback
                    report CPU_TRACE_CASES_C(index_v).name & " writeback mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert store_data_dbg = CPU_TRACE_CASES_C(index_v).store_data
                    report CPU_TRACE_CASES_C(index_v).name & " store data mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert zero_dbg = CPU_TRACE_CASES_C(index_v).zero
                    report CPU_TRACE_CASES_C(index_v).name & " zero flag mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert lt_dbg = CPU_TRACE_CASES_C(index_v).lt
                    report CPU_TRACE_CASES_C(index_v).name & " signed less-than flag mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;
                assert ltu_dbg = CPU_TRACE_CASES_C(index_v).ltu
                    report CPU_TRACE_CASES_C(index_v).name & " unsigned less-than flag mismatch at PC " &
                           to_hstring(pc_dbg)
                    severity failure;

                checked_s(index_v) <= '1';
            end if;
        end if;
    end process;

    stim_proc : process
    begin
        report "Instruction selfcheck TB: active-low reset" severity note;
        ck_rst_s <= '0';
        wait_cycles(clk_s, 12);
        ck_rst_s <= '1';

        wait_for_led(clk_s, led_s, "0001", WAIT_STAGE_CYCLES, "group 1 pass");
        wait_for_led(clk_s, led_s, "0010", WAIT_STAGE_CYCLES, "group 2 pass");
        wait_for_led(clk_s, led_s, "0011", WAIT_STAGE_CYCLES, "group 3 pass");
        wait_for_led(clk_s, led_s, "0100", WAIT_STAGE_CYCLES, "group 4 pass");
        wait_for_led(clk_s, led_s, "1111", WAIT_STAGE_CYCLES, "final pass");

        for i in 0 to 20 loop
            exit when all_trace_cases_checked(checked_s);
            wait until falling_edge(clk_s);
        end loop;

        assert all_trace_cases_checked(checked_s)
            report "Not all expected instruction trace cases were observed"
            severity failure;

        report "TB PASSED: CPU controls, datapath and RV32I instruction trace" severity note;
        finish;
    end process;

    watchdog_proc : process
    begin
        wait for 100 ms;
        assert false
            report "Global simulation timeout in tb_sys_cpu_2_0_0_wrapper_instr_selfcheck"
            severity failure;
        wait;
    end process;
end Behavioral;
