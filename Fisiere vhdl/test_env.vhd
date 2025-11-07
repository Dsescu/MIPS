library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity test_env is
    Port ( an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           clk : in STD_LOGIC);
end test_env;

architecture Behavioral of test_env is

signal branchAdr :std_logic_vector(31 downto 0) := (X"00000010");
signal jumpAdr :std_logic_vector(31 downto 0) := (X"00000000");
signal digits :std_logic_vector(31 downto 0) := (others =>'0');
signal pc_plus :std_logic_vector(31 downto 0) := (others =>'0');
signal instr :std_logic_vector(31 downto 0) := (others =>'0');
signal aluRes :std_logic_vector(31 downto 0) := (others =>'0');
signal aluResOut :std_logic_vector(31 downto 0) := (others =>'0');
signal memData :std_logic_vector(31 downto 0) := (others =>'0');


signal wd :std_logic_vector(31 downto 0) := (others =>'0');
signal rd1 :std_logic_vector(31 downto 0) := (others =>'0');
signal rd2 :std_logic_vector(31 downto 0) := (others =>'0');
signal ext_imm :std_logic_vector(31 downto 0) := (others =>'0');
signal func :std_logic_vector(5 downto 0) := (others =>'0');
signal sa :std_logic_vector(4 downto 0) := (others =>'0');


signal rst: std_logic := btn(1); 
signal PCSrc: std_logic; 
signal sel: std_logic_vector(2 downto 0) := sw(7)&sw(6)&sw(5); 

signal en: std_logic; 
signal regDst: std_logic; 
signal extOp: std_logic; 
signal aluSrc: std_logic; 
signal branch: std_logic; 
signal jump: std_logic; 
signal memWr: std_logic; 
signal memToReg: std_logic; 
signal regwr: std_logic; 
signal zero: std_logic; 
signal aluOp: std_logic_vector(2 downto 0); 


component MPG is
    Port ( enable : out STD_LOGIC;
           btn : in STD_LOGIC;
           clk : in STD_LOGIC);
end component;

component SSD is
    Port ( clk : in STD_LOGIC;
           digits : in STD_LOGIC_VECTOR(31 downto 0);
           an : out STD_LOGIC_VECTOR(7 downto 0);
           cat : out STD_LOGIC_VECTOR(6 downto 0));
end component;    

component IFetch is
    Port ( jump : in STD_LOGIC;
           jumpAdr : in STD_LOGIC_VECTOR (31 downto 0);
           PCSrc : in STD_LOGIC;
           branchAdr : in STD_LOGIC_VECTOR (31 downto 0);
           en : in STD_LOGIC;
           rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           pc_plus : out STD_LOGIC_VECTOR (31 downto 0);
           instr : out STD_LOGIC_VECTOR (31 downto 0));
end component;

component ID is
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
end component;

component UC is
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
end component;

component EX is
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
end component;

component MEM is
    Port ( memWr : in STD_LOGIC;
           aluResIn : in STD_LOGIC_VECTOR (31 downto 0);
           rd2 : in STD_LOGIC_VECTOR (31 downto 0);
           clk : in STD_LOGIC;
           en : in STD_LOGIC;
           memData : out STD_LOGIC_VECTOR (31 downto 0);
           aluResOut : out STD_LOGIC_VECTOR (31 downto 0));
end component;


begin
monopulse2: MPG port map(en ,btn(0),clk);
if1: IFetch port map(jump,jumpAdr,PCSrc,branchAdr,en,rst,clk,pc_plus,instr);
uc1: UC port map(instr(31 downto 26),regDst,extOp,aluSrc,branch,jump,memWr,memToReg,regwr,aluOp);
led(10 downto 0)<= aluOp&regDst&extOp&aluSrc&branch&jump&memWr&memToReg&regwr;


id1: ID port map( regwr,clk, instr(26 downto 0),regDst,en,extOp,wd,func,sa,rd1,rd2,ext_imm);
ex1: EX port map(rd1,rd2,ext_imm,sa,func,aluOp,pc_plus,aluSrc,zero,aluRes,branchAdr);
mem1: MEM port map(memWr,aluRes,rd2,clk,en, memData, aluResOut);
--wd<=rd1+rd2;
process(aluResOut,memData,memToReg)
begin
    if memToReg='1' then wd<=memData;
    else wd<=aluResOut;
    end if;
end process;

PCSrc<=branch and zero;
jumpAdr<=pc_plus(31 downto 28) & (instr(25 downto 0) & "00") ;

process(pc_plus, instr,sel,rd1,rd2,wd,ext_imm,aluResOut,memData)
begin
    case sel is
        when "000" =>  digits<=instr;
        when "001" =>  digits<=pc_plus;
        when "010" =>  digits<=rd1;
        when "011" =>  digits<=rd2;
        when "100" =>  digits<=ext_imm;
        when "101" =>  digits<=aluResOut;
        when "110" =>  digits<=memData;
        when "111" =>  digits<=wd;
    end case;
end process;
afisor: SSD port map(clk,digits,an,cat);

end Behavioral;
