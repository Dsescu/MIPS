library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity IFetch is
    Port ( jump : in STD_LOGIC;
           jumpAdr : in STD_LOGIC_VECTOR (31 downto 0);
           PCSrc : in STD_LOGIC;
           branchAdr : in STD_LOGIC_VECTOR (31 downto 0);
           en : in STD_LOGIC;
           rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           pc_plus : out STD_LOGIC_VECTOR (31 downto 0);
           instr : out STD_LOGIC_VECTOR (31 downto 0));
end IFetch;

--Sã se determine numãrul de valori pozitive ?i impare dintr-un ?ir de N elemente stocat în memorie 
--începând cu adresa 8. N se cite?te din memorie de la adresa 4. Numãrul de valori determinate se va scrie 
 --în memorie la adresa 0.


architecture Behavioral of IFetch is
signal a :std_logic_vector(31 downto 0) := (others =>'0'); --suma
signal b :std_logic_vector(31 downto 0) := (others =>'0'); --mux1
signal q :std_logic_vector(31 downto 0) := (others =>'0'); 
signal d :std_logic_vector(31 downto 0) := (others =>'0'); 


type rom_mem is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
signal mem : rom_mem := (
        -- $1=N, $2=contor; $3=index
        0  => B"100011_00000_00001_0000000000000100",  -- X"8C010004", 00: lw $1, 4($0) ; $1 <= Mem[$0 + 4] ; incarca valoarea de la adresa 4 din memorie în registrul $1
        1  => B"000000_00000_00000_00010_00000_100000",  -- X"00001020", 01: add $2, $0, $0 ; $2 <= $0 + $0 ; initializeaza registrul $2 cu 0
        2  => B"000000_00000_00000_00011_00000_100000",  -- X"00001820", 02: add $3, $0, $0 ; $3 <= $0 + $0 ; initializeaza registrul $3 cu 0
    
        3 => B"000100_00001_00000_0000000000001001",  -- X"10200009" , 03: beq $1, $0, 9 ; dacã N == 0 sare la instructiunea 13 (adresa de salt : 0x00000034) ; verifica daca mai sunt numere de testat

        4  => B"100011_00011_00100_0000000000001000",  -- X"8C640008", 04: lw $4, 8($3) ; $4 <= Mem[$3 + 8] ; incarca in registrul $4 valoarea ce urmeaza sa fie testata
        5  => B"000000_00000_00100_00101_00000_101010", -- X"0004282A", 05: slt $5, $0, $4 ; daca $4 > 0 atunci $5 = 1 altfel $5 = 0 ; verifica daca numarul e pozitiv
        6  => B"000100_00101_00000_0000000000000011",  -- X"10A00003", 06: beq $5, $0, 3 ; daca $5 == $0 inseamna ca numarul e negativ, sare la inst 10  (adresa de salt : 0x00000028)
        7  => B"001100_00100_00110_0000000000000001",  -- X"30860001", 07: andi $6, $4, 1 ; $6 <= $4 AND 1 , rezultatul este 1 dacã $4 este impar ; verifica daca numarul este par
        8  => B"000100_00110_00000_0000000000000001",  -- X"10C00001", 08: beq $6, $0, 1 ; dacã $6 == $0  numarul e par sare la inst 10 (adresa de salt : 0x00000028)
        9  => B"001000_00010_00010_0000000000000001",  -- X"20420001", 09: addi $2, $2, 1 ; $2 = $2 + 1 ; creste contorul pentru numere pare si pozitive 
        
        10  => B"001000_00011_00011_0000000000000100",  -- X"20630004", 10: addi $3, $3, 4 ; $3 <= $3 + 4 ; trecem la urmatorul index
        11 => B"001000_00001_00001_1111111111111111",  -- X"2021FFFF", 11: addi $1, $1, -1 ; $1 <= $1 - 1 ; decrementam N 
        12 => B"000010_00000000000000000000000011",  -- X"08000003" , 12: j 3 ; sare la instructiunea 3 (adresa de salt : 0x0000000C)
        
        13 => B"101011_00000_00010_0000000000000000",  -- X"AC020000", 13 :sw $2, 0($0) ; Mem[$0 + 0] = $2 ; scrie valoarea lui $2 in memorie la adresa 0
        others=>"00000000000000000000000000000000"
    );


begin
process(clk,rst)
begin
    if rst='1' then
        q<= (others =>'0');
    else if rising_edge(clk) then
            if en='1' then
                q<=d;
            end if;
        end if;
    end if;
end process;

a<=q+4;
pc_plus<=a;

process(PCSrc,a, branchAdr)
begin
    if PCSrc = '0' then     
        b<=a;
    else b<= branchAdr;
    end if;
end process;

process(jump,b,jumpAdr)
begin
    if jump ='0' then
        d<=b;
    else d<=jumpAdr;
    end if;
end process;

instr <= mem(conv_integer(q(6 downto 2))); 

end Behavioral;
