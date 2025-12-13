library ieee;
use ieee.std_logic_1164.all;

Entity Full_N_Adder Is
    Generic (n:integer:=4);
    PORT(
        a, b : IN std_logic_vector(n-1 downto 0);
        cin : IN std_logic;
        cout : OUT std_logic;
        f  : OUT std_logic_vector(n-1 downto 0)
    );

END Full_N_Adder;

Architecture F_nadd OF Full_N_Adder IS
	COMPONENT oneBitAdder Is
		port(
			a, b, cin: IN std_logic;
			f, cout : OUT std_logic
		);
	END COMPONENT;

    signal temp : std_logic_vector(n downto 0);

BEGIN
    temp (0)<=cin;
    loop1: for i in 0 to n-1 generate
        OBA: oneBitAdder port map (a(i), b(i), temp(i), f(i), temp(i+1));
    end generate ;
    cout <= temp(n);
END F_nadd;

