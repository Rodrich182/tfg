library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_full_adder_32bits is
end entity;

architecture sim of tb_full_adder_32bits is
    signal op1 : std_logic_vector(31 downto 0);
    signal op2 : std_logic_vector(31 downto 0);
    signal s   : std_logic_vector(31 downto 0);
begin

    dut : entity work.Full_Adder_32bits_wrapper
        port map (
            OP1 => op1,
            OP2 => op2,
            S   => s
        );

    stim_proc : process
        procedure check_sum(
            constant a        : std_logic_vector(31 downto 0);
            constant b        : std_logic_vector(31 downto 0);
            constant expected : std_logic_vector(31 downto 0)
        ) is
        begin
            op1 <= a;
            op2 <= b;
            wait for 10 ns;

            assert s = expected
                report "Resultado incorrecto"
                severity failure;
        end procedure;
    begin
        check_sum(x"00000000", x"00000000", x"00000000");
        check_sum(x"00000001", x"00000001", x"00000002");
        check_sum(x"0000000A", x"00000014", x"0000001E");
        check_sum(x"7FFFFFFF", x"00000001", x"80000000");
        check_sum(x"FFFFFFFF", x"00000001", x"00000000");
        check_sum(x"12345678", x"11111111", x"23456789");

        report "TB PASSED: Full_Adder_32bits" severity note;
        finish;
    end process;

end architecture;