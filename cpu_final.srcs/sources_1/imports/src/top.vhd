library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
    port (
        clk     : in  std_logic;
        btnc    : in  std_logic;
        sw_pc   : in  std_logic;
        sw_fast : in  std_logic;
        led     : out std_logic_vector(7 downto 0)
    );
end entity;

architecture rtl of top is
    constant SLOW_DIV : natural := 12500000;
    signal clk50 : std_logic := '0';
    signal rst_sync : std_logic_vector(1 downto 0) := "11";
    signal reset, en, tick, MemWrite : std_logic;
    signal cnt : natural range 0 to SLOW_DIV - 1 := 0;
    signal PC, Instr, ALUResult, WriteData, ReadData : std_logic_vector(31 downto 0);
    signal result_reg : std_logic_vector(7 downto 0) := x"00";
begin
    process (clk) begin
        if rising_edge(clk) then clk50 <= not clk50; end if;
    end process;

    process (clk50, btnc) begin
        if btnc = '1' then
            rst_sync <= "11";
        elsif rising_edge(clk50) then
            rst_sync <= rst_sync(0) & '0';
        end if;
    end process;
    reset <= rst_sync(1);

    process (clk50) 
    begin
        if rising_edge(clk50) then
            tick <= '0';
            if cnt = SLOW_DIV - 1 then
                cnt <= 0; tick <= '1';
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;
    en <= sw_fast or tick;

    cpu : entity work.arm 
        port map (
            clk => clk50, reset => reset, en => en, PC => PC, Instr => Instr,
            MemWrite => MemWrite, ALUResult => ALUResult, WriteData => WriteData,
            ReadData => ReadData);

    im : entity work.imem port map (a => PC(7 downto 2), rd => Instr);
    dm : entity work.dmem port map (clk => clk50, we => MemWrite, a => ALUResult(7 downto 2), wd => WriteData, rd => ReadData);

    process (clk50, reset) begin
        if reset = '1' then
            result_reg <= x"00";
        elsif rising_edge(clk50) then
            if MemWrite = '1' and unsigned(ALUResult) = 100 then
                result_reg <= WriteData(7 downto 0);
            end if;
        end if;
    end process;

    led <= PC(9 downto 2) when sw_pc = '1' else result_reg;
end architecture;
