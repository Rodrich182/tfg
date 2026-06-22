library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_unit_full_adder_1bit_selfcheck is
end entity;

architecture sim of tb_unit_full_adder_1bit_selfcheck is
    signal a         : std_logic := '0';
    signal b         : std_logic := '0';
    signal carry_in  : std_logic := '0';
    signal sum       : std_logic_vector(0 to 0);
    signal carry_out : std_logic_vector(0 to 0);
begin
    dut : entity work.Full_Adder_basico_wrapper
        port map (
            A         => a,
            B         => b,
            C         => carry_in,
            S         => sum,
            Carry_out => carry_out
        );

    stim_proc : process
        procedure check_full_adder(
            constant a_value        : std_logic;
            constant b_value        : std_logic;
            constant cin_value      : std_logic;
            constant expected_sum   : std_logic;
            constant expected_carry : std_logic
        ) is
        begin
            a        <= a_value;
            b        <= b_value;
            carry_in <= cin_value;
            wait for 10 ns;

            assert sum(0) = expected_sum
                report "Full adder: S incorrecto"
                severity failure;

            assert carry_out(0) = expected_carry
                report "Full adder: Carry_out incorrecto"
                severity failure;
        end procedure;
    begin
        check_full_adder('0', '0', '0', '0', '0');
        check_full_adder('0', '0', '1', '1', '0');
        check_full_adder('0', '1', '0', '1', '0');
        check_full_adder('0', '1', '1', '0', '1');
        check_full_adder('1', '0', '0', '1', '0');
        check_full_adder('1', '0', '1', '0', '1');
        check_full_adder('1', '1', '0', '0', '1');
        check_full_adder('1', '1', '1', '1', '1');

        report "TB PASSED: tb_unit_full_adder_1bit_selfcheck" severity note;
        finish;
    end process;
end architecture;
