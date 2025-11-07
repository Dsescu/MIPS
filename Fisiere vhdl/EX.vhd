library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
USE IEEE.numeric_std.ALL;

entity EX is
    Port ( rd1 : in STD_LOGIC_VECTOR (31 downto 0);
           rd2 : in STD_LOGIC_VECTOR (31 downto 0);
           ext_imm : in STD_LOGIC_VECTOR (31 downto 0);
           sa : in STD_LOGIC_VECTOR (4 downto 0);
           func : in STD_LOGIC_VECTOR (5 downto 0);
           aluOp : in STD_LOGIC_VECTOR (2 downto 0);
           pc_plus : in STD_LOGIC_VECTOR (31 downto 0);
           aluSrc : in STD_LOGIC;
           zero : out STD_LOGIC;
           aluRes : out STD_LOGIC_VECTOR (31 downto 0);
           branchAdr : out STD_LOGIC_VECTOR (31 downto 0));
end EX;

architecture Behavioral of EX is
signal a : std_logic_vector(31 downto 0) :=rd1;
signal b : std_logic_vector(31 downto 0);
signal c : std_logic_vector(31 downto 0);
signal ext_imm1 : std_logic_vector(31 downto 0);
signal aluCtrl :std_logic_vector(2 downto 0);
begin 

process(aluOp,func)
begin
    case aluOp is
        when "010" => 
            case func is
                when "100000" =>aluCtrl<="000";-- +
                when "100010" =>aluCtrl<="001";-- -
                when "000000" =>aluCtrl<="010";-- << 
                when "000010" =>aluCtrl<="101";-- >> 
                when "100100" =>aluCtrl<="011";-- &
                when "100101" =>aluCtrl<="100";-- |
                when "101010" =>aluCtrl<="110";-- <
                when "100110" =>aluCtrl<="111";-- ^
                when others   =>aluCtrl<="000";
            end case;
        when "000" => aluCtrl<="000";-- +
        when "001" => aluCtrl<="001";-- -
        when "011" => aluCtrl<="011";-- &
        when "100" => aluCtrl<="100";-- |
        when others => aluCtrl<="000";
     end case;
end process;

process(aluSrc,rd2,ext_imm)
begin
    if aluSrc ='1' then b<=ext_imm;
    else b<=rd2;
    end if;
end process;

process(a,b,sa,aluCtrl)
begin
    case aluCtrl is
        when "000" => c<=a+b;
        when "001" => c<=a-b;
        when "010" => c<=to_stdlogicvector(to_bitvector(b)sll conv_integer(sa));
        when "011" => c<=a and b;
        when "100" => c<=a or b;
        when "101" => c<=to_stdlogicvector(to_bitvector(b)srl conv_integer(sa));
        when "110" =>
            if signed(a)<signed(b) then c<=X"00000001";
            else c<=X"00000000";
            end if;
        when "111" => c<=a xor b;
    end case;        
end process;

zero<='1' when c=X"00000000" else '0';
aluRes<=c;
ext_imm1<=ext_imm(29 downto 0) & "00";
branchAdr<=ext_imm1+pc_plus;

end Behavioral;
