library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library std;
use std.env.all;
use work.System_Config_Pkg.ALL;
use work.ISA_Config_Pkg.ALL;

entity tb_unit_upg_memory_interface_selfcheck is
end tb_unit_upg_memory_interface_selfcheck;

architecture Behavioral of tb_unit_upg_memory_interface_selfcheck is
    constant CLK_PERIOD : time := 10 ns;

    signal clk_s             : std_logic := '0';
    signal rst_s             : std_logic := '0';
    signal pc_i_s            : std_logic_vector(31 downto 0) := (others => '0');
    signal rs1_addr_i_s      : std_logic_vector(4 downto 0) := (others => '0');
    signal rs2_addr_i_s      : std_logic_vector(4 downto 0) := (others => '0');
    signal rd_addr_i_s       : std_logic_vector(4 downto 0) := (others => '0');
    signal imm_ext_i_s       : std_logic_vector(31 downto 0) := (others => '0');
    signal mem_funct3_i_s    : std_logic_vector(2 downto 0) := FUNCT3_LW;
    signal alucontrol_s      : std_logic_vector(3 downto 0) := ALUCTRL_ADD;
    signal resultsrc_s       : std_logic_vector(1 downto 0) := RESULTSRC_ALU;
    signal memwrite_s        : std_logic := '0';
    signal alusrc_s          : std_logic := '0';
    signal srcaselect_s      : std_logic_vector(1 downto 0) := SRCASEL_RS1;
    signal regwrite_s        : std_logic := '0';
    signal mem_rdata_i_s     : std_logic_vector(31 downto 0) := (others => '0');
    signal mem_addr_o_s      : std_logic_vector(31 downto 0);
    signal mem_wdata_o_s     : std_logic_vector(31 downto 0);
    signal mem_write_o_s     : std_logic;
    signal mem_funct3_o_s    : std_logic_vector(2 downto 0);
    signal alu_res_o_s       : std_logic_vector(31 downto 0);
    signal store_data_dbg_o_s: std_logic_vector(31 downto 0);
    signal zero_o_s          : std_logic;
    signal lt_o_s            : std_logic;
    signal ltu_o_s           : std_logic;
begin
    DUT : entity work.UPG_Memory_Interface
        port map (
            clk              => clk_s,
            rst              => rst_s,
            pc_i             => pc_i_s,
            rs1_addr_i       => rs1_addr_i_s,
            rs2_addr_i       => rs2_addr_i_s,
            rd_addr_i        => rd_addr_i_s,
            imm_ext_i        => imm_ext_i_s,
            mem_funct3_i     => mem_funct3_i_s,
            ALUControl       => alucontrol_s,
            resultSrc        => resultsrc_s,
            MemWrite         => memwrite_s,
            ALUSrc           => alusrc_s,
            SrcASelect       => srcaselect_s,
            RegWrite         => regwrite_s,
            mem_rdata_i      => mem_rdata_i_s,
            mem_addr_o       => mem_addr_o_s,
            mem_wdata_o      => mem_wdata_o_s,
            mem_write_o      => mem_write_o_s,
            mem_funct3_o     => mem_funct3_o_s,
            alu_res_o        => alu_res_o_s,
            store_data_dbg_o => store_data_dbg_o_s,
            zero_o           => zero_o_s,
            lt_o             => lt_o_s,
            ltu_o            => ltu_o_s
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
        rst_s <= '1';
        wait until rising_edge(clk_s);
        rst_s <= '0';

        -- x1 <- 5
        rs1_addr_i_s <= "00000";
        rs2_addr_i_s <= "00000";
        rd_addr_i_s  <= "00001";
        imm_ext_i_s  <= x"00000005";
        alusrc_s     <= '1';
        srcaselect_s <= SRCASEL_ZERO;
        alucontrol_s <= ALUCTRL_ADD;
        resultsrc_s  <= RESULTSRC_ALU;
        regwrite_s   <= '1';
        wait until rising_edge(clk_s);
        regwrite_s <= '0';

        -- x2 <- 12
        rd_addr_i_s  <= "00010";
        imm_ext_i_s  <= x"0000000C";
        regwrite_s   <= '1';
        wait until rising_edge(clk_s);
        regwrite_s <= '0';

        -- x3 <- x1 + x2
        rs1_addr_i_s <= "00001";
        rs2_addr_i_s <= "00010";
        rd_addr_i_s  <= "00011";
        alusrc_s     <= '0';
        srcaselect_s <= SRCASEL_RS1;
        regwrite_s   <= '1';
        wait for 1 ns;
        assert alu_res_o_s = x"00000011"
            report "UPG ALU datapath mismatch for x1+x2"
            severity failure;
        assert store_data_dbg_o_s = x"0000000C"
            report "UPG store_data_dbg should mirror rs2"
            severity failure;
        wait until rising_edge(clk_s);
        regwrite_s <= '0';

        -- x5 <- LB(mem_rdata=0x80)
        rs1_addr_i_s   <= "00000";
        rs2_addr_i_s   <= "00000";
        rd_addr_i_s    <= "00101";
        imm_ext_i_s    <= x"00000000";
        alusrc_s       <= '1';
        srcaselect_s   <= SRCASEL_ZERO;
        mem_funct3_i_s <= FUNCT3_LB;
        mem_rdata_i_s  <= x"00000080";
        resultsrc_s    <= RESULTSRC_MEM;
        regwrite_s     <= '1';
        wait until rising_edge(clk_s);
        regwrite_s <= '0';

        rs2_addr_i_s <= "00101";
        wait for 1 ns;
        assert store_data_dbg_o_s = x"FFFFFF80"
            report "UPG LB sign extension mismatch"
            severity failure;
        assert mem_wdata_o_s = x"FFFFFF80"
            report "UPG mem_wdata should expose rs2 data"
            severity failure;

        -- x6 <- LHU(upper halfword)
        rd_addr_i_s    <= "00110";
        rs2_addr_i_s   <= "00000";
        imm_ext_i_s    <= x"00000002";
        mem_funct3_i_s <= FUNCT3_LHU;
        mem_rdata_i_s  <= x"1234ABCD";
        regwrite_s     <= '1';
        wait until rising_edge(clk_s);
        regwrite_s <= '0';

        rs2_addr_i_s <= "00110";
        wait for 1 ns;
        assert store_data_dbg_o_s = x"00001234"
            report "UPG LHU zero extension mismatch"
            severity failure;

        -- x7 <- PC + 4
        pc_i_s        <= x"00000040";
        rd_addr_i_s   <= "00111";
        resultsrc_s   <= RESULTSRC_PC4;
        imm_ext_i_s   <= x"00000000";
        regwrite_s    <= '1';
        wait until rising_edge(clk_s);
        regwrite_s <= '0';

        rs2_addr_i_s <= "00111";
        wait for 1 ns;
        assert store_data_dbg_o_s = x"00000044"
            report "UPG PC+4 writeback mismatch"
            severity failure;

        memwrite_s <= '1';
        wait for 1 ns;
        assert mem_write_o_s = '1' and mem_funct3_o_s = mem_funct3_i_s
            report "UPG memory control propagation mismatch"
            severity failure;
        memwrite_s <= '0';

        report "TB PASSED: tb_unit_upg_memory_interface_selfcheck" severity note;
        finish;
    end process;
end Behavioral;
