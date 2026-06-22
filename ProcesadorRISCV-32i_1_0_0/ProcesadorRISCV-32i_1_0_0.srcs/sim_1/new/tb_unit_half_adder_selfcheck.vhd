library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_unit_half_adder_selfcheck is
end entity;

architecture sim of tb_unit_half_adder_selfcheck is
    signal a     : std_logic := '0';
    signal b     : std_logic := '0';
    signal sum   : std_logic_vector(0 to 0);
    signal carry : std_logic_vector(0 to 0);
begin
    dut : entity work.half_adder_wrapper
        port map (
            A     => a,
            B     => b,
            SUM   => sum,
            Carry => carry
        );

    stim_proc : process
        procedure check_half_adder(
            constant a_value        : std_logic;
            constant b_value        : std_logic;
            constant expected_sum   : std_logic;
            constant expected_carry : std_logic
        ) is
        begin
            a <= a_value;
            b <= b_value;
            wait for 10 ns;

            assert sum(0) = expected_sum
                report "Half adder: SUM incorrecto"
                severity failure;

            assert carry(0) = expected_carry
                report "Half adder: Carry incorrecto"
                severity failure;
        end procedure;
    begin
        check_half_adder('0', '0', '0', '0');
        check_half_adder('0', '1', '1', '0');
        check_half_adder('1', '0', '1', '0');
        check_half_adder('1', '1', '0', '1');

        report "TB PASSED: tb_unit_half_adder_selfcheck" severity note;
        finish;
    end process;
end architecture;
