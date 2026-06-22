--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Sat May 30 13:09:01 2026
--Host        : DESKTOP-DBDK3LO running 64-bit major release  (build 9200)
--Command     : generate_target half_adder.bd
--Design      : half_adder
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity half_adder is
  port (
    A : in STD_LOGIC;
    B : in STD_LOGIC;
    Carry : out STD_LOGIC_VECTOR ( 0 to 0 );
    SUM : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of half_adder : entity is "half_adder,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=half_adder,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=2,numReposBlks=2,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=USER,synth_mode=Hierarchical}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of half_adder : entity is "half_adder.hwdef";
end half_adder;

architecture STRUCTURE of half_adder is
  component half_adder_util_vector_logic_0_0 is
  port (
    Op1 : in STD_LOGIC_VECTOR ( 0 to 0 );
    Op2 : in STD_LOGIC_VECTOR ( 0 to 0 );
    Res : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component half_adder_util_vector_logic_0_0;
  component half_adder_util_vector_logic_0_2 is
  port (
    Op1 : in STD_LOGIC_VECTOR ( 0 to 0 );
    Op2 : in STD_LOGIC_VECTOR ( 0 to 0 );
    Res : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component half_adder_util_vector_logic_0_2;
begin
util_vector_logic_0: component half_adder_util_vector_logic_0_0
     port map (
      Op1(0) => B,
      Op2(0) => A,
      Res(0) => Carry(0)
    );
util_vector_logic_1: component half_adder_util_vector_logic_0_2
     port map (
      Op1(0) => A,
      Op2(0) => B,
      Res(0) => SUM(0)
    );
end STRUCTURE;
