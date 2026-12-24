library ieee;
use ieee.std_logic_1164.all;

entity controller is
  port (clk, reset, en             : in  std_logic;
        Instr                      : in  std_logic_vector(31 downto 0);
        ALUFlags                   : in  std_logic_vector(3 downto 0);
        RegSrc, ImmSrc, ALUControl : out std_logic_vector(1 downto 0);
        RegWrite, ALUSrc, MemWrite : out std_logic;
        MemtoReg, PCSrc            : out std_logic);
end entity;

architecture structural of controller is
  signal FlagW : std_logic_vector(1 downto 0);
  signal PCS, RegW, MemW : std_logic;
begin
  dec : entity work.decoder port map (
    Op => Instr(27 downto 26), Funct => Instr(25 downto 20),
    Rd => Instr(15 downto 12), FlagW => FlagW, PCS => PCS, RegW => RegW,
    MemW => MemW, MemtoReg => MemtoReg, ALUSrc => ALUSrc,
    ImmSrc => ImmSrc, RegSrc => RegSrc, ALUControl => ALUControl);

  cl : entity work.condlogic port map (
    clk => clk, reset => reset, en => en, Cond => Instr(31 downto 28),
    ALUFlags => ALUFlags, FlagW => FlagW, PCS => PCS, RegW => RegW,
    MemW => MemW, PCSrc => PCSrc, RegWrite => RegWrite, MemWrite => MemWrite);
end architecture;
