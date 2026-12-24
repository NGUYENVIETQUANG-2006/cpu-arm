library ieee;
use ieee.std_logic_1164.all;

-- ImmSrc: 00 imm8 (data processing), 01 imm12 (LDR/STR), 10 imm24 (B)
entity extend is
  port (Instr  : in  std_logic_vector(23 downto 0);
        ImmSrc : in  std_logic_vector(1 downto 0);
        ExtImm : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of extend is
  signal sign : std_logic_vector(5 downto 0);
begin
  sign <= (others => Instr(23));

  with ImmSrc select ExtImm <=
    x"000000" & Instr(7 downto 0)  when "00",
    x"00000"  & Instr(11 downto 0) when "01",
    sign & Instr(23 downto 0) & "00" when others;
end architecture;
