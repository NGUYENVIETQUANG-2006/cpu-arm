library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Two async read ports, one sync write port. Reading R15 returns PC+8.
entity regfile is
  port (clk, we3      : in  std_logic;
        ra1, ra2, wa3 : in  std_logic_vector(3 downto 0);
        wd3, r15      : in  std_logic_vector(31 downto 0);
        rd1, rd2      : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of regfile is
    type reg_t is array (0 to 15) of std_logic_vector(31 downto 0);
    signal rf : reg_t := (others => (others => '0'));
begin
    process (clk) 
    begin
        if rising_edge(clk) then
            if we3 = '1' then
                rf(to_integer(unsigned(wa3))) <= wd3;
            end if;
        end if;
    end process;

    rd1 <= r15 when ra1 = "1111" else rf(to_integer(unsigned(ra1)));
    rd2 <= r15 when ra2 = "1111" else rf(to_integer(unsigned(ra2)));
end architecture;
