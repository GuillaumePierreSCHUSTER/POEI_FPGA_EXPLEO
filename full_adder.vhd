library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
	Port ( 
		-- INPUT --
		A    : in  std_logic;
        B    : in  std_logic;
        Cin  : in  std_logic;
		-- OUTPUT --
		S    : out std_logic;
        Cout : out std_logic
	);
end full_adder;

architecture behavior of full_adder is
    signal Q1 : std_logic;
    signal Q2 : std_logic;
    signal Q3 : std_logic;
    
begin
    Q1   <= A xor B;
    S    <= Q1 xor Cin;
    Q2   <= Q1 and Cin;
    Q3   <= A and B;
    Cout <= Q2 or Q3;
end behavior;

