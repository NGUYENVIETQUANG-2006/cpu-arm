library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- ALUControl: 00 ADD, 01 SUB, 10 AND, 11 ORR.  ALUFlags = N Z C V
entity alu is
  port (a, b       : in  std_logic_vector(31 downto 0);
        ALUControl : in  std_logic_vector(1 downto 0);
        Result     : out std_logic_vector(31 downto 0);
        ALUFlags   : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of alu is
  signal bx, res : std_logic_vector(31 downto 0);
  signal sum     : unsigned(32 downto 0);
  signal cin     : unsigned(0 downto 0);
  signal c, v, z : std_logic;
begin
  -- one shared adder: A - B = A + not B + 1
  bx  <= not b when ALUControl(0) = '1' else b;
  cin <= "1"   when ALUControl(0) = '1' else "0";
  sum <= resize(unsigned(a), 33) + resize(unsigned(bx), 33) + cin;

  with ALUControl select res <=
    a and b when "10",
    a or b  when "11",
    std_logic_vector(sum(31 downto 0)) when others;

  z <= '1' when res = x"00000000" else '0';
  c <= (not ALUControl(1)) and sum(32);
  v <= (not ALUControl(1)) and (not (a(31) xor b(31) xor ALUControl(0)))
       and (a(31) xor sum(31));

  Result   <= res;
  ALUFlags <= res(31) & z & c & v;
end architecture;
