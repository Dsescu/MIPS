library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity ID is
    Port ( regwr : in STD_LOGIC;
           clk : in STD_LOGIC;
           instr : in STD_LOGIC_VECTOR (26 downto 0);
           regDst : in STD_LOGIC;
           en : in STD_LOGIC;
           extOp : in STD_LOGIC;
           wd : in STD_LOGIC_VECTOR (31 downto 0);
           func : out STD_LOGIC_VECTOR (5 downto 0);
           sa : out STD_LOGIC_VECTOR (4 downto 0);
           rd1 : out STD_LOGIC_VECTOR (31 downto 0);
           rd2 : out STD_LOGIC_VECTOR (31 downto 0);
           ext_imm : out STD_LOGIC_VECTOR (31 downto 0));
end ID;

architecture Behavioral of ID is
type reg_array is array(0 to 31) of std_logic_vector(31 downto 0);
signal reg_file : reg_array:= (others => X"00000000");

signal ra1 :std_logic_vector(4 downto 0);
signal ra2 :std_logic_vector(4 downto 0);
signal wa :std_logic_vector(4 downto 0);
signal rd :std_logic_vector(4 downto 0);

begin
ra1 <= instr(25 downto 21);
ra2 <= instr(20 downto 16);
rd <= instr(15 downto 11);
process(ra2,rd,regDst)
begin
    if regDst='0' then
        wa<=ra2;
    else 
        wa<=rd;
    end if;
end process;

process (clk)
begin
        if rising_edge(clk) then
            if en='1' and regwr = '1'  then
                reg_file(conv_integer(wa)) <= wd;
            end if;
        end if;
    end process;
rd1 <= reg_file(conv_integer(ra1));
rd2 <= reg_file(conv_integer(ra2));
func<=instr(5 downto 0);
sa<=instr(10 downto 6);
ext_imm(15 downto 0) <= instr(15 downto 0);
ext_imm(31 downto 16) <= (others => instr(15)) when extOp='1' else (others=>'0'); 
    

end Behavioral;
