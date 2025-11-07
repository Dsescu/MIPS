library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity MEM is
    Port ( memWr : in STD_LOGIC;
           aluResIn : in STD_LOGIC_VECTOR (31 downto 0);
           rd2 : in STD_LOGIC_VECTOR (31 downto 0);
           clk : in STD_LOGIC;
           en : in STD_LOGIC;
           memData : out STD_LOGIC_VECTOR (31 downto 0);
           aluResOut : out STD_LOGIC_VECTOR (31 downto 0));
end MEM;

architecture Behavioral of MEM is
signal adr :std_logic_vector(5 downto 0) := aluResIn(7 downto 2); 
type ram_mem is array(0 to 63) of std_logic_vector(31 downto 0);
signal mem: ram_mem := (
    0  => x"00000000",
    1  => x"00000004",
    2  => x"00000003",
    3  => x"00000002",
    4  => x"00000015",-- 21
    5  => x"FFFFFFFF",-- -1
    others => x"00000000"
);

begin

process(clk)
begin
    if rising_edge(clk) then 
     if en='1' and memWr='1' then
            mem(conv_integer(adr))<=rd2;
     end if;
    end if;
end process;
    
memData<=mem(conv_integer(adr));
--memData<=rd2+X"00000001";
aluResOut<=aluResIn;

end Behavioral;
