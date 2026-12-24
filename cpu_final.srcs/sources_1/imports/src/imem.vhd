library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;
use std.textio.all;

-- 64-word instruction ROM, initialised from memfile.mem (one hex word per line)
entity imem is
    port (
        a  : in  std_logic_vector(5 downto 0);
        rd : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of imem is
    type rom_t is array (0 to 63) of std_logic_vector(31 downto 0);

    impure function load_rom return rom_t is
        file f     : text open read_mode is "C:/Users/Qu/Desktop/Homework/TKSVVXL/cpu_final/cpu_final.srcs/sources_1/imports/sim/memfile.dat";
        variable l : line;
        variable w : std_logic_vector(31 downto 0);
        variable m : rom_t := (others => (others => '0'));
    begin
        for i in rom_t'range loop
            exit when endfile(f);
            readline(f, l);
            hread(l, w);
            m(i) := w;
        end loop;
        return m;
    end function;

    constant rom : rom_t := load_rom;
begin
    rd <= rom(to_integer(unsigned(a)));
end architecture;