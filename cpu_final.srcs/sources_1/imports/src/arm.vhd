library ieee;
use ieee.std_logic_1164.all;

entity arm is
  port (clk, reset, en       : in  std_logic;
        PC                   : out std_logic_vector(31 downto 0);
        Instr                : in  std_logic_vector(31 downto 0);
        MemWrite             : out std_logic;
        ALUResult, WriteData : out std_logic_vector(31 downto 0);
        ReadData             : in  std_logic_vector(31 downto 0));
end entity;

architecture structural of arm is
  signal ALUFlags : std_logic_vector(3 downto 0);
  signal RegSrc, ImmSrc, ALUControl : std_logic_vector(1 downto 0);
  signal RegWrite, ALUSrc, MemtoReg, PCSrc : std_logic;
begin
  cu : entity work.controller port map (
    clk => clk, reset => reset, en => en, Instr => Instr, ALUFlags => ALUFlags,
    RegSrc => RegSrc, ImmSrc => ImmSrc, ALUControl => ALUControl,
    RegWrite => RegWrite, ALUSrc => ALUSrc, MemWrite => MemWrite,
    MemtoReg => MemtoReg, PCSrc => PCSrc);

  dp : entity work.datapath port map (
    clk => clk, reset => reset, en => en, RegSrc => RegSrc, ImmSrc => ImmSrc,
    ALUControl => ALUControl, RegWrite => RegWrite, ALUSrc => ALUSrc,
    MemtoReg => MemtoReg, PCSrc => PCSrc, ALUFlags => ALUFlags, PC => PC,
    Instr => Instr, ReadData => ReadData, ALUResult => ALUResult,
    WriteData => WriteData);
end architecture;
