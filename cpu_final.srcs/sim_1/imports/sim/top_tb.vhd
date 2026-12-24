library ieee;
use ieee.std_logic_1164.all;

entity top_tb is end entity;

architecture sim of top_tb is
  signal clk : std_logic := '0';
  signal btnc : std_logic := '1';
  signal led : std_logic_vector(7 downto 0);
  signal done : boolean := false;
begin
  clk <= not clk after 5 ns when not done else '0';

  dut : entity work.top port map (
    clk => clk, btnc => btnc, sw_pc => '0', sw_fast => '1', led => led);

  process begin
    wait for 203 ns;
    btnc <= '0';
    wait for 3 us;
    assert led = x"2F" report "FAIL: expected LED = 0x2F (47)" severity failure;
    report "PASS: LED = 0x2F (47)" severity note;
    done <= true;
    wait;
  end process;
end architecture;
