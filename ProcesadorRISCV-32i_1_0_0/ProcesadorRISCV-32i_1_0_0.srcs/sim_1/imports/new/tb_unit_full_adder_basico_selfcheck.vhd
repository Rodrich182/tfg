library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use std.env.all;

entity tb_unit_full_adder_basico_selfcheck is
end tb_unit_full_adder_basico_selfcheck;

architecture behavioral of tb_unit_full_adder_basico_selfcheck is
    type fa_case_t is record
        a        : std_logic;
        b        : std_logic;
        c        : std_logic;
        exp_sum  : std_logic;
        exp_cout : std_logic;
    end record;

    type fa_case_array_t is array (natural range <>) of fa_case_t;

    constant FA_CASES_C : fa_case_array_t := (
        ('0', '0', '0', '0', '0'),
        ('0', '0', '1', '1', '0'),
        ('0', '1', '0', '1', '0'),
        ('0', '1', '1', '0', '1'),
        ('1', '0', '0', '1', '0'),
        ('1', '0', '1', '0', '1'),
        ('1', '1', '0', '0', '1'),
        ('1', '1', '1', '1', '1')
    );

    signal a_s         : std_logic := '0';
    signal b_s         : std_logic := '0';
    signal c_s         : std_logic := '0';
    signal carry_out_s : std_logic_vector(0 to 0);
    signal sum_s       : std_logic_vector(0 to 0);
begin
    dut : entity work.Full_Adder_basico_wrapper
        port map (
            A         => a_s,
            B         => b_s,
            C         => c_s,
            Carry_out => carry_out_s,
            S         => sum_s
        );

    stim_proc : process
    begin
        for i in FA_CASES_C'range loop
            a_s <= FA_CASES_C(i).a;
            b_s <= FA_CASES_C(i).b;
            c_s <= FA_CASES_C(i).c;
            wait for 1 ns;

            assert sum_s(0) = FA_CASES_C(i).exp_sum
                report "Full adder SUM mismatch at case " & integer'image(i)
                severity failure;

            assert carry_out_s(0) = FA_CASES_C(i).exp_cout
                report "Full adder CARRY mismatch at case " & integer'image(i)
                severity failure;
        end loop;

        report "TB PASSED: tb_unit_full_adder_basico_selfcheck" severity note;
        finish;
    end process;
end behavioral;
