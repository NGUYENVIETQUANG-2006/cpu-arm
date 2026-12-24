library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
  port (clk, reset, en             : in  std_logic;
        RegSrc, ImmSrc, ALUControl : in  std_logic_vector(1 downto 0);
        RegWrite, ALUSrc           : in  std_logic;
        MemtoReg, PCSrc            : in  std_logic;
        ALUFlags                   : out std_logic_vector(3 downto 0);
        PC                         : out std_logic_vector(31 downto 0);
        Instr, ReadData            : in  std_logic_vector(31 downto 0);
        ALUResult, WriteData       : out std_logic_vector(31 downto 0));
end entity;

architecture structural of datapath is
  signal PCReg, PCNext, PCPlus4, PCPlus8 : std_logic_vector(31 downto 0);
  signal ExtImm, SrcA, SrcB, RD2, ALURes, Result : std_logic_vector(31 downto 0);
  signal RA1, RA2 : std_logic_vector(3 downto 0);
begin
  -- next PC logic
  PCPlus4 <= std_logic_vector(unsigned(PCReg) + 4);
  PCPlus8 <= std_logic_vector(unsigned(PCReg) + 8);
  PCNext  <= Result when PCSrc = '1' else PCPlus4;

  process (clk, reset) begin
    if reset = '1' then
      PCReg <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then PCReg <= PCNext; end if;
    end if;
  end process;

  -- register file
  RA1 <= "1111" when RegSrc(0) = '1' else Instr(19 downto 16);
  RA2 <= Instr(15 downto 12) when RegSrc(1) = '1' else Instr(3 downto 0);

  rf : entity work.regfile port map (
    clk => clk, we3 => RegWrite, ra1 => RA1, ra2 => RA2,
    wa3 => Instr(15 downto 12), wd3 => Result, r15 => PCPlus8,
    rd1 => SrcA, rd2 => RD2);

  ext : entity work.extend port map (
    Instr => Instr(23 downto 0), ImmSrc => ImmSrc, ExtImm => ExtImm);

  -- ALU
  SrcB <= ExtImm when ALUSrc = '1' else RD2;
  alu0 : entity work.alu port map (
    a => SrcA, b => SrcB, ALUControl => ALUControl,
    Result => ALURes, ALUFlags => ALUFlags);

  Result    <= ReadData when MemtoReg = '1' else ALURes;
  PC        <= PCReg;
  ALUResult <= ALURes;
  WriteData <= RD2;
end architecture;
