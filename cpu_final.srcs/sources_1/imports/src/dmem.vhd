library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 64-word data RAM: sync write, async read (maps to distributed LUT RAM)
entity dmem is
  port (clk, we : in  std_logic;
        a       : in  std_logic_vector(5 downto 0);
        wd      : in  std_logic_vector(31 downto 0);
        rd      : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of dmem is
  type ram_t is array (0 to 63) of std_logic_vector(31 downto 0);
  signal ram : ram_t := (others => (others => '0'));
begin
  process (clk) begin
    if rising_edge(clk) then
      if we = '1' then ram(to_integer(unsigned(a))) <= wd; end if;
    end if;
  end process;

  rd <= ram(to_integer(unsigned(a)));
end architecture;
