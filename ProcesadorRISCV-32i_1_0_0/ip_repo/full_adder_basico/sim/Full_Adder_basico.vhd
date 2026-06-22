--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Sat May 30 13:13:24 2026
--Host        : DESKTOP-DBDK3LO running 64-bit major release  (build 9200)
--Command     : generate_target Full_Adder_basico.bd
--Design      : Full_Adder_basico
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity Full_Adder_basico is
  port (
    A : in STD_LOGIC;
    B : in STD_LOGIC;
    C : in STD_LOGIC;
    Carry_out : out STD_LOGIC_VECTOR ( 0 to 0 );
    S : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of Full_Adder_basico : entity is "Full_Adder_basico,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=Full_Adder_basico,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=3,numReposBlks=3,numNonXlnxBlks=2,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=2,bdsource=USER,synth_mode=Hierarchical}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of Full_Adder_basico : entity is "Full_Adder_basico.hwdef";
end Full_Adder_basico;

architecture STRUCTURE of Full_Adder_basico is
  component Full_Adder_basico_util_vector_logic_0_0 is
  port (
    Op1 : in STD_LOGIC_VECTOR ( 0 to 0 );
    Op2 : in STD_LOGIC_VECTOR ( 0 to 0 );
    Res : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component Full_Adder_basico_util_vector_logic_0_0;
  component Full_Adder_basico_half_adder_2_0 is
  port (
    A : in STD_LOGIC;
    B : in STD_LOGIC;
    Carry : out STD_LOGIC_VECTOR ( 0 to 0 );
    SUM : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component Full_Adder_basico_half_adder_2_0;
  component Full_Adder_basico_half_adder_2_1 is
  port (
    A : in STD_LOGIC;
    B : in STD_LOGIC;
    Carry : out STD_LOGIC_VECTOR ( 0 to 0 );
    SUM : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component Full_Adder_basico_half_adder_2_1;
  signal half_adder_2_Carry : STD_LOGIC_VECTOR ( 0 to 0 );
  signal half_adder_2_SUM : STD_LOGIC_VECTOR ( 0 to 0 );
  signal half_adder_3_Carry : STD_LOGIC_VECTOR ( 0 to 0 );
begin
half_adder_2: component Full_Adder_basico_half_adder_2_0
     port map (
      A => A,
      B => B,
      Carry(0) => half_adder_2_Carry(0),
      SUM(0) => half_adder_2_SUM(0)
    );
half_adder_3: component Full_Adder_basico_half_adder_2_1
     port map (
      A => half_adder_2_SUM(0),
      B => C,
      Carry(0) => half_adder_3_Carry(0),
      SUM(0) => S(0)
    );
util_vector_logic_0: component Full_Adder_basico_util_vector_logic_0_0
     port map (
      Op1(0) => half_adder_2_Carry(0),
      Op2(0) => half_adder_3_Carry(0),
      Res(0) => Carry_out(0)
    );
end STRUCTURE;
