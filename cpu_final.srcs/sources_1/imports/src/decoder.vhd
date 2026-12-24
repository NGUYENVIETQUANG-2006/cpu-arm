library ieee;
use ieee.std_logic_1164.all;

-- Main Decoder + ALU Decoder + PC Logic (purely combinational)
entity decoder is
  port (Op               : in  std_logic_vector(1 downto 0);
        Funct            : in  std_logic_vector(5 downto 0);
        Rd               : in  std_logic_vector(3 downto 0);
        FlagW            : out std_logic_vector(1 downto 0);
        PCS, RegW, MemW  : out std_logic;
        MemtoReg, ALUSrc : out std_logic;
        ImmSrc, RegSrc   : out std_logic_vector(1 downto 0);
        ALUControl       : out std_logic_vector(1 downto 0));
end entity;

architecture rtl of decoder is
  signal Branch, ALUOp, RegWMain, Supported : std_logic;
begin
  -- Main Decoder
  process (Op, Funct) begin
    Branch <= '0'; ALUOp <= '0'; RegWMain <= '0'; MemW <= '0';
    MemtoReg <= '0'; ALUSrc <= '0'; ImmSrc <= "00"; RegSrc <= "00";
    case Op is
      when "00" =>                       -- data processing
        ALUOp <= '1'; RegWMain <= '1';
        ALUSrc <= Funct(5);              -- I bit
      when "01" =>                       -- memory
        ALUSrc <= '1'; ImmSrc <= "01";
        if Funct(0) = '1' then           -- LDR
          MemtoReg <= '1'; RegWMain <= '1';
        else                             -- STR
          MemW <= '1'; RegSrc <= "10";
        end if;
      when "10" =>                       -- B
        Branch <= '1'; ALUSrc <= '1'; ImmSrc <= "10"; RegSrc <= "01";
      when others => null;
    end case;
  end process;

  -- ALU Decoder
  process (ALUOp, Funct) begin
    ALUControl <= "00"; FlagW <= "00"; Supported <= '1';
    if ALUOp = '1' then
      case Funct(4 downto 1) is          -- cmd
        when "0100" => ALUControl <= "00";   -- ADD
        when "0010" => ALUControl <= "01";   -- SUB
        when "0000" => ALUControl <= "10";   -- AND
        when "1100" => ALUControl <= "11";   -- ORR
        when others => Supported <= '0';     -- unsupported: no effect
      end case;
      case Funct(4 downto 1) is
        when "0100" | "0010" => FlagW <= Funct(0) & Funct(0);  -- NZCV
        when "0000" | "1100" => FlagW <= Funct(0) & '0';       -- NZ
        when others => null;
      end case;
    end if;
  end process;

  RegW <= RegWMain and Supported;
  PCS  <= Branch or (RegWMain and Supported and Rd(3) and Rd(2) and Rd(1) and Rd(0));
end architecture;
