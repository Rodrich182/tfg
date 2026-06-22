library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library std;
use std.env.all;

entity tb_bd_uc_2_0_0_wave is
end tb_bd_uc_2_0_0_wave;

architecture Behavioral of tb_bd_uc_2_0_0_wave is
    constant CLK_PERIOD : time := 10 ns;

    signal clk_s          : std_logic := '0';
    signal rst_s          : std_logic := '0';
    signal resume_btn_s   : std_logic := '0';
    signal zero_s         : std_logic := '0';
    signal lt_s           : std_logic := '0';
    signal ltu_s          : std_logic := '0';
    signal alu_res_s      : std_logic_vector(31 downto 0) := (others => '0');
    signal rs1_addr_s     : std_logic_vector(4 downto 0);
    signal rs2_addr_s     : std_logic_vector(4 downto 0);
    signal rd_addr_s      : std_logic_vector(4 downto 0);
    signal pc_s           : std_logic_vector(31 downto 0);
    signal imm_ext_s      : std_logic_vector(31 downto 0);
    signal mem_funct3_s   : std_logic_vector(2 downto 0);
    signal resultsrc_s    : std_logic_vector(1 downto 0);
    signal memwrite_s     : std_logic;
    signal alucontrol_s   : std_logic_vector(3 downto 0);
    signal alusrc_s       : std_logic;
    signal srcaselect_s   : std_logic_vector(1 downto 0);
    signal regwrite_s     : std_logic;
    signal halted_s       : std_logic;
    signal resume_pulse_s : std_logic;
begin
    DUT : entity work.UC_2_0_0
        port map (
            ALUControl_0    => alucontrol_s,
            ALUSrc_0        => alusrc_s,
            MemWrite_0      => memwrite_s,
            RegWrite_0      => regwrite_s,
            SrcASelect_0    => srcaselect_s,
            alu_res_i_0     => alu_res_s,
            clk_0           => clk_s,
            halted_o_0      => halted_s,
            imm_ext_o_0     => imm_ext_s,
            lt_i_0          => lt_s,
            ltu_i_0         => ltu_s,
            mem_funct3_o_0  => mem_funct3_s,
            pc_o_0          => pc_s,
            rd_addr_o_0     => rd_addr_s,
            resultSrc_0     => resultsrc_s,
            resume_btn_i_0  => resume_btn_s,
            resume_pulse_o_0=> resume_pulse_s,
            rs1_addr_o_0    => rs1_addr_s,
            rs2_addr_o_0    => rs2_addr_s,
            rst_0           => rst_s,
            zero_i_0        => zero_s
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

    stim_proc : process
    begin
        report "UC wave TB: applying reset" severity note;
        rst_s <= '1';
        wait for 100 ns;
        rst_s <= '0';

        wait for 5 us;
        report "UC wave TB finished: inspect pc, imm_ext, decode controls and ROM fetch evolution" severity note;
        finish;
    end process;
end Behavioral;
