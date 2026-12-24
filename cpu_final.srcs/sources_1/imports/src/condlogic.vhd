library ieee;
use ieee.std_logic_1164.all;

-- Flag register + condition check; gates all state-changing signals
entity condlogic is
  port (clk, reset, en              : in  std_logic;
        Cond, ALUFlags              : in  std_logic_vector(3 downto 0);
        FlagW                       : in  std_logic_vector(1 downto 0);
        PCS, RegW, MemW             : in  std_logic;
        PCSrc, RegWrite, MemWrite   : out std_logic);
end entity;

architecture rtl of condlogic is
  signal Flags : std_logic_vector(3 downto 0);
  signal CondEx, N, Z, C, V, ge : std_logic;
begin
  process (clk, reset) begin
    if reset = '1' then
      Flags <= "0000";
    elsif rising_edge(clk) then
      if en = '1' and CondEx = '1' then
        if FlagW(1) = '1' then Flags(3 downto 2) <= ALUFlags(3 downto 2); end if;
        if FlagW(0) = '1' then Flags(1 downto 0) <= ALUFlags(1 downto 0); end if;
      end if;
    end if;
  end process;

  N <= Flags(3); Z <= Flags(2); C <= Flags(1); V <= Flags(0);
  ge <= not (N xor V);

  with Cond select CondEx <=
    Z                  when "0000",  -- EQ
    not Z              when "0001",  -- NE
    C                  when "0010",  -- CS
    not C              when "0011",  -- CC
    N                  when "0100",  -- MI
    not N              when "0101",  -- PL
    V                  when "0110",  -- VS
    not V              when "0111",  -- VC
    C and not Z        when "1000",  -- HI
    (not C) or Z       when "1001",  -- LS
    ge                 when "1010",  -- GE
    not ge             when "1011",  -- LT
    (not Z) and ge     when "1100",  -- GT
    Z or not ge        when "1101",  -- LE
    '1'                when "1110",  -- AL
    '0'                when others;

  PCSrc    <= PCS  and CondEx;
  RegWrite <= RegW and CondEx and en and not reset;
  MemWrite <= MemW and CondEx and en and not reset;
end architecture;
