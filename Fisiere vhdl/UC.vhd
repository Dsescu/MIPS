library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity UC is
   Port (
            instr : in std_logic_vector(5 downto 0);
            regDst : out std_logic;
            extOp : out std_logic;
            aluSrc : out std_logic;
            branch  : out std_logic;
            jump : out std_logic;
            memWr : out std_logic;
            memToReg : out std_logic;
            regwr : out std_logic;
            aluOp : out std_logic_vector(2 downto 0));
end UC;

architecture Behavioral of UC is

begin
process(instr)
begin
    regDst<='0';extOp<='0';aluSrc<='0';branch<='0';jump<='0';memWr<='0';memToReg<='0';regwr<='0';aluOp<="000";
    case instr is
        when "000000" =>
            regDst<='1';regwr<='1';aluOp<="010";
        when "001000" => --addi
            extOp<='1';aluSrc<='1';regwr<='1';aluOp<="000";
        when "100011" => --lw
            extOp<='1'; aluSrc<='1'; memToReg<='1'; regwr<='1'; aluOp<="000";
         when "101011" => --sw
            extOp<='1';aluSrc<='1';memWr<='1';aluOp<="000";
         when "000100" => --beq
             extOp<='1';branch<='1'; aluOp<="001";
         when "001100" => --andi
             aluSrc<='1';regwr<='1'; aluOp<="011";
         when "001101" => --ori
             aluSrc<='1';regwr<='1'; aluOp<="100";
         when "000010" => --j
             jump<='1';
         when others =>
             regDst<='0';extOp<='0';aluSrc<='0';branch<='0';jump<='0';memWr<='0';memToReg<='0';regwr<='0';aluOp<="000";
      end case;
end process;
end Behavioral;
